"""Caelestia's config nodes (`plugin/src/Caelestia/Config/*.hpp`) to the QML types that stand in for them.

The plugin declares every option, its type and its default with macros
(`CONFIG_PROPERTY(bool, enabled, true)`). This reads those declarations, never
the compiler's output, and writes `qml/config`: `GlobalConfig.qml`,
`TokenConfig.qml`, `Config.qml`, one file per enum, and `qmldir`. An unknown
macro, type or expression stops the run, so a new upstream construct is seen
instead of dropped.

    python3 -m ryostore_tools.upstream.extractors.caelestia_config <item> [--check]
"""
from __future__ import annotations

import json
from pathlib import Path
import re
import sys

HEADERS = "data/source/plugin/Config"
TARGET = "qml/config"
NOTE = "// Generated from caelestia-dots/shell plugin/src/Caelestia/Config. Do not edit.\n"
# Ryoku's own options and defaults, by option path: (type, default).
EXTRA = {
    "session.showOnHover": ("bool", False),
    "sizes.session.button": ("int", 56),
}
# Upstream's CLI and logind calls, as Ryoku's commands.
COMMANDS = {
    ("ipc", "wallpaper", "random"): ["ryogami", "wallpaper", "random"],
    ("ipc", "nexus", "open"): ["qs", "ipc", "call", "shell", "openSurface", "", "settings"],
    ("loginctl", "lock-session"): ["ryoku-shell", "lock"],
}
# Hand-written neighbours of the generated files.
STATIC = {"ConfigList": "", "ConfigStore": "", "FontStyle": "", "LibConfig": "singleton ",
          "Tokens": "singleton "}
# Computed Q_PROPERTYs that do not scale a token.
COMPUTED = {
    ("BorderConfig", "minThickness"): "2",
    ("BorderConfig", "clampedThickness"): "Math.max(minThickness, thickness)",
}
TYPES = {"bool": "bool", "int": "int", "qreal": "real", "QString": "string", "QStringList": "var",
         "QVariantMap": "var", "QVariantList": "var", "QVariant": "var", "QList<qreal>": "var"}
EMPTY = {"bool": False, "int": 0, "qreal": 0, "QString": "", "QStringList": [], "QVariantMap": {},
         "QVariantList": [], "QVariant": None, "QList<qreal>": []}
WEIGHTS = {"Thin": 100, "ExtraLight": 200, "Light": 300, "Normal": 400, "Medium": 500, "DemiBold": 600,
           "Bold": 700, "ExtraBold": 800, "Black": 900}
TOKEN = re.compile(r"""\s*(?:(?P<str>(?:u|u8|L)?"(?:[^"\\]|\\.)*"(?:_s)?)|(?P<num>\d+(?:\.\d+)?)"""
                   r"""|(?P<word>\.?[A-Za-z_]\w*(?:::\w+)*(?:<\w+>(?:::\w+)?)?)|(?P<op>[-+*/(){},=]))""")
MACRO = re.compile(r"\b(CONFIG_(?:GLOBAL_)?(?:ENUM_)?PROPERTY|CONFIG_(?:GLOBAL_)?(?:SUBOBJECT|LIST)|CONFIG_LIST_TYPE"
                   r"|FONT_STYLE|FONT_CONFIG|ENUM)\s*\(")
IGNORED = {"CONFIG_NODE", "CONFIG_NODE_NO_CTOR"}


class ConfigError(ValueError):
    pass


class Js(str):
    """A default that is a QML expression rather than a value."""


def _close(text: str, start: int) -> int:
    """Index after the bracket that closes the one at `start`."""
    depth, index = 0, start
    while index < len(text):
        char = text[index]
        if char == '"':
            index += 1
            while text[index] != '"':
                index += 2 if text[index] == "\\" else 1
        elif char in "({[":
            depth += 1
        elif char in ")}]":
            depth -= 1
            if not depth:
                return index + 1
        index += 1
    raise ConfigError("unbalanced brackets")


