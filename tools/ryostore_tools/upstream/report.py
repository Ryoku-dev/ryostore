from __future__ import annotations

from collections import Counter
import difflib
import html
from pathlib import Path
import re
import subprocess

from .merge import UpdatePlan
from .model import STORE_CHECK, UNMERGED, Integration
from .needs import CONFIGURATION, MODULE, PROGRAM, PYTHON, SERVICE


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


# What docs/pr-voice.md would not let the bot post, in a title of somebody else's.
_UNQUOTABLE = re.compile(r"(?i)https?:|[;!`*<>|\\\[\]{}@#\"\u2013\u2014]|\b(?:translations?|[0-9a-f]{7,}|ensur\w+|seamless\w*|robust\w*|comprehensive\w*|leverag\w+|enhanc\w+|streamlin\w+|utili[sz]\w+|fuck\w*|shit\w*)\b")
_PAPERWORK = re.compile(r"(?i)^(?:docs|manual|tests?)/|\.md$")


def gain(commits: list[dict], touched: dict[str, list[str]], changes: list[dict]) -> str:
    """The maker's newest title for something that came over whole: every file its commit changed is in the port as
    the maker has it, or merged cleanly. Nothing when no title is sure, because a wrong promise is worse."""
    clean = {row[key] for row in changes if row["disposition"] in ("adopted", "merged; local changes preserved") for key in ("old", "new")}
    labelled = sum(bool(_SUBJECT.match(row["subject"])) for row in commits) * 3 >= len(commits)
    for row in reversed(commits):
        found = _SUBJECT.match(row["subject"])
        if labelled and not (found and found[1].lower() == "feat") or not labelled and _CHORE.match(row["subject"]):
            continue
        said = re.sub(r"\s*\(#\d+\)$", "", found[2] if labelled else row["subject"]).strip().rstrip(".")
        files = [name for name in touched.get(row["sha"], []) if not _PAPERWORK.search(name)]
        if files and set(files) <= clean and 2 <= len(said.split()) <= 14 and not _UNQUOTABLE.search(said):
            return said
    return ""


def record(plan: UpdatePlan, integration: Integration, contributors: list[dict]) -> dict:
    return {"schema": 2, "repository": integration.repository, "previous": plan.previous,
            "candidate": plan.candidate, "acceptedRevision": plan.revision,
            "upstreams": [{"repo": u.repo, "previous": u.revision, "candidate": plan.heads.get(u.repo, u.revision),
                           "accepted": plan.revisions.get(u.repo, u.revision)} for u in integration.upstreams],
            "disabled": plan.disabled, "needs": plan.needs, "settled": plan.settled, "uncarried": plan.uncarried, "media": plan.media, "blockers": plan.blockers, "conflicts": plan.conflicts, "todo": plan.todo,
            "warnings": plan.warnings, "adopted": plan.adopted, "new": plan.new, "changes": [_slim(row) for row in plan.changes],
            "upstreamCommits": plan.commits, "gain": gain(plan.commits, plan.touched, plan.changes), "localCommits": contributors,
            "keybindingChanges": [_binding_change(row) for row in plan.binding_changes], "automaticMerge": False,
            "acceptance": {"native": "not run by updater", "measurements": "requires current record", "owner": "required"}}


def inline(value: str) -> str:
    value = value if len(value) <= 512 else value[:509] + "..."
    return html.escape(value.replace("`", "'").replace("\n", " ").replace("|", "\\|")).replace("@", "@\u200b")


_NAME = r"(?:'[^']+'|[\w.-]+/[\w./-]+)"
_NAMES = re.compile(rf"({_NAME}(?:, {_NAME}){{2,}})(?: and (\d+) more)?")


def _short(reason: str) -> str:
    """The finding without the advice after it, and long lists of names cut. conflicts.json has the full text."""
    def cut(match: re.Match) -> str:
        names = list(dict.fromkeys(match[1].split(", ")))
        rest = len(names[2:]) + int(match[2] or 0)
        return ", ".join(names[:2]) + (f" and {rest} more" if rest else "")
    return _NAMES.sub(cut, reason.removeprefix(STORE_CHECK).split("; ", 1)[0])


