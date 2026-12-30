from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path
import re

from .platform import PLATFORM_EXPORTS, PLATFORM_MODULES, RESERVED_MODULE


_URI = r"[A-Za-z_][A-Za-z0-9_.]*"
_QML_IMPORT = re.compile(rf"^\s*import\s+(?:(?P<quote>[\"'])(?P<path>[^\"']*)(?P=quote)|(?P<uri>{_URI}))(?P<rest>.*)$")
_JS_DIRECTIVE = re.compile(rf"^\s*\.import\s+(?:(?P<quote>[\"'])(?P<path>[^\"']*)(?P=quote)|(?P<uri>{_URI}))")
_ES_FROM = re.compile(r"^\s*(?:import|export|\}).*?\bfrom\s+(?P<quote>[\"'])(?P<path>[^\"']+)(?P=quote)")
_ES_BARE = re.compile(r"^\s*import\s+(?P<quote>[\"'])(?P<path>[^\"']+)(?P=quote)")
_QMLDIR_IMPORT = re.compile(rf"^\s*(?:optional\s+|default\s+)?import\s+(?P<uri>{_URI})")
_QMLDIR_MODULE = re.compile(rf"^\s*module\s+(?P<uri>{_URI})\s*$")
_QUALIFIER = re.compile(r"\bas\s+(?P<alias>[A-Za-z_][A-Za-z0-9_]*)")
_SCHEME = re.compile(r"^[A-Za-z][A-Za-z0-9+.-]*:")
# An item's tests/ run in a checkout, never on a user's desktop.
_TEST_MODULES = frozenset({"QtTest"})
# Such files do not load. They were there before the check; fix one, then drop its row.
_KNOWN_DEAD = frozenset({
    ("qml/modules/ii/background/BackgroundRoot.qml", "wallpaper"),
    ("qml/modules/ii/background/BackgroundWidgetsWindow.qml", "wallpaper"),
    ("qml/modules/tansu/desktopWidgets/PaletteWidget.qml", "../palette"),
})
_COMMENTS = re.compile(r"//[^\n]*|/\*.*?\*/", re.DOTALL)


def reserved(uri: str) -> bool:
    return uri == RESERVED_MODULE or uri.startswith(RESERVED_MODULE + ".")


def own_module(item_dir: Path, modules: list[str], uri: str) -> bool:
    # A module root is linked as <moduleRoot>/<module>, so every URI under it maps to a folder in qml/.
    roots = {module.replace("/", ".") for module in modules}
    inside = any(uri == root or uri.startswith(root + ".") for root in roots)
    return inside and (item_dir / "qml" / Path(*uri.split("."))).is_dir()


def _qml_types(directory: Path) -> set[str]:
    return {path.stem for path in directory.glob("*.qml") if path.is_file()} if directory.is_dir() else set()


@dataclass(frozen=True)
class QmlImport:
    line: int
    uri: str | None
    path: str | None
    qualified: bool
    alias: str | None = None


def qml_header(text: str) -> list[QmlImport]:
    imports: list[QmlImport] = []
    in_comment = False
    for number, line in enumerate(text.splitlines(), start=1):
        stripped = line.strip().lstrip("; ")  # a `;` may end the import above from the next line
        if in_comment:
            in_comment = "*/" not in stripped
            continue
        if stripped.startswith("/*"):
            in_comment = "*/" not in stripped
            continue
        # QML imports precede the root object; later "import" lines are string content.
        # Qt accepts a `#pragma` line, so the imports under one still count
        if stripped and not stripped.startswith(("//", "import", "pragma", "#")):
            break
        match = _QML_IMPORT.match(stripped)
        if match is not None:
            alias = _QUALIFIER.search(match.group("rest"))
            imports.append(QmlImport(number, match.group("uri"), match.group("path"), alias is not None, alias.group("alias") if alias else None))
    return imports


def js_import(line: str) -> tuple[str, str | None, str | None] | None:
    """("directive", uri, path) for a `.import` line, ("es", None, specifier) for an ES import."""
    match = _JS_DIRECTIVE.match(line)
    if match is not None:
        return "directive", match.group("uri"), match.group("path")
    match = _ES_FROM.match(line) or _ES_BARE.match(line)
    return ("es", None, match.group("path")) if match is not None else None


def qmldir_import(line: str) -> str | None:
    match = _QMLDIR_IMPORT.match(line)
    return match.group("uri") if match is not None else None


DEAD = "points at nothing in the item, so this file cannot load"


