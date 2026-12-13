"""Shape checks for the data kinds an item provides: `preset`, `colorscheme` and
`settings`. Each check returns `field: message` problems for one parsed JSON file."""
from __future__ import annotations

import math
import re
from typing import Any

from .platform import DATA_KINDS, KIND_FAMILIES, protected_setting


SETTING_KEY = re.compile(r"^[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z][A-Za-z0-9_]*)*$")
HEX = re.compile(r"^#[0-9A-Fa-f]{6}$")
# The Noctalia block RyoStore installs into the colour-scheme library; Ryoku needs
# the core three and derives the rest.
NOCTALIA_ROLES = frozenset({
    "mPrimary", "mOnPrimary", "mSecondary", "mOnSecondary", "mTertiary", "mOnTertiary",
    "mError", "mOnError", "mSurface", "mOnSurface", "mSurfaceVariant", "mOnSurfaceVariant",
    "mOutline", "mShadow",
})
NOCTALIA_CORE = ("mPrimary", "mSurface", "mOnSurface")
CONTROLS = frozenset({"toggle", "segmented", "slider", "stepper", "picker", "text", "path", "chord"})
PROTECTED = "palette, light/dark and design belong to Settings; select components under \"components\""
# A preset's `system` block: what applying it changes outside the subshell. Window
# colours are Ryoku palette roles (resolved from the live palette) or #rrggbb.
WINDOW_ROLES = frozenset({"primary", "secondary", "tertiary", "surface", "surfaceVariant", "outline", "shadow", "error"})
SYSTEM_MODES = ("dark", "light", "oled")
SYSTEM_WALLPAPERS = "data/wallpapers"


def _string(value: Any) -> bool:
    return isinstance(value, str) and bool(value.strip())


def _number(value: Any) -> bool:
    return type(value) is int or (isinstance(value, float) and math.isfinite(value))


def _count(value: Any) -> bool:
    return isinstance(value, int) and not isinstance(value, bool) and value >= 0


def _window_colour(value: Any) -> bool:
    return isinstance(value, str) and (value in WINDOW_ROLES or bool(HEX.fullmatch(value)))


def _fields(value: Any, field: str, checks: dict[str, tuple[Any, str]], problems: list[str]) -> dict:
    """Checks an object of known keys; returns it (or {} when it is not an object)."""
    if not isinstance(value, dict):
        problems.append(f"{field}: expected an object")
        return {}
    for key in sorted(value):
        if key not in checks:
            problems.append(f"{field}.{key}: unknown field; allowed: {', '.join(checks)}")
            continue
        check, expected = checks[key]
        if check is not None and not check(value[key]):
            problems.append(f"{field}.{key}: expected {expected}")
    return value


def system_problems(value: Any) -> list[str]:
    """Shape of a preset's `system` block; the catalogue checks `colorscheme` and
    `wallpaper` against the item's own contributions and files."""
    problems: list[str] = []
    colour = (_window_colour, f"a palette role ({', '.join(sorted(WINDOW_ROLES))}) or #rrggbb")
    count = (_count, "a whole number >= 0")
    toggle = (lambda v: isinstance(v, bool), "true or false")
    system = _fields(value, "system", {
        "windows": (None, ""), "fonts": (None, ""),
        "mode": (lambda v: v in SYSTEM_MODES, " or ".join(f'"{mode}"' for mode in SYSTEM_MODES)),
        "colorscheme": (_string, "the id of a colorscheme this item provides"),
        "wallpaper": (_string, f"a file under {SYSTEM_WALLPAPERS}/"),
    }, problems)
    if "windows" in system:
        windows = _fields(system["windows"], "system.windows", {
            "gapsIn": count, "gapsOut": count, "rounding": count, "borderSize": count,
            "activeBorder": colour, "inactiveBorder": colour, "shadow": (None, ""), "blur": (None, ""),
        }, problems)
        if "shadow" in windows:
            _fields(windows["shadow"], "system.windows.shadow", {
                "enabled": toggle, "range": count, "color": colour,
                "opacity": (lambda v: _number(v) and 0 <= v <= 1, "a number from 0 to 1"),
            }, problems)
        if "blur" in windows:
            _fields(windows["blur"], "system.windows.blur", {"enabled": toggle, "size": count, "passes": count}, problems)
    if "fonts" in system:
        size = (lambda v: _number(v) and v > 0, "a size > 0")
        name = (_string, "a font family name")
        _fields(system["fonts"], "system.fonts", {"ui": name, "uiSize": size, "mono": name, "monoSize": size}, problems)
    return problems


