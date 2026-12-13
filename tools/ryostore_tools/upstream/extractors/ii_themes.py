"""ii's built-in themes (`defaults/themes/*.json`) to Ryoku colour schemes.

Each file is one Material 3 palette in matugen's snake_case role names
(`primary`, `on_primary`, `surface_container_high`, ...), one mode per file:
`angel.json` and `angel_light.json` are two themes. The role map matches ii's
own Appearance.m3colors, so a derived scheme looks like the upstream theme once
Ryoku wears it. A file missing a role Ryoku needs, or carrying a role this
extractor does not know, fails, so an upstream format change is never lost.
"""
from __future__ import annotations

import hashlib
import json
from pathlib import Path

from .model import DeriveError, Extraction, Palette, color, slug

OUTPUT = "colorscheme"
ENTRY_KEYS: set[str] = set()

# Every role ii's theme files carry (dev 3086c28f4); `success*` is optional upstream.
KNOWN = {
    "background", "surface", "surface_dim", "surface_bright", "surface_container_lowest",
    "surface_container_low", "surface_container", "surface_container_high", "surface_container_highest",
    "surface_variant", "surface_tint", "on_background", "on_surface", "on_surface_variant",
    "primary", "primary_container", "primary_fixed", "primary_fixed_dim", "on_primary",
    "on_primary_container", "on_primary_fixed", "on_primary_fixed_variant",
    "secondary", "secondary_container", "secondary_fixed", "secondary_fixed_dim", "on_secondary",
    "on_secondary_container", "on_secondary_fixed", "on_secondary_fixed_variant",
    "tertiary", "tertiary_container", "tertiary_fixed", "tertiary_fixed_dim", "on_tertiary",
    "on_tertiary_container", "on_tertiary_fixed", "on_tertiary_fixed_variant",
    "error", "error_container", "on_error", "on_error_container",
    "outline", "outline_variant", "shadow", "scrim", "inverse_surface", "inverse_on_surface", "inverse_primary",
    "success", "on_success", "success_container", "on_success_container",
}
ROLE_MAP = {
    "mPrimary": "primary", "mOnPrimary": "on_primary", "mSecondary": "secondary", "mOnSecondary": "on_secondary",
    "mTertiary": "tertiary", "mOnTertiary": "on_tertiary", "mError": "error", "mOnError": "on_error",
    "mSurface": "surface", "mOnSurface": "on_surface", "mSurfaceVariant": "surface_variant",
    "mOnSurfaceVariant": "on_surface_variant", "mOutline": "outline", "mShadow": "shadow",
}
# `ii-p3drovfx-` plus the stem must fit a contribution id (31 characters).
MAX_STEM = 19


def _luminance(value: str) -> float:
    r, g, b = (int(value[i:i + 2], 16) / 255 for i in (1, 3, 5))
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def stem_for(name: str) -> str:
    """A stable id stem: the file name, shortened with a digest when it is too long."""
    value = slug(name)
    if len(value) <= MAX_STEM:
        return value
    digest = hashlib.sha256(value.encode()).hexdigest()[:4]
    return value[:MAX_STEM - 5].rstrip("-") + "-" + digest


def title(name: str) -> str:
    return " ".join(part.capitalize() for part in name.replace("-", "_").split("_") if part)


def palette(path: Path, label: str) -> Palette:
    try:
        value = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, UnicodeDecodeError, json.JSONDecodeError) as error:
        raise DeriveError(f"{label}: {error}") from error
    if not isinstance(value, dict):
        raise DeriveError(f"{label}: expected an object of roles")
    unknown = sorted(set(value) - KNOWN)
    if unknown:
        raise DeriveError(f"{label}: unrecognised role {unknown[0]!r}")
    missing = sorted(set(ROLE_MAP.values()) - set(value))
    if missing:
        raise DeriveError(f"{label}: missing role {missing[0]!r}")
    roles = {key: color(value[key], f"{label}.{key}") for key in value}
    mode = "light" if _luminance(roles.get("background", roles["surface"])) > 0.5 else "dark"
    return Palette(stem_for(path.stem), title(path.stem), mode, {k: roles[v] for k, v in ROLE_MAP.items()})


def extract(source, entry: dict) -> Extraction:
    result = Extraction(palettes=[])
    stems = set()
    for path in source.files(entry["from"], entry.get("local")):
        found = palette(path, f"{entry['from']} ({path.name})")
        if found.stem in stems:
            raise DeriveError(f"{entry['from']} ({path.name}): id stem {found.stem!r} is taken by another theme")
        stems.add(found.stem)
        result.palettes.append(found)
    return result
