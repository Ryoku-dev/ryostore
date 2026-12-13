#!/usr/bin/env python3
from __future__ import annotations

import argparse
from pathlib import Path
import sys

from ryostore_tools.catalogue import CatalogueError, build


REPO_ROOT = Path(__file__).resolve().parent.parent


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description="Validate catalogue items and write their manifest.json and the category registry.json.",
    )
    parser.add_argument("items", nargs="*", metavar="<category>/<id>", help="items to build; default: every item")
    parser.add_argument("--check", action="store_true", help="write nothing; require current generated files and resource measurements for downloadable items")
    parser.add_argument("--root", type=Path, default=REPO_ROOT, help="catalogue tree to validate with these trusted tools")
    args = parser.parse_args(argv)
    root = args.root.resolve()
    notes: list[str] = []
    try:
        written = build(root, args.items, check=args.check, notes=notes)
    except CatalogueError as error:
        print(error, file=sys.stderr)
        return 1
    if args.check:
        print("catalogue is current")
    for note in notes:
        print(f"warning: {note}", file=sys.stderr)
    for path in written:
        print(f"wrote {path.relative_to(root)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
