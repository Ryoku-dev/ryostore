"""Watch lists: names the bot reads at upstream's head and compares with a ledger the item keeps.

A name upstream has and the ledger lacks is one conflict per watch, settled by adding the ledger row.
A ledger row upstream no longer has is only a warning. Watches read text; nothing upstream runs.
"""

from __future__ import annotations

import json
import re

from .model import UpstreamError, read_json
from .transform import _mask

CODE = re.compile(r"\.(qml|js|mjs)$")
MARKERS = (("Directories.inir", "inir", r"(?<![\w./-])"), ("Directories.accelPath", "accel", r"(?<![\w./-])"),
           ("accel-run", "accel", r"(?<!\w)"), ("ShellExec.inir([", "inir", r"(?<!\w)"))
AFTER_QUOTE = re.compile(r"""^\s*(?:["'`]\s*\)?)?\s*,\s*(?:"([^"\n]+)"|'([^'\n]+)')""")
BARE_QUOTE = re.compile(r"""^\s*(?:"([^"\n]+)"|'([^'\n]+)')""")
OPTION = re.compile(r"^\s*property\s+[\w<>, .]+?\s+(\w+)\s*[:=]")
SETTINGS, HELPERS = "data/settings-map.json", "data/helper-contract.json"


def option_paths(text: str) -> list[str]:
    """The dotted `property <type> name: ...` tree of a JsonObject file, with comments and strings skipped."""
    names, stack, depth, block = [], [], 0, False
    for raw in text.splitlines():
        line, quote = [], ""
        i, n = 0, len(raw)
        while i < n:
            ch = raw[i]
            if block:
                if ch == "*" and i + 1 < n and raw[i + 1] == "/":
                    block, i = False, i + 2
                    continue
                i += 1
                continue
            if quote:
                if ch == "\\":
                    i += 2
                elif ch == quote:
                    quote = ""
                i += 1
                continue
            if ch == "/" and i + 1 < n and raw[i + 1] == "/":
                break
            if ch == "/" and i + 1 < n and raw[i + 1] == "*":
                block, i = True, i + 2
                continue
            if ch in "\"'":
                quote = ch
            else:
                line.append(ch)
            i += 1
        line = "".join(line)
        opened, depth = depth, depth + line.count("{") - line.count("}")
        while stack and depth <= stack[-1][1]:
            stack.pop()
        if match := OPTION.match(line):
            prefix = ".".join(name for name, _ in stack)
            if depth > opened and ("JsonObject {" in line or "JsonAdapter {" in line):
                stack.append((match[1], opened))
            else:
                names.append(f"{prefix}.{match[1]}" if prefix else match[1])
    return names


def covered(name: str, rows: list[str]) -> bool:
    return any(row == name or (row.endswith("**") and name.startswith(row[:-2])) for row in rows)


def _texts(sources, wanted: dict[str, set[str]]) -> dict[tuple[str, str], bytes]:
    """Bytes of the wanted upstream files at each head, through the same verified snapshot the merge reads."""
    out: dict[tuple[str, str], bytes] = {}
    for repo, paths in wanted.items():
        source = sources[repo]
        listing = source.files(source.head)
        source.prefetch(source.head, [p for p in paths if p in listing])
        for path in sorted(paths):
            if path not in listing:
                continue
            try:
                data = source.read(source.head, path)
            except UpstreamError:
                continue
            if data is not None:
                out[(repo, path)] = data
    return out


def _split_lists(items: list[str], conflicts: list, warnings: list, ledger: str, what: str) -> None:
    if items:
        conflicts.append({"ledger": ledger, "reason": f"{len(items)} {what}(s) are not in {ledger}", "items": items})


