from __future__ import annotations

import hashlib
import json
from pathlib import Path
import re

from .security import safe_relative


RESERVED = {
    "SUPER+W": {"id": "shell.wallpaper", "command": ["ryogami", "wallpaper", "ui"]},
    "SUPER+V": {"id": "shell.clipboard", "command": ["ryoku-shell", "clipboard"]},
    "SUPER+ESCAPE": {"id": "shell.quicksettings", "command": ["ryoku-shell", "quicksettings"]},
    "SUPER+COMMA": {"id": "shell.settings", "command": ["ryoku-shell", "hub", "open"]},
    "SUPER+PERIOD": {"id": "shell.subshellSettings", "command": ["ryoku-shell", "subshell-settings"]},
}
# Every platform chord; an item may record but never bind one. Component kinds reach these routes through Ryoku.
PLATFORM = RESERVED | {
    "SUPER+SPACE": {"id": "shell.launcher", "command": ["ryoku-shell", "launcher"]},
    "SUPER+K": {"id": "shell.cheatsheet", "command": ["ryoku-shell", "cheatsheet"]},
    "SUPER+TAB": {"id": "workspace.overview", "command": ["ryoku-shell", "overview"]},
    "SUPER+L": {"id": "shell.lock", "command": ["ryoku-shell", "lock"]},
}
KEYMAP_REASON = "Ryoku never installs upstream compositor keymaps; window-management defaults stay in Ryoku's provider catalogue."
LOCAL_REASON = "In-window shortcut or script line; it registers no global chord and ships with its file."
SCRIPT_SOURCES = (".qml", ".js", ".mjs")
# Wrapper types count too: any type whose name ends in GlobalShortcut, CustomShortcut or IpcHandler
# (`CompositorGlobalShortcut`, `BusIpcHandler`, `Hyprland.GlobalShortcut`).
# `InternalIpc.Handler` is caelestia's inline component over IpcHandler.
GLOBAL_DEFINITION = re.compile(r"\b(?:\w*(?:GlobalShortcut|CustomShortcut|IpcHandler)|InternalIpc\.Handler)\b")


def compositor_keymap(path: str) -> bool:
    return not path.endswith(SCRIPT_SOURCES)


def needs_decision(path: str, definition: str) -> bool:
    """Only QML global shortcut and IPC definitions need a ported or excluded decision."""
    return not compositor_keymap(path) and bool(GLOBAL_DEFINITION.search(definition))


def auto_disposition(path: str, definition: str) -> tuple[str, str] | None:
    if compositor_keymap(path):
        return "excluded", KEYMAP_REASON
    if not needs_decision(path, definition):
        return "excluded", LOCAL_REASON
    return None


def classify(ledger: dict) -> dict:
    """The ledger with every `unported` row that needs no decision moved to its standing exclusion."""
    definitions = {row["id"]: (source["path"], row["definition"]) for source in ledger["sources"] for row in source["inventory"]}
    bindings = []
    for row in ledger["bindings"]:
        automatic = auto_disposition(*definitions[row["sourceId"]]) if row.get("status") == "unported" and row.get("sourceId") in definitions else None
        bindings.append(dict(row, status=automatic[0], reason=automatic[1]) if automatic else row)
    return dict(ledger, bindings=bindings)


def normalize_chord(chord: str) -> str:
    aliases = {"MOD": "SUPER", "MOD4": "SUPER", "META": "SUPER", "WIN": "SUPER", "ESC": "ESCAPE", ",": "COMMA", ".": "PERIOD", "CONTROL": "CTRL"}
    parts = [aliases.get(p.strip().upper(), p.strip().upper()) for p in chord.split("+") if p.strip()]
    modifiers = [p for p in ("SUPER", "CTRL", "ALT", "SHIFT") if p in parts]
    return "+".join(modifiers + [p for p in parts if p not in modifiers])


DECLARATIONS = re.compile(r"\b(?:\w*(GlobalShortcut|CustomShortcut|IpcHandler)|InternalIpc\.(Handler))\s*\{")
DECLARED = {"GlobalShortcut": "name", "CustomShortcut": "name", "IpcHandler": "target", "Handler": "target"}
SHORTCUT_OBJECT = re.compile(r"\b(?:\w*GlobalShortcut|\w*CustomShortcut|Shortcut)\s*\{")


def _block_end(text: str, start: int) -> int:
    """Index just past the `}` closing the `{` at `start`, skipping strings and comments."""
    depth, index = 0, start
    while index < len(text):
        char = text[index]
        if char in "\"'`":
            index += 1
            while index < len(text) and text[index] != char:
                index += 2 if text[index] == "\\" else 1
        elif text.startswith("//", index):
            index = text.find("\n", index)
            index = len(text) if index < 0 else index
        elif text.startswith("/*", index):
            index = text.find("*/", index + 2)
            index = len(text) if index < 0 else index + 1
        elif char == "{":
            depth += 1
        elif char == "}":
            depth -= 1
            if depth == 0:
                return index + 1
        index += 1
    return len(text)


