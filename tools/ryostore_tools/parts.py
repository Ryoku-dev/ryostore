"""The parts of an item Ryoku can install on its own, and the files each one needs.

A part's files are the static closure of its declared files (entry, roster, options, ...)
plus the globs its owner declares. The closure follows only what the source states:
imports, types used from imported folders, qmldir entries and string literals that name an
item file. Loads it cannot follow (a computed path) are reported with the files they may
reach, so the owner declares them with `include`, `barInclude` or `shared` instead of the
build guessing. Every result is sorted, so the same tree gives the same parts."""
from __future__ import annotations

import bisect
from dataclasses import dataclass, replace
import json
import posixpath
import re
from pathlib import Path
from typing import Any, Iterable

from .behaviour import C_TOKENS, path_matches
from .imports import js_import, own_module, qml_header, qmldir_import, reserved
from .platform import KIND_FAMILIES


# Always installed with any part: credit, the item description and the files every part's
# runtime may touch (module qmldirs, [lifecycle] and [runtime] scripts).
CORE_FILES = ("LICENSE", "NOTICE", "PROVENANCE.txt", "README.md", "item.toml")
# Roots a part glob may name: the files the shell loads, scripts and their payload.
GLOB_ROOTS = ("qml", "bin", "data")
# A literal with one of these endings that resolves to no item file is a load the closure
# could not place; files ending the same way are what it may load.
LOADABLE = frozenset({
    ".qml", ".js", ".mjs", ".json", ".svg", ".png", ".jpg", ".jpeg", ".webp", ".gif", ".ico",
    ".ttf", ".otf", ".woff", ".woff2", ".qsb", ".frag", ".vert", ".glsl",
    ".wav", ".ogg", ".oga", ".mp3", ".flac", ".sh", ".py",
})
_CODE = frozenset({".qml", ".js", ".mjs"})
_TYPE_NAME = re.compile(r"\b[A-Z][A-Za-z0-9_]*\b")
_SINGLETON_USE = re.compile(r"(?<![\w.])([A-Z]\w*)\s*\.")
_SCHEME = re.compile(r"^[A-Za-z][A-Za-z0-9+.-]*:")
# a file name's extension: a dot after the name's own first character, then a short word
_EXTENSION = re.compile(r"(?<=[^./])\.[A-Za-z][A-Za-z0-9]{0,7}$")
_LOAD_CALL = re.compile(r"\b(?:Qt\.createComponent|Qt\.resolvedUrl|Qt\.include|setSource)\s*\(")
_PLUS_AFTER = re.compile(r"\s*\+")
_PLUS_BEFORE = re.compile(r"\+\s*$")
_QMLDIR_KEYWORDS = frozenset({
    "module", "plugin", "optional", "classname", "typeinfo", "depends", "import",
    "designersupported", "prefer", "linktarget", "default", "static", "system",
})


def _tail(value: str) -> bool:
    """A literal that ends a computed path with a loadable file type: ".qml" or "Face.qml"."""
    extension = value if value.startswith(".") and value.count(".") == 1 else posixpath.splitext(value)[1]
    return extension in LOADABLE