def preset_problems(value: Any) -> list[str]:
    if not isinstance(value, dict):
        return ["expected an object with components, settings and system"]
    problems = [f"{key}: unknown field; a preset holds only components, settings and system"
                for key in sorted(set(value) - {"components", "settings", "system"})]
    if "system" in value:
        problems.extend(system_problems(value["system"]))
    components = value.get("components", {})
    if not isinstance(components, dict):
        problems.append("components: expected an object of kind -> contribution id")
        components = {}
    for kind, selection in sorted(components.items()):
        if kind not in KIND_FAMILIES:
            problems.append(f"components.{kind}: unknown kind")
        elif kind in DATA_KINDS:
            problems.append(f"components.{kind}: data kinds are not selected")
        elif not isinstance(selection, str):
            problems.append(f"components.{kind}: expected a contribution id, or \"\" for Ryoku's own")
    settings = value.get("settings", {})
    if not isinstance(settings, dict):
        problems.append("settings: expected an object of dotted shell.json key -> value")
        settings = {}
    for key in sorted(settings):
        if not SETTING_KEY.fullmatch(key):
            problems.append(f"settings.{key}: expected a dotted shell.json key")
        elif protected_setting(key):
            problems.append(f"settings.{key}: {PROTECTED}")
    return problems


def colorscheme_problems(value: Any) -> list[str]:
    if not isinstance(value, dict):
        return ["expected a Noctalia scheme object with dark and/or light"]
    problems = [f"{key}: unknown field; expected dark and/or light" for key in sorted(set(value) - {"dark", "light"})]
    if not {"dark", "light"} & set(value):
        problems.append("dark: a scheme needs a dark or a light block")
    for mode in ("dark", "light"):
        if mode not in value:
            continue
        block = value[mode]
        if not isinstance(block, dict):
            problems.append(f"{mode}: expected an object of mRole -> #rrggbb")
            continue
        for role in NOCTALIA_CORE:
            if role not in block:
                problems.append(f"{mode}.{role}: missing required role")
        for role in sorted(block):
            if role == "terminal":
                if not isinstance(block[role], dict):
                    problems.append(f"{mode}.terminal: expected an object")
            elif role not in NOCTALIA_ROLES:
                problems.append(f"{mode}.{role}: unknown role; allowed: {', '.join(sorted(NOCTALIA_ROLES))}")
            elif not isinstance(block[role], str) or not HEX.fullmatch(block[role]):
                problems.append(f"{mode}.{role}: expected #rrggbb")
    return problems


def _choices(options: Any) -> list[Any] | None:
    if not isinstance(options, list) or not options:
        return None
    values: list[Any] = []
    for option in options:
        if isinstance(option, dict) and "value" in option:
            values.append(option["value"])
        elif isinstance(option, (str, int, float)) and not isinstance(option, bool):
            values.append(option)
        else:
            return None
    return values


