from __future__ import annotations

import argparse
import json
import os
from pathlib import Path
import posixpath
import re
import subprocess
import sys
import tempfile
import tomllib

from ..catalogue import CatalogueError, ID_PATTERN, generate_category, load_item
from ..keybindings import item_keybinding_problems
from . import causes, follow, shared
from .apply import apply_plan
from .extractors.model import DeriveError
from .generate import GenerateError, generate
from .github import GitHub, PullRequestRefused
from .merge import plan_update
from .model import (ANNOUNCEMENT, CANDIDATE, CONFIG, CONFLICTS, DIVERGENCE, LOCK, REPORT, Integration, UpstreamError, glob_match,
                    json_bytes, load_conflicts, load_lock, local_path, lock_value, safe_glob)
from .report import STORE_CHECK, description, local_commits, markdown, record
from .repository import (advance_branch, check_policy, commit_candidate, draft_landed, git, preflight_outputs, publication_pending,
                         released_version)
from .source import GitSource


def item_path(root: Path, item_id: str) -> Path:
    if not ID_PATTERN.fullmatch(item_id):
        raise UpstreamError("Invalid subshell id")
    item = local_path(root, "subshells/" + item_id)
    if not local_path(item, "item.toml").is_file():
        raise UpstreamError("Unknown subshell")
    return item


def output(name: str, value: str) -> None:
    if file := os.environ.get("GITHUB_OUTPUT"):
        with open(file, "a") as target:
            target.write(name + "=" + value + "\n")


def tracked_items(root: Path) -> list[str]:
    """Every subshell with an integration that tracks an upstream (disabled ones included)."""
    items = []
    for config in sorted(local_path(root, "subshells").glob("*/" + CONFIG)):
        item = config.parents[2]
        if (item / "item.toml").is_file() and Integration.load(item).origin == "upstream":
            items.append(item.name)
    return items


def open_sources(args, integration: Integration, *, fetch: bool = True) -> dict:
    cache = Path(args.cache).expanduser()
    return {u.repo: GitSource(cache, u.repo, u.branch, [u.revision], fetch=fetch) for u in integration.upstreams}


def write_item(item: Path, relative: str, data: bytes | None) -> None:
    path = local_path(item, relative)
    if data is None:
        path.unlink(missing_ok=True)
        return
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(data)


def derive_inputs(entries, paths, repo: str = "") -> set[str]:
    """The upstream files the extractors may read: every path an entry string names exactly or by glob, everything
    under a named folder, and, for a named file, everything beside and below it (extractors check sibling faces,
    widget folders and manifests). `paths` are item-relative upstream paths; `repo` names a second upstream, whose
    entries read `owner/name:path`."""
    paths = set(paths)
    every = {d for p in paths for d in _parents(p)}
    globs, prefixes = [], []
    for entry in entries if isinstance(entries, list) else []:
        for value in entry.values() if isinstance(entry, dict) else ():
            if not isinstance(value, str) or value.rpartition(":")[0] != repo:
                continue
            value = value.rpartition(":")[2].rstrip("/")
            if not safe_glob(value):
                continue
            if "*" in value:
                globs.append(value)
            elif value in paths:
                parent = posixpath.dirname(value)
                prefixes.append(parent + "/" if parent else None)
                globs.append(value)
            elif value in every:
                prefixes.append(value + "/")
    return {p for p in paths if any(glob_match(g, p) is not None for g in globs) or any(x and p.startswith(x) for x in prefixes)}


def _parents(path: str):
    while (path := posixpath.dirname(path)):
        yield path