def _runtime_bindings(text: str, qualifier: str, external: set[str] = frozenset()) -> set[str]:
    """String properties proven to be rooted in a user-owned standard path."""
    code, _ = _lex(text)
    if qualifier == "root":
        root_id = re.search(r"(?m)^\s*id\s*:\s*root\b", code)
        if not root_id or code[:root_id.start()].count("{") - code[:root_id.start()].count("}") != 1:
            return set()
    declarations: list[tuple[str, str]] = []
    for match in re.finditer(r"(?m)^\s*readonly\s+property\s+string\s+(\w+)\s*:", code):
        if code[:match.start()].count("{") - code[:match.start()].count("}") != 1:
            continue
        end = text.find("\n", match.end())
        declarations.append((match.group(1), text[match.end():end if end >= 0 else len(text)].strip().rstrip(";")))
    constants = {name for name, expr in declarations if re.fullmatch(r'"(?!\.{1,2}")[A-Za-z0-9_-]+"', expr)}
    result: set[str] = set()
    standard = r'StandardPaths\.standardLocations\(StandardPaths\.(?:Home|Config|GenericConfig|State|GenericCache|Runtime)Location\)\[0\](?:\s*\|\|\s*"")?'
    xdg = (r'Quickshell\.env\("XDG_(?:CONFIG|STATE|CACHE)_HOME"\)\s*\|\|\s*'
           r'\(FileUtils\.trimFileProtocol\(Directories\.home\)\s*\+\s*"/(?:\.config|\.local/state|\.cache)"\)')
    template = re.compile(r'^(?:FileUtils\.trimFileProtocol\()?`(?:file://)?\$\{(Directories|root)\.(\w+)\}([^`]*)`\)?$')
    while True:
        previous = len(result)
        for name, expr in declarations:
            if re.fullmatch(standard, expr) or ("home" in result and re.fullmatch(xdg, expr)):
                result.add(name)
                continue
            match = template.fullmatch(expr)
            if not match:
                continue
            owner, parent, suffix = match.groups()
            known = (owner == qualifier and parent in result) or (owner == "Directories" and parent in external)
            variables = re.findall(r"\$\{Directories\.(\w+)\}", suffix)
            suffix = re.sub(r"\$\{Directories\.\w+\}", "value", suffix)
            if known and all(v in constants for v in variables) and re.fullmatch(r"[-A-Za-z0-9_./]*", suffix) and ".." not in suffix.split("/"):
                result.add(name)
        if len(result) == previous:
            return result


def _runtime_template(value: str, bindings: set[str]) -> bool:
    match = re.fullmatch(r"\$\{((?:Directories|root)\.\w+)\}(/[-A-Za-z0-9_./]*)", value)
    return bool(match and match.group(1) in bindings and ".." not in match.group(2).split("/"))




@dataclass(frozen=True)
class Dynamic:
    """A load the closure could not follow. `every`: the pattern may load each candidate (a
    computed name under a folder); otherwise it names one of them at an unknown base."""
    file: str
    line: int
    text: str
    candidates: tuple[str, ...]
    every: bool
    folder: str = ""  # the folder a computed path is built under, when the code names one

    @property
    def where(self) -> str:
        return f"{self.file}:{self.line}"

    def missing(self, held: frozenset[str] | set[str]) -> list[str]:
        if self.every:
            return [path for path in self.candidates if path not in held]
        if self.candidates and not any(path in held for path in self.candidates):
            return list(self.candidates)
        return []


@dataclass(frozen=True)
class Part:
    key: str
    name: str
    files: tuple[str, ...]  # without core
    dynamic: tuple[Dynamic, ...]


@dataclass(frozen=True)
class Plan:
    core: tuple[str, ...]
    core_dynamic: tuple[Dynamic, ...]
    parts: dict[str, Part]

    def problems(self, label: str) -> list[str]:
        """Unresolved loads that may reach a file a non-desktop part does not hold, one line per
        load naming every such part (shared code repeats the same load in many parts)."""
        core = set(self.core)
        short: dict[Dynamic, tuple[list[str], list[str]]] = {}
        for key, part in sorted(self.parts.items()):
            if key == "desktop":
                continue
            held = core | set(part.files)
            for dynamic in part.dynamic + self.core_dynamic:
                missing = dynamic.missing(held)
                if missing:
                    keys, files = short.setdefault(dynamic, ([], []))
                    keys.append(key)
                    files.extend(path for path in missing if path not in files)
        found: list[str] = []
        for dynamic in sorted(short, key=lambda item: (item.file, item.line, item.text)):
            keys, files = short[dynamic]
            shown = ", ".join(files[:3]) + (f" and {len(files) - 3} more" if len(files) > 3 else "")
            need = "each of" if dynamic.every else "one of"
            found.append(
                f"{label}/{dynamic.where}: {dynamic.text!r} may load {need} {shown}, which part {', '.join(repr(key) for key in keys)} "
                "does not hold; declare it with the row's include, [shell] barInclude or [shell] shared"
            )
        return found


