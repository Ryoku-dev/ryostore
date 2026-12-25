"""Follow the types an update adds, moves and removes: Ryoku's `qmldir` files, and the files that still use them."""
from __future__ import annotations

from pathlib import Path
import posixpath
import re

from ..imports import _COMMENTS
from ..parts import Closure


_SINGLETON = re.compile(r"(?m)^\s*pragma\s+Singleton\b")


class Planned(Closure):
    """The item's static reach with planned writes laid over the files on disk (None removes a file)."""

    def __init__(self, item: Path, files: set[str], writes: dict[str, bytes | None], modules: list[str]) -> None:
        super().__init__(item, (files | {p for p, data in writes.items() if data is not None}) - {p for p, data in writes.items() if data is None}, modules)
        self.writes = writes

    def text(self, path: str) -> str:
        data = self.writes.get(path)
        return data.decode(errors="replace") if data is not None else super().text(path)


def _entry(line: str, folder: str) -> str | None:
    """The file a `[singleton] Type 1.0 File.qml` line lists."""
    words = line.split()
    return posixpath.normpath(posixpath.join(folder, words[-1])) if len(words) > 1 and words[-1].endswith((".qml", ".js", ".mjs")) else None


def listings(item: Path, writes: dict[str, bytes | None], owned) -> dict[str, bytes]:
    """The `qmldir` files to rewrite. `owned(path)` says whether Ryoku keeps that one; a new type joins its folder's
    listing, which is created when the item keeps such files, because a singleton nobody lists does not load as one."""
    texts = {path.relative_to(item).as_posix(): path.read_text() for path in sorted((item / "qml").rglob("qmldir")) if path.is_file()}
    before = dict(texts)
    listed = {entry for name, text in texts.items() for line in text.splitlines() if (entry := _entry(line, posixpath.dirname(name)))}
    for target, data in sorted(writes.items()):
        if not target.endswith((".qml", ".js", ".mjs")):
            continue
        folder, file = posixpath.split(target)
        own = f"{folder}/qmldir"
        singleton = data is not None and bool(_SINGLETON.search(data.decode(errors="replace")))
        if target in listed:
            for name in [n for n in texts if owned(n) and file in texts[n]]:
                rows = []
                for line in texts[name].splitlines(keepends=True):
                    if _entry(line, posixpath.dirname(name)) == target:
                        if data is None:
                            continue
                        if target.endswith(".qml") and not line.lstrip().startswith("internal"):
                            line = ("singleton " if singleton else "") + line.lstrip().removeprefix("singleton ")
                    rows.append(line)
                texts[name] = "".join(rows)
        elif data is not None and file.endswith(".qml") and file[:1].isupper() and before and owned(own) and not (item / target).exists():
            text = texts.get(own, _module(folder, before))
            line = f"{'singleton ' if singleton else ''}{file.removesuffix('.qml')} 1.0 {file}\n"
            texts[own] = text + ("" if not text or text.endswith("\n") else "\n") + line
    return {name: text.encode() for name, text in texts.items() if text != before.get(name)}


def _module(folder: str, texts: dict[str, str]) -> str:
    """The `module` line of a new listing, continued from the nearest folder above that has one."""
    above = folder
    while above := posixpath.dirname(above):
        if found := re.match(r"\s*module\s+(\S+)", texts.get(f"{above}/qmldir", "")):
            return f"module {found[1]}.{folder[len(above) + 1:].replace('/', '.')}\n"
    return ""


def broken(item: Path, writes: dict[str, bytes | None], modules: list[str]) -> list[tuple[str, str, str | None]]:
    """(file, type, new place) for each file that could reach a type this update removed or moved, and no longer can."""
    gone = {p for p, data in writes.items() if data is None and p.endswith(".qml")}
    if not gone:
        return []
    names: dict[str, set[str]] = {}
    for path in gone:
        names.setdefault(posixpath.basename(path).removesuffix(".qml"), set()).add(path)
    files = {p.relative_to(item).as_posix() for p in (item / "qml").rglob("*") if p.is_file()}
    before, after = Closure(item, files, modules), Planned(item, files, writes, modules)
    word = re.compile(r"\b(" + "|".join(map(re.escape, sorted(names))) + r")\b(?=\s*[.{])")
    result = []
    for path in sorted(after.files & before.files):
        if not path.endswith((".qml", ".js", ".mjs")):
            continue
        for name in sorted(set(word.findall(_COMMENTS.sub("", after.text(path))))):
            if not names[name] & before.edges(path)[0]:
                continue
            if not any(posixpath.basename(edge) == name + ".qml" for edge in after.edges(path)[0]):
                result.append((path, name, next(iter(after._by_name.get(name + ".qml", [])), None)))
    return result
