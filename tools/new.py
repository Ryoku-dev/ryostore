#!/usr/bin/env python3
from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path
import re
import shutil
import sys

from ryostore_tools.catalogue import CATEGORIES, ID_PATTERN
from ryostore_tools.upstream.model import REPOSITORY, SHA


REPO_ROOT = Path(__file__).resolve().parent.parent
CATEGORY_ALIASES = {"subshell": "subshells", "subshells": "subshells", "widget": "subshells"}
PARTS = ("bar", "dock", "launcher")
TEXT_SUFFIXES = {".toml", ".json", ".qml", ".md"}
INTEGRATION = "data/upstream/integration.json"


def display_name(item_id: str) -> str:
    return " ".join(part.capitalize() for part in item_id.split("-"))


def camel(item_id: str) -> str:
    """Widget prefixes are camelCase setting keys."""
    first, *rest = item_id.split("-")
    return first + "".join(part.capitalize() for part in rest)


def contribution_id(item_id: str, kind: str) -> str:
    suffix = "-" + kind
    if ID_PATTERN.fullmatch(item_id + suffix):
        return item_id + suffix
    digest = hashlib.sha256(item_id.encode()).hexdigest()[:8]
    prefix = item_id[:31 - len(suffix) - len(digest) - 1].rstrip("-")
    return f"{prefix}-{digest}{suffix}"


def integration(repo: str, branch: str, revision: str) -> dict:
    """A schema-2 upstream integration with no rules yet; docs/upstream-maintenance.md fills it in."""
    if not REPOSITORY.fullmatch(repo):
        raise ValueError("--upstream must be a GitHub owner/repository")
    if not SHA.fullmatch(revision):
        raise ValueError("--revision must be the full 40-character commit the port starts from")
    return {
        "schema": 2,
        "enabled": True,
        "reason": "",
        "origin": "upstream",
        "upstreams": [{"repo": repo, "branch": branch, "revision": revision}],
        "rules": [],
        "exceptions": {},
        "excluded": {},
        "adapters": [],
        "identityExclusions": {},
        "bindingSources": [],
        "budget": {"maxPatchedLines": 0},
    }


def scaffold(
    root: Path, category_arg: str, item_id: str, *, only: str = "",
    upstream: str = "", branch: str = "main", revision: str = "",
) -> Path:
    category = CATEGORY_ALIASES.get(category_arg)
    if category not in CATEGORIES:
        raise ValueError(f"unknown category {category_arg!r}")
    if not ID_PATTERN.fullmatch(item_id):
        raise ValueError("id must match ^[a-z][a-z0-9-]{1,30}$")
    template = "widget" if category_arg == "widget" else "subshell"
    if only and (only not in PARTS or template != "subshell"):
        raise ValueError("only keeps one part of the subshell starter: " + ", ".join(PARTS))
    port = integration(upstream, branch, revision) if upstream or revision else None
    source = root / "templates" / template
    destination = root / category / item_id
    if destination.exists():
        raise ValueError(f"{category}/{item_id} already exists")
    shutil.copytree(source, destination)
    name = display_name(item_id)
    placeholder = re.compile(re.escape(f"example-{template}") + r"(?:-(dock|launcher|default|settings))?")

    def identity(text: str) -> str:
        text = placeholder.sub(lambda match: contribution_id(item_id, match[1]) if match[1] else item_id, text)
        text = text.replace("exampleWidget", camel(item_id)).replace(f"Example {template.capitalize()}", name)
        # a part says which subshell it came with; on its own it is just the name
        return re.sub(r"\bExample (Dock|Launcher)\b", name if only else rf"{name} \1", text)

    # Component folders and data files are named by their contribution ids.
    for path in sorted(destination.rglob("*"), key=lambda path: len(path.parts), reverse=True):
        if path.is_file() and (path.suffix in TEXT_SUFFIXES or path.name == "NOTICE"):
            path.write_text(identity(path.read_text(encoding="utf-8")), encoding="utf-8")
        renamed = identity(path.name)
        if renamed != path.name:
            path.rename(path.with_name(renamed))
    item_path = destination / "item.toml"
    item_text = item_path.read_text(encoding="utf-8")
    item_text = re.sub(r'^name = ".*"$', f'name = "{name}"', item_text, flags=re.MULTILINE)
    # A default preset is the one row named <item>-default; longer ids cannot carry one.
    if template == "subshell" and (only or contribution_id(item_id, "default") != f"{item_id}-default"):
        item_text = item_text.split("[[provides.preset]]", 1)[0].rstrip() + "\n"
        shutil.rmtree(destination / "data/presets")
    if only or port is not None:
        # A part on its own and a port have no support link.
        item_text = re.sub(r"# Your own Ko-fi.*?\n\n", "", item_text, count=1, flags=re.DOTALL)
    if only:
        # One part on its own: the other part folders go, and only the bar has an entry and settings.
        for kind in list((destination / "qml/components").iterdir()):
            if kind.name != only:
                shutil.rmtree(kind)
        if only != "launcher":
            shutil.rmtree(destination / "qml/shared")
        if only == "bar":
            item_text = item_text.replace("standaloneBar = true", "standaloneBar = true\ncomponentsOnly = true")
            item_text = item_text.replace("# The dock and launcher are found from their folders under qml/components/.\n\n", "")
        else:
            item_text = item_text.split("[shell]", 1)[0] + f"[shell]\ncomponentsOnly = true\n\n# The {only} is found from its folder under qml/components/.\n"
            shutil.rmtree(destination / "data/settings")
        item_text = re.sub(r'^summary = .*$', f'summary = "A {only} on its own"', item_text, flags=re.MULTILINE)
        item_text = re.sub(r'^description = .*$', f'description = "Describe your {only} here: what it does, what you can change, and what makes it different."', item_text, flags=re.MULTILINE)
        item_text = re.sub(r'^tags = .*$', f'tags = ["{only}"]', item_text, flags=re.MULTILINE)
    if port is not None:
        item_text = item_text.replace('origin = "ryoku-original"', f'upstream = "https://github.com/{upstream}"')
        (destination / "NOTICE").unlink()  # it speaks for a maker of an original; a port carries its upstream's
        target = destination / INTEGRATION
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_text(json.dumps(port, indent=2) + "\n", encoding="utf-8")
    item_path.write_text(item_text, encoding="utf-8")
    return destination


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Create an item from a catalogue template.")
    parser.add_argument("category", help="subshell or widget")
    parser.add_argument("id")
    parser.add_argument("--only", default="", choices=PARTS, help="Keep one part of the subshell starter")
    parser.add_argument("--upstream", default="", metavar="OWNER/REPO", help="Port of this GitHub repository: writes data/upstream/integration.json")
    parser.add_argument("--branch", default="main", help="Upstream branch the bot follows (default: main)")
    parser.add_argument("--revision", default="", metavar="SHA", help="Full upstream commit the port starts from; required with --upstream")
    args = parser.parse_args(argv)
    try:
        destination = scaffold(
            REPO_ROOT, args.category, args.id, only=args.only,
            upstream=args.upstream, branch=args.branch, revision=args.revision,
        )
    except (OSError, ValueError) as error:
        print(error, file=sys.stderr)
        return 1
    print(destination.relative_to(REPO_ROOT))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