def glob_files(files: Iterable[str], patterns: Iterable[str]) -> list[str]:
    patterns = tuple(patterns)
    if not patterns:
        return []
    ordered = sorted(set(files))
    found: set[str] = set()
    for pattern in patterns:
        if "*" in pattern or "?" in pattern:
            found.update(path for path in ordered if path_matches(pattern, path))
            continue
        index = bisect.bisect_left(ordered, pattern)
        if index < len(ordered) and ordered[index] == pattern:
            found.add(pattern)
        prefix = pattern + "/"
        index = bisect.bisect_left(ordered, prefix)
        while index < len(ordered) and ordered[index].startswith(prefix):
            found.add(ordered[index])
            index += 1
    return sorted(found)


def _lex(text: str) -> tuple[str, list[tuple[int, int, str]]]:
    """(code with comments, string bodies and regex literals blanked, [(start, end, value)] of
    string literals). Offsets and line breaks are kept, so positions in `code` are positions in
    `text`. Regex literals are tokens of their own, so `/\\/*$/` opens no comment."""
    code: list[str] = []
    strings: list[tuple[int, int, str]] = []
    last = 0
    for match in C_TOKENS.finditer(text):
        code.append(text[last:match.start()])
        token = match.group(0)
        if match.lastgroup == "string":
            closed = len(token) > 1 and token[-1] == token[0]
            body = token[1:-1] if closed else token[1:]
            strings.append((match.start(), match.end(), body))
            code.append(token[0] + re.sub(r"[^\n]", " ", body) + (token[-1] if closed else ""))
        else:
            code.append(re.sub(r"[^\n]", " ", token))
        last = match.end()
    code.append(text[last:])
    return "".join(code), strings


def _qmldir_entries(text: str) -> tuple[dict[str, str], set[str], list[str]]:
    """({type name: file}, {singleton names}, [imported URIs]) of one qmldir."""
    types: dict[str, str] = {}
    singletons: set[str] = set()
    for raw in text.splitlines():
        tokens = raw.split("#", 1)[0].split()
        if not tokens:
            continue
        singleton = tokens[0] == "singleton"
        if tokens[0] in ("singleton", "internal"):
            tokens = tokens[1:]
        elif tokens[0] in _QMLDIR_KEYWORDS:
            continue
        if len(tokens) >= 2 and tokens[-1].endswith((".qml", ".js", ".mjs")) and tokens[0][:1].isalpha():
            types.setdefault(tokens[0], tokens[-1])
            if singleton:
                singletons.add(tokens[0])
    imports = [uri for raw in text.splitlines() if (uri := qmldir_import(raw)) is not None]
    return types, singletons, imports


