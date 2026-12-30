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


def _type(line: str) -> str:
    """The type a `[singleton|internal] Type [1.0] File.qml` line names."""
    words = line.split()
    return words[1] if words[0] in ("singleton", "internal") else words[0]


def _types(text: str, folder: str) -> set[str]:
    return {_type(line) for line in text.splitlines() if _entry(line, folder)}


def _present(item: Path, folder: str, writes: dict[str, bytes | None], skip: str) -> set[str]:
    """The source file names in `folder` after the update: what is on disk, plus writes added and minus those removed."""
    here = item / folder
    names = {p.name for p in here.glob("*") if p.is_file() and p.suffix in (".qml", ".js", ".mjs")} if here.is_dir() else set()
    for path, data in writes.items():
        if path == skip or posixpath.dirname(path) != folder or not path.endswith((".qml", ".js", ".mjs")):
            continue
        (names.add if data is not None else names.discard)(posixpath.basename(path))
    return names


def _reconcile(item: Path, folder: str, merged: str, writes: dict[str, bytes | None]) -> str:
    """A carried `qmldir`: keep upstream's module and type lines, drop types the item leaves out, add Ryoku's own
    types that have no line yet. Structural lines (module, import, depends) come from the merge untouched."""
    present = _present(item, folder, writes, f"{folder}/qmldir")
    nl = "\r\n" if "\r\n" in merged else "\n"
    kept, listed, named = [], set(), set()
    for line in merged.splitlines():
        entry = _entry(line, folder)
        home = entry is None or posixpath.dirname(entry) == folder
        # A line may list a type of a neighbouring folder (`../glyph/Art.qml`): look for it there.
        if entry is None or posixpath.basename(entry) in (present if home else _present(item, posixpath.dirname(entry), writes, "")):
            kept.append(line)
            if entry is not None:
                named.add(_type(line))
            if entry is not None and home:
                listed.add(posixpath.basename(entry))
    for name in sorted(present - listed):
        # one line a type: a neighbour's type of the same name is listed already
        if not name.endswith(".qml") or not name[:1].isupper() or name.removesuffix(".qml") in named:
            continue
        data = writes.get(f"{folder}/{name}")
        if data is None:
            path = item / folder / name
            data = path.read_bytes() if path.is_file() else b""
        kept.append(f"{'singleton ' if _SINGLETON.search(data.decode(errors='replace')) else ''}{name.removesuffix('.qml')} 1.0 {name}")
    return "".join(line + nl for line in kept)


def listings(item: Path, writes: dict[str, bytes | None], owned, upstream=dict) -> dict[str, bytes]:
    """The `qmldir` files to rewrite. `owned(path)` says whether Ryoku keeps that one; a new type joins its folder's
    listing, which is created when the item keeps such files, because a singleton nobody lists does not load as one.
    `upstream()` is upstream's text of each listing Ryoku keeps, read only when a type is new."""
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
            if file.removesuffix(".qml") in _types(text, folder):
                continue
            line = f"{'singleton ' if singleton else ''}{file.removesuffix('.qml')} 1.0 {file}\n"
            texts[own] = text + ("" if not text or text.endswith("\n") else "\n") + line
    # Upstream may list a new type outside its own folder (`inputs/ColorPicker.qml` in the folder above).
    new = {t for t, data in writes.items() if data is not None and t.endswith(".qml") and not (item / t).exists()}
    for name, data in (upstream().items() if new else ()):
        if name not in texts:
            continue
        folder = posixpath.dirname(name)
        for line in data.decode(errors="replace").splitlines():
            if _entry(line, folder) in new and _type(line) not in _types(texts[name], folder):
                texts[name] += ("" if not texts[name] or texts[name].endswith("\n") else "\n") + " ".join(line.split()) + "\n"
    result = {name: text.encode() for name, text in texts.items() if text != before.get(name)}
    for own in sorted(writes):
        if own.endswith("/qmldir") and writes[own] is not None and not owned(own):
            merged = writes[own].decode(errors="replace")
            fixed = _reconcile(item, posixpath.dirname(own), merged, writes)
            if fixed != merged:
                result[own] = fixed.encode()
    return result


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