def _row_problems(field: str, row: dict[str, Any], sections: set[str], prefix: str) -> list[str]:
    problems: list[str] = []
    for name in ("id", "label", "control", "key"):
        if not _string(row.get(name)):
            problems.append(f"{field}.{name}: expected a non-empty string")
    if problems:
        return problems
    control, key = row["control"], row["key"]
    if control == "color":
        problems.append(f"{field}.control: colour controls are not allowed; colours come from the Settings palette")
    elif control not in CONTROLS:
        problems.append(f"{field}.control: expected one of {', '.join(sorted(CONTROLS))}")
    if not SETTING_KEY.fullmatch(key):
        problems.append(f"{field}.key: expected a dotted key")
    elif prefix and protected_setting(f"{prefix}.{key}"):
        problems.append(f"{field}.key: {PROTECTED}")
    if "section" in row and (not isinstance(row["section"], str) or row["section"] not in sections):
        problems.append(f"{field}.section: not one of the page's sections")
    has_default = "default" in row
    default = row.get("default")
    if control in {"segmented", "picker"}:
        values = _choices(row.get("options"))
        if values is None:
            problems.append(f"{field}.options: expected a non-empty array of values or {{value, label}} objects")
        elif has_default and default not in values:
            problems.append(f"{field}.default: not one of the options")
    elif control in {"slider", "stepper"}:
        low, high = row.get("min"), row.get("max")
        if not _number(low) or not _number(high) or low >= high:
            problems.append(f"{field}.min: expected numbers min < max")
        elif has_default and (not _number(default) or not low <= default <= high):
            problems.append(f"{field}.default: expected a number between min and max")
    elif control == "toggle" and has_default and not isinstance(default, bool):
        problems.append(f"{field}.default: expected true or false")
    elif control in {"text", "path", "chord"} and has_default and not isinstance(default, str):
        problems.append(f"{field}.default: expected a string")
    return problems


def settings_problems(value: Any) -> list[str]:
    if not isinstance(value, dict):
        return ["expected a settings descriptor object"]
    problems = [f"{key}: unknown field" for key in sorted(set(value) - {"schema", "store", "prefix", "pages"})]
    if value.get("schema") != 1:
        problems.append("schema: expected 1")
    store = value.get("store")
    prefix = value.get("prefix", "")
    if not isinstance(store, str) or store not in {"item", "shell"}:
        problems.append("store: expected \"item\" or \"shell\"")
    elif store == "shell":
        if not isinstance(prefix, str) or not SETTING_KEY.fullmatch(prefix):
            problems.append("prefix: store \"shell\" needs a dotted shell.json prefix")
            prefix = ""
        elif protected_setting(prefix):
            problems.append(f"prefix: {PROTECTED}")
    elif "prefix" in value:
        problems.append("prefix: only used with store \"shell\"")
    pages = value.get("pages")
    if not isinstance(pages, list) or not pages:
        return problems + ["pages: expected a non-empty array"]
    page_ids: set[str] = set()
    for index, page in enumerate(pages):
        field = f"pages[{index}]"
        if not isinstance(page, dict):
            problems.append(f"{field}: expected an object")
            continue
        if not _string(page.get("id")):
            problems.append(f"{field}.id: expected a non-empty string")
        elif page["id"] in page_ids:
            problems.append(f"{field}.id: duplicate page id")
        else:
            page_ids.add(page["id"])
        if not _string(page.get("title")):
            problems.append(f"{field}.title: expected a non-empty string")
        if "icon" in page and not isinstance(page["icon"], str):
            problems.append(f"{field}.icon: expected a string")
        sections: set[str] = set()
        raw_sections = page.get("sections", [])
        if not isinstance(raw_sections, list):
            problems.append(f"{field}.sections: expected an array")
            raw_sections = []
        for number, section in enumerate(raw_sections):
            section_id = section.get("id") if isinstance(section, dict) else section
            if not _string(section_id):
                problems.append(f"{field}.sections[{number}]: expected a name or an object with id")
            else:
                sections.add(section_id)
        rows = page.get("rows")
        if not isinstance(rows, list) or not rows:
            problems.append(f"{field}.rows: expected a non-empty array")
            continue
        row_ids: set[str] = set()
        for number, row in enumerate(rows):
            row_field = f"{field}.rows[{number}]"
            if not isinstance(row, dict):
                problems.append(f"{row_field}: expected an object")
                continue
            problems.extend(_row_problems(row_field, row, sections, prefix if store == "shell" else ""))
            if isinstance(row.get("id"), str):
                if row["id"] in row_ids:
                    problems.append(f"{row_field}.id: duplicate row id")
                row_ids.add(row["id"])
    return problems


CHECKS = {"preset": preset_problems, "colorscheme": colorscheme_problems, "settings": settings_problems}