class Closure:
    """Static reach of an item's files. Per-file results are cached, so one instance serves
    every part of the item."""

    def __init__(self, item_dir: Path, files: Iterable[str], modules: list[str]) -> None:
        self.item_dir = item_dir
        self.files = frozenset(files)
        self.modules = modules
        self.dirs = frozenset(posixpath.dirname(path) for path in self.files) | frozenset(
            "/".join(path.split("/")[:end]) for path in self.files for end in range(1, path.count("/"))
        )
        self._by_dir: dict[str, list[str]] = {}
        self._by_name: dict[str, list[str]] = {}
        for path in sorted(self.files):
            self._by_dir.setdefault(posixpath.dirname(path), []).append(path)
            self._by_name.setdefault(posixpath.basename(path), []).append(path)
        self._types: dict[str, dict[str, list[str]]] = {}
        self._qmldir_imports: dict[str, list[str]] = {}
        self._singletons: dict[str, list[str]] = {}
        # per file: (imports and used types, files its string literals name, unresolved loads)
        self._edges: dict[str, tuple[frozenset[str], frozenset[str], tuple[Dynamic, ...]]] = {}
        self._runtime_cache: dict[str, set[str]] = {}

    # paths -------------------------------------------------------------------

    def text(self, path: str) -> str:
        try:
            return (self.item_dir / path).read_text(encoding="utf-8")
        except (OSError, UnicodeDecodeError):
            return ""

    @staticmethod
    def join(base: str, target: str) -> str | None:
        joined = posixpath.normpath(posixpath.join(base, target))
        return None if joined == ".." or joined.startswith("../") or joined.startswith("/") else joined

    def module_dir(self, uri: str) -> str | None:
        if not own_module(self.item_dir, self.modules, uri):
            return None
        directory = "qml/" + uri.replace(".", "/")
        return directory if directory in self.dirs else None

    def under(self, directory: str) -> list[str]:
        prefix = directory + "/"
        return sorted(path for path in self.files if path.startswith(prefix))

    def tail_matches(self, value: str) -> tuple[str, ...]:
        """Files a path literal that resolves nowhere may name: those ending with its longest
        tail (its last n..1 components) that matches any. Only path-like literals count, so
        plain words never do: with a `/`, the last component needs an extension or a `bin/`
        folder before it; without one, a known file type. A bare name never matches alone
        unless it has an extension."""
        components = [part for part in value.split("/") if part not in ("", ".", "..")]
        if not components:
            return ()
        name = components[-1]
        extension = _EXTENSION.search(name)
        if "/" in value:
            if not extension and "bin" not in components[:-1]:
                return ()
        elif not extension or extension.group(0).lower() not in LOADABLE:
            return ()
        same = self._by_name.get(name, [])
        for count in range(len(components), 0, -1):
            if count == 1 and not extension:
                break
            tail = "/".join(components[-count:])
            found = tuple(path for path in same if path == tail or path.endswith("/" + tail))
            if found:
                return found
        return ()

    def _prefixed(self, base: str, prefix: str, suffix: str) -> tuple[tuple[str, ...], str]:
        """(files, folder) a computed name may load: under the folder the prefix names, or beside
        it starting with its last segment, ending with the suffix literal when there is one."""
        if all(segment in ("", ".", "..") for segment in prefix.split("/")):
            # "./" or "../" + name: a computed path from a folder the item spreads over; the
            # literals that name each file, where the item keeps them, are what it loads
            return (), ""
        joined = self.join(base, prefix)
        if joined is None or joined == ".":
            return (), ""
        if prefix.endswith("/") or joined in self.dirs:
            folder, found = joined, self.under(joined)
        else:
            folder, name = posixpath.split(joined)
            found = [path for path in self._by_dir.get(folder, []) if posixpath.basename(path).startswith(name)]
        return tuple(path for path in found if path.endswith(suffix)), folder

    # folders -----------------------------------------------------------------

    def types(self, directory: str) -> dict[str, list[str]]:
        cached = self._types.get(directory)
        if cached is not None:
            return cached
        found: dict[str, list[str]] = {}
        for path in self._by_dir.get(directory, []):
            if path.endswith(".qml"):
                found.setdefault(posixpath.basename(path)[:-4], []).append(path)
        qmldir = posixpath.join(directory, "qmldir")
        imports: list[str] = []
        singletons: list[str] = []
        if qmldir in self.files:
            entries, singleton_names, uris = _qmldir_entries(self.text(qmldir))
            for name, target in entries.items():
                resolved = self.join(directory, target)
                if resolved in self.files and resolved not in found.get(name, []):
                    found.setdefault(name, []).append(resolved)
                if name in singleton_names and resolved in self.files:
                    singletons.append(resolved)
            imports = [module for uri in uris if (module := self.module_dir(uri)) is not None]
        self._types[directory] = found
        self._qmldir_imports[directory] = imports
        self._singletons[directory] = sorted(singletons)
        return found

    def visible(self, directories: Iterable[str]) -> list[str]:
        """The folders and every folder their qmldirs import, in first-seen order."""
        seen: list[str] = []
        pending = list(directories)
        while pending:
            directory = pending.pop(0)
            if directory in seen:
                continue
            seen.append(directory)
            self.types(directory)
            pending.extend(self._qmldir_imports[directory])
        return seen

    # one file ----------------------------------------------------------------

    def edges(self, path: str) -> tuple[frozenset[str], frozenset[str], tuple[Dynamic, ...]]:
        cached = self._edges.get(path)
        if cached is None:
            cached = self._scan(path)
            self._edges[path] = cached
        return cached

    def _scan(self, path: str) -> tuple[frozenset[str], frozenset[str], tuple[Dynamic, ...]]:
        suffix = posixpath.splitext(path)[1]
        base = posixpath.dirname(path)
        if posixpath.basename(path) == "qmldir":
            self.types(base)
            return frozenset(
                qmldir for directory in self._qmldir_imports[base]
                if (qmldir := posixpath.join(directory, "qmldir")) in self.files
            ), frozenset(), ()
        if suffix not in _CODE:
            return frozenset(), frozenset(), ()
        text = self.text(path)
        reached: set[str] = set()
        directories: list[tuple[str, str | None]] = []  # (folder, qualifier of its import)
        if suffix == ".qml":
            directories.append((base, None))
            for entry in qml_header(text):
                if entry.uri is not None:
                    module = self.module_dir(entry.uri)
                    if module is not None:
                        directories.append((module, entry.alias))
                    continue
                target = self.join(base, entry.path or "")
                if target in self.files:
                    reached.add(target)
                elif target in self.dirs:
                    directories.append((target, entry.alias))
        else:
            for line in text.splitlines():
                found = js_import(line)
                if found is None:
                    continue
                kind, uri, target = found
                if uri is not None:
                    module = self.module_dir(uri)
                    if module is not None:
                        directories.append((module, None))
                elif target is not None and (kind == "directive" or target.startswith(".")):
                    resolved = self.join(base, target)
                    if resolved in self.files:
                        reached.add(resolved)
        code, strings = _lex(text)
        names = set(_TYPE_NAME.findall(code))
        for folder, alias in directories:
            # a qualified import's types are reached only as `Alias.Type`
            used = names if alias is None else set(re.findall(rf"\b{re.escape(alias)}\s*\.\s*([A-Z][A-Za-z0-9_]*)", code))
            for directory in self.visible([folder]):
                qmldir = posixpath.join(directory, "qmldir")
                if qmldir in self.files:
                    reached.add(qmldir)
                # Qt compiles every composite singleton of an import with the importing file
                reached.update(self._singletons[directory])
                for name in used & self._types[directory].keys():
                    reached.update(self._types[directory][name])
        bindings: set[str] = set()
        if suffix == ".qml" and any("${Directories." in value or "${root." in value for _, _, value in strings):
            sources: set[str] = set()
            for folder, alias in directories:
                if alias is None:
                    for directory in self.visible([folder]):
                        sources.update(self._types[directory].get("Directories", []))
            if posixpath.basename(path) == "Directories.qml":
                sources.add(path)
            if len(sources) == 1:
                source = next(iter(sources))
                if source not in self._runtime_cache:
                    self._runtime_cache[source] = _runtime_bindings(self.text(source), "Directories")
                # Bare home/XDG roots can also name installed payloads (for
                # example ~/.config/quickshell/ii); only derived state paths
                # are evidence that a literal is user-owned data.
                external = self._runtime_cache[source] - {
                    "home", "config", "xdgConfig", "xdgState", "xdgCache", "genericCache",
                }
                bindings.update("Directories." + name for name in external)
                bindings.update("root." + name for name in _runtime_bindings(text, "root", external))
        named: set[str] = set()
        dynamic = self._literals(path, base, text, code, strings, reached, named, bindings)
        reached.discard(path)
        named.discard(path)
        return frozenset(reached), frozenset(named - reached), tuple(dynamic)

    def _literals(self, path: str, base: str, text: str, code: str, strings: list[tuple[int, int, str]], reached: set[str], named: set[str], bindings: set[str]) -> list[Dynamic]:
        breaks = [index for index, char in enumerate(text) if char == "\n"]

        def line_of(offset: int) -> int:
            return bisect.bisect_left(breaks, offset) + 1

        dynamic: list[Dynamic] = []
        used: set[int] = set()  # literals that served as a computed load's prefix or suffix
        for call in _LOAD_CALL.finditer(code):
            start, depth, end = call.end(), 1, call.end()
            while end < len(code) and depth and end - start < 400:
                depth += {"(": 1, ")": -1}.get(code[end], 0)
                end += 1
            argument = code[start:end - 1] if depth == 0 else code[start:end]
            inside = [literal for literal in strings if start <= literal[0] < start + len(argument)]
            if len(inside) == 1 and argument.strip() == code[inside[0][0]:inside[0][1]]:
                continue  # one literal: the literal pass below resolves it
            prefix = inside[0] if inside and not code[start:inside[0][0]].strip() and _PLUS_AFTER.match(code, inside[0][1]) else None
            tail = inside[-1] if inside and _PLUS_BEFORE.search(code[start:inside[-1][0]]) and _tail(inside[-1][2]) else None
            candidates, folder = self._prefixed(base, prefix[2], tail[2] if tail else "") if prefix else ((), "")
            used.update(literal[0] for literal in (prefix, tail) if literal)
            snippet = " ".join(text[call.start():min(end, call.start() + 160)].split())
            dynamic.append(Dynamic(path, line_of(call.start()), snippet, candidates, True, folder))
        for offset, close, value in strings:
            if offset in used or not value or "\n" in value or len(value) > 300 or _SCHEME.match(value):
                continue
            if _runtime_template(value, bindings):
                continue
            if "${" in value:
                # `folder/${name}.qml`: the static head names the folder, the static tail the type
                segments = re.split(r"\$\{[^}]*\}?", value)
                head, tail = segments[0], segments[-1]
                if "/" in head:
                    candidates, folder = self._prefixed(base, head, tail if _tail(tail) else "")
                    if candidates:
                        dynamic.append(Dynamic(path, line_of(offset), value, candidates, True, folder))
                # `${dir}/fonts/x.ttf`: a static segment that names an item file by its tail
                for segment in segments[1:]:
                    candidates = self.tail_matches(segment)
                    if candidates and not (reached | named).issuperset(candidates):
                        dynamic.append(Dynamic(path, line_of(offset), value, candidates, False))
                continue
            after_plus = _PLUS_BEFORE.search(code[max(0, offset - 40):offset]) is not None
            if not value.startswith("/"):
                target = self.join(base, value)
                if target in self.files:
                    named.add(target)
                    continue
                if (target in self.dirs or value.endswith("/")) and "/" in value:
                    if _PLUS_AFTER.match(code, close):
                        # "folder/" + name [+ ".qml"]: any file under the folder may load
                        rest = [literal for literal in strings if literal[0] > close and line_of(literal[0]) == line_of(offset)]
                        tail = next((literal for literal in reversed(rest) if _tail(literal[2])), None)
                        candidates, folder = self._prefixed(base, value, tail[2] if tail else "")
                        if candidates:
                            dynamic.append(Dynamic(path, line_of(offset), " ".join(text[offset:offset + 120].splitlines()[0].split()), candidates, True, folder))
                    continue
            elif not after_plus:
                continue  # an absolute path outside the item
            candidates = self.tail_matches(value)
            if candidates and not (reached | named).issuperset(candidates):
                dynamic.append(Dynamic(path, line_of(offset), value, candidates, False))
        return dynamic

    # many files --------------------------------------------------------------

    def reach(self, seeds: Iterable[str], skip: frozenset[str] = frozenset()) -> tuple[set[str], list[Dynamic]]:
        """Files reached from the seeds and the loads they could not follow. `skip` holds
        files the part declares it never loads: string literals naming them are not
        followed and unresolved loads are not taken to reach them; imports still are."""
        found: set[str] = set()
        dynamic: set[Dynamic] = set()
        pending = sorted(set(seeds) & self.files)
        while pending:
            path = pending.pop()
            if path in found:
                continue
            found.add(path)
            reached, named, loads = self.edges(path)
            dynamic.update(loads)
            pending.extend(sorted((reached | (named - skip)) - found))
        kept: list[Dynamic] = []
        for item in dynamic:
            candidates = tuple(path for path in item.candidates if path not in skip)
            if item.candidates and not candidates:
                continue
            kept.append(replace(item, candidates=candidates))
        return found, sorted(kept, key=lambda item: (item.file, item.line, item.text))


