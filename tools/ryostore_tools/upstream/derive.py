"""Regenerate an item's derived contributions from its upstream sources.

`integration.json` `derive` lists static extractors (`extractors/`). Without an
upstream tree they read the item's own materialised copy of each source (the
offline, deterministic path `build.py` checks); with one they read the upstream
checkout so the bot can list what is new. Outputs:

- the roster file of the item's `[[provides.desktopWidgets]]` row;
- `data/colorschemes/<id>.json` (a scheme's dark and light palettes merge into
  one file), `data/presets/<id>.json` and `data/settings/<id>.json`;
- `data/upstream/contributions.json`, which the build turns into provides rows.

Every entry may `rename` derived data (upstream name or stem -> new stem). A
preset entry may carry `components` (kind -> contribution id), which every
preset it derives selects, and a preset stem that already starts with the item
id loses that prefix, so upstream "<item> Default" becomes `<item>-default`.
A preset's derived `system.colorscheme` names an upstream colour scheme; derive
resolves it to the id of the colour scheme derived from it, and fails when no
colorscheme entry derives that scheme.

`data/upstream/contrib-overrides.json` holds the hand-written labels, gloss and
prefixes that upstream does not carry; they win over derived values.
"""
from __future__ import annotations

import fnmatch
import json
from pathlib import Path
import re
from types import SimpleNamespace
import tomllib

from ..platform import KIND_FAMILIES
from .extractors import EXTRACTORS
from .extractors.model import DeriveError, NotMaterialised, check_keys, slug, text
from .model import Integration, safe_path

CONTRIBUTIONS = "data/upstream/contributions.json"
OVERRIDES = "data/upstream/contrib-overrides.json"
CONTRIBUTION_ID = re.compile(r"[a-z][a-z0-9-]{1,30}")
WIDGET_ID = re.compile(r"[A-Za-z][A-Za-z0-9_-]*")
ENTRY_KEYS = {"extractor", "from", "local", "rename"}
ROSTER_ENTRY_KEYS = {"prefix", "widgets"}
PRESET_ENTRY_KEYS = {"components"}
ROSTER_ORDER = ("id", "prefix", "label", "icon", "gloss", "kind", "sizes", "style")
OVERRIDE_FIELDS = {
    "desktopWidgets": {"label": str, "gloss": str, "prefix": str, "icon": str, "kind": str, "sizes": list, "style": str},
    "colorscheme": {"name": str, "description": str},
    "preset": {"name": str, "description": str},
    "settings": {"name": str, "description": str},
}
# Output name -> contributions.json section holding the rows it produces.
SECTIONS = {"colorscheme": "colorscheme", "preset": "preset", "settings": "settings", "components": "upstreamComponents"}
DATA_FOLDERS = ("data/colorschemes/", "data/presets/", "data/settings/")


class Source:
    """Resolves the paths an extractor reads, in the upstream tree or the item."""

    def __init__(self, item_dir: Path, integration: dict, upstream_tree: Path | None, others: dict[str, Path] | None = None):
        self.item, self.raw, self.tree, self.others = item_dir, integration, upstream_tree, others or {}
        self._integration: Integration | None = None

    def _missing(self, message: str) -> DeriveError:
        return DeriveError(message) if self.tree is not None else NotMaterialised(message)

    def _resolve(self, path: str, local: str | None) -> tuple[Path, str]:
        if self.tree is not None:
            repo, _, rest = path.rpartition(":")
            if repo and repo not in self.others:
                raise DeriveError(f"{path}: {repo} is not one of this item's upstreams")
            if not safe_path(rest):
                raise DeriveError(f"unsafe upstream path {path!r}")
            return self.others[repo] if repo else self.tree, rest
        if local is None:
            if self._integration is None:
                self._integration = Integration.parse(self.raw)
            local = self._integration.target(path)
            if local is None:
                raise NotMaterialised(f"{path} is not mapped into the item")
        if not safe_path(local):
            raise DeriveError(f"unsafe item path {local!r}")
        return self.item, local

    @staticmethod
    def _plain(root: Path, target: Path) -> Path:
        current = root
        for part in target.relative_to(root).parts:
            current = current / part
            if current.is_symlink():
                raise DeriveError(f"symlinked source {current}")
        return target

    def file(self, path: str, local: str | None = None) -> Path:
        root, relative = self._resolve(path, local)
        target = self._plain(root, root.joinpath(*relative.split("/")))
        if not target.is_file():
            raise self._missing(f"{relative}: file not found")
        return target

    def directory(self, path: str, local: str | None = None) -> Path:
        root, relative = self._resolve(path, local)
        target = self._plain(root, root.joinpath(*relative.split("/")))
        if not target.is_dir():
            raise self._missing(f"{relative}: folder not found")
        return target

    def files(self, pattern: str, local: str | None = None) -> list[Path]:
        root, relative = self._resolve(pattern, local)
        found = sorted(self._plain(root, p) for p in root.glob(relative) if p.is_file())
        if not found:
            raise self._missing(f"{relative}: matches no file")
        return found


