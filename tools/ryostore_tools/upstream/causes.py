"""One cause, one entry: files that cannot load for the same missing module or folder share one row in
`conflicts.json`. Each file keeps its own row inside it, so nothing is lost and other faults stay listed."""
from __future__ import annotations

import posixpath
import re

from .model import STORE_CHECK


_PATH = re.compile(r"(?:relative import|JavaScript import|\.js include) '([^']+)' points at nothing")
_MODULE = re.compile(r"QML module '([^']+)' is not on a fresh Ryoku")


def cause(message: str, target: str) -> str | None:
    """What a store finding says is missing: a path in the item or a QML module."""
    if found := _PATH.search(message):
        return posixpath.normpath(posixpath.join(posixpath.dirname(target), found[1]))
    found = _MODULE.search(message)
    return f"QML module {found[1]}" if found else None


def split(reason: str) -> dict:
    """A held file's findings, one per line, as the row's `reason` and `also`."""
    first, *rest = reason.split("\n")
    return {"reason": first, "also": rest} if rest else {"reason": first}


def fold(rows: list[dict]) -> list[dict]:
    found: dict[str, list[dict]] = {}
    for row in rows:
        if row.get("kind") == "store" and row.get("target"):
            messages = [row["reason"], *row.get("also", [])]
            if key := next((c for m in messages if (c := cause(m, row["target"]))), None):
                found.setdefault(key, []).append(row)
    grouped = {id(row) for group in found.values() if len(group) > 1 for row in group}
    result = [row for row in rows if id(row) not in grouped]
    for key, group in found.items():
        if len(group) < 2:
            continue
        missing = "not on a fresh Ryoku" if key.startswith("QML module ") else "not in the item"
        files = [{k: v for k, v in row.items() if k != "kind"} for row in group]
        result.append({"kind": "missing", "path": key, "target": None, "files": files,
                       "reason": f"{len(files)} files cannot load: {key} is {missing}"})
    return result


def unfold(rows: list[dict]) -> list[dict]:
    result = []
    for row in rows:
        result += [dict(file, kind="store") for file in row["files"]] if row.get("kind") == "missing" else [row]
    return result


def resolved(rows: list[dict], names: list[str]) -> tuple[list[dict], list[dict]]:
    """(rows that are settled, rows that stay) for `resolve`. Naming a cause settles that one finding of each
    of its files: a file with another fault keeps a row for it."""
    done, kept = [], []
    for row in unfold(rows):
        if row.get("target") in names or row["path"] in names:
            done.append(row)
            continue
        messages = [row["reason"], *row.get("also", [])]
        left = [m for m in messages if not (row.get("target") and cause(m, row["target"]) in names)]
        if len(left) == len(messages):
            kept.append(row)
            continue
        done.append(row)
        if left:
            other = {k: v for k, v in row.items() if k != "also"}
            other["reason"] = left[0] if left[0].startswith(STORE_CHECK) else STORE_CHECK + left[0]
            kept.append(dict(other, also=left[1:]) if left[1:] else other)
    return done, fold(kept)
