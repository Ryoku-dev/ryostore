from __future__ import annotations

import json
from pathlib import Path
import re

from .merge import UpdatePlan
from .model import ANNOUNCEMENT, CONFIG, CREDITS, REPORT, Integration, UpstreamError, json_bytes, local_path
from .report import local_commits, markdown, record
from .repository import preflight_outputs


PAUSE_REASON = 'downloadPauseReason = "Upstream update awaits native, resource and owner acceptance."'


def paused_metadata(metadata: str) -> str:
    """Bump the port's patch version and keep downloads paused until the owner accepts the update. A version that
    already waits for acceptance reached nobody, so a newer update reuses it."""
    if PAUSE_REASON in metadata.splitlines() and "downloadPaused = true" in metadata.splitlines():
        return metadata
    version = re.search(r'^version = "(\d+)\.(\d+)\.(\d+)"$', metadata, re.MULTILINE)
    if not version:
        raise UpstreamError("Cannot safely bump the port's patch version")
    metadata = metadata[:version.start()] + f'version = "{version[1]}.{version[2]}.{int(version[3]) + 1}"' + metadata[version.end():]
    if not re.search(r"^downloadPaused\s*=", metadata, re.MULTILINE):
        first_table = re.search(r"^\[", metadata, re.MULTILINE)
        offset = first_table.start() if first_table else len(metadata)
        return metadata[:offset] + "downloadPaused = true\n" + PAUSE_REASON + "\n\n" + metadata[offset:]
    metadata = re.sub(r"^downloadPaused\s*=.*$", "downloadPaused = true", metadata, flags=re.MULTILINE)
    if re.search(r"^downloadPauseReason\s*=", metadata, re.MULTILINE):
        return re.sub(r"^downloadPauseReason\s*=.*$", PAUSE_REASON, metadata, count=1, flags=re.MULTILINE)
    return metadata.replace("downloadPaused = true", "downloadPaused = true\n" + PAUSE_REASON, 1)


def apply_plan(root: Path, item: Path, integration: Integration, plan: UpdatePlan, validate=None, generate=None, derive=None) -> dict:
    """Write the plan transactionally: runtime files, lock, conflicts, advanced pins, derived contributions and
    generated outputs. Any failure restores every touched file."""
    if plan.disabled:
        raise UpstreamError("Disabled integration: " + integration.raw["reason"])
    if generate:
        preflight_outputs(root)
    contributors = local_commits(root, item)
    report = record(plan, integration, contributors)
    if not plan.advanced and not plan.writes and not plan.blockers:
        return report
    writes = dict(plan.writes)
    if plan.advanced:
        # Derived files follow this file's key order, so it keeps the one its author wrote.
        writes[CONFIG] = (json.dumps(integration.with_revisions(plan.revisions), indent=2, ensure_ascii=False) + "\n").encode()
        writes["item.toml"] = paused_metadata(writes.get("item.toml", (item / "item.toml").read_bytes()).decode()).encode()
    previous_credits = json.loads((item / CREDITS).read_text()) if (item / CREDITS).exists() else {"schema": 1, "upstream": [], "local": []}
    for field, rows in (("upstream", plan.commits), ("local", contributors)):
        merged = {row["sha"]: row for row in previous_credits[field]}
        merged.update({row["sha"]: row for row in rows})
        previous_credits[field] = list(merged.values())
    writes[CREDITS] = json_bytes(previous_credits)
    writes[REPORT] = json_bytes(report)
    writes[ANNOUNCEMENT] = markdown(item.name, report).encode()
    originals = {}

    def remember(path: Path) -> None:
        if path not in originals:
            originals[path] = (path.read_bytes(), path.stat().st_mode & 0o777) if path.exists() else None

    def write(path, data):
        path = local_path(root, path.relative_to(root).as_posix())
        remember(path)
        path.parent.mkdir(parents=True, exist_ok=True)
        if data is None:
            path.unlink(missing_ok=True)
        else:
            path.write_bytes(data)
            path.chmod(originals[path][1] if originals[path] else 0o644)

    try:
        for relative, data in writes.items():
            write(local_path(item, relative), data)
        if derive:
            for relative in derive(False)["changed"]:
                remember(local_path(item, relative))
            derive(True)
        if validate:
            validate()
        if generate:
            for path, data in generate().items():
                if not path.is_file() or path.read_bytes() != data:
                    write(path, data)
    except Exception:
        for path, original in originals.items():
            if original is None:
                path.unlink(missing_ok=True)
            else:
                path.write_bytes(original[0])
                path.chmod(original[1])
        raise
    return report