def guarded_problems(item_dir: Path, label: str, files: Iterable[str], shell: dict[str, Any], optional: Iterable[str]) -> list[str]:
    """requires.qmlModules names modules a fresh Ryoku lacks. A file that imports one does not
    load there, and neither does any file that uses it as a type, so only a file nothing needs
    may: one opened by name, whose failure its opener can handle."""
    closure = Closure(item_dir, files, shell["modules"])
    importers = {
        path: entry for path in sorted(closure.files) if path.endswith(".qml")
        for entry in qml_header(closure.text(path)) if entry.uri in optional
    }
    if not importers:
        return []

    def declared(value: Any) -> set[str]:
        if isinstance(value, (dict, list)):
            return set().union(*map(declared, value.values() if isinstance(value, dict) else value))
        return {value} if isinstance(value, str) else set()

    needed = {path: "item.toml names this file" for path in declared(shell) & importers.keys()}
    for user in sorted(closure.files):
        for path in closure.edges(user)[0] & importers.keys():
            needed.setdefault(path, f"{user} cannot load without this file")
    return [
        f"{label}/{path}:{importers[path].line}: {importers[path].uri!r} is missing on a fresh Ryoku, and {why}; "
        "open the file with a Loader source or Qt.createComponent, and do without it when it does not load"
        for path, why in sorted(needed.items())
    ]


