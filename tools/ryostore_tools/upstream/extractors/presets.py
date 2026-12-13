"""Upstream style presets (JSON files) to Ryoku `preset` data.

Each preset is flattened to dotted keys. A key is either mapped to a Ryoku
setting by the entry's `settings` table, dropped by an entry `drop` prefix (with
its reason), or dropped because it is palette, light/dark or design data, which
presets never carry. Anything else fails, so a new upstream key is never lost.
"""
from __future__ import annotations

import re

from ...platform import protected_setting
from .model import DeriveError, Extraction, Preset, load_json, slug, text

OUTPUT = "preset"
ENTRY_KEYS = {"name", "settings", "drop"}
PALETTE_WORDS = {
    "palette", "theme", "themes", "color", "colors", "colour", "colours", "colorscheme", "colorScheme",
    "scheme", "matugen", "mode", "dark", "light", "darkMode", "lightMode", "design",
}
SETTING = re.compile(r"[A-Za-z][A-Za-z0-9_]*(?:\.[A-Za-z][A-Za-z0-9_]*)*")


def _flatten(value: dict, prefix: str = "") -> dict:
    out = {}
    for key, item in value.items():
        dotted = f"{prefix}.{key}" if prefix else key
        if isinstance(item, dict) and item:
            out.update(_flatten(item, dotted))
        else:
            out[dotted] = item
    return out


def _table(entry: dict, name: str) -> dict[str, str]:
    table = entry.get(name, {})
    if not isinstance(table, dict) or any(not isinstance(k, str) or not isinstance(v, str) or not v.strip() for k, v in table.items()):
        raise DeriveError(f"derive.{name}: expected an object of strings")
    return table


def extract(source, entry: dict) -> Extraction:
    mapping, drop = _table(entry, "settings"), _table(entry, "drop")
    for target in mapping.values():
        if not SETTING.fullmatch(target) or protected_setting(target):
            raise DeriveError(f"derive.settings: {target!r} is not a setting a preset may write")
    name_key = text(entry.get("name", "name"), "derive.name")
    result = Extraction(presets=[])
    for path in source.files(entry["from"], entry.get("local")):
        label = f"{entry['from']} ({path.name})"
        value = load_json(path, label)
        if not isinstance(value, dict):
            raise DeriveError(f"{label}: expected an object")
        name = value.pop(name_key, None)
        if not isinstance(name, str) or not name.strip():
            raise DeriveError(f"{label}: missing {name_key!r}")
        settings = {}
        for key, item in _flatten(value).items():
            if key in mapping:
                settings[mapping[key]] = item
            elif not any(key == p or key.startswith(p + ".") for p in drop) and not set(key.split(".")) & PALETTE_WORDS:
                raise DeriveError(f"{label}: key {key!r} is neither mapped nor dropped")
        result.presets.append(Preset(slug(path.stem), name, settings))
    return result
