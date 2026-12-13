"""Find which upstream revision a port's files really came from: the pin that matches most files, and a per-file `since`."""
from __future__ import annotations

import hashlib
from pathlib import Path

from .model import Integration, load_lock, local_path
from .source import blob_id
from .status import mapped_files
from .transform import apply as transform


RECENT = 40  # upstream versions per transformed file whose contents are fetched for comparison


def discover(item: Path, integration: Integration, sources: dict) -> tuple[dict, dict]:
    """Return the report and the lock with `since` set for every file that matches an upstream version."""
    lock = load_lock(item)
    mapped = mapped_files(item, integration, sources)
    report = {"upstreams": {}, "files": {}, "unmatched": []}
    for upstream in integration.upstreams:
        source = sources[upstream.repo]
        files = {}
        for target, (repo, path) in mapped.items():
            local = local_path(item, target)
            if repo == upstream.repo and local.is_file() and not integration.adapter(target):
                files[upstream.repo_path(path)] = (target, local.read_bytes())
        history = source.history(sorted(files))
        versions: dict[str, list[str]] = {}
        for _, touched in history:
            for path, oid in touched.items():
                if oid and path in files:
                    versions.setdefault(path, []).append(oid)
        matching: dict[str, set[str]] = {}
        contents: dict[str, bytes] = {}
        wanted = set()
        for path, (target, data) in files.items():
            local_oid = blob_id(data)
            matching[path] = {oid for oid in versions.get(path, []) if oid == local_oid}
            if local_oid in matching[path]:
                contents[local_oid] = data
            elif integration.transforms(integration.key(upstream.repo, upstream.item_path(path))):
                wanted.update(versions.get(path, [])[-RECENT:])
        contents.update(source.blobs(wanted) if wanted else {})
        for path, (target, data) in files.items():
            if matching[path]:
                continue
            transforms = integration.transforms(integration.key(upstream.repo, upstream.item_path(path)))
            matching[path] = {oid for oid in versions.get(path, [])[-RECENT:] if oid in contents and transform(transforms, target, contents[oid]) == data}
        current: dict[str, str | None] = {}
        since: dict[str, str] = {}
        best, best_score = upstream.revision, -1
        for sha, touched in history:
            for path, oid in touched.items():
                if path not in files:
                    continue
                current[path] = oid
                if oid in matching[path]:
                    since[path] = sha
            score = sum(1 for path, oid in current.items() if oid in matching[path])
            if score >= best_score:
                best, best_score = sha, score
        report["upstreams"][upstream.repo] = {"pin": upstream.revision, "suggested": best, "matching": max(best_score, 0), "files": len(files)}
        for path, (target, data) in files.items():
            if path not in since:
                report["unmatched"].append(target)
                continue
            oid = next(o for o in reversed(versions[path]) if o in matching[path])
            original = contents.get(oid)
            entry = {"upstream": upstream.repo, "path": upstream.item_path(path), "since": since[path], "blob": oid}
            if original is not None:
                entry["sha256"] = hashlib.sha256(original).hexdigest()
                entry["transformed"] = hashlib.sha256(data).hexdigest()
            lock[target] = entry
            report["files"][target] = since[path]
    report["unmatched"].sort()
    return report, lock
