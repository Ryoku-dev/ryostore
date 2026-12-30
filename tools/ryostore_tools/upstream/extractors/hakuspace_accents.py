"""HakuSpace's accent presets to Ryoku colour schemes (the Noctalia format).

HakuSpace is monochrome plus one accent. `config/UiCatalog.js` lists the
offered accents as `var accentPresets = [...]` (`label`, `hex`; the
`isPicker` row is the free colour picker and is skipped), or since 7a0659f as
two `["label", "hex"]` lists in `accentPresetsForMode`, one per mode; both
become schemes. The entry's `retired` list (`label`, `hex`) keeps the schemes
upstream dropped, so a person who applied one still has it. `config/Design.qml`
holds the fixed light and dark surface, ink and status tokens.

Upstream's `accent_palette.py` turns a seed into a dark-mode and a light-mode
accent: same hue and saturation, lightness moved just far enough for WCAG
contrast 4.5 on the dark soft surface and 7 on the light one. That
derivation is reproduced here (the script is not part of the item), reading
both surfaces from Design.qml. Each preset becomes one scheme with a dark and a
light palette. The role map inverts the port's Theme adapter: primary is the
accent (secondary and tertiary too: there is one accent), surface the default
surface, surface variant the soft surface, on-surface the overlay ink, on-
surface variant the description text, error the danger colour.
"""
from __future__ import annotations

import colorsys
import re

from .jsliteral import LiteralError, read_palette_ternary, read_var
from .model import DeriveError, Extraction, Palette, check_keys, color, slug, text

OUTPUT = "colorscheme"
ENTRY_KEYS = {"design", "retired"}

PRESET_KEYS = {"isPicker", "label", "secondary", "icon", "hex"}
TOKENS = (
    "surfaceDefault", "surfaceSoft", "surfaceInk", "onAccent", "overlayInk", "hoverSoft", "danger",
)
CONTRAST = {"dark": ("surfaceSoftDark", 1, 4.5), "light": ("surfaceSoftLight", 0, 7)}
_COLOR_PROPERTY = re.compile(r'(?m)^[ \t]*readonly[ \t]+property[ \t]+color[ \t]+([A-Za-z0-9_]+)[ \t]*:[ \t]*"([^"]*)"')


def _design(path, label: str) -> dict[str, str]:
    try:
        source = path.read_text(encoding="utf-8")
    except (OSError, UnicodeDecodeError) as error:
        raise DeriveError(f"{label}: {error}") from error
    found: dict[str, str] = {}
    for match in _COLOR_PROPERTY.finditer(source):
        if match.group(1) in found:
            raise DeriveError(f"{label}: duplicate colour {match.group(1)!r}")
        found[match.group(1)] = match.group(2)
    tokens = {}
    for token in TOKENS:
        for mode in ("Dark", "Light"):
            name = token + mode
            if name not in found:
                raise DeriveError(f"{label}: missing colour {name!r}")
            tokens[name] = color(found[name], f"{label}.{name}")
    if "fgDescriptionLight" not in found:
        raise DeriveError(f"{label}: missing colour 'fgDescriptionLight'")
    tokens["fgDescriptionLight"] = color(found["fgDescriptionLight"], f"{label}.fgDescriptionLight")
    for name, value in tokens.items():
        if len(value) != 7:
            raise DeriveError(f"{label}.{name}: expected an opaque #rrggbb, found {value!r}")
    return tokens


def _channels(value: str) -> tuple[float, float, float]:
    return tuple(int(value[index:index + 2], 16) / 255 for index in (1, 3, 5))


def _luminance(value: str) -> float:
    linear = [c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in _channels(value)]
    return sum(c * weight for c, weight in zip(linear, (0.2126, 0.7152, 0.0722)))


def _contrast(first: str, second: str) -> float:
    bright, dark = sorted((_luminance(first), _luminance(second)), reverse=True)
    return (bright + 0.05) / (dark + 0.05)


