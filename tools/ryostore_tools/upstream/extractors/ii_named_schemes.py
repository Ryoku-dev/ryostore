"""end-4 / end4-pC named colour schemes (`scripts/colors/schemes/*.json`) to Ryoku colour schemes.

Each file holds a `name`, the default `primary`/`secondary`/`tertiary` accent
names and one `dark` and one `light` block of surface roles, named `accents`
and 16 terminal colours. The roles follow upstream's own `named_scheme.py`
(`build_roles`): the default accents fill the primary, secondary and tertiary
roles, `on_accent` is the ink on all of them and on `error`, and the surface
variant is `surface_container_high`. A scheme gives two Ryoku schemes, its dark
block under the file's own name and its light block with `-light` appended.
Files whose name starts with `_` (the template) are skipped, as upstream does.
"""
from __future__ import annotations

from .model import DeriveError, Extraction, Palette, color, load_json, slug, text

OUTPUT = "colorscheme"
ENTRY_KEYS: set[str] = set()

SLOTS = ("primary", "secondary", "tertiary")
SURFACE_KEYS = {
    "surface_dim", "surface", "surface_bright", "surface_container_lowest", "surface_container_low",
    "surface_container", "surface_container_high", "surface_container_highest",
    "on_surface", "on_surface_variant", "outline", "outline_variant", "error", "on_accent",
}
BLOCK_KEYS = SURFACE_KEYS | {"accents", "term"}
TOP_KEYS = {"name", "defaults", "dark", "light", "_help"}
ROLE_MAP = {
    "mOnPrimary": "on_accent", "mOnSecondary": "on_accent", "mOnTertiary": "on_accent",
    "mError": "error", "mOnError": "on_accent", "mSurface": "surface", "mOnSurface": "on_surface",
    "mSurfaceVariant": "surface_container_high", "mOnSurfaceVariant": "on_surface_variant", "mOutline": "outline",
}


def _block(value: object, defaults: dict, label: str) -> dict[str, str]:
    if not isinstance(value, dict):
        raise DeriveError(f"{label}: expected an object")
    unknown, missing = sorted(set(value) - BLOCK_KEYS), sorted(BLOCK_KEYS - set(value))
    if unknown or missing:
        raise DeriveError(f"{label}: {'unrecognised key ' + repr(unknown[0]) if unknown else 'missing ' + repr(missing[0])}")
    roles = {key: color(value[key], f"{label}.{key}") for key in SURFACE_KEYS}
    accents = value["accents"]
    if not isinstance(accents, dict) or not accents:
        raise DeriveError(f"{label}.accents: expected a non-empty object")
    term = value["term"]
    if not isinstance(term, list) or len(term) != 16:
        raise DeriveError(f"{label}.term: expected 16 colours")
    for index, entry in enumerate(term):
        color(entry, f"{label}.term[{index}]")
    out = {"mPrimary": "", "mSecondary": "", "mTertiary": ""}
    for slot in SLOTS:
        name = defaults[slot]
        if name not in accents:
            raise DeriveError(f"{label}: default {slot} accent {name!r} is not in accents")
        out["m" + slot.capitalize()] = color(accents[name], f"{label}.accents.{name}")
    out.update({key: roles[role] for key, role in ROLE_MAP.items()})
    out["mShadow"] = "#000000"
    return out


def extract(source, entry: dict) -> Extraction:
    result = Extraction(palettes=[])
    for path in source.files(entry["from"], entry.get("local")):
        if path.stem.startswith("_"):
            continue
        label = f"{entry['from']} ({path.name})"
        value = load_json(path, label)
        if not isinstance(value, dict):
            raise DeriveError(f"{label}: expected an object")
        unknown = sorted(set(value) - TOP_KEYS)
        if unknown:
            raise DeriveError(f"{label}: unrecognised key {unknown[0]!r}")
        name = text(value.get("name"), f"{label}.name").strip()
        if not name:
            raise DeriveError(f"{label}: missing name")
        defaults = value.get("defaults")
        if not isinstance(defaults, dict) or set(defaults) != set(SLOTS) or not all(isinstance(defaults[s], str) for s in SLOTS):
            raise DeriveError(f"{label}.defaults: expected primary, secondary and tertiary accent names")
        stem = slug(path.stem)
        result.palettes.append(Palette(stem, name, "dark", _block(value.get("dark"), defaults, f"{label}.dark")))
        result.palettes.append(Palette(f"{stem}-light", f"{name} Light", "light", _block(value.get("light"), defaults, f"{label}.light")))
    return result