def _arguments(text: str) -> list[str]:
    parts, index, start = [], 0, 0
    while index < len(text):
        char = text[index]
        if char in "({[":
            index = _close(text, index)
            continue
        if char == '"':
            index += 1
            while text[index] != '"':
                index += 2 if text[index] == "\\" else 1
        elif char == ",":
            parts.append(text[start:index].strip())
            start = index + 1
        index += 1
    return [*parts, text[start:].strip()]


class Value:
    """The initialisers the headers use: literals, brace lists, arithmetic and a few named helpers."""

    def __init__(self, text: str, enums: dict[str, list[str]]):
        self.enums, self.tokens, index = enums, [], 0
        text = text.strip()
        while index < len(text):
            found = TOKEN.match(text, index)
            if not found:
                raise ConfigError(f"cannot read initialiser at {text[index:index + 40]!r}")
            self.tokens.append((found.lastgroup, found[found.lastgroup]))
            index = found.end()
            while index < len(text) and text[index].isspace():
                index += 1
        self.at = 0

    def peek(self) -> str:
        return self.tokens[self.at][1] if self.at < len(self.tokens) else ""

    def take(self, expected: str | None = None) -> str:
        value = self.peek()
        if not value or expected is not None and value != expected:
            raise ConfigError(f"expected {expected or 'a value'}, found {value!r}")
        self.at += 1
        return value

    def whole(self):
        value = self.sum()
        if self.at != len(self.tokens):
            raise ConfigError(f"unexpected {self.peek()!r} after a value")
        return value

    def sum(self):
        value = self.product()
        while self.peek() in ("+", "-"):
            sign, other = self.take(), self.product()
            if isinstance(value, Js) or isinstance(other, Js):
                value = Js(f"{_js(value)} {sign} {_js(other)}")
            else:
                value = value + other if sign == "+" else value - other
        return value

    def product(self):
        value = self.atom()
        while self.peek() in ("*", "/"):
            value = value * self.atom() if self.take() == "*" else value / self.atom()
        return value

    def items(self, end: str) -> list:
        values = []
        while self.peek() != end:
            if self.peek().startswith("."):
                key = self.take()[1:]
                self.take("=")
                values.append((key, self.sum()))
            else:
                values.append(self.sum())
            if self.peek() != end:
                self.take(",")
        self.take(end)
        return values

    def atom(self):
        kind, word = self.tokens[self.at] if self.at < len(self.tokens) else (None, "")
        self.take()
        if kind == "str":
            return json.loads(word[word.index('"'):word.rindex('"') + 1])
        if kind == "num":
            return float(word) if "." in word else int(word)
        if word == "-":
            return -self.atom()
        if word == "{":
            return self.items("}")
        if word in ("true", "false"):
            return word == "true"
        if kind != "word":
            raise ConfigError(f"unexpected {word!r}")
        name = word.rsplit("::", 1)[-1]
        if self.peek() == "(":
            self.take()
            if name == "LIST_ENTRY":
                values = [self.take(), self.take(",") and self.sum()]
                self.take(")")
            else:
                values = self.items(")")
            return self.call(word, values)
        if self.peek() == "{" and name in ("QStringList", "FontConfig"):
            return self.atom()
        if word.startswith("QFont::") and name in WEIGHTS:
            return WEIGHTS[name]
        owner = word.rsplit("::", 2)[-2] if "::" in word else ""
        if name in self.enums.get(owner, ()):
            return self.enums[owner].index(name)
        raise ConfigError(f"unknown name {word!r}")

    @staticmethod
    def call(name: str, values: list):
        if name in ("vmap", "caelestia::shell::settings::vmap"):
            return dict(values[0])
        if name in ("mark", "markCtx", "QStringLiteral", "DEFAULT_ARG", "ARG", "FONT"):
            return values[0]
        if name == "LIST_ENTRY":
            return dict(zip(("id", "enabled"), values))
        if name == "ICON_RULE_EXACT":
            return dict(zip(("name", "icon"), values))
        if name == "ICON_RULE_REGEX":
            return dict(zip(("regex", "icon"), values))
        if name == "ICON_RULE_REGEX_FLAGS":
            return dict(zip(("regex", "flags", "icon"), values))
        if name == "static_cast<int>":
            return int(values[0])
        if name == "std::numeric_limits<int>::max":
            return 2**31 - 1
        raise ConfigError(f"unknown call {name!r}")