class ImportGate:
    def __init__(self, item_dir: Path, modules: list[str], extra_modules: list[str]) -> None:
        self.item_dir = item_dir
        self.item_root = item_dir.resolve()
        self.modules = modules
        self.extra = set(extra_modules)

    def _module(self, uri: str) -> str | None:
        if reserved(uri):
            return f"QML module {uri!r} is reserved by Quickshell for the shell config root"
        if uri in PLATFORM_MODULES or own_module(self.item_dir, self.modules, uri):
            return None
        return (f"QML module {uri!r} is not on a fresh Ryoku and not a folder under one of [shell] modules; do without it, "
                "or list it in requires.qmlModules and import it only in a file a Loader or Qt.createComponent opens by name")

    def _relative(self, source: Path, target: str, kind: str) -> str | None:
        if target.startswith("/") or _SCHEME.match(target):
            return f"{kind} {target!r} must be relative to the item"
        path = source.parent / target
        try:
            path.resolve(strict=False).relative_to(self.item_root)
        except ValueError:
            return f"{kind} {target!r} leaves the item folder"
        inside = source.relative_to(self.item_dir)
        # adapters/ is copied to its place first, and tests/ may import what they build.
        # Git keeps no empty folder: one left behind by a removed file is nothing.
        there = path.is_file() or path.is_dir() and any(entry.is_file() for entry in path.rglob("*"))
        if there or kind == "JavaScript import" or inside.parts[0] in ("adapters", "tests") or (inside.as_posix(), target) in _KNOWN_DEAD:
            return None
        return f"{kind} {target!r} {DEAD}"

    def _collisions(self, label: str, source: Path, text: str, imports: list[QmlImport]) -> list[str]:
        unqualified = [entry for entry in imports if entry.uri in PLATFORM_EXPORTS and not entry.qualified]
        if not unqualified:
            return []
        local = _qml_types(source.parent)
        for entry in imports:
            if entry.path is not None and not entry.qualified and not entry.path.endswith(".js"):
                local |= _qml_types(source.parent / entry.path)
        lines = _COMMENTS.sub(lambda match: "\n" * match.group(0).count("\n"), text).splitlines()
        header_end = imports[-1].line
        found: list[str] = []
        for entry in unqualified:
            for name in sorted(local & PLATFORM_EXPORTS[entry.uri]):
                pattern = re.compile(rf"\b{re.escape(name)}\b")
                used = next((index for index, line in enumerate(lines[header_end:], start=header_end + 1) if pattern.search(line)), None)
                if used is not None:
                    found.append(f"{label}:{used}: '{name}' is both a local type and a {entry.uri} export; import {entry.uri} as Ryoku")
        return found

    def _qml(self, label: str, source: Path, text: str) -> list[str]:
        imports = qml_header(text)
        allowed = self.extra | (_TEST_MODULES if source.is_relative_to(self.item_dir / "tests") else set())
        found: list[str] = []
        for entry in imports:
            if entry.uri is None:
                problem = self._relative(source, entry.path or "", "relative import")
            elif entry.uri in allowed:
                problem = None  # parts.guarded_problems checks that nothing depends on this file
            else:
                problem = self._module(entry.uri)
            if problem is not None:
                found.append(f"{label}:{entry.line}: {problem}")
        return found + self._collisions(label, source, text, imports)

    def _js_line(self, source: Path, line: str) -> str | None:
        found = js_import(line)
        if found is None:
            return None
        kind, uri, target = found
        if kind == "directive":
            return self._relative(source, target or "", ".js include") if uri is None else self._module(uri)
        assert target is not None
        if target.startswith("."):
            return self._relative(source, target, "JavaScript import")
        if target.startswith("/") or target.lower().startswith("file:"):
            return f"JavaScript import {target!r} must be relative to the item"
        return None

    def _qmldir_line(self, source: Path, line: str) -> str | None:
        match = _QMLDIR_MODULE.match(line)
        if match is not None and reserved(match.group("uri")):
            return f"module name {match.group('uri')!r} is reserved by Quickshell"
        uri = qmldir_import(line)
        if uri is not None:
            return self._module(uri)
        return None

    def problems(self, label: str, source: Path, text: str) -> list[str]:
        if source.suffix == ".qml":
            return self._qml(label, source, text)
        if source.name == "qmldir":
            check = self._qmldir_line
        elif source.suffix in {".js", ".mjs"}:
            check = self._js_line
        else:
            return []
        return [
            f"{label}:{number}: {problem}"
            for number, line in enumerate(text.splitlines(), start=1)
            if (problem := check(source, line)) is not None
        ]