# Conflict kinds in reading order. "merge" is work by hand and comes after the decisions.
DECISIONS = {
    "licence": "The upstream licence or notice changed",
    "shortcut": "New shortcut and IPC names: record a command or a reason in `data/keybindings.json`",
    "adapter": "Ryoku's own files lack something the merged files now use",
    "carry": "Upstream changed what a Ryoku adapter is made from: carry over what matters, then run resolve",
    "missing": "One missing module or folder stops several files: add it, or exclude the files",
    "removed": "Upstream removed a file Ryoku had edited: drop it, or keep it as Ryoku's own",
    "moved": "Upstream moved what these files said elsewhere: carry the new values over, then run resolve",
    "broken": "A type these files use was removed or moved",
    "link": "Upstream links to a folder: add an import rule, or exclude it",
    "store": "Not allowed by the store's checks",
    "source": "Files the bot could not read or place",
    "inir-options": "New option paths: give each a row in `data/settings-map.json`",
    "inir-helper-verbs": "New helper verbs: give each a row in `data/helper-contract.json`",
    "folders": "Upstream has folders the watch does not list yet: add them to the watch or decide on them",
    "other": "Other",
}
# A missing module takes a whole component down, so those come first.
NEED_ORDER = (MODULE, CONFIGURATION, PYTHON, SERVICE, PROGRAM)
FULL = "The full list is in `data/upstream/report.json`."
# GitHub refuses a body over 65536 characters. Room for the open places and the credit is cut first.
BODY_LIMIT, ROOM = 60000, (24000, 12000, 4000, 0)
_SUBJECT = re.compile(r"(?i)^(feat|fix)\b[^:]*:\s*(.+)")
_CHORE = re.compile(r"(?i)^(merge|revert|bump|release|update readme|(chore|ci|docs?|tests?|build|refactor|style|perf)\b)")


def _many(count: int, one: str, more: str | None = None) -> str:
    return f"{count} {one if count == 1 else more or one + 's'}"


def _listed(rows: list, limit: int, render=lambda row: f"- {inline(row)}") -> list[str]:
    return [render(row) for row in rows[:limit]] + ([f"- ... and {len(rows) - limit} more. {FULL}"] if len(rows) > limit else [])


def _folded(title: str, lines: list[str]) -> list[str]:
    return ["<details>", f"<summary>{title}</summary>", "", *lines, "", "</details>", ""] if lines else []


def _decisions(conflicts: list[dict]) -> list[str]:
    lines = []
    for kind, title in DECISIONS.items():
        rows = [c for c in conflicts if (c.get("kind") if c.get("kind") in DECISIONS else "other") == kind]
        if not rows:
            continue
        lines += [f"**{title}**", ""]
        if kind == "missing":
            for row in rows[:40]:
                names = [f["target"] for f in row["files"]]
                more = f" and {len(names) - 10} more in `data/upstream/conflicts.json`" if len(names) > 10 else ""
                lines.append(f"- [ ] `{inline(row['path'])}`: {inline(row['reason'])}: {', '.join(f'`{inline(n)}`' for n in names[:10])}{more}")
                lines += _listed([f for f in row["files"] if f.get("also")], 15, lambda f: f"  - `{inline(f['target'])}` also: {inline('; '.join(_short(a) for a in f['also']))}")
                if lost := [f["target"] for f in row["files"] if f.get("unmerged")]:
                    lines.append(f"  - In {len(lost)} of them {UNMERGED}: " + ", ".join(f"`{inline(n)}`" for n in lost[:10]))
            lines.append("")
            continue
        same: dict[str, list[str]] = {}
        for row in rows:
            if "items" not in row:
                said = "; also ".join(_short(r) for r in [row["reason"], *row.get("also", [])])
                same.setdefault(said + (f"; {UNMERGED}" if row.get("unmerged") else ""), []).append(row.get("target") or row["path"])
        if kind not in ("shortcut", "adapter", "removed", "link", "inir-options", "inir-helper-verbs", "folders"):
            lines += _listed(list(same.items()), 40, lambda g: f"- [ ] {', '.join(f'`{inline(name)}`' for name in g[1][:10])}" + (f" and {len(g[1]) - 10} more" if len(g[1]) > 10 else "") + f": {inline(g[0])}")
            lines.append("")
            continue
        for row in rows[:40]:
            name = row.get("target") or row["path"]
            items = row.get("items", [])
            more = f", and {len(items) - 15} more in `data/upstream/conflicts.json`" if len(items) > 15 else ""
            if kind == "shortcut":
                lines += [f"- [ ] {inline(item)}" for item in items]
            elif kind == "adapter":
                lines.append(f"- [ ] `{inline(name)}` lacks {inline(', '.join(item.split()[0] for item in items[:15]))}{more}")
            elif kind in ("inir-options", "inir-helper-verbs", "folders"):
                lines.append(f"- [ ] `{inline(name)}`: " + ", ".join(inline(item) for item in items[:15]) + more)
            else:
                lines.append(f"- [ ] `{inline(name)}`" + "".join(f"; {inline(_short(a))}" for a in row.get("also", [])))
        if len(rows) > 40:
            lines.append(f"- ... and {len(rows) - 40} more, in `data/upstream/conflicts.json`")
        lines.append("")
    return lines