def _source(text: str) -> str:
    text = re.sub(r"/\*.*?\*/", "", text, flags=re.S)
    text = re.sub(r'("(?:[^"\\\n]|\\.)*")|//[^\n]*', lambda m: m[1] or "", text)
    return re.sub(r"(?m)^[ \t]*#(?:[^\n]*\\\n)*[^\n]*$", "", text)


class Model:
    """Every node class with its options in order: (kind, type, name, default)."""

    def __init__(self, headers: dict[str, str], bindings: str):
        sources = {name: _source(text) for name, text in sorted(headers.items())}
        self.enums: dict[str, list[str]] = {}
        self.lists: dict[str, str] = {}
        self.classes: dict[str, list[tuple]] = {}
        for text in sources.values():
            for name, arguments, _ in self.macros(text):
                if name == "ENUM":
                    self.enums[arguments[0]] = [a for a in arguments[1:] if a]
        struct = re.search(r"struct FontConfig \{(.*?)\n\};", "\n".join(sources.values()), re.S)
        self.font = {}
        for declaration in re.findall(r"(\w+ \w+(?: = .*?)?);", struct[1]) if struct else ():
            left, _, default = declaration.partition(" = ")
            kind, name = left.split()
            self.font[name] = (kind, self.value(kind, default) if default else None)
        for text in sources.values():
            for found in re.finditer(r"class (\w+)(?: final)?(?: : public [\w:]+)? \{", text):
                body = text[found.end() - 1:_close(text, found.end() - 1)]
                self.classes[found[1]] = self.node(found[1], body)
            for name, arguments, at in self.macros(text):
                if name == "CONFIG_LIST_TYPE":
                    self.lists[arguments[1]] = arguments[0]
                elif name == "FONT_CONFIG":
                    self.font_size(arguments[0] + arguments[1], arguments[2])
                elif name == "FONT_STYLE":
                    self.font_style(arguments)
        self.scaled = {}
        for path, token in re.findall(r"m_appearance->([\w()>-]+?)->bindTokens\(tokens->(\w+)\(\)\)", bindings):
            self.scaled[".".join(["appearance", *re.findall(r"\w+", path)])] = token

    @staticmethod
    def macros(text: str):
        for found in MACRO.finditer(text):
            end = _close(text, found.end() - 1)
            yield found[1], _arguments(text[found.end():end - 1]), found.start()

    def value(self, kind: str, text: str):
        value = self.path(text) if "QStandardPaths" in text else Value(text, self.enums).whole()
        if value == [] and kind in EMPTY:
            return EMPTY[kind]
        if kind == "QVariantMap" and isinstance(value, list):
            return dict(value)
        for entry in value if kind == "QVariantList" else ():
            if "command" in entry:
                entry["command"] = COMMANDS.get(tuple(entry["command"]), entry["command"])
                if entry["command"][0] == "caelestia":
                    raise ConfigError(f"no Ryoku command for {entry['command']}")
        return value

    @staticmethod
    def path(text: str) -> Js:
        found = re.fullmatch(r'QStandardPaths::writableLocation\(QStandardPaths::(\w+)\)\s*\+\s*u("[^"]*")_s', text)
        if not found:
            raise ConfigError(f"unknown path default {text!r}")
        return Js(f"root._std(StandardPaths.{found[1]}) + {found[2]}")

    def node(self, owner: str, body: str) -> list[tuple]:
        unknown = set(re.findall(r"\b(CONFIG_\w+)\s*\(", body)) - IGNORED - {m[1] for m in MACRO.finditer(body)}
        if unknown:
            raise ConfigError(f"{owner}: unknown macro {sorted(unknown)[0]}")
        rows = []
        for name, arguments, at in self.macros(body):
            kind, option = arguments[0], arguments[1]
            if "SUBOBJECT" in name:
                rows.append((at, "node", kind, option, None))
            elif "ENUM" in name:
                rows.append((at, "enum", kind, option, self.value(kind, arguments[2])))
            elif "LIST" in name:
                rows.append((at, "list", kind, option, self.value("QVariantList", arguments[2])))
            else:
                if kind not in TYPES:
                    raise ConfigError(f"{owner}.{option}: unknown type {kind}")
                rows.append((at, "value", kind, option, self.value(kind, arguments[2])))
        if rows:
            for found in re.finditer(r"Q_PROPERTY\((\S+) (\w+) READ", body):
                rows.append((found.start(), "computed", found[1], found[2], None))
        return [row[1:] for row in sorted(rows, key=lambda row: row[0])]

    def font_size(self, name: str, text: str) -> None:
        given = dict(self.value("FontConfig", text))
        rows = [("value", kind, option, given.get(option, default)) for option, (kind, default) in self.font.items()]
        self.classes["FontConfig" + name] = [(k, t, o, EMPTY[t] if v == [] else v) for k, t, o, v in rows]

    def font_style(self, arguments: list[str]) -> None:
        style, family, sizes = arguments[0], self.value("QString", arguments[1]), arguments[2:]
        rows = [("value", "QString", "family", family)]
        for size, text in zip(("Large", "Medium", "Small"), sizes):
            self.font_size(style + size, text)
            rows.append(("node", f"FontConfig{style}{size}", size.lower(), None))
        self.classes["FontStyle" + style] = rows


