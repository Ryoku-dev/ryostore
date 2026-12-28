"""iNiR `widgets.list`: one widget id per line, each with a folder beside the list.

The folder's `widget.json` names the widget, its icon and the sizes it draws.
"""
from __future__ import annotations

import json
import re

from .model import DEFAULT_ICON, DeriveError, Extraction, Widget, join, parent, sentence

OUTPUT = "roster"
ENTRY_KEYS: set[str] = set()
ID = re.compile(r"[A-Za-z][A-Za-z0-9_]*")


def extract(source, entry: dict) -> Extraction:
    origin = entry["from"]
    path = source.file(origin, entry.get("local"))
    try:
        lines = path.read_text(encoding="utf-8").splitlines()
    except (OSError, UnicodeDecodeError) as error:
        raise DeriveError(f"{origin}: {error}") from error
    result = Extraction(widgets=[])
    base = parent(origin)
    listed: list[str] = []
    for number, line in enumerate(lines, 1):
        value = line.strip()
        if not value or value.startswith("#"):
            continue
        if not ID.fullmatch(value):
            raise DeriveError(f"{origin}:{number}: unrecognised line {line!r}")
        if value in listed:
            raise DeriveError(f"{origin}:{number}: duplicate widget {value!r}")
        listed.append(value)
    if not listed:
        raise DeriveError(f"{origin}: lists no widgets")
    for widget_id in listed:
        if not (path.parent / widget_id).is_dir():
            result.warnings.append(f"{origin}: {widget_id} has no folder; widget left out")
            continue
        manifest = path.parent / widget_id / "widget.json"
        try:
            told = json.loads(manifest.read_text(encoding="utf-8")) if manifest.exists() else {}
            name, icon, sizes = told.get("name", sentence(widget_id)), told.get("icon", DEFAULT_ICON), told.get("sizes", [])
        except (OSError, ValueError, AttributeError) as error:
            raise DeriveError(f"{join(base, widget_id)}/widget.json: {error}") from error
        if not isinstance(name, str) or not isinstance(icon, str) or not isinstance(sizes, list) \
                or any(not isinstance(size, str) for size in sizes):
            raise DeriveError(f"{join(base, widget_id)}/widget.json: unexpected name, icon or sizes")
        result.widgets.append(Widget(widget_id, name, icon, sizes, join(base, widget_id)))
    for folder in sorted(p.name for p in path.parent.iterdir() if p.is_dir() and p.name not in listed):
        result.warnings.append(f"{join(base, folder)}: widget folder is not in {origin}")
    return result
