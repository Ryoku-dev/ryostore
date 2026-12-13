"""Ambxst layout presets (one folder per preset) to Ryoku `preset` data.

`assets/presets/<Name>/` holds one JSON file per config domain (`bar.json`,
`dock.json`, ...) plus `info.json` (`author`, `authorUrl`). Each domain file is
flattened to dotted keys under its domain, the way 0xta's generated Config reads
them (`bar.position`), and written under the entry's shell.json `prefix`
(`oxta.bar.position`). `drop` names domains or dotted keys left out, each with a
reason; every other key is carried, so a new upstream key is never lost. A key
Ryoku protects (palette, light/dark, design) fails the run. The author becomes
the preset's description. Ids and component selections are derive's: see
`rename` and `components`.

`system` lists the parts of the preset's `system` block to derive, read the way
Ambxst applies them (`config/Config.qml` and the compositor writers):

- `windows` from `compositor.json`: gaps, rounding (`theme.roundness` while
  `syncRoundness` is on), border size (`theme.srBg.border[1]` while
  `syncBorderWidth` is on), the first colour of each border list (the active one
  is `theme.srBg.border[0]` while `syncBorderColor` is on), the shadow (its
  colour is `theme.shadowColor` while `syncShadowColor` is on; its opacity is
  `shadowOpacity`, which both compositor writers read whatever
  `syncShadowOpacity` says) and the blur;
- `fonts` from `theme.json` `font`, `fontSize`, `monoFont`, `monoFontSize`;
- `mode` from `theme.json`: light while `lightMode` is on (it wins over OLED, as
  upstream's `oledMode` binding does), else oled while `oledMode` is on, else
  dark;
- `colorscheme` from `wallpaper.json` `activeColorPreset`, the key Ambxst keeps
  its fixed colour scheme in; derive resolves the scheme name to the colour
  scheme contribution derived from `assets/colors/<Name>`.

Colours become Ryoku palette roles through `ROLES`; an Ambxst role with no Ryoku
counterpart fails the run. A part whose source a preset lacks is left out of
that preset. `drop` still governs which of these keys the settings carry too.

`fontFamilies` maps an upstream font family to the family the item ships under
`[[fonts]]` when the two names differ (Terminus TTF registers as "Terminus
(TTF)"); it rewrites `theme.font` and `theme.monoFont` in the settings and the
system fonts alike.
"""
from __future__ import annotations

from pathlib import Path
import re

from ...platform import protected_setting
from .model import DeriveError, Extraction, Preset, check_keys, load_json, slug, text
from .presets import SETTING, _flatten, _table

OUTPUT = "preset"
ENTRY_KEYS = {"prefix", "drop", "system", "fontFamilies"}
FONT_KEYS = ("theme.font", "theme.monoFont")
INFO = "info"
INFO_KEYS = {"author", "authorUrl"}
SYSTEM_PARTS = ("windows", "fonts", "mode", "colorscheme")
HEX = re.compile(r"#[0-9A-Fa-f]{6}")
# Ambxst's Material roles (modules/theme/Colors.qml) -> the Ryoku palette role a
# window colour names. Fixed, container and tonal variants fold onto their family;
# the high surface containers read as surfaceVariant.
ROLES = {
    **dict.fromkeys(("primary", "primaryContainer", "primaryFixed", "primaryFixedDim", "inversePrimary",
                     "surfaceTint", "sourceColor"), "primary"),
    **dict.fromkeys(("secondary", "secondaryContainer", "secondaryFixed", "secondaryFixedDim"), "secondary"),
    **dict.fromkeys(("tertiary", "tertiaryContainer", "tertiaryFixed", "tertiaryFixedDim"), "tertiary"),
    **dict.fromkeys(("error", "errorContainer"), "error"),
    **dict.fromkeys(("background", "surface", "surfaceBright", "surfaceDim", "surfaceContainerLowest",
                     "surfaceContainerLow", "surfaceContainer"), "surface"),
    **dict.fromkeys(("surfaceVariant", "surfaceContainerHigh", "surfaceContainerHighest"), "surfaceVariant"),
    **dict.fromkeys(("outline", "outlineVariant"), "outline"),
    **dict.fromkeys(("shadow", "scrim"), "shadow"),
}
# config/Config.qml defaults of the compositor sync toggles a preset may omit.
SYNC_DEFAULTS = {"syncRoundness": True, "syncBorderWidth": False, "syncBorderColor": False, "syncShadowColor": False}


def _matches(key: str, pattern: str) -> bool:
    return key == pattern or key.startswith(pattern + ".")