def _js(value) -> str:
    if isinstance(value, Js):
        return str(value)
    if isinstance(value, float) and value.is_integer():
        value = int(value)
    return "undefined" if value is None else json.dumps(value, ensure_ascii=False)


class Writer:
    def __init__(self, model: Model):
        self.model, self.lines, self.seen = model, [], set()

    def option(self, pad: str, path: str, kind: str, name: str, read: str, extra: str = "") -> None:
        self.lines += [f"{pad}property {kind} {name}: {read}",
                       f"{pad}on{name[0].upper()}{name[1:]}Changed: root._w(this, {_js(path.split('.'))}{extra})"]

    def node(self, owner: str, path: str, depth: int) -> None:
        pad, prefix = "    " * depth, path + "." if path else ""
        if owner not in self.model.classes:
            raise ConfigError(f"{path}: unknown node {owner}")
        rows = list(self.model.classes[owner])
        for key, (kind, value) in EXTRA.items():
            parent, _, name = key.rpartition(".")
            if parent == path:
                if not any(row[2] == name for row in rows):
                    rows.append(("value", kind, name, value))
                self.seen.add(key)
        for what, kind, name, default in rows:
            here = prefix + name
            if here in EXTRA:
                default = EXTRA[here][1]
            if what == "node":
                self.lines.append(f"{pad}readonly property QtObject {name}: QtObject {{")
                self.node(kind, here, depth + 1)
                self.lines.append(pad + "}")
            elif what == "value":
                read = f"root._v({_js(here.split('.'))}, {_js(default)})"
                self.option(pad, here, TYPES[kind], name, read)
            elif what == "enum":
                keys = _js(self.model.enums[kind])
                self.option(pad, here, "int", name, f"root._e({_js(here.split('.'))}, {keys}, {default})", f", {keys}")
            elif what == "list":
                fields = {row[2]: row[3] for row in self.model.classes[self.model.lists[kind]]}
                self.lines.append(f"{pad}readonly property ConfigList {name}: ConfigList {{ store: root; path: {_js(here.split('.'))}; "
                                  f"fields: ({_js(fields)}); defaults: {_js(default)} }}")
            elif (owner, name) in COMPUTED:
                self.lines.append(f"{pad}readonly property {kind} {name}: {COMPUTED[owner, name]}")
            elif path in self.model.scaled:
                token = f"TokenConfig.appearance.{self.model.scaled[path]}.{name}"
                self.lines.append(f"{pad}readonly property {kind} {name}: {token if name == 'full' else f'Math.trunc({token} * scale)'}")
            else:
                raise ConfigError(f"{here}: unknown computed property of {owner}")


