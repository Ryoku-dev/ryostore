#!/usr/bin/env python3
"""Print an item's parts: files and bytes of each, and the loads the closure could not
follow, so the item's owner can declare them with include, barInclude or shared."""
from __future__ import annotations

import argparse
from pathlib import Path
import sys

from ryostore_tools.catalogue import CatalogueError, item_directories, item_plan
from ryostore_tools.parts import Dynamic, Plan


REPO_ROOT = Path(__file__).resolve().parent.parent
CATEGORY = "subshells"


def size(value: int) -> str:
    for unit in ("B", "KiB", "MiB"):
        if value < 1024 or unit == "MiB":
            return f"{value:.0f} {unit}" if unit == "B" else f"{value:.1f} {unit}"
        value /= 1024
    return ""


def describe(dynamic: Dynamic, held: set[str]) -> str:
    missing = dynamic.missing(held)
    if not dynamic.candidates:
        reach = "reach unknown"
    else:
        reach = f"{'each of' if dynamic.every else 'one of'} {len(dynamic.candidates)} file(s)"
        if missing:
            reach += f", {len(missing)} not held: " + ", ".join(missing[:3]) + (" ..." if len(missing) > 3 else "")
    return f"{dynamic.where}: {dynamic.text}  [{reach}]"


def report(label: str, plan: Plan, sizes: dict[str, int], key: str | None, details: bool) -> None:
    core = set(plan.core)
    core_bytes = sum(sizes[path] for path in core)
    print(f"{label}  core: {len(core)} files, {size(core_bytes)}")
    for part_key, part in sorted(plan.parts.items()):
        if key is not None and part_key != key:
            continue
        held = core | set(part.files)
        loads = list(part.dynamic) + ([] if part_key == "desktop" else list(plan.core_dynamic))
        open_loads = [dynamic for dynamic in loads if dynamic.missing(held)]
        total = core_bytes + sum(sizes[path] for path in part.files)
        print(f"  {part_key:<44} {len(held):>5} files {size(total):>10}  unresolved {len(loads)} ({len(open_loads)} not held)")
        if details:
            for dynamic in loads:
                print(f"      {describe(dynamic, held)}")
        if key is not None:
            for path in sorted(held):
                print(f"      {path}")


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("item", nargs="?", help="item id or subshells/<id>; default: every item, summary only")
    parser.add_argument("key", nargs="?", help="one part key (bar, desktop, <kind>/<rowId>): also list its files")
    args = parser.parse_args(argv)
    if args.item:
        item_id = args.item.removeprefix(f"{CATEGORY}/")
        directories = [REPO_ROOT / CATEGORY / item_id]
        if not (directories[0] / "item.toml").is_file():
            print(f"{CATEGORY}/{item_id}: item.toml is missing", file=sys.stderr)
            return 1
    else:
        directories = item_directories(REPO_ROOT, CATEGORY)
    failed = False
    for directory in directories:
        label = f"{CATEGORY}/{directory.name}"
        try:
            plan = item_plan(REPO_ROOT, CATEGORY, directory)
        except CatalogueError as error:
            print(f"{label}: {error}", file=sys.stderr)
            failed = True
            continue
        if args.key is not None and args.key not in plan.parts:
            print(f"{label}: no part {args.key!r}; parts: {', '.join(sorted(plan.parts))}", file=sys.stderr)
            return 1
        sizes = {path: (directory / path).stat().st_size for path in set(plan.core).union(*(part.files for part in plan.parts.values()))}
        report(label, plan, sizes, args.key, details=bool(args.item))
    return 1 if failed else 0


if __name__ == "__main__":
    raise SystemExit(main())
