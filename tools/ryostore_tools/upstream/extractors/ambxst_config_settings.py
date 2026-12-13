"""Ambxst's config defaults to one Ryoku settings descriptor.

Ambxst keeps every domain's defaults in `config/defaults/<domain>.js`, a
`.pragma library` file holding `var data = {...}`. Each domain becomes a page
(in file order); a nested object becomes a section of its page. A key's control
follows its default's type: a boolean is a toggle, an integer a stepper, a
fractional number a slider, a string a text field, or a segmented control when
`options` lists its values. Number ranges default to 0..max(10, 4 × default)
for steppers and 0..1 for sliders (0..4 × default past 1), mirrored for
negative defaults; `ranges` overrides them. `defaults` replaces a default the
port ships differently.

`prefix` is the shell.json prefix the values live under (`store = "shell"`);
without it the values stay in the item's own settings file. `skip` leaves whole
domain files out and `hide` leaves keys out (dotted prefixes or globs), each
with a reason. A list, null or empty object that is not hidden fails the run, so
a new upstream key is never dropped silently. `extra` holds hand-written pages
for settings the port adds; a page whose id matches a derived page appends its
rows (and sections) there, any other is added after the derived pages.
"""
from __future__ import annotations

import fnmatch
import re

from ...datakinds import settings_problems
from .jsliteral import LiteralError, read_var
from .model import DeriveError, Extraction, Settings, sentence, text
from .presets import SETTING, _table

OUTPUT = "settings"
ENTRY_KEYS = {"prefix", "name", "skip", "hide", "options", "defaults", "ranges", "extra"}
STEM = "settings"
VARIABLE = "data"
DOMAIN = re.compile(r"[A-Za-z][A-Za-z0-9_]*")


def _object(entry: dict, name: str) -> dict:
    value = entry.get(name, {})
    if not isinstance(value, dict) or any(not isinstance(key, str) for key in value):
        raise DeriveError(f"derive.{name}: expected an object keyed by dotted setting")
    return value


def _hidden(key: str, hide: dict[str, str]) -> str | None:
    for pattern in hide:
        if key == pattern or key.startswith(pattern + ".") or fnmatch.fnmatchcase(key, pattern):
            return pattern
    return None


def _leaves(value: dict, path: tuple[str, ...]):
    for key, item in value.items():
        if not DOMAIN.fullmatch(key):
            raise DeriveError(f"{'.'.join(path)}: {key!r} is not a setting name")
        if isinstance(item, dict) and item:
            yield from _leaves(item, path + (key,))
        else:
            yield path + (key,), item


def _range(default: float, slider: bool) -> list:
    if slider:
        reach = 1.0 if abs(default) <= 1 else abs(default) * 4
    else:
        reach = int(max(10, abs(default) * 4))
    return [-reach if default < 0 else 0, reach]


def _label(name: str) -> str:
    """`shadowXOffset` -> `Shadow x offset` (a capital run before a word splits)."""
    return sentence(re.sub(r"([A-Z])(?=[A-Z][a-z])", r"\1 ", name))


def _row(key: str, parts: tuple[str, ...], default: object, entry_tables: dict, label: str) -> dict:
    options, ranges = entry_tables["options"], entry_tables["ranges"]
    row: dict = {"id": "-".join(parts), "label": _label(parts[-1]), "key": key}
    if isinstance(default, bool):
        row.update(default=default, control="toggle")
    elif isinstance(default, (int, float)):
        slider = isinstance(default, float)
        low, high = ranges.get(key, _range(default, slider))
        row.update(default=default, control="slider" if slider else "stepper", min=low, max=high)
    elif isinstance(default, str):
        row["default"] = default
        if key in options:
            row.update(control="segmented", options=options[key])
        else:
            row["control"] = "text"
    else:
        raise DeriveError(f"{label}: {key!r} defaults to {default!r}, which no control edits; hide it with a reason")
    return row