def upstream_new(item: Path, integration: Integration, sources: dict) -> tuple[list[str], list[str]]:
    """Run the static extractors on every upstream's head, for the PR's "New: ..." list."""
    entries = integration.raw.get("derive")
    if not entries:
        return [], []
    from .derive import derive
    with tempfile.TemporaryDirectory(prefix="ryoku-upstream-tree-") as folder:
        roots = {}
        for number, upstream in enumerate(integration.upstreams):
            source, root = sources[upstream.repo], Path(folder) / str(number)
            root.mkdir()
            tree = {upstream.item_path(p): p for p in source.files(source.head)}
            tree.pop(None, None)
            wanted = {tree[p] for p in derive_inputs(entries, tree, upstream.repo if number else "")}
            source.extract(source.head, root, wanted)
            roots[upstream.repo] = root / upstream.subdir if upstream.subdir else root
        try:
            result = derive(item, integration.raw, roots[integration.primary.repo], others=roots, write=False)
            known = set(derive(item, integration.raw, write=False)["warnings"])  # the merged revision had these already
        except (UpstreamError, ValueError, OSError, KeyError) as error:
            return [], [f"Derive on upstream head failed: {error}"]
    return list(result.get("new", [])), [f"Derive on upstream head: {w}" for w in result.get("warnings", [])
                                           if w not in known and "identityExclusions" not in w]


SHARED = "added to [shell] shared, because a part loads it by a fixed path"


class OpenWork(Exception):
    """The update holds together, but a maintainer has things to fix in its pull request."""


def refused_files(item: Path, integration: Integration, plan, error: Exception) -> dict[str, str]:
    """The files of this update that a failed check names, with the reason, so the rest can go on without them."""
    reasons: dict[str, str] = {}
    for line in str(error).splitlines():
        found = re.match(rf"subshells/{re.escape(item.name)}/(.+?)(?::\d+)*: (.+)", line)
        if found:
            said = reasons.get(found[1])
            if said is None:
                reasons[found[1]] = STORE_CHECK + found[2]
            elif found[2] not in said.removeprefix(STORE_CHECK).split("\n"):
                reasons[found[1]] = f"{said}\n{found[2]}"
    if isinstance(error, DeriveError):
        names = [v for entry in integration.raw.get("derive", []) for v in entry.values() if isinstance(v, str)]
        for row in plan.changes:
            if row.get("local") and any(name == row["new"] or (safe_glob(name) and glob_match(name, row["new"]) is not None) for name in names):
                reasons.setdefault(row["local"], f"Ryoku's themes and widgets can no longer be read from it: {error}")
    if isinstance(error, GenerateError):
        reasons.update({target: f"Ryoku's generated files can no longer be made from it: {error}" for target in plan.writes if target.startswith(error.folder + "/")})
    merged = {row["local"] for row in plan.changes if row.get("local")}
    return {target: reason for target, reason in reasons.items() if target in merged and target in plan.writes}


