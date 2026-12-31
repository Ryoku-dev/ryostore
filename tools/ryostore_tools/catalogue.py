from __future__ import annotations

from dataclasses import dataclass, replace
import hashlib
import json
import os
from pathlib import Path, PurePosixPath
import re
import tomllib
from typing import Any

from .behaviour import BehaviourError, PathGate, behaviour_problems, compositor_findings, load_allowlist, path_matches, scanned_files, timer_process_findings, unknown_allowlist_items
from .collisions import platform_name_problems
from .datakinds import CHECKS as DATA_CHECKS, SYSTEM_WALLPAPERS
from .images import preview_problem
from .imports import reserved
from .layout import layout_problems
from . import measurements
from .measurements import MeasurementError
from . import bundles, rices
from .platform import DATA_KINDS, KIND_FAMILIES, OWNED_SURFACES, OWNED_WIDGET_PREFIXES, PLATFORM_MODULES, RYOKU_WIDGET_PREFIXES
from .security import SecurityError, payload_files, safe_relative, screen_item
from . import fontlicence, parts, support
from .standards import ACCESS, REPO_PATTERN, RYOKU_PATTERN, access_text
from .parts import GLOB_ROOTS, glob_files
from .keybindings import item_keybinding_problems
from .settings_index import problems as settings_index_problems


CATEGORIES = ("subshells",)
SHELL_CATEGORIES = {"subshells"}
ID_PATTERN = re.compile(r"^[a-z][a-z0-9-]{1,30}$")
WIDGET_ID_PATTERN = re.compile(r"^[A-Za-z][A-Za-z0-9_-]*$")
SEMVER_PATTERN = re.compile(r"^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)(?:-[0-9A-Za-z-]+(?:\.[0-9A-Za-z-]+)*)?(?:\+[0-9A-Za-z-]+(?:\.[0-9A-Za-z-]+)*)?$")
SPDX_PATTERN = re.compile(r"^[A-Za-z0-9][A-Za-z0-9.+-]*(?: (?:AND|OR|WITH) [A-Za-z0-9][A-Za-z0-9.+-]*)*$")
COLOR_PATTERN = re.compile(r"^#[0-9A-Fa-f]{6}$")
URI_PATTERN = re.compile(r"^[A-Za-z_][A-Za-z0-9_.]*$")
TOP_LEVEL_KEYS = {
    "id", "name", "version", "summary", "description", "license", "authors", "porters", "tags",
    "upstream", "origin", "accent", "surface", "preview", "screenshots", "official", "listed", "requires",
    "downloadPaused", "downloadPauseReason", "shell", "provides", "lifecycle", "runtime", "fonts",
    "repo", "ryoku", "access", "support",
}
ORIGINS = {"upstream", "ryoku-original"}
# [[fonts]]: font families Ryoku installs for the user (fontconfig) with the item, so a
# preset's system fonts resolve. Only these licences, each credited in NOTICE or PROVENANCE.txt.
FONT_FIELDS = frozenset({"family", "files", "license", "licenseFile"})
FONT_LICENSES = ("OFL-1.1", "Apache-2.0", "MIT")
FONT_MAGIC = {".ttf": (b"\x00\x01\x00\x00", b"true"), ".otf": (b"OTTO",)}
FONT_CREDIT_FILES = ("NOTICE", "PROVENANCE.txt")
# provides row fields by family; data kinds name a JSON `file` (settings may embed a page `entry` instead).
# Any row may limit itself to one compositor (`windowManager`) and name the files only it reaches (`paths`),
# and name files its part needs that the closure cannot see (`include`) or names but never loads (`exclude`).
GATE_FIELDS = frozenset({"windowManager", "paths"})
PART_FIELDS = frozenset({"include", "exclude"})
COMMON_FIELDS = frozenset({"id", "name", "description", "entry", "preview", "screenshots", "options", "requiresRuntime"}) | GATE_FIELDS | PART_FIELDS
WIDGET_FIELDS = frozenset({"id", "name", "description", "roster", "widget", "options", "screenshots", "requiresRuntime"}) | GATE_FIELDS | PART_FIELDS
DATA_FIELDS = frozenset({"id", "name", "description", "file", "entry", "screenshots"}) | GATE_FIELDS | PART_FIELDS
# a roster record's optional `style`: the look its widget starts in until the user picks one
ROSTER_STYLES = ("ryoku", "original")
COMPONENT_FIELDS = frozenset({"name", "description", "preview", "screenshots", "options", "requiresRuntime"}) | GATE_FIELDS | PART_FIELDS
# gate globs name files the compositor lint scans
GATE_PATH_ROOTS = ("qml", "bin")
COMPONENTS_DIR = "qml/components"
DERIVED_CONTRIBUTIONS = "data/upstream/contributions.json"
DERIVED_FIELDS = ("id", "name", "description", "file")
SETTING_KEY_PATTERN = re.compile(r"^[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z][A-Za-z0-9_]*)+$")
HUB_EDITORS = {""}
PACKAGE_MANAGERS = {"pacman", "dnf", "xbps"}
ENV_KEY_PATTERN = re.compile(r"^[A-Z][A-Z0-9_]*$")
PROTECTED_ENV = {"PATH", "HOME", "USER", "SHELL", "LANG", "DISPLAY"}
PROTECTED_ENV_PREFIXES = ("LC_", "LD_", "XDG_", "QT_", "QML", "WAYLAND_", "DBUS_", "RYOKU_", "MALLOC_")
ENV_EXPANDED = ("HOME", "XDG_DATA_HOME", "XDG_STATE_HOME", "XDG_CONFIG_HOME", "XDG_CACHE_HOME", "RYOKU_ITEM_DIR")
ENV_REFERENCE = re.compile(r"\$(?:(" + "|".join(ENV_EXPANDED) + r")(?![A-Za-z0-9_]))?")


class CatalogueError(ValueError):
    pass


@dataclass(frozen=True)
class BuiltItem:
    category: str
    item_id: str
    directory: Path
    listed: bool
    manifest_bytes: bytes
    registry_entry: dict[str, Any]
    # warnings for a plain build, errors with --check
    measurement_notes: tuple[str, ...] = ()
    measurement_warnings: tuple[str, ...] = ()
    support: dict[str, str] | None = None


def json_bytes(value: object) -> bytes:
    return (json.dumps(value, indent=2, sort_keys=True, ensure_ascii=False) + "\n").encode("utf-8")


# The installed store rejects metadata responses larger than 4 MiB.
MAX_MANIFEST_BYTES = 4 << 20


def manifest_bytes(value: object, label: str, draft: list[str] | None = None) -> bytes:
    encoded = json_bytes(value)
    if len(encoded) > MAX_MANIFEST_BYTES:
        encoded = (json.dumps(value, sort_keys=True, ensure_ascii=False, separators=(",", ":")) + "\n").encode("utf-8")
    if len(encoded) > MAX_MANIFEST_BYTES:
        problem = f"{label}/manifest.json: {len(encoded) / (1 << 20):.1f} MiB is over the store limit even when compact, so the item must carry fewer files"
        if draft is None:
            raise CatalogueError(problem)
        draft.append(problem)
    return encoded


def _error(path: str, field: str, message: str) -> CatalogueError:
    return CatalogueError(f"{path}:{field}: {message}")


