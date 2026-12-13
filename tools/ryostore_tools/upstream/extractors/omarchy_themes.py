"""Omarchy themes (`themes/<name>/`) to Ryoku `preset` data.

Picking an Omarchy theme sets light or dark and the colours from its
`colors.toml` (the colour scheme `json-palettes` derives from the same file),
and the Hyprland window look from its `hyprland.lua`. A theme that ships no
`hyprland.lua` gets the one Omarchy renders from `default/themed/hyprland.lua.tpl`
(`{{ hypr_gradient <colors.toml key> <fallback> }}` for the active and inactive
border); a theme's own file replaces the rendered one, and whatever it leaves
unset comes from `default/hypr/looknfeel.lua`, which every theme loads first.

Every preset's `system.windows` carries the borders, plus each window key some
theme changes (rounding on Solitude, the shadow on Lumon), so applying another
theme puts that key back to Omarchy's own value. Gradients keep their first
stop. A colour equal to the theme's accent is the palette role `primary` (the
accent is the scheme's primary). Fonts and wallpapers are not theme data here:
Omarchy sets fonts on their own (`omarchy-font-set`), and the theme backgrounds
are not redistributed (see the item's NOTICE).

`looknfeel` and `template` are the upstream paths of those two files. Lua is
read as data: `local` assignments and `hl.config` tables; any other call in a
theme's file is left out with a warning.
"""
from __future__ import annotations

import re
import tomllib

from .model import DeriveError, Extraction, Preset, slug, text

OUTPUT = "preset"
ENTRY_KEYS = {"looknfeel", "template"}

_TOKEN = re.compile(r'\s+|--[^\n]*|"(?:[^"\\]|\\.)*"|[A-Za-z_][A-Za-z0-9_]*(?:\.[A-Za-z_][A-Za-z0-9_]*)*|-?\d+(?:\.\d+)?|[{}()\[\]=,]')
_HEX = re.compile(r"(?:rgba?\()?#?([0-9A-Fa-f]{6})([0-9A-Fa-f]{2})?\)?")
_TEMPLATE = re.compile(r"^local\s+(\w+)\s*=\s*\{\{\s*hypr_gradient\s+(\w+)\s+(\S+)\s*\}\}\s*$", re.M)
# Ryoku window keys -> where Omarchy's Lua keeps them.
BORDERS = (("activeBorder", "active_border"), ("inactiveBorder", "inactive_border"))
_KEYS = {
    "gapsIn": ("general", "gaps_in"), "gapsOut": ("general", "gaps_out"),
    "borderSize": ("general", "border_size"), "rounding": ("decoration", "rounding"),
    "shadow": ("decoration", "shadow"), "blur": ("decoration", "blur"),
}


class _Lua:
    """A Lua chunk read as data: locals, `hl.config` tables and the other calls."""

    def __init__(self, source: str, label: str):
        self.label = label
        self.tokens = [t for t in _TOKEN.findall(source) if t.strip() and not t.startswith("--")]
        if "".join(self.tokens).replace(" ", "") != re.sub(r"--[^\n]*|\s+", "", source):
            raise DeriveError(f"{label}: unrecognised Lua")
        self.at = 0
        self.locals: dict[str, object] = {}
        self.config: dict = {}
        self.calls: list[str] = []
        while self.at < len(self.tokens):
            self._statement()

    def _peek(self) -> str | None:
        return self.tokens[self.at] if self.at < len(self.tokens) else None

    def _take(self, expected: str | None = None) -> str:
        token = self._peek()
        if token is None or (expected is not None and token != expected):
            raise DeriveError(f"{self.label}: expected {expected or 'a token'}, found {token!r}")
        self.at += 1
        return token

    def _statement(self) -> None:
        token = self._take()
        if token == "local":
            name = self._take()
            self._take("=")
            self.locals[name] = self._value()
        elif self._peek() == "(":
            self._take("(")
            if token == "hl.config":
                value = self._value()
                if not isinstance(value, dict):
                    raise DeriveError(f"{self.label}: hl.config takes a table")
                _merge(self.config, value)
                self._take(")")
            else:
                depth = 1
                while depth:
                    part = self._take()
                    depth += part == "(" or (-1 if part == ")" else 0)
                self.calls.append(token)
        else:
            raise DeriveError(f"{self.label}: unrecognised statement at {token!r}")

    def _value(self) -> object:
        token = self._take()
        if token.startswith('"'):
            return token[1:-1]
        if token in ("true", "false"):
            return token == "true"
        if re.fullmatch(r"-?\d+(?:\.\d+)?", token):
            return float(token) if "." in token else int(token)
        if token == "{":
            table: dict = {}
            items: list = []
            while self._peek() != "}":
                if self._peek() == "[":
                    self._take("[")
                    key = self._value()
                    self._take("]")
                    self._take("=")
                    table[key] = self._value()
                elif self.at + 1 < len(self.tokens) and self.tokens[self.at + 1] == "=" and re.fullmatch(r"\w+", self._peek() or ""):
                    key = self._take()
                    self._take("=")
                    table[key] = self._value()
                else:
                    items.append(self._value())
                if self._peek() == ",":
                    self._take(",")
            self._take("}")
            if table and items:
                raise DeriveError(f"{self.label}: mixed Lua table")
            return items if items else table
        if re.fullmatch(r"\w+", token):
            if token not in self.locals:
                raise DeriveError(f"{self.label}: {token} is not a local of the file")
            return self.locals[token]
        raise DeriveError(f"{self.label}: unrecognised value {token!r}")


