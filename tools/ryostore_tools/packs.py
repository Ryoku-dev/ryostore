"""One archive per item version, so the Store fetches an item in one go.

A workflow makes them after a merge, from the merged files alone, and puts them on the
`packs` release. Nobody writes or uploads one, and nothing of an item is run here. The name
is the manifest's hash, so an archive never changes and every listed version has its own.
The Store checks each file in it against the manifest, and fetches the files one by one
when there is no archive.
"""

from __future__ import annotations

import gzip
import hashlib
import io
import json
from pathlib import Path
import tarfile
from typing import Any, Iterator

from .tracks import CATEGORIES, Git, TrackError, registry_rows


# packMinFiles in ryostore-app: the Store asks for no archive of a smaller item
PACK_FILES = 50
# GitHub takes 1000 files on a release
KEEP = 900


def listed(git: Git, pins: dict, head: str) -> Iterator[tuple[str, str, str, str]]:
    """(name, commit, label, manifest path) of every item version people can install now."""
    seen = set()
    registries: dict = {}
    for category in CATEGORIES:
        versions = [(head, row) for row in registry_rows(git, head, category, registries).values()]
        versions += [(pin["commit"], registry_rows(git, pin["commit"], category, registries)[item_id]) for item_id, pin in pins[category].items()]
        for commit, row in versions:
            name = f"{row['manifestSha256']}.tar.gz"
            if name not in seen:
                seen.add(name)
                yield name, commit, f"{category}/{row['id']}", row.get("manifest", "manifest.json")


def pack(git: Git, commit: str, label: str, manifest_path: str, name: str) -> bytes | None:
    """The archive of one item version, or None when it has too few files for one."""
    where = f"{label}@{commit[:10]}"
    raw = git.show(commit, f"{label}/{manifest_path}") or b""
    if f"{hashlib.sha256(raw).hexdigest()}.tar.gz" != name:
        raise TrackError(f"{where}: manifest.json does not match the registry's manifestSha256")
    files: list[dict[str, Any]] = sorted((entry for entry in json.loads(raw)["files"] if entry["install"]), key=lambda entry: entry["source"])
    if len(files) < PACK_FILES:
        return None
    stored = git.files(f"{commit}:{label}")
    missing = [entry["source"] for entry in files if entry["source"] not in stored]
    if missing:
        raise TrackError(f"{where}: manifest names files that are not there: {', '.join(missing[:5])}")
    contents = git.blobs(sorted({stored[entry["source"]] for entry in files}))
    out = io.BytesIO()
    with gzip.GzipFile(filename="", mode="wb", compresslevel=9, fileobj=out, mtime=0) as zipped, \
            tarfile.open(fileobj=zipped, mode="w", format=tarfile.PAX_FORMAT) as archive:
        for entry in files:
            data = contents[stored[entry["source"]]]
            if len(data) != entry["size"] or hashlib.sha256(data).hexdigest() != entry["sha256"]:
                raise TrackError(f"{where}: {entry['source']} differs from the manifest")
            member = tarfile.TarInfo(entry["source"])
            member.size = len(data)
            archive.addfile(member, io.BytesIO(data))
    return out.getvalue()


def write(git: Git, pins: dict, head: str, have: list[str], out: Path) -> tuple[list[str], list[str]]:
    """Write the archives that are not in have; have is oldest first. Returns a line for each
    one and the old ones to delete, which no listed version uses."""
    out.mkdir(parents=True, exist_ok=True)
    wanted, lines = set(), []
    for name, commit, label, manifest_path in listed(git, pins, head):
        wanted.add(name)
        if name in have:
            continue
        data = pack(git, commit, label, manifest_path, name)
        if data is not None:
            (out / name).write_bytes(data)
            lines.append(f"{label} {commit[:10]} {name} {len(data)}")
    spare = [name for name in have if name not in wanted]
    return lines, spare[:max(0, len(have) + len(lines) - KEEP)]
