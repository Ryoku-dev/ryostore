"""Keep the keybinding ledger in step with merged files, so that only a really new name waits for a person."""
from __future__ import annotations

import hashlib
import re

from ..keybindings import RESERVED, auto_disposition, binding_inventory, needs_decision


NEW = "New in an upstream update: record its working command, or why it is left out."
OUTSIDE = "Upstream file outside this port; Ryoku does not ship it."
_KIND = re.compile(r"(GlobalShortcut|CustomShortcut|IpcHandler|InternalIpc\.Handler)\b")


def label(row: dict) -> tuple[str, str]:
    """What a definition is, whichever file, line or occurrence holds it."""
    kind = _KIND.search(row["definition"])
    return (kind[1].replace("InternalIpc.Handler", "IpcHandler"), row.get("target") or row.get("name") or "") if kind else (row["definition"], "")


def refresh(ledger: dict, path: str, data: bytes | None, known=(), default: tuple[str, str] | None = None) -> dict:
    """The ledger with `path` read again from `data` (None drops it). A definition keeps the decision it had under
    `path` or a `known` path; a new one takes `default`, a (status, reason), or waits as `unported`."""
    decisions = {row["sourceId"]: row for row in ledger["bindings"] if row.get("sourceId")}
    paths = [path, *known]
    earlier: dict[tuple[str, str], list[dict]] = {}
    for source in sorted((s for s in ledger["sources"] if s["path"] in paths), key=lambda s: paths.index(s["path"])):
        for row in source["inventory"]:
            if row["id"] in decisions:
                earlier.setdefault(label(row), []).append(decisions[row["id"]])
    replaced = {row["id"] for source in ledger["sources"] if source["path"] == path for row in source["inventory"]}
    inventory = binding_inventory(path, data or b"")
    rows = []
    for row in inventory:
        same = earlier.get(label(row), [])
        old = same.pop(0) if len(same) > 1 else same[0] if same else None
        if not old or old["status"] == "unported":
            status, reason = auto_disposition(path, row["definition"]) or default or ("unported", old["reason"] if old else NEW)
            old = {"chord": row["chord"], "command": [], "status": status, "reason": reason}
            if row["chord"] in RESERVED:
                old |= {"command": RESERVED[row["chord"]]["command"], "status": "platform", "reason": "Ryoku owns this chord."}
        rows.append(dict(old, id="upstream-" + row["id"], sourceId=row["id"]))
    bindings = [row for row in ledger["bindings"] if row.get("sourceId") not in replaced]
    place = next((n for n, row in enumerate(ledger["bindings"]) if row.get("sourceId") in replaced), len(bindings))
    sources = [s for s in ledger["sources"] if s["path"] != path]
    if inventory:
        entry = {"path": path, "sha256": hashlib.sha256(data).hexdigest(), "inventory": inventory}
        index = next((n for n, s in enumerate(ledger["sources"]) if s["path"] == path), len(sources))
        sources.insert(index, entry)
    return dict(ledger, sources=sources, bindings=bindings[:place] + rows + bindings[place:])


def undecided(ledger: dict) -> list[str]:
    """The names this and earlier updates brought in that nobody has decided on yet."""
    waiting = {row.get("sourceId") for row in ledger["bindings"] if row["status"] == "unported" and row["reason"] == NEW}
    return [describe(row) for source in ledger["sources"] for row in source["inventory"]
            if row["id"] in waiting and needs_decision(row["source"], row["definition"])]


def describe(row: dict) -> str:
    kind, name = label(row)
    return f"{'IPC target' if kind == 'IpcHandler' else 'global shortcut'} {name or 'without a name'} in {row['source']}"
