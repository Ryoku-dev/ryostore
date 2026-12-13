"""Names an item may not take from Ryoku: IPC targets Ryoku's shell answers, and
global shortcuts in Ryoku's appid. A store item runs in the same shell process, so
a duplicate target or shortcut silently steals Ryoku's own."""
from __future__ import annotations

from collections.abc import Iterable
from pathlib import Path
import re

from .behaviour import _line, _mask_c_like, _matching, _statements
from .platform import RYOKU_IPC_TARGETS, RYOKU_SHORTCUT_APPID, RYOKU_SHORTCUTS


_IPC_TYPES = ("BusIpcHandler", "IpcHandler")
_LITERAL = re.compile(r"\"((?:\\.|[^\"\\\n])*)\"|'((?:\\.|[^'\\\n])*)'")
# The root object of a QML file: the first `Type {` once comments and strings are masked.
_ROOT = re.compile(r"(?<![\w.$])(?:[A-Za-z_]\w*\.)*([A-Z]\w*)\s*\{")


def _object(types: Iterable[str]) -> re.Pattern[str]:
    names = "|".join(sorted(map(re.escape, types), key=len, reverse=True))
    return re.compile(rf"(?<![\w.$])(?:[A-Za-z_]\w*\.)*({names})\s*\{{")


def _literals(expression: str | None) -> list[str]:
    return [match.group(1) if match.group(1) is not None else match.group(2) for match in _LITERAL.finditer(expression or "")]


class _Sources:
    """The QML files of one tree, masked on demand (most never need it)."""

    def __init__(self, files: Iterable[tuple[str, Path]]) -> None:
        self.texts = {relative: path.read_text(encoding="utf-8", errors="replace")
                      for relative, path in files if path.suffix == ".qml"}
        self._masked: dict[str, tuple[str, str]] = {}

    def mentioning(self, names: Iterable[str]) -> list[tuple[str, str, str]]:
        names = tuple(names)
        result: list[tuple[str, str, str]] = []
        for relative, text in self.texts.items():
            if any(name in text for name in names):
                if relative not in self._masked:
                    self._masked[relative] = _mask_c_like(text)
                result.append((relative, *self._masked[relative]))
        return result

    def ipc_types(self) -> set[str]:
        """IpcHandler, BusIpcHandler and every component here whose root object is one of them:
        a wrapper such as `ShellIpc.qml` is an IpcHandler under another name."""
        types = set(_IPC_TYPES)
        while True:
            wrappers = set()
            for relative, _code, masked in self.mentioning(types):
                root = _ROOT.search(masked)
                name = Path(relative).stem
                if root and root.group(1) in types and name not in types:
                    wrappers.add(name)
            if not wrappers:
                return types
            types |= wrappers

    def ipc_targets(self) -> list[tuple[str, int, str]]:
        types = self.ipc_types()
        pattern = _object(types)
        found: list[tuple[str, int, str]] = []
        for relative, code, masked in self.mentioning(types):
            for match in pattern.finditer(masked):
                open_index = match.end() - 1
                props = _statements(code, masked, open_index + 1, _matching(masked, open_index))
                line = _line(code, match.start(1))
                found.extend((relative, line, target) for target in _literals(props.get("target")))
        return found


def ipc_targets(files: Iterable[tuple[str, Path]]) -> list[tuple[str, int, str]]:
    """(relative, line, target) for every literal target an IPC handler in these files names,
    including handlers declared through a wrapper component among the same files."""
    return _Sources(files).ipc_targets()


def platform_name_problems(label: str, files: list[tuple[str, Path]]) -> list[str]:
    sources = _Sources(files)
    problems = [
        f"{label}/{relative}:{line}: IPC target {target!r} belongs to Ryoku; prefix it with the item id"
        for relative, line, target in sources.ipc_targets()
        if target in RYOKU_IPC_TARGETS
    ]
    shortcut = _object(("GlobalShortcut",))
    for relative, code, masked in sources.mentioning(("GlobalShortcut",)):
        for match in shortcut.finditer(masked):
            open_index = match.end() - 1
            props = _statements(code, masked, open_index + 1, _matching(masked, open_index))
            if RYOKU_SHORTCUT_APPID not in _literals(props.get("appid")):
                continue
            names = [name for name in _literals(props.get("name")) if name in RYOKU_SHORTCUTS]
            owner = f"Ryoku's {names[0]!r} shortcut" if names else "Ryoku's shortcuts"
            where = f"{label}/{relative}:{_line(code, match.start(1))}"
            problems.append(f"{where}: GlobalShortcut appid {RYOKU_SHORTCUT_APPID!r} is reserved for {owner}; keep the default appid")
    return problems