def generate(headers: dict[str, str], bindings: str) -> dict[str, str]:
    """File name -> content for `qml/config`, from header name -> text and `rootnodes.cpp`."""
    model = Model(headers, bindings)
    files, writers = {}, []
    for name, owner, store in (("GlobalConfig", "ConfigRoot", "shell.json"), ("TokenConfig", "TokensRoot", "shell-tokens.json")):
        writer = Writer(model)
        writer.node(owner, "", 1)
        writers.append(writer)
        files[f"{name}.qml"] = (NOTE + "pragma Singleton\n\nimport QtCore\nimport QtQuick\n\nConfigStore {\n    id: root\n\n"
                                f"    file: {json.dumps(store)}\n\n" + "\n".join(writer.lines) + "\n}\n")
    unused = set(EXTRA) - writers[0].seen - writers[1].seen
    if unused:
        raise ConfigError(f"Ryoku's option {sorted(unused)[0]} has no node to live in")
    rows = [row for row in model.classes["ConfigRoot"] if row[0] != "computed"]
    files["Config.qml"] = (NOTE + "pragma Singleton\n\nimport QtQuick\nimport Quickshell\n\nSingleton {\n" + "".join(
        f"    readonly property {'QtObject' if what == 'node' else TYPES[kind]} {name}: GlobalConfig.{name}\n" for what, kind, name, _ in rows)
        + "\n    function forScreen(screen: string): QtObject {\n        return GlobalConfig;\n    }\n}\n")
    for name, values in model.enums.items():
        files[f"{name}.qml"] = NOTE + f"import QtQml\n\nQtObject {{\n    enum Enum {{ {', '.join(values)} }}\n}}\n"
    kinds = {**STATIC, "GlobalConfig": "singleton ", "TokenConfig": "singleton ", "Config": "singleton ", **{e: "" for e in model.enums}}
    files["qmldir"] = "".join(f"{kinds[n]}{n} 1.0 {n}.qml\n" for n in sorted(kinds))
    return files


def outputs(item: Path) -> dict[Path, str]:
    folder = item / HEADERS
    headers = {path.name: path.read_text(encoding="utf-8") for path in sorted(folder.glob("*.hpp"))}
    if not headers:
        raise ConfigError(f"{folder}: no headers")
    files = generate(headers, (folder / "rootnodes.cpp").read_text(encoding="utf-8"))
    return {item / TARGET / name: content for name, content in files.items()}


def stale(item: Path) -> list[str]:
    """Generated files that differ from the headers the item carries, and generated files nothing writes any more."""
    files = outputs(item)
    found = [path.name for path, content in files.items() if not path.is_file() or path.read_text(encoding="utf-8") != content]
    return sorted(found + [p.name for p in (item / TARGET).glob("*.qml") if p not in files and p.read_text(encoding="utf-8").startswith(NOTE)])


def main(arguments: list[str]) -> int:
    item = Path(arguments[0])
    if "--check" in arguments:
        found = stale(item)
        print("\n".join(f"{TARGET}/{name} is out of date" for name in found) or "up to date")
        return bool(found)
    files = outputs(item)
    for name in stale(item):
        if item / TARGET / name not in files:
            (item / TARGET / name).unlink()
    for path, content in files.items():
        path.write_text(content, encoding="utf-8")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
