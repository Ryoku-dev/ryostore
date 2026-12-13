"""iNiR theme presets (`modules/common/ThemePresets.qml`) to Ryoku colour schemes.

`presets` lists the themes. A theme's `colors` names another `property var`
that holds its Material 3 roles (`m3primary`, `m3surface`, ...) and
`darkmode`. Shima's bridge (`modules/common/Appearance.qml`) feeds each m3 role
from the Ryoku role of the same name, so the inverse is that same mapping. The
wallpaper theme (`colors: null`) and the user's own palette (`"custom"`) are not
fixed palettes and give no scheme.
"""
from __future__ import annotations

import re

from .jsliteral import Expr, LiteralError, read_property
from .model import DeriveError, Extraction, Palette, color, slug, text

OUTPUT = "colorscheme"
ENTRY_KEYS: set[str] = set()

PRESET_KEYS = {"id", "name", "description", "icon", "colors", "tags", "meta"}
IDENTIFIER = re.compile(r"[A-Za-z_][A-Za-z0-9_]*")
ROLES = {
    "mPrimary": "m3primary", "mOnPrimary": "m3onPrimary", "mSecondary": "m3secondary", "mOnSecondary": "m3onSecondary",
    "mTertiary": "m3tertiary", "mOnTertiary": "m3onTertiary", "mError": "m3error", "mOnError": "m3onError",
    "mSurface": "m3surface", "mOnSurface": "m3onSurface", "mSurfaceVariant": "m3surfaceVariant",
    "mOnSurfaceVariant": "m3onSurfaceVariant", "mOutline": "m3outline", "mShadow": "m3shadow",
}


def _hex6(value: object, label: str) -> str:
    """A scheme colour is #rrggbb; an opaque #rrggbbff drops its alpha, any other alpha fails."""
    value = color(value, label)
    if len(value) == 9:
        if value[7:] != "ff":
            raise DeriveError(f"{label}: translucent colour {value!r} cannot be a scheme role")
        value = value[:7]
    return value


def _read(content: str, name: str, label: str) -> object:
    try:
        return read_property(content, name)
    except LiteralError as error:
        raise DeriveError(f"{label}: {error}") from error


def extract(source, entry: dict) -> Extraction:
    origin = entry["from"]
    path = source.file(origin, entry.get("local"))
    try:
        content = path.read_text(encoding="utf-8")
    except (OSError, UnicodeDecodeError) as error:
        raise DeriveError(f"{origin}: {error}") from error
    presets = _read(content, "presets", origin)
    if not isinstance(presets, list):
        raise DeriveError(f"{origin}: `presets` must be an array")
    result = Extraction(palettes=[])
    for index, preset in enumerate(presets):
        where = f"{origin}: presets[{index}]"
        if not isinstance(preset, dict):
            raise DeriveError(f"{where}: expected an object")
        unknown = sorted(set(preset) - PRESET_KEYS)
        if unknown:
            raise DeriveError(f"{where}: unrecognised key {unknown[0]!r}")
        ident = text(preset.get("id"), f"{where}.id")
        name = text(preset.get("name"), f"{where}.name")
        colors = preset.get("colors")
        if colors is None:
            result.warnings.append(f"{where} ({ident}): wallpaper-generated, not a fixed palette; no colour scheme")
            continue
        if colors == "custom":
            result.warnings.append(f"{where} ({ident}): the user's own palette, not a fixed one; no colour scheme")
            continue
        if not isinstance(colors, Expr) or not IDENTIFIER.fullmatch(colors.text):
            raise DeriveError(f"{where}.colors: expected the name of a palette property, found {colors!r}")
        palette = f"{origin}: {colors.text}"
        roles = _read(content, colors.text, palette)
        if not isinstance(roles, dict):
            raise DeriveError(f"{palette}: expected an object")
        dark = roles.get("darkmode")
        if not isinstance(dark, bool):
            raise DeriveError(f"{palette}.darkmode: expected true or false, found {dark!r}")
        mapped = {role: _hex6(roles.get(m3), f"{palette}.{m3}") for role, m3 in ROLES.items()}
        result.palettes.append(Palette(slug(ident), name, "dark" if dark else "light", mapped))
    return result