def accent_variant(seed: str, surface: str, endpoint: int, minimum: float) -> str:
    """Upstream accent_palette.py `variant`: the closest lightness that passes."""
    if _contrast(seed, surface) >= minimum:
        return seed
    hue, lightness, saturation = colorsys.rgb_to_hls(*_channels(seed))
    failing, passing = lightness, endpoint
    result = "#ffffff" if endpoint else "#000000"
    for _ in range(24):
        candidate = (failing + passing) / 2
        value = "#%02x%02x%02x" % tuple(round(c * 255) for c in colorsys.hls_to_rgb(hue, candidate, saturation))
        if _contrast(value, surface) >= minimum:
            passing, result = candidate, value
        else:
            failing = candidate
    return result


def _grey_at_lightness(value: str) -> str:
    """Qt.hsla(0, 0, c.hslLightness, 1): the adapter's dark description text."""
    channels = _channels(value)
    level = round((max(channels) + min(channels)) / 2 * 255)
    return "#%02x%02x%02x" % (level, level, level)


def extract(source, entry: dict) -> Extraction:
    label = entry["from"]
    design_from = text(entry.get("design"), "design")
    try:
        catalog = source.file(entry["from"], entry.get("local")).read_text(encoding="utf-8")
        lists = read_palette_ternary(catalog, "accentPresetsForMode")
        if lists is None:
            presets = read_var(catalog, "accentPresets")
        else:
            presets = [{"isPicker": False, "label": label_, "hex": "#" + str(value)}
                       for light in (1, 0) for label_, value in lists[light]]
        for row in entry.get("retired") or []:
            presets.append({"isPicker": False, **row})
    except (OSError, UnicodeDecodeError, LiteralError, TypeError, ValueError) as error:
        raise DeriveError(f"{label}: {error}") from error
    if not isinstance(presets, list) or not presets:
        raise DeriveError(f"{label}: `accentPresets` must be a non-empty array")
    tokens = _design(source.file(design_from), design_from)
    result = Extraction(palettes=[])
    for index, preset in enumerate(presets):
        where = f"{label}.accentPresets[{index}]"
        check_keys(preset, PRESET_KEYS, where, {"isPicker", "label", "hex"})
        if preset["isPicker"] is True:
            continue
        if preset["isPicker"] is not False:
            raise DeriveError(f"{where}.isPicker: expected a boolean")
        name = text(preset["label"], f"{where}.label").strip()
        if not name:
            raise DeriveError(f"{where}.label: empty")
        seed = color(preset["hex"], f"{where}.hex")
        if len(seed) != 7:
            raise DeriveError(f"{where}.hex: expected #rrggbb, found {preset['hex']!r}")
        for mode, (surface, endpoint, minimum) in CONTRAST.items():
            suffix = mode.capitalize()
            accent = accent_variant(seed, tokens[surface], endpoint, minimum)
            description = tokens["fgDescriptionLight"] if mode == "light" else _grey_at_lightness(accent)
            colors = {
                "mPrimary": accent, "mOnPrimary": tokens["onAccent" + suffix],
                "mSecondary": accent, "mOnSecondary": tokens["onAccent" + suffix],
                "mTertiary": accent, "mOnTertiary": tokens["onAccent" + suffix],
                "mError": tokens["danger" + suffix], "mOnError": tokens["surfaceInk" + suffix],
                "mSurface": tokens["surfaceDefault" + suffix], "mOnSurface": tokens["overlayInk" + suffix],
                "mSurfaceVariant": tokens["surfaceSoft" + suffix], "mOnSurfaceVariant": description,
                "mOutline": tokens["hoverSoft" + suffix], "mShadow": tokens["surfaceInkDark"],
            }
            result.palettes.append(Palette(slug(name), f"HakuSpace {name}", mode, colors))
    if not result.palettes:
        raise DeriveError(f"{label}: `accentPresets` holds no fixed accent")
    return result