def update(args, root: Path, item: Path, integration: Integration) -> int:
    if args.command == "publish":
        client = GitHub(os.environ.get("GITHUB_REPOSITORY", ""), os.environ.get("GH_TOKEN", ""))
        if draft_landed(root, f"origin/{args.base}", item.name):
            print(client.close_landed(root, f"upstream/{item.name}", args.base))
            return 0
        link = f"https://github.com/{client.repository}/blob/upstream/{item.name}/subshells/{item.name}/{ANNOUNCEMENT}"
        body = description(json.loads((item / REPORT).read_text()), link)
        name = tomllib.loads((item / "item.toml").read_text())["name"]
        try:
            pr = client.publish(root, item.name, f"upstream/{item.name}", args.base, body, title=f"Update {name}")
        except PullRequestRefused as error:
            print(str(error))
            return 0
        print(pr["html_url"])
        return 0
    merge_problem = None
    if args.command == "prepare":
        try:
            advance_branch(root, f"origin/{args.base}", item.name)
        except UpstreamError as error:
            if "merge conflicts" not in str(error):
                raise
            merge_problem = str(error)
        integration = Integration.load(item)
        check_policy(root, f"origin/{args.base}", item.name, integration)
        preflight_outputs(root)
    if args.command == "merge":
        if dirty := git(root, "status", "--porcelain", "--", f"subshells/{item.name}").stdout.splitlines():
            raise UpstreamError(f"merge works in your checkout and refuses uncommitted changes under subshells/{item.name}: "
                                + ", ".join(line[3:] for line in dirty[:5]) + (" ..." if len(dirty) > 5 else ""))
    sources = open_sources(args, integration)
    plan = plan_update(item, integration, sources)
    if merge_problem:
        plan.blockers.append(merge_problem)
    relevant = plan.blockers or plan.writes or plan.conflicts or plan.warnings or any(r["local"] for r in plan.changes)
    unchanged = all(plan.heads.get(repo) == pin for repo, pin in plan.pins.items())
    if args.command in ("prepare", "merge") and ((unchanged and not merge_problem) or not relevant):
        print(f"{item.name}: no port update")
        if args.command == "prepare":
            output("changed", "false")
            base = f"origin/{args.base}"
            waiting = publication_pending(root, base, item.name) or (
                not merge_problem and not plan.disabled and draft_landed(root, base, item.name))
            output("publish", "true" if waiting else "false")
        return 0
    new, notes = upstream_new(item, integration, sources)
    if debt := item_keybinding_problems(item, acceptance=True):
        notes.append(f"{len(debt)} keybinding ledger finding(s) still need a decision; see data/KEYBINDINGS.md")
    plan.new = new
    plan.warnings += notes
    if args.command == "inspect":
        report = record(plan, integration, local_commits(root, item))
        folder = Path(args.out)
        folder.mkdir(parents=True, exist_ok=True)
        (folder / "report.json").write_bytes(json_bytes(report))
        (folder / "UPDATE.md").write_text(markdown(item.name, report))
        print(json.dumps({"item": item.name, "old": plan.previous, "candidate": plan.candidate, "commits": len(plan.commits),
                          "changes": len(plan.changes), "conflicts": len(plan.conflicts), "adopted": len(plan.adopted),
                          "blockers": len(plan.blockers), "report": str(folder / "report.json")}))
        return 0
    def derive_step(write: bool) -> dict:
        from .derive import derive
        changed = derive(item, integration.raw, None, write=write)["changed"]
        return {"changed": changed + generate(item, integration.raw.get("generate", []), write=write)}

    def validate() -> None:
        todo: list[str] = []
        load_item(root, "subshells", item, draft=todo)
        if refused_files(item, integration, plan, problems := CatalogueError("\n".join(todo))):
            raise problems
        if todo != plan.todo:
            raise OpenWork(todo)

    steps = (validate, lambda: generate_category(root, "subshells", draft=item.name))
    held: dict[str, str] = {}
    literal: dict[str, str] = {}  # file to add to [shell] shared -> the file that names it
    sharing = True
    report = None

    def replan():
        fresh = plan_update(item, integration, sources, held)
        fresh.new, fresh.blockers = new, plan.blockers
        fresh.warnings += notes
        return fresh

    released = released_version(root, f"origin/{args.base}" if args.command == "prepare" else "HEAD", item.name)
    while report is None:
        added = [p for p, user in literal.items() if user not in held and plan.writes.get(p, local_path(item, p).is_file()) not in (None, False)]
        if added:
            plan.writes["item.toml"] = shared.declare(local_path(item, "item.toml").read_text(), added).encode()
            plan.settled[:] = [s for s in plan.settled if s["how"] != SHARED] + [{"file": p, "line": 0, "how": SHARED} for p in added]
        try:
            report = apply_plan(root, item, integration, plan, *steps, derive=derive_step, released=released)
        except OpenWork as work:
            plan.todo = work.args[0]
        except Exception as error:
            if sharing and isinstance(error, CatalogueError):
                merged = {row["local"] for row in plan.changes if row.get("local")}
                found = {p: f for p, f in shared.literal_loads(str(error), item.name, lambda p: local_path(item, p).is_file()).items() if f in merged and p not in literal}
                if found:
                    literal.update(found)
                    continue
            if refused := refused_files(item, integration, plan, error):
                held.update(refused)
                plan = replan()
                continue
            if literal:
                # a shared file must never cost the update: go on without them
                literal.clear()
                sharing, held = False, {}
                plan = replan()
                continue
            plan.blockers.append(f"Candidate static validation failed: {error}")
            plan.writes.clear()
            plan.revisions = dict(plan.pins)
            plan.revision = plan.previous
            report = apply_plan(root, item, integration, plan, *steps, released=released)
    if args.command == "merge":
        print(json.dumps({"item": item.name, "files": len(plan.writes), "conflicts": len(report["conflicts"]),
                          "toFix": len(report["todo"]), "blockers": len(report["blockers"]), "pinAdvanced": plan.advanced}))
        return 0
    changed = commit_candidate(root, item.name, plan.candidate, bool(plan.blockers or plan.conflicts or plan.todo))
    output("changed", "true" if changed else "false")
    output("publish", "true" if publication_pending(root, f"origin/{args.base}", item.name) else "false")
    print(json.dumps({"item": item.name, "changed": changed, "conflicts": len(report["conflicts"]), "toFix": len(report["todo"]), "blockers": len(report["blockers"]), "pinAdvanced": plan.advanced}))
    if summary := os.environ.get("GITHUB_STEP_SUMMARY"):
        with open(summary, "a") as target:
            target.write(markdown(item.name, report))
    return 0


