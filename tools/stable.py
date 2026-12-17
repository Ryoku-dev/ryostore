#!/usr/bin/env python3
"""Check the stable pins in stable.json, or build the stable view that main carries."""

from __future__ import annotations

import argparse
from pathlib import Path
import sys

from ryostore_tools.tracks import STABLE_FILE, Git, TrackError, build, check, format_pins, load_pins


REPO_ROOT = Path(__file__).resolve().parent.parent


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=REPO_ROOT, help="catalogue checkout to read")
    commands = parser.add_subparsers(dest="command", required=True)
    checking = commands.add_parser("check", help=f"check {STABLE_FILE} in the work tree")
    checking.add_argument("--head", default="HEAD", help="history every pin must come from (default: HEAD)")
    checking.add_argument("--previous", default="origin/main", help="the current stable view, for re-pin warnings")
    building = commands.add_parser("build", help="print the tree object of the stable view")
    building.add_argument("--source", default="HEAD", help="unstable-dev commit to build from (default: HEAD)")
    args = parser.parse_args(argv)
    git = Git(args.root.resolve())
    try:
        if args.command == "check":
            # Branches cut before the pins existed carry none; building still refuses that.
            if not (git.root / STABLE_FILE).is_file():
                print(f"{STABLE_FILE}: not here, nothing pinned to check")
                return 0
            text = (git.root / STABLE_FILE).read_text(encoding="utf-8")
            head, previous = git.resolve(args.head), git.resolve(args.previous)
            if head is None:
                raise TrackError(f"{args.head}: not a commit here")
        else:
            head = git.resolve(args.source)
            if head is None:
                raise TrackError(f"{args.source}: not a commit here")
            raw = git.show(head, STABLE_FILE)
            # Fail closed: building without pins would empty main for every stable machine.
            if raw is None:
                raise TrackError(f"{STABLE_FILE} is missing at {head[:10]}; refusing to build an empty stable view")
            text, previous = raw.decode("utf-8"), None
        pins = load_pins(text)
        errors, warnings = check(git, pins, head, previous)
        if format_pins(pins) != text:
            errors.append(f"{STABLE_FILE}: keep one item per line, ids sorted, as docs/submissions.md shows")
        for warning in warnings:
            print(f"warning: {warning}", file=sys.stderr)
        if errors:
            raise TrackError("\n".join(errors))
        if args.command == "check":
            print(f"{STABLE_FILE}: {sum(len(pins[category]) for category in pins)} pins are good")
        else:
            print(build(git, pins, head))
    except (OSError, TrackError) as error:
        print(error, file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