def singleton_problems(item_dir: Path, label: str, files: Iterable[str], modules: list[str]) -> list[str]:
    """A singleton a qmldir registers in a folder the file does not import is a plain type there: the
    file compiles, and every use of it fails when it runs."""
    closure = Closure(item_dir, files, modules)
    homes: dict[str, set[str]] = {}
    for path in closure.files:
        if posixpath.basename(path) != "qmldir":
            continue
        entries, singletons, _ = _qmldir_entries(closure.text(path))
        for name in singletons:
            if (target := closure.join(posixpath.dirname(path), entries.get(name, ""))) in closure.files:
                homes.setdefault(name, set()).add(target)
    problems = []
    for path in sorted(closure.files):
        # only qml/ runs from where it lies; adapters/ holds sources the upstream bot copies there
        if not homes or not path.startswith("qml/") or not path.endswith(".qml"):
            continue
        text = closure.text(path)
        header = qml_header(text)
        # ponytail: a module from outside the item (Ryoku's own) may give the same name, so such a file is
        # skipped; a list of Ryoku's singleton names in shipped.json would let it be read too
        if any(entry.uri and not entry.alias and not reserved(entry.uri) and not own_module(item_dir, modules, entry.uri)
               and not entry.uri.startswith(("Qt", "Quickshell")) for entry in header):
            continue
        code = re.sub(r"(?m)^[ \t]*import\b.*", "", _lex(text)[0])
        used = set(_SINGLETON_USE.findall(code)) & homes.keys()
        used -= {entry.alias for entry in header} | {posixpath.basename(path)[:-4]}
        for name in sorted(used):
            beside = closure.text(posixpath.join(posixpath.dirname(path), name + ".qml"))
            # a `typeof Name` guard means the file knows the name may be missing
            if beside.startswith("pragma Singleton") or "\npragma Singleton" in beside or re.search(rf"\btypeof\s+{name}\b", code):
                continue
            if any(edge in homes[name] or posixpath.basename(edge) == name + ".qml" for edge in closure.edges(path)[0]):
                continue
            line = next(number for number, row in enumerate(code.splitlines(), 1) if re.search(rf"\b{name}\s*\.", row))
            folders = sorted({posixpath.relpath(posixpath.dirname(home), posixpath.dirname(path)) for home in homes[name]})
            problems.append(f"{label}/{path}:{line}: {name} is a singleton of a folder this file does not import, so every use "
                            f"of it fails when it runs; import {' or '.join(repr(folder) for folder in folders)}")
    return problems


