from __future__ import annotations

import html
from pathlib import Path
import subprocess

from ..keybindings import PLATFORM
from .merge import UpdatePlan
from .model import Integration


def local_commits(root: Path, item: Path) -> list[dict]:
    result = subprocess.run(["git", "-C", str(root), "log", "--format=%H%x00%an%x00%s", "--", item.relative_to(root).as_posix()], capture_output=True, text=True)
    if result.returncode:
        return []
    rows = []
    for line in result.stdout.splitlines():
        sha, author, subject = line.split("\0", 2)
        if author == "github-actions[bot]":
            continue
        rows.append({"sha": sha, "author": author, "subject": subject})
    return rows


def _slim(row: dict) -> dict:
    """A change without its shortcut inventories: the item ships this report, so it keeps only what changed."""
    return {key: value for key, value in row.items() if key not in ("previousInventory", "incomingInventory")}


def _binding_change(row: dict) -> dict:
    old, new = row.get("previousInventory", []), row.get("incomingInventory", [])
    before, after = {r["definition"] for r in old}, {r["definition"] for r in new}
    return dict(_slim(row), removed=[r for r in old if r["definition"] not in after], added=[r for r in new if r["definition"] not in before])


def record(plan: UpdatePlan, integration: Integration, contributors: list[dict]) -> dict:
    return {"schema": 2, "repository": integration.repository, "previous": plan.previous,
            "candidate": plan.candidate, "acceptedRevision": plan.revision,
            "upstreams": [{"repo": u.repo, "previous": u.revision, "candidate": plan.heads.get(u.repo, u.revision),
                           "accepted": plan.revisions.get(u.repo, u.revision)} for u in integration.upstreams],
            "disabled": plan.disabled, "blockers": plan.blockers, "conflicts": plan.conflicts, "todo": plan.todo,
            "warnings": plan.warnings, "adopted": plan.adopted, "new": plan.new, "changes": [_slim(row) for row in plan.changes],
            "upstreamCommits": plan.commits, "localCommits": contributors,
            "keybindingChanges": [_binding_change(row) for row in plan.binding_changes], "automaticMerge": False,
            "acceptance": {"native": "not run by updater", "measurements": "requires current record", "owner": "required"}}


def inline(value: str) -> str:
    value = value if len(value) <= 512 else value[:509] + "..."
    return html.escape(value.replace("`", "'").replace("\n", " ").replace("|", "\\|")).replace("@", "@\u200b")


def _capped(lines: list[str], rows: list, limit: int, render, what: str) -> None:
    lines += [render(row) for row in rows[:limit]]
    if len(rows) > limit:
        lines.append(f"- All {len(rows)} {what} are retained in `data/upstream/report.json`.")


def markdown(item_id: str, report: dict) -> str:
    lines = [f"## Upstream update: {item_id}", ""]
    for row in report["upstreams"]:
        lines.append(f"- [{row['repo']}](https://github.com/{row['repo']}): "
                     f"[{row['previous'][:12]} → {row['candidate'][:12]}](https://github.com/{row['repo']}/compare/{row['previous']}...{row['candidate']})"
                     + ("" if row["accepted"] == row["candidate"] else " (pin kept)"))
    lines += ["", "Upstream is merged per file after the item's import transforms. A conflicting file keeps its "
              "previous local content and is listed below; the pin advances regardless. `build.py --check` fails "
              "until every conflict is resolved. No automatic merge or installation is enabled.", ""]
    if report["new"]:
        lines += ["### New upstream contributions", ""]
        _capped(lines, report["new"], 60, lambda entry: f"- New: {inline(entry)}", "new entries")
        lines.append("")
    if report["conflicts"]:
        lines += ["### Conflicts to resolve", "",
                  "Resolve each file by hand, then run `tools/upstream.py resolve " + item_id + " <file>`.", ""]
        _capped(lines, report["conflicts"], 60, lambda c: f"- [ ] {inline(c.get('target') or c['path'])} ({inline(c['path'])}): {inline(c['reason'])}", "conflicts")
        lines.append("")
    if report["todo"]:
        lines += ["### To fix before this can merge", "", "`build.py --check` fails until these are gone.", ""]
        _capped(lines, report["todo"], 60, lambda t: f"- [ ] {inline(t)}", "problems")
        lines.append("")
    if report["blockers"]:
        lines += ["### Blockers", ""]
        _capped(lines, report["blockers"], 30, lambda b: f"- {inline(b)}", "blockers")
        lines.append("")
    if report["warnings"]:
        lines += ["### Warnings", ""]
        _capped(lines, report["warnings"], 40, lambda w: f"- {inline(w)}", "warnings")
        lines.append("")
    if report["adopted"]:
        lines += ["### Adopted upstream files", ""]
        _capped(lines, report["adopted"], 40, lambda a: f"- {inline(a)}", "adopted files")
        lines.append("")
    lines += ["### Review and acceptance", "",
              "- [ ] Verify independent/full/mixed entry loading and complete unload.",
              "- [ ] Verify Settings palette and Ryoku/authored design modes.",
              "- [ ] Review keybinding ports and announce remaps/exclusions.",
              "- [ ] Capture changed UI and run version-matched resource measurements.",
              "- [ ] Owner review; downloads stay paused until accepted.", "",
              "### Ryoku platform shortcuts", "",
              "Items never bind these chords; Ryoku routes them to the selected component.", "",
              "| Shortcut | Ryoku command |", "| --- | --- |"]
    lines += [f"| {chord} | `{' '.join(action['command'])}` |" for chord, action in PLATFORM.items()]
    lines += ["", "The item’s `data/KEYBINDINGS.md` records each port, remap, exclusion and outstanding definition. "
              "Compositor keymaps are excluded automatically; only global shortcut and IPC definitions need a decision.", "",
              "### Affected files and components", "", "| Source | Port | Components | Result |", "| --- | --- | --- | --- |"]
    for row in report["changes"][:45]:
        lines.append(f"| {inline(row['new'])} | {inline(row.get('local') or 'outside port')} | {inline(', '.join(row['components']))} | {inline(row['disposition'])} |")
    if len(report["changes"]) > 45:
        lines.append(f"\nAll {len(report['changes'])} file changes are retained in `data/upstream/report.json`.")
    if report["keybindingChanges"]:
        lines += ["", "### Changed shortcut definitions", ""]
        for row in report["keybindingChanges"][:60]:
            lines.append(f"- {inline(row['new'])}: {len({r['definition'] for r in row['added']})} added/changed, {len({r['definition'] for r in row['removed']})} removed/changed definitions, listed in the report.")
    lines += ["", "### Contributor credit", "", "Upstream commits (original authors and links):", ""]
    for commit in report["upstreamCommits"][:100]:
        lines.append(f"- [{commit['sha'][:12]}]({commit['url']}) — {inline(commit['author'])}: {inline(commit['subject'])}")
    if len(report["upstreamCommits"]) > 100:
        lines.append("- The complete commit/author list is in `data/upstream/credits.json` and the report.")
    authors = sorted({c["author"] for c in report["localCommits"]})
    lines += ["", "Local port contributors: " + (", ".join(inline(a) for a in authors) or "see existing repository history and NOTICE") + ".",
              "Original licences and notices are retained. Credit is recorded without attribution trailers.", ""]
    body = "\n".join(lines)
    if len(body) > 60000:
        body = body[:58000] + "\n\nFull analysis and credits are retained in the committed report.\n"
    return body