class _Item:
    """Validation state for one item folder; every message names `<category>/<id>/<file>:<field>`."""

    def __init__(self, repo_root: Path, category: str, directory: Path, draft: list[str] | None = None) -> None:
        self.repo_root = repo_root
        self.draft = draft
        self.category = category
        self.directory = directory
        self.label = f"{category}/{directory.name}"
        self.toml = f"{self.label}/item.toml"
        self.upstream_tracked = False
        self.shared_compositor_paths: list[str] = []
        self.bar_include: list[str] = []
        self.bar_exclude: list[str] = []
        self.shared: list[str] = []
        self.desktop_only: list[str] = []

    def table(self, owner: dict[str, Any], field: str, *, optional: bool = False) -> dict[str, Any]:
        value = owner.get(field)
        if value is None and optional:
            return {}
        if not isinstance(value, dict):
            raise _error(self.toml, field, "expected a table")
        return value

    def string(self, owner: dict[str, Any], field: str, *, optional: bool = False, default: str = "", label: str = "", source: str = "") -> str:
        name = f"{label}.{field}" if label else field
        if field not in owner and optional:
            return default
        value = owner.get(field)
        if not isinstance(value, str) or (not value.strip() and not optional):
            raise _error(source or self.toml, name, "expected a non-empty string")
        return value

    def strings(self, owner: dict[str, Any], field: str, *, optional: bool = False, label: str = "", source: str = "") -> list[str]:
        name = f"{label}.{field}" if label else field
        if field not in owner and optional:
            return []
        value = owner.get(field)
        if not isinstance(value, list) or any(not isinstance(item, str) or not item for item in value):
            raise _error(source or self.toml, name, "expected an array of non-empty strings")
        if len(value) != len(set(value)):
            raise _error(source or self.toml, name, "entries must be unique")
        return value

    def known_keys(self, value: dict[str, Any], allowed: set[str] | frozenset[str], field: str, *, source: str = "") -> None:
        unknown = sorted(set(value) - allowed)
        if unknown:
            raise _error(source or self.toml, f"{field}.{unknown[0]}" if field else unknown[0], "unknown field")

    def path(self, field: str, value: str, *, directory: bool = False, under: str = "", source: str = "") -> Path:
        where = source or self.toml
        if not safe_relative(value):
            raise _error(where, field, "expected a safe path inside the item")
        if under and not value.startswith(f"{under}/"):
            raise _error(where, field, f"must be inside {under}/")
        candidate = self.directory.joinpath(*PurePosixPath(value).parts)
        try:
            candidate.resolve(strict=False).relative_to(self.directory.resolve())
        except ValueError as error:
            raise _error(where, field, "path leaves the item") from error
        if candidate.is_symlink():
            raise _error(where, field, "symlinks are forbidden")
        if directory and not candidate.is_dir():
            raise _error(where, field, f"directory does not exist: {value}")
        if not directory and not candidate.is_file():
            raise _error(where, field, f"file does not exist: {value}")
        return candidate

    def load_toml(self) -> dict[str, Any]:
        source = self.directory / "item.toml"
        try:
            value = tomllib.loads(source.read_text(encoding="utf-8"))
        except FileNotFoundError as error:
            raise CatalogueError(f"{self.toml}: missing item.toml") from error
        except (OSError, UnicodeDecodeError, tomllib.TOMLDecodeError) as error:
            raise CatalogueError(f"{self.toml}: cannot read TOML: {error}") from error
        self.known_keys(value, TOP_LEVEL_KEYS, "")
        return value

    def roster(self, field: str, relative: str) -> list[dict[str, Any]]:
        label = f"{self.label}/{relative}"
        try:
            records = json.loads(self.directory.joinpath(*PurePosixPath(relative).parts).read_text(encoding="utf-8"))
        except (OSError, UnicodeDecodeError, json.JSONDecodeError) as error:
            raise _error(self.toml, field, f"cannot read JSON: {error}") from error
        if not isinstance(records, list):
            raise CatalogueError(f"{label}: expected an array of records")
        for index, record in enumerate(records):
            if not isinstance(record, dict):
                raise _error(label, f"[{index}]", "expected an object")
            for name in ("id", "prefix", "label", "kind"):
                if not isinstance(record.get(name), str) or not record[name]:
                    raise _error(label, f"[{index}].{name}", "expected a non-empty string")
            if not WIDGET_ID_PATTERN.fullmatch(record["id"]):
                raise _error(label, f"[{index}].id", "expected ^[A-Za-z][A-Za-z0-9_-]*$")
            if not isinstance(record.get("sizes"), list):
                raise _error(label, f"[{index}].sizes", "expected an array")
            if "style" in record and record["style"] not in ROSTER_STYLES:
                raise _error(label, f"[{index}].style", "expected \"ryoku\" or \"original\"")
            prefix = record["prefix"]
            if prefix in RYOKU_WIDGET_PREFIXES:
                raise _error(label, f"[{index}].prefix", f"{prefix!r} is one of Ryoku's own widgets; prefix it with the item id")
            for start, owner in OWNED_WIDGET_PREFIXES.items():
                if prefix.startswith(start) and self.directory.name != owner:
                    raise _error(label, f"[{index}].prefix", f"{start}* prefixes belong to {owner}")
        return records

    def data_file(self, kind: str, relative: str) -> Any:
        label = f"{self.label}/{relative}"
        try:
            value = json.loads(self.directory.joinpath(*PurePosixPath(relative).parts).read_text(encoding="utf-8"))
        except (OSError, UnicodeDecodeError, json.JSONDecodeError) as error:
            raise CatalogueError(f"{label}: cannot read JSON: {error}") from error
        problems = DATA_CHECKS[kind](value)
        if problems:
            raise CatalogueError("\n".join(f"{label}:{problem}" for problem in problems))
        return value

    def contribution(self, kind: str, row: Any, field: str, source: str) -> dict[str, Any]:
        """One provides row of any kind, from item.toml, a component folder or derived data."""
        def sub(key: str) -> str:
            return f"{field}.{key}" if field else key

        family = KIND_FAMILIES[kind]
        if family == "widgets":
            allowed, required = WIDGET_FIELDS, {"id", "roster", "widget"}
        elif family == "data":
            allowed, required = DATA_FIELDS, {"id", "name"}
        else:
            allowed, required = COMMON_FIELDS, {"id", "name", "entry"}
        if not isinstance(row, dict):
            raise _error(source, field, "expected a table")
        self.known_keys(row, allowed, field, source=source)
        missing = sorted(required - set(row))
        if missing:
            raise _error(source, sub(missing[0]), "missing required field")
        for key in allowed - {"screenshots", "requiresRuntime", "paths"} - PART_FIELDS:
            if key in row:
                self.string(row, key, label=field, source=source)
        self.gate_paths(row, "windowManager", "paths", field, source)
        for key in sorted(PART_FIELDS):
            self.globs(row, key, field, source, roots=GLOB_ROOTS)
        if not ID_PATTERN.fullmatch(row["id"]):
            raise _error(source, sub("id"), "invalid id; expected ^[a-z][a-z0-9-]{1,30}$")
        if not isinstance(row.get("requiresRuntime", False), bool):
            raise _error(source, sub("requiresRuntime"), "expected true or false")
        normalized = dict(row)
        for screenshot in self.strings(row, "screenshots", optional=True, label=field, source=source):
            self.path(sub("screenshots"), screenshot, under="screenshots", source=source)
        for key in ("entry", "preview", "widget"):
            if key in row:
                self.path(sub(key), row[key], under="qml", source=source)
        if "roster" in row:
            self.path(sub("roster"), row["roster"], source=source)
        if "options" in row:
            self.path(sub("options"), row["options"], directory=family == "widgets", under="qml", source=source)
            if family != "widgets" and not row["options"].endswith(".qml"):
                raise _error(source, sub("options"), "expected a QML file")
        if family == "widgets":
            normalized["rosterRecords"] = self.roster(sub("roster"), row["roster"])
        if family == "data":
            if kind == "settings" and ("file" in row) == ("entry" in row):
                raise _error(source, sub("file"), "set file (a descriptor) or entry (an embedded page), not both")
            if kind != "settings" and "entry" in row:
                raise _error(source, sub("entry"), "data kinds use file")
            if kind != "settings" and "file" not in row:
                raise _error(source, sub("file"), "missing required field")
            if "file" in row:
                self.path(sub("file"), row["file"], under="data", source=source)
                if not row["file"].endswith(".json"):
                    raise _error(source, sub("file"), "expected a JSON file")
                normalized["data"] = self.data_file(kind, row["file"])
        return normalized

    def globs(self, owner: dict[str, Any], key: str, field: str, source: str, *, roots: tuple[str, ...] = GATE_PATH_ROOTS) -> list[str]:
        """Item-relative globs under `roots`: compositor gate paths, or files a part needs."""
        name = f"{field}.{key}" if field else key
        patterns = self.strings(owner, key, optional=True, label=field, source=source)
        for index, pattern in enumerate(patterns):
            if not safe_relative(pattern) or pattern.split("/", 1)[0] not in roots:
                under = ", ".join(f"{root}/" for root in roots[:-1]) + f" or {roots[-1]}/"
                raise _error(source, f"{name}[{index}]", f"expected an item-relative glob under {under} (`*`, `?`, `**`)")
        return patterns

    def gate_paths(self, owner: dict[str, Any], gate_key: str, paths_key: str, field: str, source: str) -> list[str]:
        """The globs under `paths_key`, which need the compositor gate `gate_key` beside them."""
        if paths_key in owner and gate_key not in owner:
            raise _error(source, f"{field}.{paths_key}" if field else paths_key, f"needs {gate_key}; paths only widen a compositor gate")
        return self.globs(owner, paths_key, field, source)

    def part_gates(self, shell: dict[str, Any], window_manager: str, files: list[tuple[str, Path]]) -> list[PathGate]:
        """Compositor gates on parts: each gated row, and [shell] barWindowManager for the bar and full desktop.
        A gate's globs must each match a file, and never a file an ungated part loads. [shell]
        sharedCompositorPaths name files both kinds of part load, whose calls of a gated compositor
        degrade to no-ops elsewhere; they need at least one gate."""
        gated: list[tuple[str, str, list[str]]] = []  # (field, window manager, globs)
        ungated: list[str] = []
        for kind, rows in shell["provides"].items():
            for row in rows:
                if "windowManager" in row:
                    gated.append((f"provides.{kind}.{row['id']}", row["windowManager"], row.get("paths", [])))
                else:
                    ungated.extend(row[key] for key in ("entry", "preview", "widget", "options", "roster", "file") if key in row)
        if "barWindowManager" in shell:
            gated.append(("shell.bar", shell["barWindowManager"], shell.get("barPaths", [])))
        else:
            ungated.extend(path for path in (shell["entry"], shell.get("barEntry"), shell.get("settingsWindow")) if path)
        if window_manager and gated:
            raise _error(self.toml, "requires.windowManager", f"already limits the whole item; drop it or the gate on {gated[0][0]}")
        relatives = [relative for relative, _ in files]

        def matched(field: str, pattern: str) -> list[str]:
            found = [relative for relative in relatives if path_matches(pattern, relative)]
            if not found:
                raise _error(self.toml, field, f"{pattern!r} matches no file in the item")
            return found

        gates: list[PathGate] = []
        for owner, manager, patterns in gated:
            field = "shell.barPaths" if owner == "shell.bar" else f"{owner}.paths"
            for pattern in patterns:
                shared = next((relative for relative in matched(field, pattern) if any(relative == path or relative.startswith(f"{path}/") for path in ungated)), None)
                if shared is not None:
                    raise _error(self.toml, field, f"{pattern!r} matches {shared}, which a part without this gate loads; list shared files in shell.sharedCompositorPaths")
            gates.append(PathGate(manager, tuple(patterns)))
        if self.shared_compositor_paths:
            if not gated:
                raise _error(self.toml, "shell.sharedCompositorPaths", "needs a part gated on a compositor (a row's windowManager or shell.barWindowManager)")
            for pattern in self.shared_compositor_paths:
                matched("shell.sharedCompositorPaths", pattern)
            gates.extend(PathGate(manager, tuple(self.shared_compositor_paths)) for manager in sorted({manager for _, manager, _ in gated}))
        return gates

    def fonts(self, metadata: dict[str, Any]) -> list[dict[str, Any]]:
        """[[fonts]] rows: each family's font files, licence id and licence file, credited by name
        and licence file in the item's NOTICE or PROVENANCE.txt."""
        rows = metadata.get("fonts", [])
        if not isinstance(rows, list):
            raise _error(self.toml, "fonts", "expected an array of tables")
        credits = "\n".join(
            (self.directory / name).read_text(encoding="utf-8") for name in FONT_CREDIT_FILES if (self.directory / name).is_file()
        )
        result: list[dict[str, Any]] = []
        families: set[str] = set()
        shipped: set[str] = set()
        for index, row in enumerate(rows):
            field = f"fonts[{index}]"
            if not isinstance(row, dict):
                raise _error(self.toml, field, "expected a table")
            self.known_keys(row, FONT_FIELDS, field)
            family = self.string(row, "family", label=field).strip()
            if family.casefold() in families:
                raise _error(self.toml, f"{field}.family", f"{family!r} is already declared")
            families.add(family.casefold())
            files = self.strings(row, "files", label=field)
            if not files:
                raise _error(self.toml, f"{field}.files", "expected at least one font file")
            for number, relative in enumerate(files):
                where = f"{field}.files[{number}]"
                suffix = PurePosixPath(relative).suffix.lower()
                if suffix not in FONT_MAGIC:
                    raise _error(self.toml, where, "expected a .ttf or .otf file")
                with self.path(where, relative).open("rb") as handle:
                    if not handle.read(4).startswith(FONT_MAGIC[suffix]):
                        raise _error(self.toml, where, f"is not a {suffix[1:].upper()} font")
                if relative in shipped:
                    raise _error(self.toml, where, "already belongs to another family")
                shipped.add(relative)
            license_id = self.string(row, "license", label=field)
            if license_id not in FONT_LICENSES:
                raise _error(self.toml, f"{field}.license", f"expected one of {', '.join(FONT_LICENSES)}")
            license_file = self.string(row, "licenseFile", label=field)
            self.path(f"{field}.licenseFile", license_file)
            if family not in credits or license_file not in credits:
                raise _error(self.toml, field, f"{' or '.join(FONT_CREDIT_FILES)} must credit {family!r} and name {license_file}")
            result.append({"family": family, "files": files, "license": license_id, "licenseFile": license_file})
        return result

    def part_plan(self, shell: dict[str, Any], files: list[tuple[str, Path]], name: str, fonts: list[dict[str, Any]]) -> parts.Plan:
        """Each installable part's files. Every part glob (include, exclude, barInclude,
        barExclude, shared, desktopOnly) must match a file."""
        relatives = [relative for relative, _ in files]
        declared = [
            ("shell.barInclude", self.bar_include), ("shell.barExclude", self.bar_exclude),
            ("shell.shared", self.shared), ("shell.desktopOnly", self.desktop_only),
        ]
        rows: dict[str, dict[tuple[str, str], list[str]]] = {"include": {}, "exclude": {}}
        for kind, provided in shell["provides"].items():
            for row in provided:
                for key in sorted(PART_FIELDS):
                    if row.get(key):
                        rows[key][(kind, row["id"])] = row[key]
                        declared.append((f"provides.{kind}.{row['id']}.{key}", row[key]))
        for field, patterns in declared:
            for pattern in patterns:
                if not glob_files(relatives, [pattern]):
                    raise _error(self.toml, field, f"{pattern!r} matches no file in the item")
        return parts.plan(
            self.directory, relatives, shell, item_name=name,
            bar_include=self.bar_include, bar_exclude=self.bar_exclude, shared=self.shared,
            desktop_only=self.desktop_only, includes=rows["include"], excludes=rows["exclude"],
            bar_files=[path for font in fonts for path in (*font["files"], font["licenseFile"])],
        )

    def discovered(self) -> list[tuple[str, dict[str, Any]]]:
        """Rows from the folder convention qml/components/<kind>/<id>/Main.qml (+ component.toml)."""
        rows: list[tuple[str, dict[str, Any]]] = []
        for kind, family in KIND_FAMILIES.items():
            kind_dir = self.directory / COMPONENTS_DIR / kind
            if family in {"bar", "widgets", "data"} or not kind_dir.is_dir() or kind_dir.is_symlink():
                continue
            for folder in sorted(kind_dir.iterdir(), key=lambda path: path.name):
                if folder.is_symlink() or not (folder / "Main.qml").is_file():
                    continue
                base = f"{COMPONENTS_DIR}/{kind}/{folder.name}"
                source = f"{self.label}/{base}/component.toml"
                metadata: dict[str, Any] = {}
                if (folder / "component.toml").is_file():
                    try:
                        metadata = tomllib.loads((folder / "component.toml").read_text(encoding="utf-8"))
                    except (OSError, UnicodeDecodeError, tomllib.TOMLDecodeError) as error:
                        raise CatalogueError(f"{source}: cannot read TOML: {error}") from error
                    self.known_keys(metadata, COMPONENT_FIELDS, "", source=source)
                row = {"id": folder.name, "name": " ".join(part.capitalize() for part in folder.name.split("-")), **metadata, "entry": f"{base}/Main.qml"}
                rows.append((kind, self.contribution(kind, row, "", source)))
        return rows

    def derived(self) -> list[tuple[str, dict[str, Any]]]:
        """Data-kind rows the upstream derive step generated into data/upstream/contributions.json."""
        path = self.directory / DERIVED_CONTRIBUTIONS
        if not path.is_file():
            return []
        source = f"{self.label}/{DERIVED_CONTRIBUTIONS}"
        try:
            value = json.loads(path.read_text(encoding="utf-8"))
        except (OSError, UnicodeDecodeError, json.JSONDecodeError) as error:
            raise CatalogueError(f"{source}: cannot read JSON: {error}") from error
        if not isinstance(value, dict):
            raise CatalogueError(f"{source}: expected an object")
        rows: list[tuple[str, dict[str, Any]]] = []
        for kind in sorted(DATA_KINDS):
            records = value.get(kind, [])
            if not isinstance(records, list):
                raise _error(source, kind, "expected an array")
            for index, record in enumerate(records):
                trimmed = {key: record[key] for key in DERIVED_FIELDS if key in record} if isinstance(record, dict) else record
                rows.append((kind, self.contribution(kind, trimmed, f"{kind}[{index}]", source)))
        return rows

    def contributions(self, metadata: dict[str, Any]) -> dict[str, list[dict[str, Any]]]:
        """Every provides row by kind, only kinds with rows. Hand-written rows win over a
        discovered component folder, which wins over a derived row with the same id."""
        provides = self.table(metadata, "provides", optional=True)
        result: dict[str, dict[str, dict[str, Any]]] = {}
        for kind in sorted(provides):
            field = f"provides.{kind}"
            if kind not in KIND_FAMILIES:
                raise _error(self.toml, field, f"unknown kind; allowed: {', '.join(k for k, f in KIND_FAMILIES.items() if f != 'bar')}")
            if KIND_FAMILIES[kind] == "bar":
                raise _error(self.toml, field, "a bar is [shell] entry or barEntry with standaloneBar = true; it is selected by item id")
            rows = provides[kind]
            if not isinstance(rows, list):
                raise _error(self.toml, field, "expected an array of tables")
            seen = result.setdefault(kind, {})
            for index, row in enumerate(rows):
                normalized = self.contribution(kind, row, f"{field}[{index}]", self.toml)
                if normalized["id"] in seen:
                    raise _error(self.toml, f"{field}[{index}].id", "duplicate contribution id")
                seen[normalized["id"]] = normalized
        for kind, row in self.discovered() + self.derived():
            result.setdefault(kind, {}).setdefault(row["id"], row)
        return {kind: [rows[key] for key in sorted(rows)] for kind, rows in result.items() if rows}

    def presets(self, provided: dict[str, list[dict[str, Any]]], standalone_bar: bool) -> None:
        """A preset selects only this item's own parts; `<item>-default` is the complete subshell.
        Its `system` block names only this item's own colour schemes and wallpaper files."""
        item_id = self.directory.name
        schemes = {own["id"] for own in provided.get("colorscheme", [])}
        for row in provided.get("preset", []):
            label = f"{self.label}/{row['file']}"
            if row["id"].endswith("-default") and row["id"] != f"{item_id}-default":
                raise _error(label, "id", f"only {item_id}-default names this item's default preset")
            for kind, selection in row["data"].get("components", {}).items():
                if not selection:
                    continue
                if KIND_FAMILIES[kind] == "bar":
                    if selection != item_id or not standalone_bar:
                        raise _error(label, f"components.{kind}", "selects this item's own bar, which needs [shell] standaloneBar = true")
                elif selection not in {own["id"] for own in provided.get(kind, [])}:
                    raise _error(label, f"components.{kind}", "selection is not provided by this item")
            system = row["data"].get("system", {})
            if "colorscheme" in system and system["colorscheme"] not in schemes:
                raise _error(label, "system.colorscheme", "names no colorscheme this item provides")
            if "wallpaper" in system:
                self.path("system.wallpaper", system["wallpaper"], under=SYSTEM_WALLPAPERS, source=label)

    def scripts(self, metadata: dict[str, Any], table_name: str, allowed: set[str]) -> dict[str, str]:
        table = self.table(metadata, table_name, optional=True)
        self.known_keys(table, allowed, table_name)
        result: dict[str, str] = {}
        for name in sorted(table):
            value = self.string(table, name, label=table_name)
            script = self.path(f"{table_name}.{name}", value, under="bin")
            if not os.access(script, os.X_OK):
                raise _error(self.toml, f"{table_name}.{name}", "script must be executable")
            result[name] = value
        return result

    def shell(self, metadata: dict[str, Any]) -> dict[str, Any]:
        shell = self.table(metadata, "shell")
        self.known_keys(shell, {"entry", "barEntry", "settingsWindow", "barScreenshots", "subshellOwns", "frameHost", "owns", "ownsSetting", "env", "modules", "settings", "standaloneBar", "componentsOnly", "preset", "barWindowManager", "barPaths", "sharedCompositorPaths", "barInclude", "barExclude", "shared", "desktopOnly"}, "shell")
        bar_window_manager = self.string(shell, "barWindowManager", optional=True, label="shell")
        if "barWindowManager" in shell and not bar_window_manager.strip():
            raise _error(self.toml, "shell.barWindowManager", "expected a non-empty string")
        bar_paths = self.gate_paths(shell, "barWindowManager", "barPaths", "shell", self.toml)
        # build-time only: the manifest does not carry them
        self.shared_compositor_paths = self.globs(shell, "sharedCompositorPaths", "shell", self.toml)
        self.bar_include = self.globs(shell, "barInclude", "shell", self.toml, roots=GLOB_ROOTS)
        self.bar_exclude = self.globs(shell, "barExclude", "shell", self.toml, roots=GLOB_ROOTS)
        self.shared = self.globs(shell, "shared", "shell", self.toml, roots=GLOB_ROOTS)
        self.desktop_only = self.globs(shell, "desktopOnly", "shell", self.toml, roots=GLOB_ROOTS)
        bar_screenshots = self.strings(shell, "barScreenshots", optional=True, label="shell")
        for screenshot in bar_screenshots:
            self.path("shell.barScreenshots", screenshot, under="screenshots")
        bar_entry = self.string(shell, "barEntry", optional=True, label="shell")
        if bar_entry:
            self.path("shell.barEntry", bar_entry, under="qml")
        subshell_owns = shell.get("subshellOwns", [])
        if not isinstance(subshell_owns, list) or any(not isinstance(s, str) or s not in OWNED_SURFACES for s in subshell_owns):
            raise _error(self.toml, "shell.subshellOwns", "expected supported surface names")
        if subshell_owns and not bar_entry:
            raise _error(self.toml, "shell.subshellOwns", "requires a separate shell.barEntry")
        standalone_bar = shell.get("standaloneBar", False)
        if not isinstance(standalone_bar, bool):
            raise _error(self.toml, "shell.standaloneBar", "expected a boolean")
        components_only = shell.get("componentsOnly", False)
        if not isinstance(components_only, bool):
            raise _error(self.toml, "shell.componentsOnly", "expected a boolean")
        if components_only and (bar_entry or subshell_owns):
            raise _error(self.toml, "shell.componentsOnly", "has no full-desktop entry or ownership")
        preset = self.table(shell, "preset", optional=True)
        self.known_keys(preset, {"launcher", "dock"}, "shell.preset")
        provided = self.contributions(metadata)
        for kind, value in preset.items():
            if not isinstance(value, str) or value not in {row["id"] for row in provided.get(kind, [])}:
                raise _error(self.toml, f"shell.preset.{kind}", "selection is not provided by this item")
        self.presets(provided, standalone_bar)
        default_preset = f"{self.directory.name}-default"
        if components_only and (preset or any(row["id"] == default_preset for row in provided.get("preset", []))):
            raise _error(self.toml, "shell.preset", "component-only packages do not declare a full preset")
        # parts with no bar, such as a widget on its own, have nothing for `entry` to name
        parts_only = components_only and not standalone_bar
        if parts_only:
            if "entry" in shell:
                raise _error(self.toml, "shell.entry", "names the bar; set standaloneBar = true with it, or drop it")
            if not any(KIND_FAMILIES[kind] != "data" for kind in provided):
                raise _error(self.toml, "shell.componentsOnly", "needs a bar (standaloneBar = true) or at least one part")
        entry = self.string(shell, "entry", optional=parts_only, label="shell")
        if entry:
            self.path("shell.entry", entry, under="qml")
        if bar_entry and bar_entry == entry:
            raise _error(self.toml, "shell.barEntry", "must be separate from the full subshell entry")
        settings_window = self.string(shell, "settingsWindow", optional=True, label="shell")
        if settings_window:
            self.path("shell.settingsWindow", settings_window, under="qml")
            if settings_window in (entry, bar_entry):
                raise _error(self.toml, "shell.settingsWindow", "must be its own window root, separate from entry and barEntry")
        frame_host = self.string(shell, "frameHost", optional=True, default="each", label="shell")
        if frame_host not in {"each", "primary"}:
            raise _error(self.toml, "shell.frameHost", "expected 'each' or 'primary'")
        owns = self.strings(shell, "owns", optional=True, label="shell")
        unknown_owns = sorted(set(owns) - OWNED_SURFACES)
        if unknown_owns:
            raise _error(self.toml, "shell.owns", f"unsupported surface {unknown_owns[0]!r}; allowed: {', '.join(sorted(OWNED_SURFACES))}")
        owns_setting = self.table(shell, "ownsSetting", optional=True)
        for surface in sorted(owns_setting):
            field = f"shell.ownsSetting.{surface}"
            if surface not in owns and surface not in subshell_owns:
                raise _error(self.toml, field, "surface is not listed in shell.owns or shell.subshellOwns")
            key = owns_setting[surface]
            if not isinstance(key, str) or not SETTING_KEY_PATTERN.fullmatch(key):
                raise _error(self.toml, field, "expected a dotted shell.json key such as 'python.general.notifications'")
        env = self.table(shell, "env", optional=True)
        for key in sorted(env):
            field = f"shell.env.{key}"
            if not ENV_KEY_PATTERN.fullmatch(key):
                raise _error(self.toml, field, "expected a name matching ^[A-Z][A-Z0-9_]*$")
            if key in PROTECTED_ENV or key.startswith(PROTECTED_ENV_PREFIXES):
                raise _error(self.toml, field, "protected variable; Ryoku sets it")
            if not isinstance(env[key], str):
                raise _error(self.toml, field, "expected a string")
            for match in ENV_REFERENCE.finditer(env[key]):
                if match.group(1) is None:
                    raise _error(self.toml, field, f"only ${', $'.join(ENV_EXPANDED)} are expanded; '$' at offset {match.start()} is not one of them")
        modules = self.strings(shell, "modules", optional=True, label="shell")
        for index, module in enumerate(modules):
            field = f"shell.modules[{index}]"
            if reserved(module):
                raise _error(self.toml, field, "'qs' is reserved by Quickshell; rename the module")
            module_dir = self.path(field, f"qml/{module}", directory=True)
            # A root may hold only submodules (nomarchy.Commons), each with its own qmldir.
            if not any(module_dir.rglob("qmldir")):
                raise _error(self.toml, field, f"qml/{module} has no qmldir")
        settings = self.table(shell, "settings", optional=True)
        self.known_keys(settings, {"ipc", "call", "args", "hubEditor", "requiresSubshell"}, "shell.settings")
        normalized_settings: dict[str, Any] = {
            field: self.string(settings, field, optional=True, label="shell.settings")
            for field in ("ipc", "call", "hubEditor")
        }
        args = settings.get("args", [])
        if not isinstance(args, list) or any(not isinstance(arg, str) for arg in args):
            raise _error(self.toml, "shell.settings.args", "expected an array of strings")
        normalized_settings["args"] = args
        requires_subshell = settings.get("requiresSubshell", False)
        if not isinstance(requires_subshell, bool):
            raise _error(self.toml, "shell.settings.requiresSubshell", "expected a boolean")
        if requires_subshell and components_only:
            raise _error(self.toml, "shell.settings.requiresSubshell", "component-only packages have no full-desktop mode")
        if requires_subshell:
            normalized_settings["requiresSubshell"] = True
        if bool(normalized_settings["ipc"]) != bool(normalized_settings["call"]):
            raise _error(self.toml, "shell.settings", "set ipc and call together")
        if normalized_settings["hubEditor"] not in HUB_EDITORS:
            raise _error(self.toml, "shell.settings.hubEditor", "retired Hub editors are not supported; use shell.settings.ipc and call")
        result = {
            "entry": entry,
            "frameHost": frame_host,
            "owns": owns,
            "ownsSetting": dict(owns_setting),
            "env": dict(env),
            "modules": modules,
            "settings": normalized_settings,
            "provides": provided,
            "lifecycle": self.scripts(metadata, "lifecycle", {"activate", "deactivate", "palette"}),
            "runtime": self.scripts(metadata, "runtime", {"check", "install", "start"}),
        }
        if standalone_bar:
            result["standaloneBar"] = True
        if components_only:
            result["componentsOnly"] = True
        if bar_entry:
            result["barEntry"] = bar_entry
        if settings_window:
            result["settingsWindow"] = settings_window
        if bar_screenshots:
            result["barScreenshots"] = bar_screenshots
        if subshell_owns:
            result["subshellOwns"] = subshell_owns
        if preset:
            result["preset"] = dict(preset)
        if bar_window_manager:
            result["barWindowManager"] = bar_window_manager
        if bar_paths:
            result["barPaths"] = bar_paths
        return result

    def derived_freshness(self) -> tuple[list[str], list[str]]:
        """Stale derived contributions (errors) and derive's warnings, without writing."""
        from .upstream.derive import derive
        raw = json.loads((self.directory / "data/upstream/integration.json").read_text(encoding="utf-8"))
        result = derive(self.directory, raw, None, write=False)
        stale = [f"{self.label}/{path}: derived file is stale; regenerate it with tools/upstream.py" for path in result["changed"]]
        return stale, [f"{self.label}: {warning}" for warning in result["warnings"]]

    def build(self) -> BuiltItem:
        problems = layout_problems(self.category, self.directory, self.label)
        derive_warnings: list[str] = []
        if self.category in SHELL_CATEGORIES:
            problems.extend(f"{self.label}/data/keybindings.json: {p}" for p in item_keybinding_problems(self.directory))
            problems.extend(settings_index_problems(self.directory, self.label))
            if (self.directory / "data/upstream/integration.json").exists():
                from .upstream.model import Integration, UpstreamError, conflict_problems
                try:
                    # Bot-tracked even while the integration is disabled for repair.
                    self.upstream_tracked = Integration.load(self.directory).origin == "upstream"
                    if self.draft is None:
                        problems.extend(f"{self.label}/{p}" for p in conflict_problems(self.directory))
                    stale, derive_warnings = self.derived_freshness()
                    problems.extend(stale)
                except UpstreamError as error:
                    problems.append(f"{self.label}/data/upstream/integration.json: {error}")
        try:
            built, more = self._build()
        except (CatalogueError, SecurityError, BehaviourError, MeasurementError) as error:
            raise CatalogueError("\n".join([*problems, str(error)])) from error
        problems.extend(more)
        if derive_warnings:
            built = replace(built, measurement_warnings=built.measurement_warnings + tuple(derive_warnings))
        if self.draft is not None:
            self.draft.extend(problems)
        elif problems:
            raise CatalogueError("\n".join(problems))
        return built

    def _build(self) -> tuple[BuiltItem, list[str]]:
        metadata = self.load_toml()
        item_id = self.string(metadata, "id")
        if not ID_PATTERN.fullmatch(item_id):
            raise _error(self.toml, "id", "expected ^[a-z][a-z0-9-]{1,30}$")
        if self.directory.name != item_id:
            raise _error(self.toml, "id", f"must equal folder name {self.directory.name!r}")
        name = self.string(metadata, "name")
        version = self.string(metadata, "version")
        if not SEMVER_PATTERN.fullmatch(version):
            raise _error(self.toml, "version", "expected semantic version x.y.z")
        summary = self.string(metadata, "summary")
        description = self.string(metadata, "description")
        license_id = self.string(metadata, "license")
        if not SPDX_PATTERN.fullmatch(license_id):
            raise _error(self.toml, "license", "expected an SPDX license id or expression")
        authors = self.strings(metadata, "authors")
        if not authors:
            raise _error(self.toml, "authors", "expected at least one author")
        porters = self.strings(metadata, "porters", optional=True)
        tags = self.strings(metadata, "tags")
        preview = self.string(metadata, "preview", optional=True, default="preview.webp")
        problem = preview_problem(self.path("preview", preview))
        if problem:
            raise _error(self.toml, "preview", problem)
        screenshots = self.strings(metadata, "screenshots", optional=True)
        for index, screenshot in enumerate(screenshots):
            self.path(f"screenshots[{index}]", screenshot, under="screenshots")
        accent = metadata.get("accent", "#7aa2f7")
        surface = metadata.get("surface", "#101010")
        for field, value in (("accent", accent), ("surface", surface)):
            if not isinstance(value, str) or not COLOR_PATTERN.fullmatch(value):
                raise _error(self.toml, field, "expected #rrggbb")
        upstream = self.string(metadata, "upstream", optional=True)
        if upstream and not upstream.startswith("https://"):
            raise _error(self.toml, "upstream", "expected an https:// URL")
        origin = self.string(metadata, "origin", optional=True)
        if origin and origin not in ORIGINS:
            raise _error(self.toml, "origin", "expected 'upstream' or 'ryoku-original'")
        if origin == "ryoku-original" and upstream:
            raise _error(self.toml, "upstream", "a ryoku-original item has no upstream")
        if origin == "upstream" and not upstream:
            raise _error(self.toml, "upstream", "required with origin = 'upstream'")
        # Older ports include the team in authors. Preserve pinned item manifests.
        if upstream and not porters and len(authors) > 1 and authors[-1] == "Ryoku Team":
            authors, porters = authors[:-1], authors[-1:]
        if porters and not upstream:
            raise _error(self.toml, "porters", "a port requires an upstream URL")
        repo = self.string(metadata, "repo", optional=True)
        if repo and not (match := REPO_PATTERN.fullmatch(repo)):
            raise _error(self.toml, "repo", "expected https://github.com/<you>/ryoku-<subshell|widget|other>-<id>")
        if repo and match["id"] != item_id:
            raise _error(self.toml, "repo", f"must end in the id: ryoku-{match['kind']}-{item_id}")
        ryoku = self.string(metadata, "ryoku", optional=True)
        if ryoku and not RYOKU_PATTERN.fullmatch(ryoku):
            raise _error(self.toml, "ryoku", "expected the Ryoku version you tested on, such as 2.0")
        access = self.table(metadata, "access", optional=True)
        self.known_keys(access, frozenset(ACCESS), "access")
        for key in access:
            self.string(access, key, label="access")
        official = metadata.get("official", False)
        listed = metadata.get("listed", True)
        paused = metadata.get("downloadPaused", False)
        for field, value in (("official", official), ("listed", listed), ("downloadPaused", paused)):
            if not isinstance(value, bool):
                raise _error(self.toml, field, "expected true or false")
        pause_reason = self.string(metadata, "downloadPauseReason", optional=True)
        if paused and not pause_reason.strip():
            raise _error(self.toml, "downloadPauseReason", "required when downloadPaused = true")
        if pause_reason and not paused:
            raise _error(self.toml, "downloadPauseReason", "only used with downloadPaused = true")

        requires = self.table(metadata, "requires", optional=True)
        self.known_keys(requires, {"packageManagers", "windowManager", "reason", "qmlModules"}, "requires")
        package_managers = self.strings(requires, "packageManagers", optional=True, label="requires")
        invalid_managers = sorted(set(package_managers) - PACKAGE_MANAGERS)
        if invalid_managers:
            raise _error(self.toml, "requires.packageManagers", f"unsupported manager {invalid_managers[0]!r}")
        qml_modules = self.strings(requires, "qmlModules", optional=True, label="requires")
        for index, module in enumerate(qml_modules):
            if not URI_PATTERN.fullmatch(module):
                raise _error(self.toml, f"requires.qmlModules[{index}]", "invalid QML module URI")
            if reserved(module):
                raise _error(self.toml, f"requires.qmlModules[{index}]", "'qs' is reserved by Quickshell")
        window_manager = self.string(requires, "windowManager", optional=True, label="requires")
        reason = self.string(requires, "reason", optional=True, label="requires")

        shell_block = self.shell(metadata)
        reason_against = support.problem(metadata)
        if not reason_against and "support" in metadata and self.upstream_tracked:
            reason_against = "only for original work; data/upstream/integration.json says this is a port"
        if reason_against:
            raise _error(self.toml, "support", reason_against)
        fonts = self.fonts(metadata)
        problems: list[str] = []

        files = payload_files(self.directory, self.label)
        gate = (shell_block["modules"], qml_modules) if shell_block else None
        screen_item(self.directory, self.label, files, gate, self.draft)
        problems.extend(platform_name_problems(self.label, files))
        # a repository's licence does not relicense a font somebody else drew: the font's own fields do,
        # or the licence file the item has for it, named in [[fonts]] or beside the font
        named = {relative for row in fonts for relative in row["files"]}
        problems.extend(f"{self.label}/{path.relative_to(self.directory).as_posix()}: this font cannot be passed on as it is: {why}. "
                        + fontlicence.advice(path) for path, why in fontlicence.unlicensed(
                            path for _, path in files if path.relative_to(self.directory).as_posix() not in named))
        if shell_block is not None:
            gates = self.part_gates(shell_block, window_manager, files)
            sources = scanned_files(self.directory, files)
            problems.extend(behaviour_problems(
                self.label, window_manager,
                compositor_findings(sources) + timer_process_findings(sources),
                load_allowlist(self.repo_root), gates,
            ))
            optional = set(qml_modules) - PLATFORM_MODULES
            if optional:
                problems.extend(parts.guarded_problems(self.directory, self.label, [path for path, _ in files], shell_block, optional))
            problems.extend(parts.singleton_problems(self.directory, self.label, [path for path, _ in files], shell_block["modules"]))
            plan = self.part_plan(shell_block, files, name, fonts)
            problems.extend(plan.problems(self.label))
        manifest: dict[str, Any] = {
            "schema": 1,
            "id": item_id,
            "category": self.category,
            "version": version,
            "destination": f"ryoku/{self.category}/{item_id}",
            "files": [
                {
                    "source": relative,
                    "destination": relative,
                    "sha256": hashlib.sha256(file_path.read_bytes()).hexdigest(),
                    "mode": "0755" if file_path.stat().st_mode & 0o111 else "0644",
                    "size": file_path.stat().st_size,
                    "install": True,
                }
                for relative, file_path in files
            ],
        }
        if shell_block is not None:
            # `include` and `exclude` only feed the parts below; Ryoku reads the result, never the globs
            manifest["shell"] = {**shell_block, "provides": {
                kind: [{key: value for key, value in row.items() if key not in PART_FIELDS} for row in rows]
                for kind, rows in shell_block["provides"].items()
            }}
            if fonts:
                manifest["shell"]["fonts"] = fonts
            sizes = {relative: file_path.stat().st_size for relative, file_path in files}
            core_bytes = sum(sizes[path] for path in plan.core)
            manifest["parts"] = {"core": {"files": list(plan.core), "bytes": core_bytes}} | {
                key: {"files": list(part.files), "bytes": core_bytes + sum(sizes[path] for path in part.files)}
                for key, part in plan.parts.items()
            }
        manifest_raw = manifest_bytes(manifest, self.label, self.draft)
        # Released clients reject unknown registry fields. Keep port credits in About.
        port_credit = ""
        if porters:
            names = ["the Ryoku team" if name == "Ryoku Team" else name for name in porters]
            port_credit = "Ported by " + " and ".join(filter(None, (", ".join(names[:-1]), names[-1]))) + "."
        entry: dict[str, Any] = {
            "id": item_id,
            "name": name,
            "version": version,
            "path": self.label,
            "author": ", ".join(authors),
            "license": license_id,
            "summary": summary,
            # the Store shows this text, so people read what an item touches before they install it
            "description": "\n\n".join(filter(None, (description, port_credit, access_text(access)))),
            "tags": tags,
            "screenshots": screenshots,
            "accent": accent,
            "surface": surface,
            "preview": preview,
            "manifest": "manifest.json",
            "manifestSha256": hashlib.sha256(manifest_raw).hexdigest(),
            "upstream": upstream or repo,
        }
        if origin or upstream:
            entry["origin"] = origin or "upstream"
        # Always present so Hub can tell Official from Community.
        entry["official"] = official
        if self.upstream_tracked:
            entry["upstreamTracked"] = True
        if paused:
            entry["downloadPaused"] = True
            entry["downloadPauseReason"] = pause_reason
        if window_manager:
            entry["windowManager"] = window_manager
            if reason:
                entry["windowManagerReason"] = reason
        if package_managers:
            entry["packageManagers"] = package_managers
            if reason:
                entry["packageManagersReason"] = reason
        if qml_modules:
            entry["requiresQmlModules"] = qml_modules
        if shell_block is not None and shell_block["provides"]:
            entry["provides"] = {kind: [row["id"] for row in rows] for kind, rows in shell_block["provides"].items()}
        if shell_block is not None:
            entry["parts"] = {
                key: {"bytes": manifest["parts"][key]["bytes"], "files": len(part.files) + len(plan.core), "name": part.name}
                for key, part in plan.parts.items()
            }
            # the roster labels, so the Add catalogue can describe a set that is not installed
            widgets = {
                row["id"]: [{"id": record["id"], "label": record["label"], "icon": record.get("icon", "")} for record in row["rosterRecords"]]
                for row in shell_block["provides"].get("desktopWidgets", [])
            }
            if widgets:
                entry["widgets"] = widgets
        notes: list[str] = []
        warnings: list[str] = []
        if shell_block is not None:
            measured = measurements.load(self.repo_root, item_id)
            notes = measurements.problems(self.label, version, measured, required=listed and not paused, warnings=warnings)
            if measured is not None and measured["version"] == version and listed:
                entry["metadata"] = measurements.registry_metadata(measured)
            if shell_block.get("standaloneBar"):
                entry.setdefault("metadata", {})["standaloneBar"] = True
            if shell_block.get("componentsOnly"):
                entry.setdefault("metadata", {})["componentsOnly"] = True
        return BuiltItem(self.category, item_id, self.directory, listed, manifest_raw, entry, tuple(notes), tuple(warnings), metadata.get("support")), problems


