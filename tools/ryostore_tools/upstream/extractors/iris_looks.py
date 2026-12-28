"""iNiR's iRiS themes (`modules/iris/settings/IrisThemes.qml` `curated`) to Ryoku `preset` data.

A theme is a set of iRiS settings. Choosing one upstream (`IrisThemes.apply`)
writes every path the theme system owns: the theme's own value where it has
one, else the path's fallback, so a theme never inherits the previous one's
leftovers. The owned paths are `extraPaths` plus every row of
`IrisOptions.qml` `studioRows` whose path starts with `iris.`, that is not a
`pieces` row, that has a fallback and that `excludedPaths` does not name. The
theme's id is recorded in `iris.appearance.themeId`.

Values are written under the entry's shell.json `prefix` (the item's store
prefix). The entry's `dock` names the key each dock path has in the item's dock design
(`dock.<design>.<key>`); every other `iris.dock.*` path, and any other path left
out, is named in `drop` with a reason. A theme value
written with `root.values({...})` takes upstream's short forms (`theme.*`,
`glass.*` and `surfaces.*` under `iris.appearance.`). Anything the reader cannot
evaluate statically fails, so a new upstream form is never lost.
"""
from __future__ import annotations

import re

from ...platform import protected_setting
from .jsliteral import Expr, LiteralError, _Lexer, _Parser, read_property
from .model import DeriveError, Extraction, Preset, check_keys, slug, text
from .presets import SETTING, _table

OUTPUT = "preset"
ENTRY_KEYS = {"options", "optionsLocal", "prefix", "design", "drop", "dock"}
THEME_KEYS = {"id", "name", "author", "tags", "description", "values"}
VALUES_CALL = re.compile(r"root\.values\(\s*(\{.*\})\s*\)", re.S)
EMPTY = re.compile(r"\(\s*\{\s*\}\s*\)")


def _source_text(source, path: str, local: str | None) -> str:
    try:
        return source.file(path, local).read_text(encoding="utf-8")
    except (OSError, UnicodeDecodeError) as error:
        raise DeriveError(f"{path}: {error}") from error


def _property(content: str, name: str, label: str) -> object:
    try:
        return read_property(content, name)
    except LiteralError as error:
        raise DeriveError(f"{label}: {error}") from error


def _literal(content: str, label: str) -> object:
    try:
        parser = _Parser(content, 0)
        value = parser.value()
        if parser.lexer.peek() is not None:
            raise LiteralError("trailing text")
        return value
    except (LiteralError, ValueError, IndexError) as error:
        raise DeriveError(f"{label}: {error}") from error


def _plain(value: object, label: str) -> object:
    if isinstance(value, Expr):
        raise DeriveError(f"{label}: {value.text!r} is not a literal")
    if isinstance(value, list):
        return [_plain(item, label) for item in value]
    if isinstance(value, dict):
        return {key: _plain(item, f"{label}.{key}") for key, item in value.items()}
    return value


def studio_fallbacks(content: str, label: str) -> dict[str, object]:
    """path -> fallback of each `studioRows` row, read without evaluating the rows' functions."""
    found = list(re.finditer(r"(?m)^[ \t]*(?:readonly[ \t]+)?property[ \t]+var[ \t]+studioRows[ \t]*:", content))
    if len(found) != 1:
        raise DeriveError(f"{label}: expected exactly one `property var studioRows`")
    lexer = _Lexer(content, found[0].end())
    rows: list[dict] = []
    row: dict | None = None
    depth, previous = 0, None
    try:
        while True:
            token = lexer.next()
            if token.kind == "punct" and token.text in "([{":
                depth += 1
                if depth == 2:
                    if token.text != "{":
                        raise LiteralError("studioRows: expected an array of row objects")
                    row = {}
                previous = token
                continue
            if token.kind == "punct" and token.text in ")]}":
                depth -= 1
                if depth == 1 and row is not None:
                    rows.append(row)
                    row = None
                if depth == 0:
                    break
                previous = token
                continue
            colon = lexer.peek()
            if depth == 2 and token.kind in ("ident", "str") and previous is not None and previous.kind == "punct" \
                    and previous.text in ("{", ",") and colon is not None and colon.kind == "punct" and colon.text == ":":
                lexer.next()
                key = str(token.value)
                if key == "fallback":
                    parser = _Parser(content, 0)
                    parser.lexer = lexer
                    row[key] = parser.value()
                else:
                    tokens, nested = [], 0
                    while True:
                        ahead = lexer.peek()
                        if ahead is None:
                            raise LiteralError("studioRows: unterminated row")
                        if ahead.kind == "punct" and nested == 0 and ahead.text in (",", "}"):
                            break
                        if ahead.kind == "punct" and ahead.text in "([{":
                            nested += 1
                        elif ahead.kind == "punct" and ahead.text in ")]}":
                            nested -= 1
                        tokens.append(lexer.next())
                    if key in ("path", "kind"):
                        if len(tokens) != 1 or tokens[0].kind != "str":
                            raise LiteralError(f"studioRows: a row's {key} is not a string literal")
                        row[key] = tokens[0].value
                previous = lexer.peek()
                continue
            previous = token
    except LiteralError as error:
        raise DeriveError(f"{label}: {error}") from error
    out: dict[str, object] = {}
    for row in rows:
        path = row.get("path")
        if not isinstance(path, str) or not path.startswith("iris.") or row.get("kind") == "pieces" or "fallback" not in row:
            continue
        out.setdefault(path, _plain(row["fallback"], f"{label}: studioRows {path}.fallback"))
    return out


