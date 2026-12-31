#!/usr/bin/env python3
"""Tansu's installed plugins for PluginService.qml and PluginState.qml: the verbs of
upstream's scripts/state/plugin-state.sh. `start` is the first scan of a shell: it leaves
the helper's mark that `loaded` removes, so a plugin that takes the shell down stays off."""
import os
import re
import sys

from plugin_paths import ITEM, cp, home, index, plugins, records, state

ID = re.compile(r"[a-z0-9][a-z0-9-]{0,39}")


def scan():
    if index().get("off") or not plugins.is_dir():
        return
    parts = (home / "parts").resolve()
    for link in sorted(plugins.iterdir()):
        # ours only: a link into an installed repository
        if not (link.is_symlink() and link.is_dir() and parts in link.resolve().parents):
            continue
        files = " ".join(f for f in ("Widget.qml", "Bar.qml", "Popup.qml", "Service.qml") if (link / f).is_file())
        print(f"\x1e{link.name}\x1f{files}\x1f{link.resolve()}")
        if (link / "plugin.json").is_file():
            print((link / "plugin.json").read_text(encoding="utf-8", errors="replace"))


def main(mode, *args):
    if mode in ("start", "scan"):
        if mode == "start" and (home / "index.json").exists():
            cp.run([ITEM, "start"])
        scan()
    elif mode == "loaded":
        cp.run([ITEM, "loaded"])
    elif mode == "dir":
        print(plugins)
    elif mode == "load" and ID.fullmatch(args[0]):
        path = state / f"{args[0]}.json"
        if path.is_file():
            print(path.read_text(encoding="utf-8"), end="")
    elif mode == "save" and ID.fullmatch(args[0]):
        state.mkdir(parents=True, exist_ok=True)
        part = state / f"{args[0]}.json.tmp"
        part.write_text(args[1] + "\n", encoding="utf-8")
        part.replace(state / f"{args[0]}.json")
    elif mode == "secret":
        if args[0] and os.path.isfile(args[0]):
            sys.stdout.write(open(args[0], encoding="utf-8", errors="replace").read())
    else:
        sys.exit(2)


if __name__ == "__main__":
    try:
        main(*sys.argv[1:])
    except (cp.Refused, OSError) as error:
        print(error, file=sys.stderr)
        sys.exit(1)
