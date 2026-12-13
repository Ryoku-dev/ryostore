"""MacShell `MacWidgets.qml`: `typeNames` (id -> label) and `sizeNames`; each type
draws from `<Type>Widget.qml` beside the file."""
from __future__ import annotations

from .model import DEFAULT_ICON, DeriveError, Extraction, Widget, join, literal, parent, text

OUTPUT = "roster"
ENTRY_KEYS: set[str] = set()


def extract(source, entry: dict) -> Extraction:
    origin = entry["from"]
    path = source.file(origin, entry.get("local"))
    types = literal(path, "typeNames", origin)
    sizes = literal(path, "sizeNames", origin)
    for name, value in (("typeNames", types), ("sizeNames", sizes)):
        if not isinstance(value, dict) or not value:
            raise DeriveError(f"{origin}: `{name}` is not a non-empty object")
        for key, label in value.items():
            text(label, f"{origin}: {name}.{key}")
    result = Extraction(widgets=[])
    for widget_id, label in types.items():
        face = widget_id[:1].upper() + widget_id[1:] + "Widget.qml"
        if not (path.parent / face).is_file():
            result.warnings.append(f"{origin}: {widget_id} has no {face}; widget left out")
            continue
        result.widgets.append(Widget(widget_id, label, DEFAULT_ICON, list(sizes), join(parent(origin), face)))
    return result