def roster_paths(closure: Closure, roster: str, widget: str, records: list[dict[str, Any]], folders: Iterable[str] = ()) -> tuple[list[str], list[Dynamic], set[str]]:
    """(files, unresolved names, folders used) for a roster's records: every `.qml` or `.js`
    value (`face`, `options`, `configPage`) resolved against the widget's folder, the
    roster's, `qml/`, then each folder the part's own code builds a computed path under
    (`"../faces/" + record.face`), in that order."""
    text = closure.text(roster)
    seeds: list[str] = []
    dynamic: list[Dynamic] = []
    used: set[str] = set()
    fixed = (posixpath.dirname(widget), posixpath.dirname(roster), "qml")
    bases = [*fixed, *(folder for folder in folders if folder not in fixed)]
    for record in records:
        for key in sorted(record):
            value = record[key]
            if not isinstance(value, str) or posixpath.splitext(value)[1] not in _CODE:
                continue
            base = next((base for base in bases if closure.join(base, value) in closure.files), None)
            if base is not None:
                seeds.append(closure.join(base, value) or "")
                if base not in fixed:
                    used.add(base)
                continue
            line = next((number for number, row in enumerate(text.splitlines(), start=1) if json.dumps(value) in row), 1)
            dynamic.append(Dynamic(roster, line, value, closure.tail_matches(value), False))
    return seeds, dynamic, used