def extract(source, entry: dict) -> Extraction:
    skip, hide = _table(entry, "skip"), _table(entry, "hide")
    options, defaults, ranges = _object(entry, "options"), _object(entry, "defaults"), _object(entry, "ranges")
    for key, values in options.items():
        if not isinstance(values, list) or not values:
            raise DeriveError(f"derive.options.{key}: expected a non-empty array")
    for key, bounds in ranges.items():
        if not isinstance(bounds, list) or len(bounds) != 2 or any(isinstance(b, bool) or not isinstance(b, (int, float)) for b in bounds):
            raise DeriveError(f"derive.ranges.{key}: expected [min, max]")
    prefix = text(entry.get("prefix", ""), "derive.prefix")
    if prefix and not SETTING.fullmatch(prefix):
        raise DeriveError(f"derive.prefix: {prefix!r} is not a dotted shell.json key")
    name = text(entry.get("name", "Settings"), "derive.name").strip()
    if not name:
        raise DeriveError("derive.name: empty")

    result = Extraction(settings=[])
    tables = {"options": options, "ranges": ranges}
    seen: set[str] = set()
    used_hide: set[str] = set()
    pages = []
    for path in source.files(entry["from"], entry.get("local")):
        domain = path.name.removesuffix(".js")
        label = f"{entry['from']} ({path.name})"
        if not path.name.endswith(".js") or not DOMAIN.fullmatch(domain):
            raise DeriveError(f"{label}: expected <domain>.js")
        if domain in skip:  # skipped domains may be left out of the item, so no unmatched-skip warning
            continue
        try:
            data = read_var(path.read_text(encoding="utf-8"), VARIABLE)
        except (OSError, UnicodeDecodeError, LiteralError) as error:
            raise DeriveError(f"{label}: {error}") from error
        if not isinstance(data, dict):
            raise DeriveError(f"{label}: `{VARIABLE}` must be an object")
        rows, sections = [], []
        for parts, default in _leaves(data, (domain,)):
            key = ".".join(parts)
            seen.add(key)
            pattern = _hidden(key, hide)
            if pattern is not None:
                used_hide.add(pattern)
                continue
            if key in defaults:
                if type(defaults[key]) is not type(default) and not (
                        isinstance(default, (int, float)) and not isinstance(default, bool)
                        and isinstance(defaults[key], (int, float)) and not isinstance(defaults[key], bool)):
                    raise DeriveError(f"derive.defaults.{key}: expected the type of upstream's default {default!r}")
                default = defaults[key]
            row = _row(key, parts, default, tables, label)
            if len(parts) > 2:
                section = "-".join(parts[1:-1])
                if section not in [s["id"] for s in sections]:
                    sections.append({"id": section, "title": _label(" ".join(parts[1:-1]))})
                row["section"] = section
            rows.append(row)
        if rows:
            page = {"id": domain, "title": _label(domain)}
            if sections:
                page["sections"] = sections
            page["rows"] = rows
            pages.append(page)

    for key in sorted(set(hide) - used_hide):
        result.warnings.append(f"derive.hide.{key}: matches no config default")
    for table, label in ((options, "options"), (defaults, "defaults"), (ranges, "ranges")):
        for key in sorted(set(table) - seen):
            result.warnings.append(f"derive.{label}.{key}: matches no config default")
    extra = entry.get("extra", [])
    if not isinstance(extra, list) or any(not isinstance(page, dict) or not isinstance(page.get("id"), str) for page in extra):
        raise DeriveError("derive.extra: expected an array of pages with an id")
    for page in extra:
        derived = next((p for p in pages if p["id"] == page["id"]), None)
        if derived is None:
            pages.append(page)
            continue
        unknown = sorted(set(page) - {"id", "title", "sections", "rows"})
        if unknown:
            raise DeriveError(f"derive.extra.{page['id']}: {unknown[0]!r} cannot change a derived page")
        if not isinstance(page.get("rows", []), list) or not isinstance(page.get("sections", []), list):
            raise DeriveError(f"derive.extra.{page['id']}: rows and sections must be arrays")
        if page.get("sections"):
            derived["sections"] = [*derived.get("sections", []), *page["sections"]]
            derived["rows"] = derived.pop("rows")  # keep rows last
        derived["rows"] = [*derived["rows"], *page.get("rows", [])]
    if not pages:
        raise DeriveError(f"{entry['from']}: no setting is left to show")
    descriptor = {"schema": 1, "store": "shell" if prefix else "item"}
    if prefix:
        descriptor["prefix"] = prefix
    descriptor["pages"] = pages
    problems = settings_problems(descriptor)
    if problems:
        raise DeriveError(f"{entry['from']}: {problems[0]}")
    result.settings.append(Settings(STEM, name, descriptor))
    return result