def load_item(repo_root: Path, category: str, item_dir: Path, *, draft: list[str] | None = None) -> BuiltItem:
    """`draft` is the upstream bot's: problems a maintainer can fix in its pull request are added to it and listed
    conflicts are left out, instead of failing. Security problems and malformed metadata always fail."""
    if category not in CATEGORIES:
        raise CatalogueError(f"unsupported category {category!r}; shell content belongs in subshells/")
    return _Item(repo_root, category, item_dir, draft).build()


def item_plan(repo_root: Path, category: str, item_dir: Path) -> parts.Plan:
    """The parts of one item without the rest of the build, for tools/parts.py."""
    item = _Item(repo_root, category, item_dir)
    metadata = item.load_toml()
    shell = item.shell(metadata)
    try:
        files = payload_files(item_dir, item.label)
    except SecurityError as error:
        raise CatalogueError(str(error)) from error
    return item.part_plan(shell, files, item.string(metadata, "name"), item.fonts(metadata))


def item_directories(repo_root: Path, category: str) -> list[Path]:
    category_dir = repo_root / category
    if not category_dir.is_dir():
        return []
    return sorted(
        (path for path in category_dir.iterdir() if path.is_dir() and (path / "item.toml").is_file()),
        key=lambda path: path.name,
    )