def _parts(entry: dict) -> tuple[str, ...]:
    parts = entry.get("system", [])
    if not isinstance(parts, list) or any(part not in SYSTEM_PARTS for part in parts) or len(set(parts)) != len(parts):
        raise DeriveError(f"derive.system: expected a list of distinct parts from {', '.join(SYSTEM_PARTS)}")
    return tuple(parts)


def _role(value: object, label: str) -> str:
    if isinstance(value, str) and HEX.fullmatch(value):
        return value.lower()
    if isinstance(value, str) and value in ROLES:
        return ROLES[value]
    raise DeriveError(f"{label}: {value!r} is neither #rrggbb nor an Ambxst role with a Ryoku palette role")


def _first(value: object, label: str, fallback: str) -> str:
    """An Ambxst colour list (a gradient); the compositor takes its first stop."""
    if not isinstance(value, list):
        raise DeriveError(f"{label}: expected a list of colours")
    return _role(value[0] if value else fallback, f"{label}[0]")


def _count(value: object, label: str) -> int:
    if not isinstance(value, int) or isinstance(value, bool) or value < 0:
        raise DeriveError(f"{label}: expected a whole number >= 0, found {value!r}")
    return value


def _flag(value: object, label: str) -> bool:
    if not isinstance(value, bool):
        raise DeriveError(f"{label}: expected true or false, found {value!r}")
    return value


def _windows(compositor: dict, theme: dict, label: str) -> dict:
    c, t = compositor, theme
    sync = {key: _flag(c.get(key, default), f"{label}/compositor.json.{key}") for key, default in SYNC_DEFAULTS.items()}
    border = t.get("srBg", {}).get("border") if isinstance(t.get("srBg"), dict) else None
    if border is not None and (not isinstance(border, list) or len(border) < 2):
        raise DeriveError(f"{label}/theme.json.srBg.border: expected [colour, width]")
    windows: dict = {}
    for key in ("gapsIn", "gapsOut"):
        if key in c:
            windows[key] = _count(c[key], f"{label}/compositor.json.{key}")
    if sync["syncRoundness"]:
        if "roundness" in t:
            windows["rounding"] = _count(t["roundness"], f"{label}/theme.json.roundness")
    elif "rounding" in c:
        windows["rounding"] = _count(c["rounding"], f"{label}/compositor.json.rounding")
    if sync["syncBorderWidth"]:
        if border is not None:
            windows["borderSize"] = _count(border[1], f"{label}/theme.json.srBg.border[1]")
    elif "borderSize" in c:
        windows["borderSize"] = _count(c["borderSize"], f"{label}/compositor.json.borderSize")
    if sync["syncBorderColor"]:
        if border is not None:
            windows["activeBorder"] = _role(border[0] or "primary", f"{label}/theme.json.srBg.border[0]")
    elif "activeBorderColor" in c:
        windows["activeBorder"] = _first(c["activeBorderColor"], f"{label}/compositor.json.activeBorderColor", "primary")
    if "inactiveBorderColor" in c:
        windows["inactiveBorder"] = _first(c["inactiveBorderColor"], f"{label}/compositor.json.inactiveBorderColor", "surface")
    shadow: dict = {}
    if "shadowEnabled" in c:
        shadow["enabled"] = _flag(c["shadowEnabled"], f"{label}/compositor.json.shadowEnabled")
    if "shadowRange" in c:
        shadow["range"] = _count(c["shadowRange"], f"{label}/compositor.json.shadowRange")
    if "shadowOpacity" in c:
        opacity = c["shadowOpacity"]
        if isinstance(opacity, bool) or not isinstance(opacity, (int, float)) or not 0 <= opacity <= 1:
            raise DeriveError(f"{label}/compositor.json.shadowOpacity: expected a number from 0 to 1, found {opacity!r}")
        shadow["opacity"] = opacity
    source, colour = (t, "theme") if sync["syncShadowColor"] else (c, "compositor")
    if "shadowColor" in source:
        shadow["color"] = _role(source["shadowColor"], f"{label}/{colour}.json.shadowColor")
    if shadow:
        windows["shadow"] = shadow
    blur = {}
    for key, name in (("blurEnabled", "enabled"), ("blurSize", "size"), ("blurPasses", "passes")):
        if key in c:
            where = f"{label}/compositor.json.{key}"
            blur[name] = _flag(c[key], where) if name == "enabled" else _count(c[key], where)
    if blur:
        windows["blur"] = blur
    return windows