def _places(rows: list[dict], room: int) -> list[str]:
    """What upstream did at each open place, as a diff against the text both sides started from."""
    lines, size = [], 0
    for row in rows:
        block = [f"`{inline(row['target'])}`", ""]
        for place in row.get("places") or row["kept"]:
            changed = [line.rstrip("\n") for line in list(difflib.unified_diff(place["was"].splitlines(), place["upstream"].splitlines(), lineterm="", n=1))[2:]]
            changed = [line for line in changed if not line.startswith("@@")]
            text = "\n".join(line[:200] for line in changed[:40]) + ("\n..." if len(changed) > 40 else "")
            fence = "`" * max(3, 1 + max(map(len, re.findall(r"`+", text)), default=0))
            block += [*([f"Line {place['line']}:", ""] if row.get("places") else []), fence + "diff", text, fence, ""]
        size += sum(map(len, block))
        if size > room:
            return lines + ["The other places are in `data/upstream/conflicts.json`."]
        lines += block
    return lines


def _carries(rows: list[dict], room: int) -> list[str]:
    """Upstream's own change to each adapter's source, shortened here and whole in `data/upstream/report.json`."""
    lines, size = [], 0
    for row in rows:
        block = [f"`{inline(row['target'])}` ({inline(row.get('since', ''))[:12]})", ""]
        diff = row.get("diff", []) + (["..."] * row.get("diffMore", 0))
        text = "\n".join(line[:200] for line in diff[:40]) + ("\n..." if len(diff) > 40 else "")
        fence = "`" * max(3, 1 + max(map(len, re.findall(r"`+", text)), default=0))
        block += [fence + "diff", text, fence, ""]
        size += sum(map(len, block))
        if size > room:
            return lines + [f"The other adapter changes are in `data/upstream/report.json`."]
        lines += block
    return lines


def _news(commits: list[dict]) -> list[str]:
    """Upstream's own words for what a user would notice, newest first."""
    subjects = [c["subject"] for c in reversed(commits)]
    found = [(m[1].lower(), m[2]) for subject in subjects if (m := _SUBJECT.match(subject))]
    if len(found) * 3 < len(subjects):  # this project does not label its commits
        return _listed([s for s in subjects if not _CHORE.match(s)], 15)
    features, fixes = ([text for kind, text in found if kind == wanted] for wanted in ("feat", "fix"))
    return _listed(features, 12) + ([f"- Plus {_many(len(fixes), 'fix', 'fixes')}, such as: {inline(fixes[0])}"] if fixes else [])


