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

from ryostore_tools.submissions import _uploaded_image, evaluate, repository_image, screenshot_references


ROOT = Path(__file__).resolve().parent.parent


def git(*args: str, required: bool = True) -> str:
    result = subprocess.run(["git", "-C", str(ROOT), *args], capture_output=True, text=True)
    if required and result.returncode:
        raise ValueError("Git could not inspect the contribution; fetch the base branch first")
    return result.stdout if result.returncode == 0 else ""


def local(args):
    head = git("rev-parse", "HEAD").strip()
    base = git("rev-parse", "--verify", "--end-of-options", args.base + "^{commit}").strip()
    paths = git("diff", "--name-only", f"{base}...HEAD").splitlines()
    body = args.body.read_text(encoding="utf-8")
    identities = {}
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
        if new and tomllib.loads(new).get("official", False) and not (tomllib.loads(old) if old else {}).get("official", False):
            promotions.append(item)
    return evaluate(body, head, args.author, paths, official_promotions=tuple(promotions), screenshot_ids=identities)


def main(argv=None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    check = commands.add_parser("check", help="Check a draft PR body without contacting GitHub")
    check.add_argument("--body", type=Path, required=True)
    check.add_argument("--base", default="origin/main")
    check.add_argument("--author", required=True, help="Your GitHub login, without @")
    check.add_argument("--repository", default="Ryoku-dev/ryostore", help="Repository owning screenshot URLs")
    commands.add_parser("github", help="Handle a metadata event from a trusted base-branch workflow")
    commands.add_parser("labels", help="Create the repository's submission labels using GH_TOKEN")
    args = parser.parse_args(argv)
    try:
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
            event = json.loads(Path(os.environ["GITHUB_EVENT_PATH"]).read_text(encoding="utf-8"))
            url = "https://github.com/" + repository + "/actions/runs/" + os.environ["GITHUB_RUN_ID"]
            decision = Gate(client, repository, url).run(event)
        lines = [f"Origin: {decision.origin}", f"Product changes: {', '.join(decision.products) or 'none (repository maintenance)'}"]
        lines += ["- " + problem for problem in decision.problems]
        if not decision.problems:
            lines.append("Submission evidence is complete. This is not machine, visual or content certification; CODEOWNER approval is required.")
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