def scan_options(integration, sources, item) -> tuple[list, list]:
    conflicts, warnings, wanted, slots = [], [], {}, {}
    for repo, source in sources.items():
        for path in source.files(source.head):
            name = path.rsplit("/", 1)[-1]
            if name == "ConfigOptions.qml":
                wanted.setdefault(repo, set()).add(path)
            elif name == "plugin.json" and path.startswith("families/") and path.count("/") == 2:
                wanted.setdefault(repo, set()).add(path)
            elif name.endswith("ConfigSchema.qml") and path.startswith("families/"):
                wanted.setdefault(repo, set()).add(path)
    names: dict[str, str] = {}
    texts = _texts(sources, wanted)
    for (repo, path), data in texts.items():
        if path.endswith("plugin.json"):
            slots[path.rsplit("/", 1)[0]] = json.loads(data).get("configKey") or path.split("/")[1]
    for (repo, path), data in sorted(texts.items()):
        if path.endswith("plugin.json"):
            continue
        prefix = ""
        if path.startswith("families/"):
            prefix = f"{slots.get(path.rsplit('/', 1)[0], path.split('/')[1]).split('.')[0]}."
        for name in option_paths(data.decode(errors="replace")):
            names.setdefault(prefix + name, integration.key(repo, path))
    ledger = read_json(item, SETTINGS, None)
    rows = [row["path"] for row in (ledger or {}).get("rows", []) if isinstance(row, dict) and isinstance(row.get("path"), str)]
    _split_lists(sorted(f"{name} (from {origin})" for name, origin in names.items() if not covered(name, rows)), conflicts, warnings, SETTINGS, "upstream option path")
    ours = {row.get("path") for row in (ledger or {}).get("rows", []) if isinstance(row, dict) and row.get("ours")}  # Ryoku's, never upstream's
    gone = sorted(row for row in rows if row not in ours and not row.endswith("**") and not any(name == row or name.startswith(row + ".") for name in names))
    if gone:
        warnings.append(f"{SETTINGS}: {len(gone)} row(s) upstream no longer has: " + ", ".join(gone[:5]) + (" and more" if len(gone) > 5 else ""))
    return conflicts, warnings


def scan_helper_verbs(integration, sources, item, mapped) -> tuple[list, list]:
    wanted: dict[str, set[str]] = {}
    for repo, path in mapped:
        if CODE.search(path):
            wanted.setdefault(repo, set()).add(path)
    found: dict[tuple[str, str], str] = {}
    computed: dict[str, int] = {}
    texts: dict[str, str] = {}
    for (repo, path), data in sorted(_texts(sources, wanted).items()):
        key, text = integration.key(repo, path), data.decode(errors="replace")
        texts[integration.target(key) or key] = text
        if not any(marker in text for marker, _, _ in MARKERS):  # masking every file is the expensive part
            continue
        masked = _mask(text)
        for marker, program, before in MARKERS:
            for match in re.finditer(before + re.escape(marker), text):
                tail = text[match.end():]
                hit = AFTER_QUOTE.match(tail) or BARE_QUOTE.match(tail)
                if hit and (verb := hit[1] or hit[2]):
                    found.setdefault((program, verb), key)
                elif masked[match.start()] != " ":  # real code, not a comment or path string
                    computed[key] = computed.get(key, 0) + 1
    ledger = read_json(item, HELPERS, None)
    rows = {(row["program"], row["verb"]): row.get("users", []) for row in (ledger or {}).get("verbs", [])
            if isinstance(row, dict) and "program" in row and "verb" in row}
    # A reviewed file is asked about again when its number of computed calls changes.
    reviewed = {row.get("in"): row.get("calls") for row in (ledger or {}).get("computed", []) if isinstance(row, dict)}
    items = sorted(f"{program} {verb} (from {key})" for (program, verb), key in found.items() if (program, verb) not in rows)
    items += sorted(f"computed in {key}" for key, calls in computed.items() if reviewed.get(key) != calls)
    conflicts, warnings = [], []
    _split_lists(items, conflicts, warnings, HELPERS, "upstream helper verb")
    ours = {(row["program"], row["verb"]) for row in (ledger or {}).get("verbs", []) if isinstance(row, dict) and row.get("ours")}

    def named(verb: str, users: list) -> bool:
        """A verb picked at run time is not in `found`; its row names the file, and the file still names the verb."""
        return any(verb in text for path, text in texts.items() if any(path.endswith(user) for user in users))
    gone = sorted(f"{program} {verb}" for (program, verb), users in rows.items()
                  if (program, verb) not in ours and (program, verb) not in found and not named(verb, users))
    if gone:
        warnings.append(f"{HELPERS}: {len(gone)} verb(s) upstream no longer calls: " + ", ".join(gone[:5]) + (" and more" if len(gone) > 5 else ""))
    return conflicts, warnings


def scan_folders(integration, sources, entry) -> tuple[list, list]:
    repo, path = integration.split(entry["path"])
    prefix = path[:-1] if path.endswith("*") else path.rstrip("/") + "/"
    listing = sources[repo].files(sources[repo].head)
    names = {rest.split("/", 1)[0] for rest in (p[len(prefix):] for p in listing if p.startswith(prefix)) if "/" in rest}
    known = set(entry.get("known", []))
    conflicts, warnings = [], []
    items = sorted(f"{name} (from {entry['path']})" for name in names - known)
    _split_lists(items, conflicts, warnings, entry["path"], "folder upstream has")
    if gone := sorted(known - names):
        warnings.append(f"{entry['path']}: {len(gone)} name(s) upstream no longer has: " + ", ".join(gone[:5]) + (" and more" if len(gone) > 5 else ""))
    return conflicts, warnings

