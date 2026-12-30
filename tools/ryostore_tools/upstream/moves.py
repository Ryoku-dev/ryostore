"""Ryoku's small edits in files upstream removes or moves: imports that must follow a move, and a removed file
whose copy says nothing of its own and that nothing uses."""
from __future__ import annotations

from pathlib import Path
import posixpath
import re

from ..imports import _COMMENTS
from .folders import _entry


IMPORT = re.compile(r'^(\s*\.?import\s+")([^":]+)(".*)$')
IMPORT_LINE = re.compile(r"\s*\.?import\b")
ESCAPE = re.compile(r"(?<!\\)((?:\\\\)*)\\u([0-9a-fA-F]{4})")
# Lists of the port's files that the bot keeps itself, and prose.
RECORDS = ("data/upstream/", "data/keybindings.json", "data/KEYBINDINGS.md", "manifest.json")


def rebase_imports(ours: bytes, base: bytes, old: str, new: str, exists) -> bytes:
    """Point the relative imports Ryoku added at the same places from the file's new folder."""
    shipped = {line.strip() for line in base.decode(errors="surrogateescape").splitlines()}
    lines = ours.decode(errors="surrogateescape").split("\n")
    for at, line in enumerate(lines):
        found = IMPORT.match(line)
        if not found or line.strip() in shipped or found[2].startswith("/"):
            continue
        place = posixpath.normpath(posixpath.join(posixpath.dirname(old), found[2]))
        if place.startswith("..") or not exists(place):
            continue
        spec = posixpath.relpath(place, posixpath.dirname(new) or ".")
        if found[2].startswith("./") and not spec.startswith("."):
            spec = "./" + spec
        if posixpath.normpath(posixpath.join(posixpath.dirname(new), found[2])) != place:
            lines[at] = found[1] + spec + found[3] + line[found.end():]
    return "\n".join(lines).encode(errors="surrogateescape")


def _plain(data: bytes) -> list[str]:
    def char(found: re.Match) -> str:
        code = int(found[2], 16)
        # A control or half a pair written out is not the same source text.
        return found[0] if code < 0x80 or 0xD800 <= code < 0xE000 else found[1] + chr(code)

    text = ESCAPE.sub(char, data.decode(errors="surrogateescape"))
    return [line.strip() for line in text.splitlines() if line.strip() and not IMPORT_LINE.match(line)]


def cosmetic(base: bytes, ours: bytes) -> bool:
    """Ryoku's copy differs only in imports, indentation or how a character is written."""
    return _plain(base) == _plain(ours)


def unused(item: Path, gone: set[str], writes: dict[str, bytes | None]) -> set[str]:
    """The files of `gone` that no file staying in the item names, after the update's writes. A `qmldir` line is
    a listing, not a use, but the type name it gives the file is searched for too."""
    paths = {p.relative_to(item).as_posix() for p in item.rglob("*") if p.is_file()} | set(writes)
    texts = {}
    for path in sorted(paths):
        if path.startswith(RECORDS) or path.endswith(".md") or (path in writes and writes[path] is None):
            continue
        data = writes[path] if path in writes else (item / path).read_bytes()
        texts[path] = data.decode(errors="replace")
    names = {path: {posixpath.basename(path).rsplit(".", 1)[0]} for path in gone}
    for path, text in texts.items():
        if posixpath.basename(path) == "qmldir":
            for line in text.splitlines():
                if (entry := _entry(line, posixpath.dirname(path))) in names:
                    names[entry].add(next(w for w in line.split() if w not in ("singleton", "internal")))
    result = set(gone)
    while True:
        live = [_COMMENTS.sub("", text) if path.endswith((".qml", ".js", ".mjs")) else text
                for path, text in texts.items() if path not in result and posixpath.basename(path) != "qmldir"]
        # the plain `in` first: a regex per name and file takes many minutes on a port of thousands of files
        used = {path for path in result if any(name in text and re.search(rf"(?<!\w){re.escape(name)}(?!\w)", text)
                                               for name in names[path] for text in live)}
        if not used:
            return result
        result -= used
