"""Minflair's built-in themes to Ryoku colour schemes (the Noctalia format).

Minflair declares its fixed palettes as the `themes` literal in
`Core/Theme.qml`: a list of `{name, dark: {...}, light: {...}}` objects whose
variants hold `name`, `bg`, `fg`, `accent` and `accentComplementary`. Each
variant becomes its own scheme. The role map inverts the port's Theme adapter
(`bg` is surface, `fg` on-surface, `accent` primary, `accentComplementary`
tertiary), so a derived scheme looks like the upstream theme once Ryoku wears it.
"""
from __future__ import annotations

from .model import DeriveError, Extraction, Palette, check_keys, color, literal, slug, text

OUTPUT = "colorscheme"
ENTRY_KEYS: set[str] = set()

THEME_KEYS = {"name", "dark", "light"}
VARIANT_KEYS = {"name", "bg", "fg", "accent", "accentComplementary"}
ROLE_MAP = {"mSurface": "bg", "mOnSurface": "fg", "mPrimary": "accent", "mTertiary": "accentComplementary"}


def extract(source, entry: dict) -> Extraction:
    path = source.file(entry["from"], entry.get("local"))
    label = entry["from"]
    themes = literal(path, "themes", label)
    if not isinstance(themes, list) or not themes:
        raise DeriveError(f"{label}: `themes` must be a non-empty array")
    result = Extraction(palettes=[])
    for index, theme in enumerate(themes):
        where = f"{label}.themes[{index}]"
        check_keys(theme, THEME_KEYS, where, THEME_KEYS)
        text(theme["name"], f"{where}.name")
        for mode in ("dark", "light"):
            variant = check_keys(theme[mode], VARIANT_KEYS, f"{where}.{mode}", VARIANT_KEYS)
            name = text(variant["name"], f"{where}.{mode}.name").strip()
            if not name:
                raise DeriveError(f"{where}.{mode}.name: empty")
            colors = {role: color(variant[key], f"{where}.{mode}.{key}") for role, key in ROLE_MAP.items()}
            result.palettes.append(Palette(slug(name), name, mode, colors))
    return result
