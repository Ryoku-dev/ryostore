#!/usr/bin/env python3
"""Check a PR's declarations locally, or handle trusted GitHub metadata events."""

from __future__ import annotations

import argparse
import json
import os
from pathlib import Path
import subprocess
import sys
import tomllib

from ryostore_tools.catalogue import CatalogueError, load_item
from ryostore_tools.standards import problems as standard_problems
from ryostore_tools.submissions import _uploaded_image, evaluate, repository_image, screenshot_references


ROOT = Path(__file__).resolve().parent.parent


def git(*args: str, required: bool = True) -> str:
    result = subprocess.run(["git", "-C", str(ROOT), *args], capture_output=True, text=True)
    if required and result.returncode:
        raise ValueError("Git could not inspect the contribution; fetch the base branch first")
    return result.stdout if result.returncode == 0 else ""


def standards(base: str) -> int:
    """What `ryostore test` asks, for every changed item that has its own repo."""
    names = git("diff", "--name-only", "--diff-filter=ACMR", f"{base}...HEAD", "--", "subshells").splitlines()
    failed = 0
    for item in sorted({ROOT / "subshells" / name.split("/")[1] for name in names if name.count("/") > 1}):
        if not (item / "item.toml").is_file():
            continue
        if not tomllib.loads((item / "item.toml").read_text(encoding="utf-8")).get("repo"):
            print(f"{item.name}: was in the Store before additions had their own repo, skipped")
            continue
        try:
            found = standard_problems(item, json.loads(load_item(ROOT, "subshells", item).manifest_bytes)["shell"]["provides"])
        except CatalogueError as error:
            found = str(error).splitlines()
        failed += bool(found)
        print("\n".join([f"{item.name}: {'fix these' if found else 'ready'}", *(f"  - {problem}" for problem in found)]))
    return 1 if failed else 0


def local(args):
    head = git("rev-parse", "HEAD").strip()
    base = git("rev-parse", "--verify", "--end-of-options", args.base + "^{commit}").strip()
    paths = git("diff", "--name-only", f"{base}...HEAD").splitlines()
    body = args.body.read_text(encoding="utf-8")
    identities, repos = {}, {}
    for ref in screenshot_references(body):
        if _uploaded_image(ref):
            identities[ref] = ref
            continue
        path = repository_image(ref, args.repository, head)
        entry = git("ls-tree", head, "--", path) if path else ""
        fields = entry.split(None, 3)
        identities[ref] = fields[2] if len(fields) == 4 and fields[:2] == ["100644", "blob"] else None
    promotions = []
    products = evaluate(body, head, args.author, paths).products
    for item in products:
        if not item.startswith("subshells/"):
            continue
        new = git("show", f"{head}:{item}/item.toml", required=False)
        old = git("show", f"{base}:{item}/item.toml", required=False)
        repos[item] = str(tomllib.loads(new).get("repo", "")) or (None if old else "") if new else None
        if new and tomllib.loads(new).get("official", False) and not (tomllib.loads(old) if old else {}).get("official", False):
            promotions.append(item)
    return evaluate(body, head, args.author, paths, official_promotions=tuple(promotions), screenshot_ids=identities, title=args.title, repos=repos)


def main(argv=None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    check = commands.add_parser("check", help="Check a draft PR body without contacting GitHub")
    check.add_argument("--body", type=Path, required=True)
    check.add_argument("--title", default="", help="The pull request's title")
    check.add_argument("--base", default="origin/unstable-dev")
    check.add_argument("--author", required=True, help="Your GitHub login, without @")
    check.add_argument("--repository", default="Ryoku-dev/ryostore", help="Repository owning screenshot URLs")
    commands.add_parser("github", help="Handle a metadata event from a trusted base-branch workflow")
    commands.add_parser("support", help="Judge a pull request's support links with a read-only token, for the github command")
    commands.add_parser("labels", help="Create the repository's submission labels using GH_TOKEN")
    quality = commands.add_parser("standards", help="Check the README, description, previews and [access] of changed items")
    quality.add_argument("--base", default="origin/unstable-dev")
    commands.add_parser("deadlines", help="Warn about failing pull requests, and close those that failed for a week")
    args = parser.parse_args(argv)
    try:
        if args.command == "standards":
            return standards(args.base)
        if args.command == "check":
            decision = local(args)
        else:
            from ryostore_tools.submission_github import Gate
            from ryostore_tools.upstream.github import GitHub

            repository = os.environ["GITHUB_REPOSITORY"]
            client = GitHub(repository, os.environ["GH_TOKEN"])
            if args.command == "labels":
                from ryostore_tools.submission_github import ensure_labels

                ensure_labels(client, repository, json.loads((ROOT / ".github/labels.json").read_text()))
                print("Submission labels are current")
                return 0
            if args.command == "deadlines":
                print("\n".join(Gate(client, repository, "").deadlines()) or "Nothing to do")
                return 0
            event = json.loads(Path(os.environ["GITHUB_EVENT_PATH"]).read_text(encoding="utf-8"))
            if args.command == "support":
                from ryostore_tools.support import judge

                verdict, head, reasons = judge(client, repository, int(event.get("pull_request", {}).get("number") or event["inputs"]["number"]))
                print("\n".join([f"Support links: {verdict}", *(f"- {reason}" for reason in reasons)]))
                with Path(os.environ["GITHUB_OUTPUT"]).open("a", encoding="utf-8") as output:
                    output.write(f"verdict={verdict}\nhead={head}\n")
                return 0
            url = "https://github.com/" + repository + "/actions/runs/" + os.environ["GITHUB_RUN_ID"]
            gate = Gate(client, repository, url, (os.environ.get("SUPPORT_VERDICT", ""), os.environ.get("SUPPORT_HEAD", "")))
            decision = gate.run(event)
            if gate.labels_only:
                print(f"Merged PR labels refreshed ({decision.origin}). Existing reviews and checks are unchanged.")
                return 0
        lines = [f"Origin: {decision.origin}", f"Product changes: {', '.join(decision.products) or 'none (repository maintenance)'}"]
        lines += ["- " + problem for problem in decision.problems]
        if not decision.problems:
            lines.append("The form is complete. A maintainer still reviews the work itself.")
        if decision.sensitive:
            lines.append("Content concern flagged for a maintainer; no keyword-based rejection is performed.")
        report = "\n".join(lines) + "\n"
        print(report)
        if os.environ.get("GITHUB_STEP_SUMMARY"):
            with Path(os.environ["GITHUB_STEP_SUMMARY"]).open("a", encoding="utf-8") as summary:
                summary.write(report)
        return 1 if decision.problems else 0
    except (KeyError, OSError, ValueError) as error:
        print(f"Submission check failed: {error}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