def description(report: dict, link: str) -> str:
    """The pull request's description, in the voice of docs/pr-voice.md: what a person has left to do. The long
    work list is `markdown`, which the branch carries."""
    conflicts = report["conflicts"]
    # a held file keeps its old text, so upstream's change there is a hand merge too
    by_hand = {row.get("target") or row.get("path") for row in conflicts if row.get("kind") == "merge"}
    by_hand |= {f.get("target") or f.get("path") for row in conflicts for f in row.get("files", [row]) if f.get("unmerged")}
    waiting, todo, blockers = _waiting(conflicts), len(report.get("todo") or []), len(report.get("blockers") or [])
    left = [text for count, text in ((len(by_hand), f"merge {_many(len(by_hand), 'file')} by hand"),
                                     (waiting, f"make {_many(waiting, 'decision')}"),
                                     (todo, f"fix {_many(todo, 'failing check')}"),
                                     (blockers, f"clear {_many(blockers, 'blocker')}")) if count]
    repos = " and ".join(row["repo"] for row in report["upstreams"])
    said = f"The bot brought in what is new from {repos}"
    if left:
        steps = ", ".join(left[:-1]) + (" and " if len(left) > 1 else "") + left[-1]
        said += f", but you need to {steps} before this can be merged"
    else:
        said += ", and nothing is left to merge by hand. Try it on a screen before you merge it"
    said += "."
    if got := report.get("gain"):
        said += f' You get, in their words: "{got}".'
    if needs := sorted({row["name"] for row in report.get("needs", []) if row.get("run") or row.get("kind") == MODULE}):
        said += " It also wants things Ryoku does not ship, like " + " and ".join(map(inline, needs[:2])) + "."
    if new := report.get("media", {}).get("left"):
        names = ", ".join(inline(row.split(": ")[0].rsplit("/", 1)[-1]) for row in new[:2])
        said += f" {_many(len(new), 'new picture, sound, font or theme', 'new pictures, sounds, fonts or themes')} of theirs did not come over, like {names}."
    return f"{said}\n\nThe full list for you: {link}"


def _waiting(conflicts: list[dict]) -> int:
    return sum(len(row.get("items", [])) if row.get("kind") in ("shortcut", "inir-options", "inir-helper-verbs", "folders") else 1
               for row in conflicts if row.get("kind") != "merge")


def markdown(item_id: str, report: dict) -> str:
    for room in ROOM:
        body = _body(item_id, report, room)
        if len(body) <= BODY_LIMIT:
            break
    return body[:BODY_LIMIT]


