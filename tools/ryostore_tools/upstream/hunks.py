"""Settle the overlaps a line merge leaves when only one answer makes sense; the rest stays open for a person.

An open place keeps Ryoku's text, so one overlap no longer costs a file its other upstream changes. Every settled
place is reported, because a reviewer has to be able to look at it."""
from __future__ import annotations

import difflib
import json
from pathlib import Path
import re
import subprocess
import tempfile

from ..parts import _lex
from . import sides


MARK = 60
HUNK = re.compile(rf"(?ms)^<{{{MARK}}} ours\r?\n(.*?)^\|{{{MARK}}} base\r?\n(.*?)^={{{MARK}}}\r?\n(.*?)^>{{{MARK}}} upstream\r?\n")
IMPORT = re.compile(r"\s*(?:\.?import|\.?pragma)\b|\s*//")
# A number or a dotted name is one word: half of each side makes a third thing nobody wrote.
WORD = re.compile(r"\n\s*|[\w.]+[^\S\n]*|[^\w\s][^\S\n]*|[^\S\n]+")
# Below this likeness a side rewrote the lines, and words that still line up do so by chance.
ALIKE = 0.6


def _git_merge(ours: bytes, base: bytes, theirs: bytes) -> tuple[int, str]:
    with tempfile.TemporaryDirectory(prefix="ryoku-merge-") as directory:
        files = [Path(directory) / name for name in ("ours", "base", "upstream")]
        for path, content in zip(files, (ours, base, theirs)):
            path.write_bytes(content)
        labels = [part for name in ("ours", "base", "upstream") for part in ("-L", name)]
        result = subprocess.run(["git", "merge-file", "-p", "--diff3", f"--marker-size={MARK}", *labels, *map(str, files)], capture_output=True)
    if result.returncode < 0 or result.returncode > 127:
        raise ValueError(result.stderr.decode(errors="replace").strip() or "git merge-file failed")
    return result.returncode, result.stdout.decode(errors="surrogateescape")


def _imports(ours: list[str], base: list[str], theirs: list[str]) -> list[str] | None:
    """Both sides' import changes, unless they changed the same import."""
    dropped, added = [r for r in base if r not in theirs], [r for r in theirs if r not in base]
    if added and any(row not in ours for row in dropped):
        return None
    kept = [row for row in ours if row not in dropped]
    return kept + [row for row in added if row not in kept]


def _within(ours: list[str], base: list[str], theirs: list[str]) -> bool:
    """Ryoku only added lines, and upstream now has them all. A line Ryoku removed never counts: it would come back."""
    ours, base, theirs = ([line.strip().rstrip(",") for line in rows] for rows in (ours, base, theirs))
    return all(line in ours for line in base) and all(line in theirs for line in ours if line not in base)


def _likeness(one: str, other: str) -> float:
    words = [WORD.findall(text) for text in (one, other)]
    # ponytail: the matcher is quadratic, so a hunk this big goes to a person.
    return 0.0 if max(map(len, words)) > 3000 else difflib.SequenceMatcher(None, *words, False).ratio()


def _words(ours: str, base: str, theirs: str) -> str | None:
    """A three-way merge word by word: edits that touch different words of the same lines."""
    rows = [WORD.findall(text) for text in (ours, base, theirs)]
    if min(_likeness(base, ours), _likeness(base, theirs)) < ALIKE:
        return None
    count, merged = _git_merge(*("".join(word.replace("\n", "\x01") + "\n" for word in row).encode(errors="surrogateescape") for row in rows))
    return None if count else merged.replace("\n", "").replace("\x01", "\n")


def _settle(ours: str, base: str, theirs: str, port: set[str] | None = None) -> tuple[str, str] | None:
    """`port` is the stripped lines of Ryoku's whole file, given for code, where the rules of `sides` hold."""
    squeezed = ["".join(text.split()) for text in (ours, base, theirs)]
    if squeezed[0] == squeezed[2] or squeezed[1] == squeezed[2]:
        return ours, "only the spacing differs"
    if squeezed[0] == squeezed[1]:
        return theirs, "Ryoku had only changed the spacing"
    rows = [[line for line in text.splitlines() if line.strip()] for text in (ours, base, theirs)]
    if all(IMPORT.match(line) for side in rows for line in side) and (merged := _imports(*rows)) is not None:
        return "".join(line + "\n" for line in merged) + ("\n" if ours.endswith("\n\n") else ""), "both sides' import changes are in"
    if _within(*rows):
        return theirs, "upstream now has the lines Ryoku had added"
    if not rows[0] and len(rows[2]) <= len(rows[1]) and _likeness(base, theirs) >= ALIKE:
        return ours, "upstream edited lines Ryoku had removed; they stay out"
    if all(rows) and (merged := _words(ours, base, theirs)) is not None:
        return merged, "both sides changed different words"
    if port is not None:
        return (sides.around(ours, base, theirs) or sides.unguarded(ours, base, theirs)
                or sides.gone(ours, base, theirs, port, lambda one, other: _likeness(one, other) >= ALIKE))
    return None


def merge(base: bytes, ours: bytes, theirs: bytes, path: str = "") -> tuple[bytes, list[dict], list[dict]]:
    """(merged file, places still open, places settled). An open place holds Ryoku's text in the file."""
    _, text = _git_merge(ours, base, theirs)
    pieces, line, end = [], 1, 0
    port = {row.strip() for row in ours.decode(errors="replace").splitlines()} if path.endswith((".qml", ".js", ".mjs")) else None
    places, settled = [], []
    for match in HUNK.finditer(text):
        ours_text, base_text, theirs_text = match.groups()
        answer = _settle(ours_text, base_text, theirs_text, port)
        before, chosen = text[end:match.start()], answer[0] if answer else ours_text
        line += before.count("\n")
        if answer:
            settled.append({"line": line, "how": answer[1]})
        else:
            places.append({"line": line, "was": base_text, "upstream": theirs_text})
        pieces += [before, chosen]
        line += chosen.count("\n")
        end = match.end()
    merged = "".join(pieces) + text[end:]
    if "<" * MARK in merged:
        raise ValueError("a merge marker was left over")
    return merged.encode(errors="surrogateescape"), places, settled


def fits(path: str, ours: bytes, merged: bytes) -> bool:
    """Whether the merged file still reads as a file. Open places keep Ryoku's text, so one half of a block that
    upstream rebuilt can come in without the other half."""
    if path.endswith(".json"):
        try:
            json.loads(ours)
        except ValueError:
            return True
        try:
            json.loads(merged)
        except ValueError:
            return False
        return True
    if not path.endswith((".qml", ".js", ".mjs")):
        return True
    code, before = (_lex(data.decode(errors="replace"))[0] for data in (merged, ours))
    return all(code.count(one) - code.count(other) == before.count(one) - before.count(other) for one, other in ("{}", "()", "[]"))