def generate_category(
    repo_root: Path, category: str, notes: list[str] | None = None, *, warnings: list[str] | None = None,
    draft: str | None = None,
) -> dict[Path, bytes]:
    """Generated files for one category, with measurement problems and historical warnings."""
    if category not in CATEGORIES:
        raise CatalogueError(f"unknown category {category!r}")
    built: list[BuiltItem] = []
    errors: list[str] = []
    for directory in item_directories(repo_root, category):
        try:
            built.append(load_item(repo_root, category, directory, draft=[] if directory.name == draft else None))
        except CatalogueError as error:
            errors.append(str(error))
    owners: dict[tuple[str, str], str] = {}
    for item in built:
        for kind, ids in item.registry_entry.get("provides", {}).items():
            for contribution_id in ids:
                owner = owners.setdefault((kind, contribution_id), item.item_id)
                if owner != item.item_id:
                    errors.append(f"{category}/{item.item_id}: provides.{kind} id {contribution_id!r} is already provided by {category}/{owner}; ids are unique per kind across the store")
    prefixes: dict[str, str] = {}
    for item in built:
        for widget_set in json.loads(item.manifest_bytes).get("shell", {}).get("provides", {}).get("desktopWidgets", []):
            where = f"{category}/{item.item_id} {widget_set['id']}"
            for record in widget_set["rosterRecords"]:
                owner = prefixes.get(record["prefix"])
                if owner is not None:
                    errors.append(f"{where}: widget prefix {record['prefix']!r} is also used by {owner}; prefixes are unique across the store")
                prefixes.setdefault(record["prefix"], where)
    if errors:
        raise CatalogueError("\n".join(errors))
    if notes is not None:
        notes.extend(note for item in built for note in item.measurement_notes)
    if warnings is not None:
        warnings.extend(note for item in built for note in item.measurement_warnings)
    outputs = {item.directory / "manifest.json": item.manifest_bytes for item in built}
    registry = {"schema": 1, category: [item.registry_entry for item in built if item.listed]}
    outputs[repo_root / category / "registry.json"] = json_bytes(registry)
    # Released apps refuse a whole registry over one unknown field, so the links have their own file.
    outputs[repo_root / support.FILE] = json_bytes({"schema": 1, category: {item.item_id: item.support for item in built if item.listed and item.support}})
    return outputs