def _expand(values: dict, label: str) -> dict:
    """upstream's `values()`: short `theme.*`, `glass.*`, `surfaces.*` keys live under `iris.appearance.`."""
    out = {}
    for key, value in values.items():
        path = key if key.startswith("iris.") else f"iris.appearance.{key}" \
            if key.startswith(("theme.", "glass.", "surfaces.")) else key
        out[path] = _plain(value, f"{label}.{key}")
    return out


def _values(value: object, label: str) -> dict:
    if isinstance(value, dict):
        return _plain(value, label)
    if isinstance(value, Expr):
        if EMPTY.fullmatch(value.text.strip()):
            return {}
        call = VALUES_CALL.fullmatch(value.text.strip())
        if call:
            inner = _literal(call.group(1), label)
            if isinstance(inner, dict):
                return _expand(inner, label)
    raise DeriveError(f"{label}: expected ({{}}) or root.values({{...}}), found {value!r}")


def extract(source, entry: dict) -> Extraction:
    origin = entry["from"]
    prefix = text(entry.get("prefix", ""), "derive.prefix")
    design = text(entry.get("design", ""), "derive.design")
    if prefix and not SETTING.fullmatch(prefix):
        raise DeriveError(f"derive.prefix: {prefix!r} is not a dotted shell.json key")
    drop = _table(entry, "drop")
    dock = _table(entry, "dock")
    themes_text = _source_text(source, origin, entry.get("local"))
    options = text(entry.get("options"), "derive.options")
    options_text = _source_text(source, options, entry.get("optionsLocal"))

    excluded = _property(themes_text, "excludedPaths", origin)
    extra = _property(themes_text, "extraPaths", origin)
    curated = _property(themes_text, "curated", origin)
    if not isinstance(excluded, list) or not all(isinstance(p, str) for p in excluded):
        raise DeriveError(f"{origin}: excludedPaths must be a list of paths")
    if not isinstance(extra, list) or not isinstance(curated, list):
        raise DeriveError(f"{origin}: extraPaths and curated must be arrays")

    owned: dict[str, object] = {}
    for index, row in enumerate(extra):
        row = check_keys(row, {"path", "fallback"}, f"{origin}: extraPaths[{index}]", {"path", "fallback"})
        owned[text(row["path"], f"{origin}: extraPaths[{index}].path")] = _plain(row["fallback"], f"{origin}: extraPaths[{index}]")
    for path, fallback in studio_fallbacks(options_text, options).items():
        if path not in excluded:
            owned.setdefault(path, fallback)

    targets: dict[str, str | None] = {}
    used: set[str] = set()
    for path in owned:
        if path in drop:
            targets[path] = None
            used.add(path)
            continue
        if path in dock:
            if not design:
                raise DeriveError(f"derive.dock.{path}: the entry names no dock design")
            targets[path] = f"dock.{design}.{text(dock[path], f'derive.dock.{path}')}"
            used.add(path)
        elif path.startswith("iris.dock."):
            # Ryoku's dock holds these, so a value under the item's prefix would be read by nothing.
            raise DeriveError(f"{origin}: {path} is a dock path; name its key in derive.dock or drop it with a reason")
        else:
            targets[path] = f"{prefix}.{path}" if prefix else path
        if not SETTING.fullmatch(targets[path]) or protected_setting(targets[path]):
            raise DeriveError(f"{origin}: {path} lands on {targets[path]!r}, a setting presets may not write")
    theme_id_key = f"{prefix}.iris.appearance.themeId" if prefix else "iris.appearance.themeId"

    result = Extraction(presets=[])
    for index, theme in enumerate(curated):
        where = f"{origin}: curated[{index}]"
        theme = check_keys(theme, THEME_KEYS, where, {"id", "name", "values"})
        ident = text(theme["id"], f"{where}.id")
        name = text(theme["name"], f"{where}.name")
        values = _values(theme["values"], f"{where} ({ident}).values")
        for path in sorted(set(values) - set(owned)):
            result.warnings.append(f"{where} ({ident}): {path} is not a theme path; upstream's apply leaves it out too")
        settings = {}
        for path, fallback in owned.items():
            if targets[path] is not None:
                settings[targets[path]] = values.get(path, fallback)
        settings[theme_id_key] = ident
        description = text(theme.get("description", ""), f"{where}.description").strip()
        if not description and isinstance(theme.get("tags"), list):
            description = ", ".join(str(tag) for tag in theme["tags"]).capitalize() + "."
        author = theme.get("author")
        if isinstance(author, str) and author.strip():
            description = f"{description} By {author.strip()}.".strip()
        result.presets.append(Preset(slug(ident), name, dict(sorted(settings.items())), description))
    for name, table in (("drop", drop), ("dock", dock)):
        for path in sorted(set(table) - used):
            result.warnings.append(f"derive.{name}.{path}: matches no theme path")
    return result