def _merge(into: dict, value: dict) -> None:
    for key, item in value.items():
        if isinstance(item, dict) and isinstance(into.get(key), dict):
            _merge(into[key], item)
        else:
            into[key] = item


def _get(config: dict, *path: str) -> object:
    for part in path:
        if not isinstance(config, dict) or part not in config:
            return None
        config = config[part]
    return config


def _colour(value: object, label: str) -> tuple[str, float]:
    """A Hyprland colour or gradient -> (#rrggbb of its first stop, alpha)."""
    if isinstance(value, dict):
        value = value.get("colors")
    if isinstance(value, list):
        value = value[0] if value else None
    if not isinstance(value, str):
        raise DeriveError(f"{label}: expected a colour, found {value!r}")
    match = _HEX.match(value.strip().split()[0])
    if not match:
        raise DeriveError(f"{label}: unrecognised colour {value!r}")
    alpha = int(match.group(2), 16) / 255 if match.group(2) else 1.0
    return "#" + match.group(1).lower(), alpha


def _window(key: str, value: object, accent: str, label: str) -> object:
    if key in ("gapsIn", "gapsOut", "borderSize", "rounding"):
        if not isinstance(value, int) or isinstance(value, bool) or value < 0:
            raise DeriveError(f"{label}: {key} must be a whole number")
        return value
    if not isinstance(value, dict) or not isinstance(value.get("enabled"), bool):
        raise DeriveError(f"{label}: {key} must be a table with enabled")
    out: dict = {"enabled": value["enabled"]}
    if key == "shadow" and value["enabled"]:
        if isinstance(value.get("range"), int):
            out["range"] = value["range"]
        if "color" in value:
            hexa, alpha = _colour(value["color"], f"{label}: shadow.color")
            out["color"] = "primary" if hexa == accent else hexa
            out["opacity"] = round(alpha, 2)
    if key == "blur" and value["enabled"]:
        for name in ("size", "passes"):
            if isinstance(value.get(name), int):
                out[name] = value[name]
    return out


def extract(source, entry: dict) -> Extraction:
    look_label = text(entry.get("looknfeel"), "derive.looknfeel")
    template_label = text(entry.get("template"), "derive.template")
    look = _Lua(source.file(look_label).read_text(encoding="utf-8"), look_label).config
    template_text = source.file(template_label).read_text(encoding="utf-8")
    gradients = {name: (key, fallback) for name, key, fallback in _TEMPLATE.findall(template_text)}
    # each gradient local reads as its own name, so the config shows which one a border uses
    rendered = _Lua(_TEMPLATE.sub(lambda m: f'local {m.group(1)} = "{m.group(1)}"', template_text), template_label).config
    refs = {}
    for role, field in BORDERS:
        local = _get(rendered, "general", "col", field)
        if local not in gradients:
            raise DeriveError(f"{template_label}: general.col.{field} is not a hypr_gradient local")
        refs[role] = gradients[local]

    themes = []
    for path in source.files(entry["from"], entry.get("local")):
        label = f"{entry['from']} ({path.parent.name})"
        try:
            colors = tomllib.loads(path.read_text(encoding="utf-8"))
        except (UnicodeDecodeError, tomllib.TOMLDecodeError) as error:
            raise DeriveError(f"{label}: {error}") from error
        if colors.get("mode") not in ("dark", "light") or not isinstance(colors.get("accent"), str):
            raise DeriveError(f"{label}: needs mode (dark or light) and accent")
        lua_path = path.parent / "hyprland.lua"
        own = None
        if lua_path.is_symlink():
            raise DeriveError(f"{label}: symlinked hyprland.lua")
        if lua_path.is_file():
            own = _Lua(lua_path.read_text(encoding="utf-8"), f"themes/{path.parent.name}/hyprland.lua")
        themes.append((path.parent.name, colors, own))

    result = Extraction(presets=[])
    varied = sorted({key for _, _, own in themes if own for key, where in _KEYS.items() if _get(own.config, *where) is not None})
    for name, colors, own in themes:
        label = f"themes/{name}"
        accent, _ = _colour(colors["accent"], f"{label}/colors.toml: accent")
        windows: dict = {}
        for role, field in BORDERS:
            if own is not None:
                value = _get(own.config, "general", "col", field)
                if value is None:
                    value = _get(look, "general", "col", field)
            else:
                key, fallback = refs[role]
                value = colors.get(key) or colors.get(fallback) or fallback
            hexa, _ = _colour(value, f"{label}: {field}")
            windows[role] = "primary" if hexa == accent else hexa
        for key in varied:
            value = _get(own.config, *_KEYS[key]) if own is not None else None
            if value is None:
                value = _get(look, *_KEYS[key])
            if value is None:
                raise DeriveError(f"{look_label}: {'.'.join(_KEYS[key])} is unset")
            windows[key] = _window(key, value, accent, f"{label}: {'.'.join(_KEYS[key])}")
        if own is not None:
            for call in own.calls:
                result.warnings.append(f"{label}/hyprland.lua: {call}(...) has no Ryoku window setting; left out")
        title = name.replace("-", " ").replace("_", " ").title()
        result.presets.append(Preset(
            slug(name), title, {},
            f"Omarchy's {title} theme: its colours in {colors['mode']} mode and its window borders.",
            system={"mode": colors["mode"], "colorscheme": slug(name), "windows": windows}))
    return result