def _body(item_id: str, report: dict, room: int) -> str:
    conflicts, needs, settled = report["conflicts"], report.get("needs", []), report.get("settled", [])
    merges = [c for c in conflicts if c.get("kind") == "merge"]
    decisions = [c for c in conflicts if c.get("kind") != "merge"]
    places = sum(len(c.get("places") or c.get("kept") or [0]) for c in merges)
    waiting = _waiting(conflicts)
    lines = [f"## Upstream update: {item_id}", ""]
    for row in report["upstreams"]:
        lines.append(f"- [{row['repo']}](https://github.com/{row['repo']}): "
                     f"[{row['previous'][:12]} → {row['candidate'][:12]}](https://github.com/{row['repo']}/compare/{row['previous']}...{row['candidate']})"
                     + ("" if row["accepted"] == row["candidate"] else " (pin kept)"))
    lines += ["", f"**{_many(len(needs), 'thing')} Ryoku does not ship, {_many(waiting, 'decision')}, {_many(places, 'place')} to merge by hand in {_many(len(merges), 'file')}"
              + (f", {_many(len(report['todo']), 'problem')} to fix" if report["todo"] else "") + (f", {_many(len(report['blockers']), 'blocker')}" if report["blockers"] else "")
              + f".** {_many(len({row['local'] for row in report['changes'] if row.get('local')}), 'port file')} touched, {_many(len(settled), 'overlap')} settled by the bot.", ""]
    if len(report["adopted"]) >= 50:
        folders = Counter("/".join(path.split("/")[:-1][:3]) for path in report["adopted"]).most_common(6)
        lines += [f"{len(report['adopted'])} new files, most of them in " + ", ".join(f"`{inline(name)}` ({count})" for name, count in folders) + ". Leave out what Ryoku does not want with `excluded` in `data/upstream/integration.json`.", ""]
    lines += ["### Needs something Ryoku does not ship", ""]
    if needs:
        lines += ["Ryoku's packages do not install these, so a fresh install can lack them. Leave the part out, make it work without (`docs/shells.md`), or ask for the package in the desktop first.", ""]
        grouped: dict[tuple, list[str]] = {}
        for need in needs:
            grouped.setdefault((need["kind"], *need["files"]), []).append(need["name"])
        lines += _listed(sorted(grouped.items(), key=lambda g: NEED_ORDER.index(g[0][0])), 60, lambda g: f"- [ ] {_many(len(g[1]), g[0][0]).split(' ', 1)[1]} "
                         f"{', '.join(f'`{inline(name)}`' for name in g[1])}, used by {inline(', '.join(g[0][1:4]))}" + (f" and {len(g[0]) - 4} more" if len(g[0]) > 4 else ""))
    else:
        lines.append("Nothing new: no QML module, Quickshell configuration, program, Python package or service this port did not already use.")
    lines.append("")
    if report["blockers"]:
        lines += ["### Blockers", "", *_listed(report["blockers"], 30), ""]
    if report["new"] or report["upstreamCommits"]:
        lines += ["### What changes for people", "", *_listed(report["new"], 60, lambda entry: f"- New: {inline(entry)}"), *_news(report["upstreamCommits"]), ""]
    if decisions:
        lines += ["### Decide", "", *_decisions(decisions)]
    if merges:
        lines += ["### Merge by hand", "", "Both sides changed the same lines. A file with line numbers holds Ryoku's text there and every other upstream change; the others are as Ryoku had them.",
                  f"When a file is right, run `python3 tools/upstream.py resolve {item_id} <file>`; it takes the paths of the decisions too.", ""]
        lines += _listed(merges, 100, lambda c: f"- [ ] `{inline(c.get('target') or c['path'])}`: " + (f"line {', '.join(str(p['line']) for p in c['places'])}" if c.get("places") else inline(c["reason"])))
    held = [f for c in decisions for f in c.get("files", [c]) if f.get("places")]
    if shown := [c for c in merges if c.get("places") or c.get("kept")] + held:
        lines += ["", *_folded("What upstream changed at each place", _places(shown, room))]
    if carries := [c for c in decisions if c.get("kind") == "carry"]:
        lines += ["", *_folded("What upstream changed behind each adapter", _carries(carries, room))]
    if report["todo"]:
        lines += ["### To fix before this can merge", "", "`build.py --check` fails until these are gone.", "", *_listed(report["todo"], 60, lambda t: f"- [ ] {inline(_short(t))}"), ""]
    if report["warnings"]:
        lines += ["### Warnings", "", *_listed(report["warnings"], 40), ""]
    how: dict[str, list[str]] = {}
    for row in settled:
        how.setdefault(row["how"], []).append(row["file"] + (f":{row['line']}" if row["line"] else ""))
    lines += _folded(f"{_many(len(settled), 'overlap')} settled by the bot", [line for reason, files in how.items() for line in (f"**{inline(reason)}**", "", *_listed(files, 60), "")])
    lines += _folded(_many(len(report["adopted"]), "new file"), _listed(report["adopted"], 60))
    if uncarried := report.get("uncarried", []):
        lines += _folded(_many(len(uncarried), "new upstream file") + " not carried",
                         ["They are new in a folder Ryoku owns, and nothing Ryoku has or gets names them.", "", *_listed(uncarried, 60)])
    if (media := report.get("media", {})).get("theirs"):
        lines += ["### Pictures, sounds, fonts and themes", "", f"The maker has {media['theirs']} of them and {media['here']} are here."]
        if media["left"]:
            lines += ["", "New since the last update and not here. Take each one along if its licence allows it:", "", *_listed(media["left"], 60)]
        lines += [""]
    if shortcuts := [row for row in report["keybindingChanges"] if row["added"] or row["removed"]]:
        lines += _folded("Files with changed shortcut definitions", _listed(shortcuts, 60, lambda row: f"- {inline(row['new'])}: {len({r['definition'] for r in row['added']})} added or changed, {len({r['definition'] for r in row['removed']})} removed or changed"))
    lines += ["### Before accepting", "",
              "- [ ] Load each part alone and together, then unload everything.",
              "- [ ] Look at changed screens in both Ryoku designs and both palettes, and capture them.",
              "- [ ] Measure the new version.",
              "- [ ] Owner review. Once merged, unstable users get this version; stable users when `stable.json` names it.", "",
              "The steps are in `docs/upstream-maintenance.md`.", ""]
    credit = _listed(report["upstreamCommits"], room // 240, lambda c: f"- [{c['sha'][:12]}]({c['url']}) — {inline(c['author'])}: {inline(c['subject'])}")
    lines += _folded(f"Contributor credit: {_many(len(report['upstreamCommits']), 'upstream commit')}", credit)
    authors = sorted({c["author"] for c in report["localCommits"]})
    lines += ["Local port contributors: " + (", ".join(inline(a) for a in authors) or "see existing repository history and NOTICE") + ".",
              "Original licences and notices are retained. Every commit and author is in `data/upstream/credits.json`.", ""]
    return "\n".join(lines)