def plan(
    item_dir: Path,
    files: list[str],
    shell: dict[str, Any],
    *,
    item_name: str,
    bar_include: list[str],
    bar_exclude: list[str],
    shared: list[str],
    desktop_only: list[str],
    includes: dict[tuple[str, str], list[str]],
    excludes: dict[tuple[str, str], list[str]],
    bar_files: Iterable[str] = (),
) -> Plan:
    """Every part of one item. `includes` and `excludes` map (kind, row id) to that row's
    globs. `desktop_only` globs, and a part's own `exclude` globs, name files the part's
    code names but never loads (a settings window's pages a registry lists): its string
    literals are not followed to them and its unresolved loads are not taken to reach them.
    `bar_files` install with the bar and the full desktop (the item's [[fonts]] files: a
    preset's theme apply needs the bar)."""
    closure = Closure(item_dir, files, shell["modules"])
    desktop = frozenset(glob_files(files, desktop_only))
    fixed = {path for path in CORE_FILES if path in closure.files}
    for module in shell["modules"]:
        fixed.update(path for path in closure.under(f"qml/{module}") if posixpath.basename(path) == "qmldir")
    fixed.update(shell.get("lifecycle", {}).values())
    fixed.update(shell.get("runtime", {}).values())
    core_reach, core_dynamic = closure.reach(glob_files(files, shared), desktop)
    core = fixed | core_reach

    def part(key: str, name: str, seeds: Iterable[str], skip: frozenset[str], extra: Iterable[Dynamic] = (), explained: set[str] | None = None) -> Part:
        reached, dynamic = closure.reach(seeds, skip)
        # a computed path under a folder the roster's names resolve in loads those names
        kept = {item for item in [*dynamic, *extra] if not (explained and item.folder in explained)}
        return Part(key, name, tuple(sorted(reached - core)), tuple(sorted(kept, key=lambda item: (item.file, item.line, item.text))))

    parts: dict[str, Part] = {}
    bar = shell.get("barEntry") or (shell["entry"] if shell.get("standaloneBar") else "")
    if bar:
        # the item's own settings window (Super+.) opens from the bar as well as the full desktop,
        # and a preset's fonts install where its theme can be applied
        seeds = [bar, *([shell["settingsWindow"]] if shell.get("settingsWindow") else []), *bar_files, *glob_files(files, bar_include)]
        parts["bar"] = part("bar", item_name, seeds, desktop | set(glob_files(files, bar_exclude)))
    for kind, rows in sorted(shell["provides"].items()):
        widgets = KIND_FAMILIES.get(kind) == "widgets"
        for row in rows:
            seeds = [row[key] for key in ("entry", "preview", "widget", "roster", "file") if key in row]
            if "options" in row:
                seeds.extend(closure.under(row["options"]) if widgets else [row["options"]])
            seeds.extend(glob_files(files, includes.get((kind, row["id"]), [])))
            skip = desktop | set(glob_files(files, excludes.get((kind, row["id"]), [])))
            key = f"{kind}/{row['id']}"
            if not widgets:
                parts[key] = part(key, row.get("name") or row["id"], seeds, skip)
                continue
            folders: list[str] = []
            while True:
                named, unresolved, explained = roster_paths(closure, row["roster"], row["widget"], row["rosterRecords"], folders)
                _, loads = closure.reach(seeds + named, skip)
                more = sorted({item.folder for item in loads if item.folder} - set(folders))
                if not more:
                    break
                folders.extend(more)
            parts[key] = part(key, row.get("name") or row["id"], seeds + named, skip, unresolved, explained)
    parts["desktop"] = Part("desktop", item_name, tuple(sorted(set(files) - core)), ())
    return Plan(tuple(sorted(core)), tuple(core_dynamic), parts)
