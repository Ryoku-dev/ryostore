#!/usr/bin/env python3
"""Write the archives of the item versions the Store lists. packs.yml runs this after a merge."""

from __future__ import annotations

import argparse
from pathlib import Path
import sys

from ryostore_tools.packs import write
from ryostore_tools.tracks import STABLE_FILE, Git, TrackError, load_pins


REPO_ROOT = Path(__file__).resolve().parent.parent


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=REPO_ROOT, help="catalogue checkout to read")
    parser.add_argument("--source", default="HEAD", help="unstable-dev commit to pack (default: HEAD)")
    parser.add_argument("--have", type=Path, help="names that are published already, one a line, oldest first")
    parser.add_argument("--spare", type=Path, help="write the names of published archives to delete here")
    parser.add_argument("out", type=Path, help="folder for the new archives")
    args = parser.parse_args(argv)
    git = Git(args.root.resolve())
    try:
        head = git.resolve(args.source)
        raw = git.show(head, STABLE_FILE) if head else None
        if raw is None:
            raise TrackError(f"{args.source}: no commit with a {STABLE_FILE}")
        have = args.have.read_text(encoding="utf-8").split() if args.have else []
        lines, spare = write(git, load_pins(raw.decode("utf-8")), head, have, args.out)
        if args.spare:
            args.spare.write_text("".join(name + "\n" for name in spare), encoding="utf-8")
    except (OSError, TrackError) as error:
        print(error, file=sys.stderr)
        return 1
    print("\n".join(lines) or "every archive is there")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