def status(args, item: Path, integration: Integration) -> int:
    from .status import divergence
    sources = open_sources(args, integration) if args.fetch else None
    if sources:
        follow.prepare(item, integration, sources)
    report, lock = divergence(item, integration, sources)
    write_item(item, DIVERGENCE, json_bytes(report))
    if sources and lock != load_lock(item):
        write_item(item, LOCK, json_bytes(lock_value(lock)))
    print(json.dumps({"item": item.name, "summary": report["summary"], "patchedLines": report["patchedLines"],
                      "linesCounted": report["linesCounted"], **({"budget": report["budget"]} if "budget" in report else {})}))
    return 1 if report.get("budget", {}).get("over") else 0


def resolve(args, item: Path, integration: Integration) -> int:
    """Mark hand-resolved conflicts: drop them from conflicts.json and move each file's merge base to its current pin."""
    if not args.paths:
        raise UpstreamError("Name the resolved files")
    conflicts, lock = load_conflicts(item), load_lock(item)
    done, remaining = causes.resolved(conflicts, args.paths)
    waiting = {row.get("target") for row in causes.unfold(remaining)}
    for row in done:
        if row.get("target") and row["target"] not in waiting and row.get("kind") not in ("shortcut", "broken"):  # those name Ryoku's own files
            repo, path = integration.split(row["path"])
            if repo in {u.repo for u in integration.upstreams}:
                lock[row["target"]] = {"upstream": repo, "path": path, "since": integration.upstream(repo).revision}
    if not done:
        raise UpstreamError("No listed conflict matches " + ", ".join(args.paths))
    write_item(item, CONFLICTS, json_bytes({"schema": 1, "conflicts": remaining}) if remaining else None)
    write_item(item, LOCK, json_bytes(lock_value(lock)))
    print(json.dumps({"item": item.name, "resolved": len(done), "remaining": len(remaining)}))
    return 0