def _own_text(body: str) -> str:
    """A block's body without its nested blocks, so a child's `name:` or `target:` is not the parent's."""
    result, index = [], 1
    while index < len(body) - 1:
        char = body[index]
        if char == "{":
            index += _block_end(body[index:], 0)
            continue
        if body.startswith(("//", "/*"), index):
            end = body.find("\n" if body[index + 1] == "/" else "*/", index + 2)
            index = len(body) - 1 if end < 0 else end + (0 if body[index + 1] == "/" else 2)
            continue
        if char in "\"'`":
            end = index + 1
            while end < len(body) and body[end] != char:
                end += 2 if body[end] == "\\" else 1
            result.append(body[index:end + 1])
            index = end + 1
            continue
        result.append(char)
        index += 1
    return "".join(result)


def declarations(text: str) -> dict[int, dict]:
    """Line -> the global shortcut `name` or IPC `target` declared by the object opening there, in any
    declaration form: a bare object, a property binding (`property IpcHandler h: IpcHandler { ... }`) or a
    list element. A value that is not a string literal is kept as written, for review."""
    found = {}
    for match in DECLARATIONS.finditer(text):
        line = text.count("\n", 0, match.start()) + 1
        if line in found:
            continue
        brace = match.end() - 1
        body = _own_text(text[brace:brace + _block_end(text[brace:], 0)])
        field = DECLARED[match[1] or match[2]]
        value = re.search(rf"(?:^|[\s;{{]){field}\s*:\s*(\"[^\"\n]*\"|'[^'\n]*'|[^;\n}}]+)", body)
        raw = value[1].strip() if value else ""
        found[line] = {field: raw[1:-1] if raw[:1] in "\"'" and raw[-1:] == raw[:1] else raw}
    return found


def binding_inventory(path: str, data: bytes) -> list[dict]:
    if b"\0" in data:
        return []
    text = data.decode("utf-8", errors="replace")
    rows = []
    occurrences = {}
    has_shortcuts = bool(SHORTCUT_OBJECT.search(text))
    declared = declarations(text) if path.endswith(SCRIPT_SOURCES) else {}
    variables = dict(re.findall(r"(?m)^\s*set\s+(\$\w+)\s+(\S+)\s*$", text))
    sequence_chords = {}
    for match in re.finditer(r'''\bsequences?\s*:\s*(\[[^\]]*\]|"[^"\n]*"|'[^'\n]*')''', text):
        line = text.count("\n", 0, match.start()) + 1
        sequence_chords[line] = [normalize_chord(value) for value in re.findall(r'''["']([^"']+)["']''', match[1])]
    for number, line in enumerate(text.splitlines(), 1):
        stripped = line.strip()
        if not stripped or stripped.startswith(("//", "#", "--")):
            continue
        qml_binding = number in declared or SHORTCUT_OBJECT.search(stripped) or (has_shortcuts and re.search(r"\bsequences?\s*:", stripped))
        sway = re.match(r"bind(?:sym|code)\s+((?:--\S+\s+)*)(\S+)", stripped)
        mango = re.match(r"bind\w*\s*=\s*([^,]*),\s*([^,]*),", stripped)
        is_binding = bool(sway or mango) or any(term in stripped for term in ("hl.bind(", "o.bind(")) or bool(qml_binding) or bool(re.match(r"[\w+.,:-]+(?:\s+[^{}]*)?\s*\{", stripped) and ("+" in stripped.split()[0] or stripped.startswith(("Print", "XF86"))))
        if not is_binding:
            continue
        chord = ""
        lua = re.search(r'(?:mainMod\s*\.\.\s*)?["\']([^"\']+)["\']', stripped)
        if sway:
            value = sway[2]
            for _ in range(len(variables)):
                replaced = re.sub(r"\$\w+", lambda m: variables.get(m[0], m[0]), value)
                if replaced == value:
                    break
                value = replaced
            if "$" not in value and stripped.startswith("bindsym"):
                chord = normalize_chord(value)
        elif mango:
            modifiers = mango[1].strip()
            value = ("" if modifiers.upper() == "NONE" else modifiers + "+") + mango[2].strip()
            if "$" not in value:
                chord = normalize_chord(value)
        elif any(call in stripped for call in ("hl.bind(", "o.bind(")) and lua:
            chord = normalize_chord(("SUPER+" if lua[0].startswith("mainMod") else "") + lua[1])
        elif "{" in stripped and "+" in stripped.split()[0]:
            chord = normalize_chord(stripped.split()[0])
        chords = sequence_chords.get(number, [])
        if chords:
            chord = chords[0]
        occurrence = occurrences.get(stripped, 0)
        occurrences[stripped] = occurrence + 1
        record = {"id": hashlib.sha256((path + "\0" + stripped + "\0" + str(occurrence)).encode()).hexdigest()[:16], "source": path, "line": number, "chord": chord, "definition": stripped}
        record.update(declared.get(number, {}))
        if len(chords) > 1:
            record["chords"] = chords
        rows.append(record)
    return rows


