from __future__ import annotations

import hashlib
import json
from pathlib import Path
import subprocess
import tomllib

from .keybindings import RESERVED, binding_inventory, ledger_problems, reviewed_source, reserved_registrations
from .upstream.report import inline


def render_ledger(value: dict) -> str:
    lines = ["# Keybindings", "", "Ryoku owns the global defaults. This package never installs an upstream compositor keymap.",
             "Ported commands are available actions; custom chords must be added through Ryoku Settings > Windows > Keyboard shortcuts.",
             "Unported definitions below are audit findings, not working shortcut claims.", "",
             "| Chord | Command | Disposition | Reason |", "| --- | --- | --- | --- |"]
    for row in value["bindings"]:
        lines.append(f"| {inline(row['chord'] or 'dynamic / unnamed')} | {inline(' '.join(row['command']) or 'not ported')} | {row['status']} | {inline(row['reason'])} |")
    lines += ["", "## Upstream definitions", ""]
    for source in value["sources"]:
        lines.append(f"### {inline(source['path'])}")
        lines.append("")
        for row in source["inventory"]:
            keys = " / ".join(row.get("chords", [row["chord"]])) or "dynamic"
            lines.append(f"- L{row['line']} `{inline(row['definition'])}`; keys: {inline(keys)} ({row['id']})")
        lines.append("")
    return "\n".join(lines)


def contribution_problems(root: Path, base: str) -> list[str]:
    def git(*args):
        return subprocess.run(["git", "-C", str(root), *args], capture_output=True, text=True)
    changed = git("diff", "--name-only", "--diff-filter=ACMR", f"{base}...HEAD")
    if changed.returncode:
        return ["Cannot inspect contribution base: " + base]
    paths = changed.stdout.splitlines()
    items = {"/".join(path.split("/")[:2]) for path in paths if path.startswith(("subshells/",)) and len(path.split("/")) > 2}
    problems = []
    for relative in sorted(items):
        item = root / relative
        if not (item / "item.toml").exists():
            continue
        previous = relative
        new = git("cat-file", "-e", f"{base}:{previous}/item.toml").returncode != 0
        if new:
            legacy = "barstyles/" + item.name
            if git("cat-file", "-e", f"{base}:{legacy}/item.toml").returncode == 0:
                previous, new = legacy, False
        ledger = item / "data/keybindings.json"
        local_bindings = []
        for path in paths:
            if path.startswith(relative + "/qml/") and path.endswith(".qml") and (root / path).is_file():
                content = (root / path).read_bytes()
                if previous != relative:
                    old = subprocess.run(["git", "-C", str(root), "show", f"{base}:{previous}/{Path(path).relative_to(relative).as_posix()}"], capture_output=True)
                    if old.returncode == 0 and old.stdout == content:
                        continue
                if binding_inventory(str((root / path).relative_to(item)), content):
                    local_bindings.append((str((root / path).relative_to(item)), content))
        if not ledger.exists():
            # an item with its own repo says so under [access], and may take no chord of Ryoku's
            if tomllib.loads((item / "item.toml").read_text()).get("repo"):
                problems.extend(
                    f"{relative}/{path}: packages must not register reserved Ryoku chord {chord}"
                    for path, content in local_bindings for chord in reserved_registrations(path, content)
                )
            elif new or local_bindings:
                problems.append(f"{relative}: add data/keybindings.json and announce every port/remap/exclusion")
            continue
        try:
            value = json.loads(ledger.read_text())
            problems.extend(f"{relative}: {problem}" for problem in ledger_problems(value, acceptance=new))
            declared = {row.get("id") for row in value["bindings"] if row.get("status") == "platform"}
            if not {row["id"] for row in RESERVED.values()} <= declared:
                problems.append(f"{relative}: document every Ryoku-owned shortcut")
            for path, content in local_bindings:
                for chord in reserved_registrations(path, content):
                    problems.append(f"{relative}/{path}: packages must not register reserved Ryoku chord {chord}")
                if not reviewed_source(value, path, content):
                    problems.append(f"{relative}/{path}: inventory and port every changed global shortcut")
            ledger_changed = relative + "/data/keybindings.json" in paths
            announcement = item / "data/KEYBINDINGS.md"
            announced = announcement.is_file() and announcement.read_text() == render_ledger(value)
            if (new or local_bindings or ledger_changed) and not announced:
                problems.append(f"{relative}: announce shortcuts with tools/keybindings.py announce {relative}")
        except (ValueError, KeyError, TypeError) as error:
            problems.append(f"{relative}: invalid keybinding ledger: {error}")
    return problems
