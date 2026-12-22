"""ii (end-4 / p3drovfx) `WidgetsRegistry.qml`: the `builtinWidgets` array."""
from __future__ import annotations

from .jsliteral import ResolvedUrl
from .model import DEFAULT_ICON, DeriveError, Extraction, Widget, check_keys, join, literal, parent, text

OUTPUT = "roster"
ENTRY_KEYS: set[str] = set()
KEYS = {"widgetId", "name", "category", "qmlPath", "icon", "description", "configPage", "styleOverride"}


def extract(source, entry: dict) -> Extraction:
    origin = entry["from"]
    path = source.file(origin, entry.get("local"))
    widgets = literal(path, "builtinWidgets", origin)
    if not isinstance(widgets, list) or not widgets:
        raise DeriveError(f"{origin}: `builtinWidgets` is not a non-empty array")
    result = Extraction(widgets=[])
    base = parent(origin)
    for index, spec in enumerate(widgets):
        label = f"{origin}: builtinWidgets[{index}]"
        check_keys(spec, KEYS, label, {"widgetId", "name", "qmlPath"})
        widget_id = text(spec["widgetId"], f"{label}.widgetId")
        name = text(spec["name"], f"{label}.name")
        url = spec["qmlPath"]
        if not isinstance(url, ResolvedUrl):
            raise DeriveError(f"{label}.qmlPath: expected Qt.resolvedUrl(\"...\"), found {url!r}")
        # ii's faces draw their own round card; Ryoku's plate behind one shows as a second frame
        extra = {"style": "original"}
        if "category" in spec:
            extra["category"] = text(spec["category"], f"{label}.category")
        if spec.get("configPage"):
            extra["configPage"] = text(spec["configPage"], f"{label}.configPage")
        icon = text(spec["icon"], f"{label}.icon") if "icon" in spec else DEFAULT_ICON
        if "description" in spec:
            text(spec["description"], f"{label}.description")
        if not (path.parent / url.path).is_file():
            result.warnings.append(f"{label} ({widget_id}): face {url.path} is missing; widget left out")
            continue
        result.widgets.append(Widget(widget_id, name, icon, [], join(base, url.path), extra))
    return result
