#!/usr/bin/env python3
import argparse
import hashlib
import json
from pathlib import Path
import sys

from ryostore_tools.keybindings import binding_inventory
from ryostore_tools.keybinding_review import contribution_problems, render_ledger


def main():
    parser = argparse.ArgumentParser(description="Inventory, announce and review contributed shortcuts")
    parser.add_argument("command", choices=("inventory", "announce", "check"))
    parser.add_argument("path", nargs="?")
    parser.add_argument("--base", default="origin/unstable-dev")
    parser.add_argument("--root", default=str(Path(__file__).resolve().parent.parent))
    args = parser.parse_args()
    root = Path(args.root).resolve()
    if args.command == "check":
        problems = contribution_problems(root, args.base)
        print("\n".join(problems) if problems else "Shortcut porting and announcements checked")
        return int(bool(problems))
    if not args.path:
        parser.error("path is required")
    path = Path(args.path)
    if args.command == "inventory":
        content = path.read_bytes()
        print(json.dumps({"path": path.as_posix(), "sha256": hashlib.sha256(content).hexdigest(), "inventory": binding_inventory(path.as_posix(), content)}, indent=2))
    else:
        item = root / path
        item.resolve().relative_to(root)
        value = json.loads((item / "data/keybindings.json").read_text())
        (item / "data/KEYBINDINGS.md").write_text(render_ledger(value))
    return 0


if __name__ == "__main__":
    sys.exit(main())
