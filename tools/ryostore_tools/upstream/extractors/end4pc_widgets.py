"""end4-pC `WidgetsLoader.qml`: the desktop widget layer's `Repeater` model.

The model is an array of `{ key, alwaysOnLock? }` records. Each key is wired to
its face by a `case "<key>": return <componentId>` line and a
`Component { id: <componentId>; <Face> { ... } }` block, and the face file
`<Face>.qml` lives under `widgets/` beside the loader. Every record becomes a
roster widget whose `face` is that file's upstream path, so the item's widget
host can build it. A key without its case, component or face file is a warning
and the widget is left out; a face file nothing lists is a warning too.
"""
from __future__ import annotations

import re

from .jsliteral import LiteralError, _Parser
from .model import DEFAULT_ICON, DeriveError, Extraction, Widget, check_keys, join, parent, sentence, text

OUTPUT = "roster"
ENTRY_KEYS: set[str] = set()
KEYS = {"key", "alwaysOnLock"}
MODEL = re.compile(r"\bRepeater\s*\{\s*model\s*:")
CASE = r'case\s+"{key}"\s*:\s*return\s+([A-Za-z_]\w*)'
COMPONENT = r"\bComponent\s*\{{\s*id\s*:\s*{id}\s*;?\s*([A-Z]\w*)\s*\{{"


def extract(source, entry: dict) -> Extraction:
    origin = entry["from"]
    path = source.file(origin, entry.get("local"))
    try:
        content = path.read_text(encoding="utf-8")
    except (OSError, UnicodeDecodeError) as error:
        raise DeriveError(f"{origin}: {error}") from error
    found = list(MODEL.finditer(content))
    if len(found) != 1:
        raise DeriveError(f"{origin}: expected exactly one `Repeater {{ model: [...] }}`, found {len(found)}")
    try:
        records = _Parser(content, found[0].end()).value()
    except (LiteralError, ValueError, IndexError) as error:
        raise DeriveError(f"{origin}: Repeater model: {error}") from error
    if not isinstance(records, list) or not records:
        raise DeriveError(f"{origin}: the Repeater model is not a non-empty array")
    widgets_dir = path.parent / "widgets"
    faces = {p.stem: p for p in widgets_dir.rglob("*.qml")} if widgets_dir.is_dir() else {}
    base = join(parent(origin), "widgets")
    result = Extraction(widgets=[])
    used: set[str] = set()
    for index, record in enumerate(records):
        label = f"{origin}: model[{index}]"
        check_keys(record, KEYS, label, {"key"})
        key = text(record["key"], f"{label}.key")
        if "alwaysOnLock" in record and not isinstance(record["alwaysOnLock"], bool):
            raise DeriveError(f"{label}.alwaysOnLock: expected a boolean")
        case = re.search(CASE.format(key=re.escape(key)), content)
        component = re.search(COMPONENT.format(id=re.escape(case[1])), content) if case else None
        face = faces.get(component[1]) if component else None
        if face is None:
            result.warnings.append(f"{label} ({key}): no face wired to it; widget left out")
            continue
        used.add(face.stem)
        relative = face.relative_to(widgets_dir).as_posix()
        result.widgets.append(Widget(key, sentence(key), DEFAULT_ICON, [], join(base, relative),
                                     {"face": join(base, relative)}))
    for stem, face in sorted(faces.items()):
        if stem.endswith("Widget") and not stem.startswith("Abstract") and stem not in used:
            result.warnings.append(f"{join(base, face.relative_to(widgets_dir).as_posix())}: widget face is not in the loader")
    return result
