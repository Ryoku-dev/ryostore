"""Caelestia's colour schemes (caelestia-dots/cli `data/schemes/<name>/<flavour>/<mode>.txt`) to Ryoku colour schemes.

Each file is one Material 3 palette, a `<role> <RRGGBB>` line per role, for one
scheme name, flavour and mode (`dark` or `light`); the maker's library
(caelestia-dots/lib `src/scheme/data`) keeps them now, without the two roles Material
retired: surfaceVariant reads as surfaceContainerHighest and shadow as black. `caelestia scheme set -n
<name> -f <flavour> -m <mode>` wears it. A name and flavour become one Ryoku
scheme whose dark and light blocks are that flavour's two files. The flavour is
left out of the id when it is the scheme's base one (`default`, `medium`,
`main`) or its only one, so `gruvbox/medium` is `gruvbox` and `gruvbox/hard` is
`gruvbox-hard`. Roles map the way Caelestia's own shell reads them
(`m3primary`, `m3surface`, ...). A malformed line, a mode other than dark or
light, or a file missing a role Ryoku needs fails the run.
"""
from __future__ import annotations

import re

from .model import DeriveError, Extraction, Palette, slug

OUTPUT = "colorscheme"
ENTRY_KEYS: set[str] = set()

LINE = re.compile(r"([A-Za-z][A-Za-z0-9_]*) ([0-9A-Fa-f]{6})")
BASE_FLAVOURS = {"default", "medium", "main"}
MODES = {"dark", "light"}
RETIRED = {"surfaceVariant": "surfaceContainerHighest"}
ROLE_MAP = {
    "mPrimary": "primary", "mOnPrimary": "onPrimary", "mSecondary": "secondary", "mOnSecondary": "onSecondary",
    "mTertiary": "tertiary", "mOnTertiary": "onTertiary", "mError": "error", "mOnError": "onError",
    "mSurface": "surface", "mOnSurface": "onSurface", "mSurfaceVariant": "surfaceVariant",
    "mOnSurfaceVariant": "onSurfaceVariant", "mOutline": "outline", "mShadow": "shadow",
}


def _roles(path, label: str) -> dict[str, str]:
    try:
        content = path.read_text(encoding="utf-8")
    except (OSError, UnicodeDecodeError) as error:
        raise DeriveError(f"{label}: {error}") from error
    roles: dict[str, str] = {}
    for number, line in enumerate(content.splitlines(), 1):
        if not line.strip():
            continue
        found = LINE.fullmatch(line.strip())
        if not found:
            raise DeriveError(f"{label}:{number}: expected `<role> <RRGGBB>`, found {line!r}")
        if found.group(1) in roles:
            raise DeriveError(f"{label}:{number}: duplicate role {found.group(1)!r}")
        roles[found.group(1)] = "#" + found.group(2).lower()
    for role, stand_in in RETIRED.items():
        if stand_in in roles:
            roles.setdefault(role, roles[stand_in])
    roles.setdefault("shadow", "#000000")
    missing = sorted(set(ROLE_MAP.values()) - set(roles))
    if missing:
        raise DeriveError(f"{label}: missing role {missing[0]!r}")
    return roles


def extract(source, entry: dict) -> Extraction:
    files = source.files(entry["from"], entry.get("local"))
    flavours: dict[str, set[str]] = {}
    for path in files:
        flavours.setdefault(path.parent.parent.name, set()).add(path.parent.name)
    result = Extraction(palettes=[])
    for path in files:
        label = f"{entry['from']} ({path.parent.parent.name}/{path.parent.name}/{path.name})"
        name, flavour, mode = path.parent.parent.name, path.parent.name, path.stem
        if path.suffix != ".txt" or mode not in MODES:
            raise DeriveError(f"{label}: expected dark.txt or light.txt")
        roles = _roles(path, label)
        base = flavour in BASE_FLAVOURS or len(flavours[name]) == 1
        stem = slug(name if base else f"{name}-{flavour}")
        title = name.capitalize() if base else f"{name.capitalize()} {flavour.capitalize()}"
        result.palettes.append(Palette(stem, title, mode, {key: roles[role] for key, role in ROLE_MAP.items()}))
    return result
