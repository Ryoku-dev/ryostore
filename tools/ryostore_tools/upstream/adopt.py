"""Bootstrap an integration candidate for a port that has none, by blob, basename and line similarity."""
from __future__ import annotations

from collections import Counter
from pathlib import Path, PurePosixPath

from .model import Integration, UpstreamError, local_path
from .source import blob_id
from .status import local_files


THRESHOLD = 0.5
COMMON = 40  # a line found in more upstream files than this says nothing about origin


def _lines(data: bytes) -> list[str] | None:
    if b"\0" in data:
        return None
    try:
        text = data.decode()
    except UnicodeDecodeError:
        return None
    return [line.strip() for line in text.splitlines() if len(line.strip()) > 3]


def adopt(item: Path, source, revision: str) -> tuple[dict, dict]:
    """Return a schema-2 candidate (disabled until reviewed) and a summary with every match and its score."""
    tree = {path: oid for path, (mode, oid) in source.files(revision).items() if mode in ("100644", "100755")}
    by_blob, by_name = {}, {}
    for path, oid in tree.items():
        by_blob.setdefault(oid, []).append(path)
        by_name.setdefault(PurePosixPath(path).name, []).append(path)
    local = {target: local_path(item, target).read_bytes() for target in local_files(item)}
    matches, claimed = {}, set()
    for target, data in local.items():
        paths = by_blob.get(blob_id(data), [])
        if paths:
            name = PurePosixPath(target).name
            best = sorted(paths, key=lambda p: (PurePosixPath(p).name != name, p))[0]
            if best not in claimed:
                matches[target] = (best, 1.0, "blob")
                claimed.add(best)
    remaining = {t: lines for t, data in local.items() if t not in matches and (lines := _lines(data))}
    suffixes = {PurePosixPath(t).suffix for t in remaining}
    candidates = [p for p in tree if PurePosixPath(p).suffix in suffixes and p not in claimed]
    source.prefetch(revision, candidates)
    index: dict[str, set[str]] = {}
    for path in candidates:
        try:
            data = source.read(revision, path)
        except UpstreamError:
            continue
        for line in set(_lines(data or b"") or ()):
            index.setdefault(line, set()).add(path)
    for target, lines in sorted(remaining.items()):
        votes = Counter()
        for line in lines:
            owners = index.get(line, ())
            if len(owners) <= COMMON:
                votes.update(owners)
        name = PurePosixPath(target).name
        scored = sorted(((count / len(lines) + (0.05 if PurePosixPath(p).name == name else 0), p) for p, count in votes.items() if p not in claimed), reverse=True)
        if scored and scored[0][0] >= THRESHOLD:
            score, path = scored[0]
            matches[target] = (path, round(min(score, 1.0), 3), "basename+lines" if PurePosixPath(path).name == name else "lines")
            claimed.add(path)
    candidate = {"schema": 2, "enabled": False, "origin": "upstream",
                 "reason": "Candidate from tools/upstream.py adopt; review every mapping, add rules, exclusions and adapters, then enable.",
                 "upstreams": [{"repo": source.repo, "branch": source.branch, "revision": revision}],
                 "rules": [], "exceptions": {path: target for target, (path, _, _) in sorted(matches.items())},
                 "excluded": {}, "adapters": [], "identityExclusions": {}, "bindingSources": []}
    Integration.parse(candidate)
    summary = {"item": item.name, "revision": revision, "local": len(local), "matched": len(matches),
               "byBlob": sum(1 for m in matches.values() if m[2] == "blob"),
               "matches": {target: {"upstream": path, "score": score, "by": how} for target, (path, score, how) in sorted(matches.items())},
               "unmatched": sorted(set(local) - set(matches))}
    return candidate, summary
