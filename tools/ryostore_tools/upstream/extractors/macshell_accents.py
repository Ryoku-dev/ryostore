"""MacShell's accent colours to Ryoku colour schemes (the Noctalia format).

MacShell's look is Light or Dark plus one accent: `MacDock.qml` lists the
offered accents as `accentChoices` (`name`, `c`), and the System Settings palette
in the same file holds the light and dark tones as `readonly property color
<role>: dark ? "<dark>" : "<light>"` (`contentSolid` the window background, `card`
the raised surface, `text` the ink). Each accent becomes one scheme with a dark
and a light palette on those tones. The role map follows the port's bridge
(Gokko hands Ryoku's primary to MacShell as its accent): primary is the accent,
error MacShell's Red accent, and the ink on the accent is black or white,
whichever contrasts more.
"""
from __future__ import annotations

import re

from .model import DeriveError, Extraction, Palette, check_keys, color, literal, slug, text

OUTPUT = "colorscheme"
ENTRY_KEYS: set[str] = set()

TONES = {"mSurface": "contentSolid", "mSurfaceVariant": "card", "mOnSurface": "text"}
_TONE = re.compile(r'readonly\s+property\s+color\s+(\w+)\s*:\s*dark\s*\?\s*"(#[0-9A-Fa-f]{6})"\s*:\s*"(#[0-9A-Fa-f]{6})"')


def _luminance(value: str) -> float:
    def channel(c: float) -> float:
        return c / 12.92 if c <= 0.03928 else ((c + 0.055) / 1.055) ** 2.4
    r, g, b = (channel(int(value[i:i + 2], 16) / 255) for i in (1, 3, 5))
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def _ink(fill: str) -> str:
    lum = _luminance(fill)
    return "#000000" if (lum + 0.05) / 0.05 >= 1.05 / (lum + 0.05) else "#ffffff"


def extract(source, entry: dict) -> Extraction:
    origin = entry["from"]
    path = source.file(origin, entry.get("local"))
    choices = literal(path, "accentChoices", origin)
    if not isinstance(choices, list) or not choices:
        raise DeriveError(f"{origin}: `accentChoices` is not a non-empty array")
    tones: dict[str, tuple[str, str]] = {}
    for name, dark, light in _TONE.findall(path.read_text(encoding="utf-8")):
        tones.setdefault(name, (dark.lower(), light.lower()))
    missing = sorted(set(TONES.values()) - set(tones))
    if missing:
        raise DeriveError(f"{origin}: no `{missing[0]}: dark ? ... : ...` colour")
    accents = []
    for index, choice in enumerate(choices):
        where = f"{origin}.accentChoices[{index}]"
        check_keys(choice, {"name", "c"}, where, {"name", "c"})
        accents.append((text(choice["name"], f"{where}.name").strip(), color(choice["c"], f"{where}.c")))
    red = dict(accents).get("Red")
    if red is None:
        raise DeriveError(f"{origin}: `accentChoices` has no Red (the error colour)")
    result = Extraction(palettes=[])
    for name, accent in accents:
        for mode, index in (("dark", 0), ("light", 1)):
            colors = {role: tones[tone][index] for role, tone in TONES.items()}
            colors.update({"mPrimary": accent, "mOnPrimary": _ink(accent), "mError": red, "mOnError": _ink(red)})
            result.palettes.append(Palette(slug(name), name, mode, colors))
    return result
