"""Divergence of a port from its upstream, derived from the tree instead of a hand-kept patch list."""
from __future__ import annotations

import difflib
import hashlib
import posixpath
from pathlib import Path

from .model import Integration, UpstreamError, fill, glob_match, load_lock, local_path
from .transform import apply as transform


SKIPPED = ("data/upstream/", "data/keybindings.json", "data/KEYBINDINGS.md")


def local_files(item: Path) -> list[str]:
    """Shipped port files (qml/, bin/, data/), minus upstream bookkeeping and the shortcut ledger."""
    result = []
    for top in ("qml", "bin", "data"):
        folder = local_path(item, top)
        if not folder.is_dir():
            continue
        for path in folder.rglob("*"):
            relative = path.relative_to(item).as_posix()
            if path.is_file() and not path.is_symlink() and "__pycache__" not in path.parts and not relative.startswith(SKIPPED):
                result.append(relative)
    return sorted(result)


def mapped_files(item: Path, integration: Integration, sources: dict | None = None) -> dict[str, tuple[str, str]]:
    """Local file -> (upstream repo, upstream path) from the lock and the exceptions, then from the rules: over each
    pinned tree with sources, or offline by reading each local path back through the rules."""
    mapped = {target: (row["upstream"], row["path"]) for target, row in load_lock(item).items()}
    for key, target in integration.raw["exceptions"].items():
        mapped.setdefault(target, integration.split(key))
    if sources:
        for upstream in integration.upstreams:
            for path in sources[upstream.repo].files(upstream.revision):
                relative = upstream.item_path(path)
                target = integration.target(integration.key(upstream.repo, relative)) if relative else None
                if target:
                    mapped.setdefault(target, (upstream.repo, relative))
        return mapped
    for target in local_files(item):
        for rule in [] if target in mapped else integration.raw["rules"]:
            captures = glob_match(rule["to"], target)
            key = fill(rule["from"], captures) if captures is not None else None
            if key and integration.target(key) == target:
                mapped[target] = integration.split(key)
                break
    return mapped


def _structural(text: bytes) -> bytes:
    """A `qmldir` without its type-listing lines: only module, import, optional import and depends lines remain."""
    try:
        lines = text.decode().splitlines()
    except UnicodeDecodeError:
        return text
    return "\n".join(l for l in lines if not (len(l.split()) > 1 and l.split()[-1].endswith((".qml", ".js", ".mjs")))).encode()


def _qmldir_class(target: str, data: bytes, original: bytes, expected: bytes) -> str | None:
    """For a carried `qmldir`, type-listing lines are Ryoku's own add/remove delta, never a patch; only the module,
    import and depends lines must match upstream. None for other files, which fall back to a byte comparison."""
    if posixpath.basename(target) != "qmldir":
        return None
    if data == original:
        return "identical"
    return "transformed-only" if _structural(data) == _structural(expected) else "patched"


def changed_lines(before: bytes, after: bytes) -> int | None:
    try:
        old, new = before.decode().splitlines(), after.decode().splitlines()
    except UnicodeDecodeError:
        return None
    return sum(1 for line in difflib.unified_diff(old, new, lineterm="", n=0) if line[:1] in "+-" and not line.startswith(("+++", "---")))


def divergence(item: Path, integration: Integration, sources: dict | None = None) -> tuple[dict, dict]:
    """Class every port file as identical, transformed-only, patched, adapter, ryoku-only, dropped or unverified.
    Offline it compares against the lock's digests; with sources it reads upstream, counts patched lines and
    returns lock entries for mapped files that had none."""
    lock = load_lock(item)
    mapped = mapped_files(item, integration, sources)
    repos = {u.repo for u in integration.upstreams}
    if sources:
        wanted: dict[tuple[str, str], set[str]] = {}
        for target, (repo, path) in mapped.items():
            if repo not in repos:
                continue
            upstream = integration.upstream(repo)
            revision = lock[target]["since"] if target in lock else upstream.revision
            wanted.setdefault((repo, revision), set()).add(upstream.repo_path(path))
        for (repo, revision), paths in wanted.items():
            sources[repo].prefetch(revision, paths)
    files, patched = {}, 0
    for target in sorted(set(local_files(item)) | set(mapped)):
        path = local_path(item, target)
        row = {}
        if integration.adapter(target):
            row["class"] = "adapter"
        elif target not in mapped:
            row["class"] = "ryoku-only"
        elif not path.is_file():
            row["class"] = "dropped"
        else:
            repo, upstream_path = mapped[target]
            key = integration.key(repo, upstream_path)
            row["upstream"] = key
            data, entry = path.read_bytes(), lock.get(target)
            original = None
            if sources and repo in repos:
                upstream = integration.upstream(repo)
                revision = entry["since"] if entry else upstream.revision
                try:
                    original = sources[repo].read(revision, upstream.repo_path(upstream_path))
                except UpstreamError:
                    original = None
                if original is not None and entry is None:
                    lock[target] = {"upstream": repo, "path": upstream_path, "since": revision,
                                    "blob": sources[repo].files(revision)[upstream.repo_path(upstream_path)][1],
                                    "sha256": hashlib.sha256(original).hexdigest(),
                                    "transformed": hashlib.sha256(transform(integration.transforms(key), target, original)).hexdigest()}
            if original is not None:
                expected = transform(integration.transforms(key), target, original)
                if row_class := _qmldir_class(target, data, original, expected):
                    row["class"] = row_class
                    if row_class == "patched":
                        row["lines"] = changed_lines(_structural(expected), _structural(data))
                else:
                    row["class"] = "identical" if data == original else "transformed-only" if data == expected else "patched"
                    if row["class"] == "patched":
                        row["lines"] = changed_lines(expected, data)
            elif entry and "sha256" in entry:
                digest = hashlib.sha256(data).hexdigest()
                row["class"] = "identical" if digest == entry["sha256"] else "transformed-only" if digest == entry.get("transformed") else "patched"
                if row["class"] == "patched":
                    row["lines"] = None
            else:
                row["class"] = "unverified"
        if isinstance(row.get("lines"), int):
            patched += row["lines"]
        files[target] = row
    summary = {}
    for row in files.values():
        summary[row["class"]] = summary.get(row["class"], 0) + 1
    report = {"schema": 1, "revisions": {u.repo: u.revision for u in integration.upstreams}, "summary": dict(sorted(summary.items())),
              "patchedLines": patched, "linesCounted": bool(sources), "files": files}
    if "budget" in integration.raw:
        limit = integration.raw["budget"]["maxPatchedLines"]
        report["budget"] = {"maxPatchedLines": limit, "over": bool(sources) and patched > limit}
    return report, lock