def _system(parts: tuple[str, ...], domains: dict[str, dict], label: str, families: dict[str, str]) -> dict:
    theme = domains.get("theme", {})
    system: dict = {}
    if "windows" in parts and "compositor" in domains:
        windows = _windows(domains["compositor"], theme, label)
        if windows:
            system["windows"] = windows
    if "fonts" in parts:
        fonts = {}
        for key, name in (("font", "ui"), ("fontSize", "uiSize"), ("monoFont", "mono"), ("monoFontSize", "monoSize")):
            if key not in theme:
                continue
            value = theme[key]
            if name in ("ui", "mono"):
                if not isinstance(value, str) or not value.strip():
                    raise DeriveError(f"{label}/theme.json.{key}: expected a font family name, found {value!r}")
            elif isinstance(value, bool) or not isinstance(value, (int, float)) or value <= 0:
                raise DeriveError(f"{label}/theme.json.{key}: expected a size > 0, found {value!r}")
            fonts[name] = families.get(value, value) if name in ("ui", "mono") else value
        if fonts:
            system["fonts"] = fonts
    if "mode" in parts and ("lightMode" in theme or "oledMode" in theme):
        light = _flag(theme.get("lightMode", False), f"{label}/theme.json.lightMode")
        oled = _flag(theme.get("oledMode", False), f"{label}/theme.json.oledMode")
        system["mode"] = "light" if light else "oled" if oled else "dark"
    scheme = domains.get("wallpaper", {}).get("activeColorPreset")
    if "colorscheme" in parts and scheme:
        system["colorscheme"] = text(scheme, f"{label}/wallpaper.json.activeColorPreset")
    return system


def extract(source, entry: dict) -> Extraction:
    drop = _table(entry, "drop")
    families = _table(entry, "fontFamilies")
    renamed: set[str] = set()
    parts = _parts(entry)
    prefix = text(entry.get("prefix", ""), "derive.prefix")
    if prefix and not SETTING.fullmatch(prefix):
        raise DeriveError(f"derive.prefix: {prefix!r} is not a dotted shell.json key")
    folders: dict[str, dict[str, Path]] = {}
    for path in source.files(entry["from"], entry.get("local")):
        if path.suffix != ".json":
            raise DeriveError(f"{entry['from']} ({path.parent.name}/{path.name}): expected a JSON domain file")
        folders.setdefault(path.parent.name, {})[path.stem] = path
    result = Extraction(presets=[])
    used: set[str] = set()
    for name, files in sorted(folders.items()):
        if not name.strip():
            raise DeriveError(f"{entry['from']}: preset folder has no name")
        description = ""
        if INFO in files:
            label = f"{entry['from']} ({name}/{INFO}.json)"
            info = check_keys(load_json(files.pop(INFO), label), INFO_KEYS, label)
            if "author" in info:
                description = f"By {text(info['author'], f'{label}.author').strip()}."
        domains: dict[str, dict] = {}
        for domain, path in sorted(files.items()):
            label = f"{entry['from']} ({name}/{path.name})"
            if not SETTING.fullmatch(domain) or "." in domain:
                raise DeriveError(f"{label}: {domain!r} is not a config domain name")
            value = load_json(path, label)
            if not isinstance(value, dict):
                raise DeriveError(f"{label}: expected an object")
            domains[domain] = value
        settings: dict = {}
        for domain, value in domains.items():
            label = f"{entry['from']} ({name}/{domain}.json)"
            for key, item in _flatten(value, domain).items():
                dropped = [pattern for pattern in drop if _matches(key, pattern)]
                if dropped:
                    used.update(dropped)
                    continue
                if not SETTING.fullmatch(key):
                    raise DeriveError(f"{label}: key {key!r} is not a dotted setting name")
                full = f"{prefix}.{key}" if prefix else key
                if protected_setting(full):
                    raise DeriveError(f"{label}: key {full!r} is a setting presets may not write; drop it with a reason")
                if key in FONT_KEYS and item in families:
                    renamed.add(item)
                    item = families[item]
                settings[full] = item
        if not settings:
            raise DeriveError(f"{entry['from']} ({name}): the preset carries no settings")
        system = _system(parts, domains, f"{entry['from']} [{name}]", families)
        result.presets.append(Preset(slug(name), name, settings, description, system=system))
    for family in sorted(set(families) - renamed):
        result.warnings.append(f"derive.fontFamilies.{family}: matches no preset font")
    for pattern in sorted(set(drop) - used):
        result.warnings.append(f"derive.drop.{pattern}: matches no preset key")
    return result
