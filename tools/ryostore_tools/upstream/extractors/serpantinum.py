"""Serpantinum `WidgetRegistry.qml`: the `types` object, one widget per key and
one roster size per variant whose face file exists. Since upstream took plugins,
`types` merges them into the `builtinTypes` literal, which is what it ships."""
from __future__ import annotations

import re

from .jsliteral import I18nRef
from .model import DEFAULT_ICON, DeriveError, Extraction, Widget, check_keys, join, literal, load_json, parent, text

OUTPUT = "roster"
ENTRY_KEYS = {"translations"}
# `category` and `picker` group widgets in Serpantinum's own picker; `props` and
# `circleMask` configure a variant's face, the `default*` keys its first size. None
# of them changes the roster sizes.
TYPE_KEYS = {"name", "icon", "category", "picker", "defaultWidth", "defaultHeight", "defaultVariant", "variants", "additionalSettings", "requiresFilePicker", "defaultWidthRatio", "defaultHeightRatio"}
VARIANT_KEYS = {"file", "icon", "label", "props", "circleMask", "defaultWidth", "defaultHeight"}


def _translate(value: object, strings: dict | None, label: str) -> str:
    if isinstance(value, str):
        return value
    if not isinstance(value, I18nRef):
        raise DeriveError(f"{label}: expected a string or I18n.t(...), found {value!r}")
    found: object = strings
    for part in value.key.split("."):
        found = found.get(part) if isinstance(found, dict) else None
    if isinstance(found, str):
        return found
    if value.default is not None:
        return value.default
    raise DeriveError(f"{label}: I18n key {value.key!r} has no default and no translation")


def extract(source, entry: dict) -> Extraction:
    origin = entry["from"]
    path = source.file(origin, entry.get("local"))
    strings = None
    if "translations" in entry:
        strings = load_json(source.file(text(entry["translations"], "derive.translations")), entry["translations"])
        if not isinstance(strings, dict):
            raise DeriveError(f"{entry['translations']}: expected an object")
    declared = re.search(r"(?m)^[ \t]*(?:readonly[ \t]+)?property[ \t]+var[ \t]+builtinTypes[ \t]*:", path.read_text(encoding="utf-8"))
    types = literal(path, "builtinTypes" if declared else "types", origin)
    if not isinstance(types, dict) or not types:
        raise DeriveError(f"{origin}: `types` is not a non-empty object")
    result = Extraction(widgets=[])
    base = parent(origin)
    referenced: set[str] = set()
    for widget_id, spec in types.items():
        label = f"{origin}: types.{widget_id}"
        check_keys(spec, TYPE_KEYS, label, {"name", "variants"})
        name = _translate(spec["name"], strings, f"{label}.name")
        variants = spec["variants"]
        if not isinstance(variants, dict) or not variants:
            raise DeriveError(f"{label}.variants: expected a non-empty object literal")
        sizes, first = [], ""
        for variant, face in variants.items():
            check_keys(face, VARIANT_KEYS, f"{label}.variants.{variant}", {"file"})
            relative = text(face["file"], f"{label}.variants.{variant}.file")
            parts = relative.split("/")
            if len(parts) > 2 and parts[0] == "faces":
                referenced.add(parts[1])
            if (path.parent / relative).is_file():
                sizes.append(variant)
                first = first or relative
            else:
                result.warnings.append(f"{label}: variant {variant!r} face {relative} is missing; size left out")
        if not sizes:
            result.warnings.append(f"{label}: no face file exists; widget left out")
            continue
        result.widgets.append(Widget(widget_id, name, DEFAULT_ICON, sizes, join(base, first)))
    faces = path.parent / "faces"
    if faces.is_dir():
        for folder in sorted(p.name for p in faces.iterdir() if p.is_dir()):
            if folder not in referenced:
                result.warnings.append(f"{join(base, 'faces/' + folder)}: face folder has no registry entry")
    return result
