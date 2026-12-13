"""Palette files to Ryoku colour schemes (the Noctalia dark/light format).

Two upstream formats are known: Serpantinum `themes/*.json` (Catppuccin role
names under `colors`) and Omarchy `themes/<name>/colors.toml`. The role maps
invert each port's own bridge (Python `ThemeBackend.qml`, Nomarchy `Color.qml`),
so a derived scheme looks like the upstream theme once Ryoku wears it.
"""
from __future__ import annotations

import json
from pathlib import Path
import tomllib

from .model import DeriveError, Extraction, Palette, color, slug

OUTPUT = "colorscheme"
ENTRY_KEYS: set[str] = set()

SERPANTINUM_ROLES = {
    "base", "mantle", "crust", "text", "subtext0", "subtext1", "surface0", "surface1", "surface2",
    "overlay0", "overlay1", "overlay2", "blue", "sapphire", "peach", "green", "red", "mauve", "pink",
    "yellow", "maroon", "teal",
}
SERPANTINUM_MAP = {
    "mPrimary": "mauve", "mOnPrimary": "crust", "mSecondary": "teal", "mOnSecondary": "crust",
    "mTertiary": "peach", "mOnTertiary": "crust", "mError": "red", "mOnError": "crust",
    "mSurface": "base", "mOnSurface": "text", "mSurfaceVariant": "surface0", "mOnSurfaceVariant": "subtext0",
    "mOutline": "overlay0", "mShadow": "crust",
}
OMARCHY_REQUIRED = {
    "mode", "accent", "background", "foreground", "red", "magenta", "cyan", "muted", "selection",
    "lighter_background", "darker_background",
}
OMARCHY_KEYS = OMARCHY_REQUIRED | {
    "dark_background", "dark_foreground", "light_foreground", "bright_foreground", "yellow", "orange",
    "green", "blue", "brown", "bright_red", "bright_yellow", "bright_green", "bright_cyan", "bright_blue",
    "bright_magenta", "active_border_color", "active_tab_background", "hyprland_active_border",
    "hyprland_inactive_border",
} | {
    # Omarchy's app-icon roles (docs/theming.md) and boot splash/login overrides (docs/boot-splash.md): a theme
    # may set them, but the shell does not wear them, so they map onto no Ryoku role.
    "icon_main", "icon_main_end", "icon_mark", "icon_paper", "icon_body", "icon_edge", "icon_ink", "icon_shadow",
    "icon_contrast", "icon_red", "icon_orange", "splash_background", "splash_foreground", "splash_accent",
    "splash_error",
}
OMARCHY_MAP = {
    "mPrimary": "accent", "mOnPrimary": "background", "mSecondary": "magenta", "mOnSecondary": "background",
    "mTertiary": "cyan", "mOnTertiary": "background", "mError": "red", "mOnError": "background",
    "mSurface": "background", "mOnSurface": "foreground", "mSurfaceVariant": "lighter_background",
    "mOnSurfaceVariant": "muted", "mOutline": "selection", "mShadow": "darker_background",
}


def _luminance(value: str) -> float:
    r, g, b = (int(value[i:i + 2], 16) / 255 for i in (1, 3, 5))
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def _serpantinum(path: Path, label: str, warnings: list[str]) -> Palette | None:
    raw = path.read_bytes()
    if not raw.strip():
        warnings.append(f"{label}: empty file; no colour scheme")
        return None
    try:
        value = json.loads(raw)
    except (UnicodeDecodeError, json.JSONDecodeError) as error:
        raise DeriveError(f"{label}: {error}") from error
    if not isinstance(value, dict) or set(value) - {"name", "colors", "isColorFocused", "isMatugen"}:
        raise DeriveError(f"{label}: unrecognised palette keys {sorted(value) if isinstance(value, dict) else value!r}")
    if not isinstance(value.get("name"), str) or not value["name"].strip():
        raise DeriveError(f"{label}: missing name")
    if value.get("isMatugen") is True and "colors" not in value:
        warnings.append(f"{label}: wallpaper-generated (isMatugen), not a fixed palette; no colour scheme")
        return None
    colors = value.get("colors")
    if not isinstance(colors, dict) or set(colors) != SERPANTINUM_ROLES:
        raise DeriveError(f"{label}: `colors` must hold exactly the Catppuccin roles")
    roles = {role: color(colors[role], f"{label}.colors.{role}") for role in SERPANTINUM_ROLES}
    mode = "light" if _luminance(roles["base"]) > 0.5 else "dark"
    return Palette(slug(value["name"]), value["name"], mode, {k: roles[v] for k, v in SERPANTINUM_MAP.items()})


def _omarchy(path: Path, label: str) -> Palette:
    try:
        value = tomllib.loads(path.read_text(encoding="utf-8"))
    except (UnicodeDecodeError, tomllib.TOMLDecodeError) as error:
        raise DeriveError(f"{label}: {error}") from error
    unknown, missing = sorted(set(value) - OMARCHY_KEYS), sorted(OMARCHY_REQUIRED - set(value))
    if unknown or missing:
        raise DeriveError(f"{label}: {'unrecognised key ' + repr(unknown[0]) if unknown else 'missing ' + repr(missing[0])}")
    if value["mode"] not in ("dark", "light"):
        raise DeriveError(f"{label}: mode must be dark or light")
    if any(not isinstance(item, str) for item in value.values()):
        raise DeriveError(f"{label}: expected string values")
    roles = {role: color(value[role], f"{label}.{role}") for role in OMARCHY_MAP.values()}
    name = path.parent.name
    return Palette(slug(name), name.replace("-", " ").replace("_", " ").title(), value["mode"],
                   {k: roles[v] for k, v in OMARCHY_MAP.items()})


def extract(source, entry: dict) -> Extraction:
    result = Extraction(palettes=[])
    for path in source.files(entry["from"], entry.get("local")):
        label = f"{entry['from']} ({path.parent.name}/{path.name})"
        if path.suffix == ".json":
            palette = _serpantinum(path, label, result.warnings)
        elif path.name.endswith(".toml"):
            palette = _omarchy(path, label)
        else:
            raise DeriveError(f"{label}: unrecognised palette format")
        if palette is not None:
            result.palettes.append(palette)
    return result
