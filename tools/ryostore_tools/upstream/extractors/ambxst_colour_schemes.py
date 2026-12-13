"""Ambxst colour schemes to Ryoku colour schemes (the Noctalia format).

Ambxst ships each fixed scheme as `assets/colors/<Name>/{dark,light}.json`: a
flat object of Material roles where `over*` is Material's "on" colour, plus
`red…white` families. Each mode file becomes one palette; derive merges a
scheme's dark and light palettes into one colour scheme. The role map inverts
0xta's Colors adapter (Ryoku primary is Ambxst `primary`, on-primary is
`overPrimary`, and so on), so a derived scheme looks like the upstream one once
Ryoku wears it. The plain 8-colour terminal files beside them are not read.
"""
from __future__ import annotations

from .model import DeriveError, Extraction, Palette, color, load_json, slug

OUTPUT = "colorscheme"
ENTRY_KEYS: set[str] = set()

ROLE_MAP = {
    "mPrimary": "primary", "mOnPrimary": "overPrimary",
    "mSecondary": "secondary", "mOnSecondary": "overSecondary",
    "mTertiary": "tertiary", "mOnTertiary": "overTertiary",
    "mError": "error", "mOnError": "overError",
    "mSurface": "surface", "mOnSurface": "overSurface",
    "mSurfaceVariant": "surfaceVariant", "mOnSurfaceVariant": "overSurfaceVariant",
    "mOutline": "outline", "mShadow": "shadow",
}


def extract(source, entry: dict) -> Extraction:
    result = Extraction(palettes=[])
    for path in source.files(entry["from"], entry.get("local")):
        scheme = path.parent.name
        label = f"{entry['from']} ({scheme}/{path.name})"
        if path.suffix != ".json" or path.stem not in ("dark", "light"):
            raise DeriveError(f"{label}: expected dark.json or light.json")
        if not scheme.strip():
            raise DeriveError(f"{label}: scheme folder has no name")
        value = load_json(path, label)
        if not isinstance(value, dict) or not value:
            raise DeriveError(f"{label}: expected an object of colour roles")
        missing = sorted(set(ROLE_MAP.values()) - set(value))
        if missing:
            raise DeriveError(f"{label}: missing role {missing[0]!r}")
        # Every role must be a colour, so a format change upstream fails loudly.
        roles = {key: color(item, f"{label}.{key}") for key, item in value.items()}
        result.palettes.append(Palette(slug(scheme), scheme, path.stem, {k: roles[v] for k, v in ROLE_MAP.items()}))
    return result