def _camel(value: str) -> str:
    return "".join(part[:1].upper() + part[1:] for part in re.split(r"[_\-\s]+", value) if part)


def _dump(value: object) -> bytes:
    return (json.dumps(value, indent=2, ensure_ascii=False) + "\n").encode()


def _roster_bytes(records: list[dict]) -> bytes:
    lines = ",\n".join("  " + json.dumps(r, ensure_ascii=False, separators=(",", ":")) for r in records)
    return f"[\n{lines}\n]\n".encode()


def _item_path(item_dir: Path, relative: str) -> Path:
    if not safe_path(relative):
        raise DeriveError(f"unsafe item path {relative!r}")
    current = item_dir
    for part in relative.split("/"):
        current = current / part
        if current.is_symlink():
            raise DeriveError(f"symlinked item path {relative}")
    return current


def _read_json(path: Path, default: object) -> object:
    if not path.exists():
        return default
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except (OSError, UnicodeDecodeError, json.JSONDecodeError) as error:
        raise DeriveError(f"{path.name}: {error}") from error


def _overrides(item_dir: Path) -> dict[str, dict[str, dict]]:
    value = _read_json(_item_path(item_dir, OVERRIDES), {})
    check_keys(value, {"schema", *OVERRIDE_FIELDS}, OVERRIDES)
    if value.get("schema", 1) != 1:
        raise DeriveError(f"{OVERRIDES}: unsupported schema")
    result: dict[str, dict[str, dict]] = {}
    for section, fields in OVERRIDE_FIELDS.items():
        table = value.get(section, {})
        if not isinstance(table, dict):
            raise DeriveError(f"{OVERRIDES}.{section}: expected an object")
        for key, override in table.items():
            label = f"{OVERRIDES}.{section}.{key}"
            check_keys(override, set(fields), label)
            for name, kind in fields.items():
                if name in override and not isinstance(override[name], kind):
                    raise DeriveError(f"{label}.{name}: expected {kind.__name__}")
            if any(not isinstance(size, str) for size in override.get("sizes", [])):
                raise DeriveError(f"{label}.sizes: expected strings")
            if override.get("kind", "face") not in ("face", "canvas"):
                raise DeriveError(f"{label}.kind: expected face or canvas")
            if override.get("style", "ryoku") not in ("ryoku", "original"):
                raise DeriveError(f"{label}.style: expected ryoku or original")
        result[section] = table
    return result


def _roster_file(item_dir: Path, contribution: str | None) -> str:
    try:
        metadata = tomllib.loads((item_dir / "item.toml").read_text(encoding="utf-8"))
    except (OSError, UnicodeDecodeError, tomllib.TOMLDecodeError) as error:
        raise DeriveError(f"item.toml: {error}") from error
    rows = metadata.get("provides", {}).get("desktopWidgets", [])
    if contribution is not None:
        rows = [row for row in rows if isinstance(row, dict) and row.get("id") == contribution]
    if len(rows) != 1 or not isinstance(rows[0].get("roster"), str):
        raise DeriveError("a widget extractor needs exactly one [[provides.desktopWidgets]] row with a roster"
                          + ("" if contribution is None else f" (id {contribution!r})"))
    return rows[0]["roster"]


def _excluded(exclusions: dict, *names: str) -> str | None:
    for pattern, reason in exclusions.items():
        if any(name and fnmatch.fnmatchcase(name, pattern) for name in names):
            return reason
    return None