def ledger_problems(value: dict, *, acceptance: bool = False) -> list[str]:
    errors = []
    if not isinstance(value, dict) or set(value) != {"schema", "sources", "bindings"} or type(value.get("schema")) is not int or value.get("schema") != 1:
        return ["Invalid keybinding ledger schema"]
    if not isinstance(value["sources"], list) or not isinstance(value["bindings"], list):
        return ["Expected keybinding sources and bindings arrays"]
    automatic = set()
    if acceptance:
        try:
            automatic = {row["id"] for row, classed in zip(value["bindings"], classify(value)["bindings"]) if classed is not row}
        except (KeyError, TypeError, AttributeError):
            pass
    seen = set()
    for row in value["bindings"]:
        if not isinstance(row, dict) or not all(k in row for k in ("id", "chord", "command", "status", "reason")):
            errors.append("Every keybinding needs id, chord, command, status and reason")
            continue
        if not isinstance(row["id"], str) or not row["id"] or row["id"] in seen:
            errors.append("Keybinding ids must be unique")
            continue
        seen.add(row["id"])
        if "sourceId" in row and (not isinstance(row["sourceId"], str) or not row["sourceId"]):
            errors.append(f"{row['id']}: invalid source definition id")
        if not isinstance(row["chord"], str) or not isinstance(row["command"], list) or any(not isinstance(s, str) or not s for s in row["command"]):
            errors.append(f"{row['id']}: invalid chord/command")
            continue
        chord = normalize_chord(row["chord"])
        if chord in RESERVED and (row["command"] != RESERVED[chord]["command"] or row["status"] != "platform"):
            errors.append(f"{row['id']}: {chord} is reserved for Ryoku")
        elif chord in PLATFORM and row["status"] == "ported":
            errors.append(f"{row['id']}: {chord} is a Ryoku platform chord; items must not bind it")
        if row["status"] not in ("platform", "ported", "excluded", "unported") or not isinstance(row["reason"], str) or not row["reason"].strip():
            errors.append(f"{row['id']}: disposition and reason required")
        if row["status"] in ("platform", "ported") and not row["command"]:
            errors.append(f"{row['id']}: ported binding needs its real command")
        if acceptance and row["status"] == "unported" and row["id"] not in automatic:
            errors.append(f"{row['id']}: upstream binding remains unported")
    for source in value["sources"]:
        if not isinstance(source, dict) or set(source) != {"path", "sha256", "inventory"} or not isinstance(source.get("inventory"), list) or not re.fullmatch(r"[0-9a-f]{64}", str(source.get("sha256", ""))):
            errors.append("Every binding source needs its digest and complete inventory")
            continue
        if not isinstance(source["path"], str) or not safe_relative(source["path"]):
            errors.append("Binding source paths must be relative and safe")
        for row in source["inventory"]:
            if not isinstance(row, dict) or not all(k in row for k in ("id", "source", "line", "chord", "definition")) or row["source"] != source["path"]:
                errors.append("Invalid binding inventory record")
    for chord, action in RESERVED.items():
        if not any(r.get("id") == action["id"] and r.get("chord") and normalize_chord(r["chord"]) == chord and r.get("command") == action["command"] and r.get("status") == "platform" for r in value["bindings"] if isinstance(r, dict)):
            errors.append(f"Document the reserved Ryoku action {action['id']} on {chord}")
    return errors


def reviewed_source(ledger: dict, path: str, content: bytes) -> bool:
    if ledger_problems(ledger):
        return False
    source = next((s for s in ledger["sources"] if s["path"] == path), None)
    if not source or source["sha256"] != hashlib.sha256(content).hexdigest() or source["inventory"] != binding_inventory(path, content):
        return False
    ports = {r.get("sourceId"): r for r in ledger["bindings"] if r.get("sourceId")}
    return all(not needs_decision(path, row["definition"]) or (row["id"] in ports and ports[row["id"]]["status"] != "unported")
               for row in source["inventory"])


def reserved_registrations(path: str, content: bytes) -> list[str]:
    return sorted({chord for row in binding_inventory(path, content) for chord in row.get("chords", [row["chord"]]) if chord in PLATFORM})


def item_keybinding_problems(item: Path, *, acceptance: bool = False) -> list[str]:
    path = item / "data/keybindings.json"
    if not path.exists():
        return []
    try:
        return ledger_problems(json.loads(path.read_text()), acceptance=acceptance)
    except (OSError, ValueError) as error:
        return [f"Cannot read keybinding ledger: {error}"]