def run(args) -> int:
    if not re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9_./-]*", args.base) or ".." in args.base:
        raise UpstreamError("Invalid target branch")
    root = Path(args.root).resolve()
    if args.command == "list":
        items = tracked_items(root)
        if args.only and args.only != "all":
            items = [i for i in items if i == args.only]
        print(json.dumps(items) if args.json else "\n".join(items))
        return 0
    if args.command == "notice":
        client = GitHub(os.environ.get("GITHUB_REPOSITORY", ""), os.environ.get("GH_TOKEN", ""))
        print(client.notice(os.environ["GITHUB_RUN_ID"], args.base))
        return 0
    if not args.item:
        raise UpstreamError(f"{args.command} needs an item id")
    item = item_path(root, args.item)
    if args.command == "adopt":
        from .adopt import adopt
        if local_path(item, CONFIG).exists():
            raise UpstreamError(f"{item.name} already has {CONFIG}; adopt only bootstraps items without one")
        if not args.upstream or not args.branch:
            raise UpstreamError("adopt needs --upstream owner/repo and --branch")
        source = GitSource(Path(args.cache).expanduser(), args.upstream, args.branch, [args.revision] if args.revision else [])
        candidate, summary = adopt(item, source, args.revision or source.head)
        write_item(item, CANDIDATE, json_bytes(candidate))
        print(json.dumps(dict(summary, candidate=CANDIDATE), indent=2))
        return 0
    integration = Integration.load(item)
    if integration.origin != "upstream":
        print(f"{item.name}: Ryoku-original, no upstream to track")
        output("changed", "false")
        output("publish", "false")
        return 0
    if args.command == "status":
        return status(args, item, integration)
    if args.command == "resolve":
        return resolve(args, item, integration)
    if args.command == "derive":
        from .derive import derive
        result = derive(item, integration.raw, None)
        print(json.dumps({"item": item.name, "changed": result.get("changed", []), "new": result.get("new", []), "warnings": result.get("warnings", [])}, indent=2))
        return 0
    if args.command == "discover-pin":
        from .discover import discover
        report, lock = discover(item, integration, open_sources(args, integration))
        if args.write:
            write_item(item, LOCK, json_bytes(lock_value(lock)))
        print(json.dumps(report, indent=2))
        return 0
    if not integration.enabled and args.command != "inspect":
        if args.command == "publish":
            raise UpstreamError("Disabled integration: " + integration.raw["reason"])
        print(f"{item.name}: disabled — {integration.raw['reason']}")
        if args.command != "merge":
            output("changed", "false")
            output("publish", "false")
        return 0
    if not integration.enabled:
        integration = Integration.parse(dict(integration.raw, enabled=True))
    return update(args, root, item, integration)


def main(argv=None) -> int:
    parser = argparse.ArgumentParser(description="Maintain faithful upstream ports without running upstream code")
    parser.add_argument("command", choices=("list", "status", "inspect", "prepare", "merge", "publish", "resolve", "adopt", "discover-pin", "derive", "notice"))
    parser.add_argument("item", nargs="?")
    parser.add_argument("paths", nargs="*", help="resolve: the resolved local files (or upstream paths)")
    parser.add_argument("--root", default=str(Path(__file__).resolve().parents[3]))
    # drafts go where every pull request goes; main is generated from stable.json
    parser.add_argument("--base", default="unstable-dev")
    parser.add_argument("--cache", default=str(Path.home() / ".cache/ryostore-upstream"))
    parser.add_argument("--out", default="upstream-report")
    parser.add_argument("--json", action="store_true", help="list: print a JSON array (the workflow matrix)")
    parser.add_argument("--only", default="", help="list: keep only this item (or all)")
    parser.add_argument("--fetch", action="store_true", help="status: read upstream to count patched lines and fill lock.json")
    parser.add_argument("--write", action="store_true", help="discover-pin: record each file's since in lock.json")
    parser.add_argument("--upstream", help="adopt: owner/repo")
    parser.add_argument("--branch", help="adopt: tracked branch")
    parser.add_argument("--revision", help="adopt: full revision (default: branch head)")
    args = parser.parse_args(argv)
    try:
        return run(args)
    except (OSError, ValueError, RuntimeError, subprocess.SubprocessError) as error:
        print(f"upstream: {error}", file=sys.stderr)
        if os.environ.get("GITHUB_ACTIONS"):
            detail = str(error).replace("%", "%25").replace("\r", "%0D").replace("\n", "%0A")
            print(f"::error title=Upstream {args.command} {args.item or ''}::{detail}")
        return 1