def _contribution_id(item: str, stem: str, label: str, seen: set[str]) -> str:
    value = f"{item}-{stem}"
    if not CONTRIBUTION_ID.fullmatch(value):
        raise DeriveError(f"{label}: derived id {value!r} is not a valid contribution id (^[a-z][a-z0-9-]{{1,30}}$)")
    if value in seen:
        raise DeriveError(f"{label}: duplicate derived id {value!r}")
    seen.add(value)
    return value


def _rename(entry: dict, label: str) -> dict[str, str]:
    table = entry.get("rename", {})
    if not isinstance(table, dict):
        raise DeriveError(f"{label}.rename: expected an object of upstream name or stem -> stem")
    result = {}
    for key, value in table.items():
        stem = slug(value) if isinstance(value, str) else ""
        if not stem:
            raise DeriveError(f"{label}.rename.{key}: expected a non-empty stem")
        result[key] = stem
    return result


def _selection(entry: dict, label: str) -> dict[str, str]:
    table = entry.get("components", {})
    if not isinstance(table, dict):
        raise DeriveError(f"{label}.components: expected an object of kind -> contribution id")
    for kind, contribution in table.items():
        if KIND_FAMILIES.get(kind) in (None, "data"):
            raise DeriveError(f"{label}.components.{kind}: not a component kind")
        if not isinstance(contribution, str):
            raise DeriveError(f"{label}.components.{kind}: expected a contribution id, or \"\" for Ryoku's own")
    return dict(table)