def selected_categories(repo_root: Path, selectors: list[str]) -> list[str]:
    if not selectors:
        return list(CATEGORIES)
    categories: set[str] = set()
    for selector in selectors:
        parts = PurePosixPath(selector).parts
        if len(parts) != 2 or parts[0] not in CATEGORIES or not ID_PATTERN.fullmatch(parts[1]):
            raise CatalogueError(f"invalid item selector {selector!r}; expected <category>/<id>")
        if not (repo_root / parts[0] / parts[1] / "item.toml").is_file():
            raise CatalogueError(f"{selector}: item.toml is missing")
        categories.add(parts[0])
    return [category for category in CATEGORIES if category in categories]


def build(repo_root: Path, selectors: list[str], *, check: bool, notes: list[str] | None = None) -> list[Path]:
    """Validate generated files and release measurements. Historical records for paused or
    unlisted items remain warnings and supply no resource metadata."""
    for retired in ("barstyles", "profiles"):
        if (repo_root / retired).exists():
            raise CatalogueError(f"{retired}/ is retired; keep shell content in subshells/")
    outputs: dict[Path, bytes] = {}
    errors: list[str] = []
    measurement_notes: list[str] = []
    measurement_warnings: list[str] = []
    for category in selected_categories(repo_root, selectors):
        try:
            outputs.update(generate_category(repo_root, category, measurement_notes, warnings=measurement_warnings))
        except CatalogueError as error:
            errors.append(str(error))
    if not selectors:
        try:
            outputs.update(rices.generate(repo_root))
            outputs.update(bundles.generate(repo_root))
        except (rices.RiceError, bundles.BundleError) as error:
            errors.append(str(error))
        labels = {f"{category}/{path.name}" for category in SHELL_CATEGORIES for path in item_directories(repo_root, category)}
        errors.extend(measurements.orphans(repo_root, {label.split("/", 1)[1] for label in labels}))
        try:
            errors.extend(unknown_allowlist_items(load_allowlist(repo_root), labels))
        except BehaviourError as error:
            errors.append(str(error))
    if errors:
        raise CatalogueError("\n".join(errors))
    stale = sorted(path for path, expected in outputs.items() if not path.is_file() or path.read_bytes() != expected)
    if notes is not None:
        notes.extend(measurement_warnings)
    if check:
        problems = [
            f"{path.relative_to(repo_root)}: generated file is stale; run python3 tools/build.py" for path in stale
        ] + measurement_notes
        if problems:
            raise CatalogueError("\n".join(problems))
        return []
    if notes is not None:
        notes.extend(measurement_notes)
    for path in stale:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(outputs[path])
    return stale