def derive(item_dir: Path, integration: dict, upstream_tree: Path | None = None, *, others: dict[str, Path] | None = None,
           write: bool = True) -> dict:
    """Regenerate the derived contributions. Returns `roster` (records or None),
    `colorschemes`, `presets`, `settings`, `components` (rows), `new`, `warnings`
    and `changed` (item paths that differ, or would differ, from disk)."""
    item_dir = Path(item_dir)
    result: dict = {"roster": None, "colorschemes": [], "presets": [], "settings": [], "components": [],
                    "new": [], "warnings": [], "changed": []}
    entries = integration.get("derive", [])
    if not isinstance(entries, list):
        raise DeriveError("derive: expected an array of extractor entries")
    if not entries:
        return result
    if write and upstream_tree is not None:
        raise DeriveError("derive writes only from the materialised item tree; pass write=False with an upstream tree")
    item = item_dir.name
    exclusions = integration.get("identityExclusions", {})
    if not isinstance(exclusions, dict):
        raise DeriveError("identityExclusions: expected an object")
    previous = _read_json(_item_path(item_dir, CONTRIBUTIONS), {})
    if not isinstance(previous, dict):
        raise DeriveError(f"{CONTRIBUTIONS}: expected an object")
    overrides = _overrides(item_dir)
    source = Source(item_dir, integration, upstream_tree, others)

    widgets: list[tuple] = []
    palettes, presets, settings, components = [], [], [], []
    pending: set[str] = set()
    roster_file = None
    ran = False
    for index, entry in enumerate(entries):
        label = f"derive[{index}]"
        name = entry.get("extractor") if isinstance(entry, dict) else None
        if name not in EXTRACTORS:
            raise DeriveError(f"{label}: unknown extractor {name!r}")
        module = EXTRACTORS[name]
        extra = ROSTER_ENTRY_KEYS if module.OUTPUT == "roster" else PRESET_ENTRY_KEYS if module.OUTPUT == "preset" else set()
        check_keys(entry, ENTRY_KEYS | module.ENTRY_KEYS | extra, label, {"extractor", "from"})
        rename = _rename(entry, label)
        selection = _selection(entry, label)
        for key in ("from", "local", "prefix", "widgets"):
            if key in entry:
                text(entry[key], f"{label}.{key}")
        if module.OUTPUT == "roster":
            target = _roster_file(item_dir, entry.get("widgets"))
            if roster_file not in (None, target):
                raise DeriveError(f"{label}: widget extractors of one item must share one roster")
            roster_file = target
        try:
            extraction = module.extract(source, entry)
        except NotMaterialised as error:
            result["warnings"].append(f"{label} ({name}): source not materialised yet ({error}); derived output left as is")
            pending.add(module.OUTPUT)
            continue
        ran = True
        result["warnings"].extend(extraction.warnings)
        renamed: set[str] = set()
        for value in [*(extraction.palettes or []), *(extraction.presets or []), *(extraction.settings or [])]:
            key = value.name if value.name in rename else value.stem if value.stem in rename else None
            if key is not None:
                renamed.add(key)
                value.stem = rename[key]
        for key in sorted(set(rename) - renamed):
            result["warnings"].append(f"{label}.rename.{key}: matches no derived name or stem")
        for preset in extraction.presets or []:
            if preset.stem.startswith(item + "-"):
                preset.stem = preset.stem[len(item) + 1:]
            preset.components = dict(selection)
        prefix = entry.get("prefix", _camel(item)[:1].lower() + _camel(item)[1:])
        for widget in extraction.widgets or []:
            reason = _excluded(exclusions, widget.id, widget.path, widget.path + "/")
            if reason:
                result["warnings"].append(f"widget {widget.id}: left out by identityExclusions ({reason})")
            else:
                widgets.append((widget, prefix))
        for kept, found, names in ((palettes, extraction.palettes, lambda p: (p.stem, p.name)),
                                   (presets, extraction.presets, lambda p: (p.stem, p.name)),
                                   (settings, extraction.settings, lambda s: (s.stem, s.name)),
                                   (components, extraction.components, lambda c: (c.folder, c.path, c.path + "/"))):
            for value in found or []:
                reason = _excluded(exclusions, *names(value))
                if reason:
                    result["warnings"].append(f"{names(value)[0]}: left out by identityExclusions ({reason})")
                else:
                    kept.append(value)
    if not ran:
        return result  # nothing is materialised yet: every derived file stays as it is

    outputs: dict[str, bytes] = {}
    contributions: dict = {"schema": 1}
    new: list[str] = []

    if roster_file is not None:
        if "roster" in pending:
            if "roster" in previous:
                contributions["roster"] = previous["roster"]
        else:
            existing = _read_json(_item_path(item_dir, roster_file), [])
            known = {r.get("id") for r in existing if isinstance(r, dict)} if isinstance(existing, list) else set()
            records, prefixes = [], set()
            table = overrides.get("desktopWidgets", {})
            for widget, prefix in widgets:
                if not WIDGET_ID.fullmatch(widget.id):
                    raise DeriveError(f"widget {widget.id!r}: invalid roster id")
                if any(r["id"] == widget.id for r in records):
                    raise DeriveError(f"widget {widget.id!r}: derived twice")
                record = {"id": widget.id, "prefix": prefix + _camel(widget.id), "label": widget.label,
                          "icon": widget.icon, "kind": "face", "sizes": widget.sizes, **widget.extra}
                record.update(table.get(widget.id, {}))
                if record["prefix"] in prefixes:
                    raise DeriveError(f"widget {widget.id!r}: duplicate prefix {record['prefix']!r}")
                prefixes.add(record["prefix"])
                ordered = {key: record[key] for key in ROSTER_ORDER if key in record}
                ordered.update((key, value) for key, value in record.items() if key not in ordered)
                records.append(ordered)
                if widget.id not in known:
                    new.append(f"widget {widget.id}")
            for key in sorted(set(table) - {r["id"] for r in records}):
                result["warnings"].append(f"{OVERRIDES}: desktopWidgets.{key} matches no derived widget")
            if not records:
                raise DeriveError(f"{roster_file}: derivation produced no widgets")
            outputs[roster_file] = _roster_bytes(records)
            contributions["roster"] = {"file": roster_file, "widgets": [r["id"] for r in records]}
            result["roster"] = records

    def data_rows(output: str, folder: str, values: list, content) -> list[dict]:
        section = SECTIONS[output]
        if output in pending:
            return list(previous.get(section, []))
        before = {row.get("id") for row in previous.get(section, []) if isinstance(row, dict)}
        table, rows, seen = overrides.get(section, {}), [], set()
        for value in values:
            contribution = _contribution_id(item, value.stem, f"{output} {value.name!r}", seen)
            override = table.get(contribution, {})
            row = {"id": contribution, "name": override.get("name", value.name), "file": f"data/{folder}/{contribution}.json"}
            description = override.get("description", getattr(value, "description", ""))
            if description:
                row["description"] = description
            outputs[row["file"]] = _dump(content(value))
            rows.append(row)
            if contribution not in before:
                new.append(f"{section} {contribution}")
        for key in sorted(set(table) - seen):
            result["warnings"].append(f"{OVERRIDES}: {section}.{key} matches no derived {section}")
        return rows

    schemes: dict[str, SimpleNamespace] = {}
    for palette in palettes:  # a scheme's dark and light palettes share one stem and one file
        scheme = schemes.setdefault(palette.stem, SimpleNamespace(stem=palette.stem, name=palette.name, blocks={}))
        if palette.mode in scheme.blocks:
            raise DeriveError(f"colorscheme {palette.name!r}: duplicate derived {palette.mode} palette for {item}-{palette.stem!r}")
        scheme.blocks[palette.mode] = palette.colors
    contributions["colorscheme"] = data_rows("colorscheme", "colorschemes", list(schemes.values()),
                                             lambda s: {mode: s.blocks[mode] for mode in ("dark", "light") if mode in s.blocks})
    if "colorscheme" in pending:
        scheme_ids = {row.get("name"): row.get("id") for row in previous.get("colorscheme", []) if isinstance(row, dict)}
    else:
        scheme_ids = {name: f"{item}-{s.stem}" for s in schemes.values() for name in (s.name, slug(s.name), s.stem)}
    for preset in presets:
        if "colorscheme" in preset.system:
            name = preset.system["colorscheme"]
            if name not in scheme_ids and slug(name) not in scheme_ids:
                raise DeriveError(f"preset {preset.name!r}: system.colorscheme names {name!r}, which no colorscheme entry derives")
            preset.system["colorscheme"] = scheme_ids.get(name) or scheme_ids[slug(name)]
    contributions["preset"] = data_rows("preset", "presets", presets, lambda p: {
        "components": p.components, "settings": p.settings, **({"system": p.system} if p.system else {})})
    contributions["settings"] = data_rows("settings", "settings", settings, lambda s: s.descriptor)

    if "components" in pending:
        contributions["upstreamComponents"] = list(previous.get("upstreamComponents", []))
    else:
        before = {(row.get("kind"), row.get("folder")) for row in previous.get("upstreamComponents", []) if isinstance(row, dict)}
        rows, seen = [], set()
        for component in components:
            contribution = _contribution_id(item, slug(component.folder), f"component {component.path}", seen)
            entry = f"qml/components/{component.kind}/{contribution}/Main.qml"
            rows.append({"kind": component.kind, "id": contribution, "name": component.name,
                         "description": component.description, "folder": component.path,
                         "entry": entry if _item_path(item_dir, entry).is_file() else None})
            if (component.kind, component.path) not in before:
                new.append(f"component {component.kind} from {component.path}")
        contributions["upstreamComponents"] = rows

    result["colorschemes"] = contributions["colorscheme"]
    result["presets"] = contributions["preset"]
    result["settings"] = contributions["settings"]
    result["components"] = contributions["upstreamComponents"]
    result["new"] = new
    outputs[CONTRIBUTIONS] = _dump(contributions)

    keep = set(outputs) | {row.get("file") for s in ("colorscheme", "preset", "settings") for row in contributions[s]}
    stale = sorted({row.get("file") for s in ("colorscheme", "preset", "settings") for row in previous.get(s, [])
                    if isinstance(row, dict) and isinstance(row.get("file"), str)} - keep)
    derived_before = {row.get("file") for s in ("colorscheme", "preset", "settings") for row in previous.get(s, []) if isinstance(row, dict)}
    for relative, content in sorted(outputs.items()):
        path = _item_path(item_dir, relative)
        current = path.read_bytes() if path.is_file() else None
        if current == content:
            continue
        if current is not None and relative.startswith(DATA_FOLDERS) and relative not in derived_before:
            raise DeriveError(f"{relative}: exists and was not derived; refusing to overwrite it")
        result["changed"].append(relative)
        if write:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(content)
    for relative in stale:
        if not relative.startswith(DATA_FOLDERS):
            raise DeriveError(f"{CONTRIBUTIONS}: {relative!r} is not a derived data file")
        path = _item_path(item_dir, relative)
        if path.is_file():
            result["changed"].append(relative)
            if write:
                path.unlink()
    result["changed"].sort()
    return result
