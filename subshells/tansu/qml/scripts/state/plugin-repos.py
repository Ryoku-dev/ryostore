#!/usr/bin/env python3
"""Tansu's plugin repositories for PluginRepoService.qml: the verbs and output of upstream's
scripts/state/plugin-repos.sh, on Ryoku's community-parts helper.

Differences from upstream, on purpose: only repositories on the maker's own list install
(no From a URL); the helper fetches one commit and refuses links, paths that leave the
folder and set-uid files; nothing runs; nothing checks for updates by itself."""
import json
import os
import re
import shutil
import sys
import time

from plugin_paths import ITEM, cp, home, listcache, lockfile, plugins, records, repos, seen, state

LIST_URL = "https://raw.githubusercontent.com/Blapples/SekaiPop/main/plugins.json"
KEY = re.compile(r"[A-Za-z0-9][A-Za-z0-9-]{0,38}/[A-Za-z0-9._-]{1,100}")
ID = re.compile(r"[a-z0-9][a-z0-9-]{0,39}")
ICONS = "eb0b04b73c57ebe7717b941855e791ef2413421c"  # the maker's commit this port follows


def icons():
    """A plugin may name any of the maker's icons; the ones Tansu does not use arrive with the first plugin."""
    # ponytail: two of the five styles (what every icon falls back to); the others when someone asks
    for style in ("outline", "bold"):
        if not (home / "packs" / f"icons-{style}").is_dir():
            try:
                cp.run([ITEM, "pack", f"icons-{style}", "Blapples/SekaiPop", "--commit", ICONS,
                        "--dir", f"sekaipop/assets/icons/{style}", "--only", "svg"])
            except cp.Refused as error:  # the plugin still works, with font icons
                print(f"icons: {error}", file=sys.stderr)


def name_of(key):
    if not KEY.fullmatch(key) or key.split("/")[1] in (".", ".."):
        raise cp.Refused("not a repository")
    return key.replace("/", ".")


def write(path, text):
    path.parent.mkdir(parents=True, exist_ok=True)
    part = path.with_name(path.name + ".new")
    part.write_text(text, encoding="utf-8")
    part.replace(path)


def listed(key):
    try:
        entries = json.loads(listcache.read_text(encoding="utf-8"))
        entries = entries.get("plugins", []) if isinstance(entries, dict) else entries
        return any(str(e.get("repo", "")).lower() == key.lower() for e in entries if isinstance(e, dict))
    except (OSError, ValueError, AttributeError):
        return False


def installed(key):
    name = name_of(key)
    return next((p for p in cp.run([ITEM, "list"])["parts"] if p["name"] == name), None)


def move(key, commit):
    """Update or go back: the same install, at a commit the helper or the maker named."""
    have = installed(key)
    if not have:
        print("status=missing")
        return
    part = cp.run([ITEM, "install", have["repo"], "--name", have["name"], "--commit", commit])["part"]
    relink(have["name"])
    print(f"previous={have['commit']}\nstatus=ok\ncommit={part['commit']}")


def relink(name):
    """A link whose folder the new commit no longer has would break the scan; drop it."""
    for link in plugins.glob("*"):
        if link.is_symlink() and not link.exists():
            link.unlink()


def main(mode, *args):
    if mode == "paths":
        print(f"repos={repos}\nplugins={plugins}\nlock={lockfile}\nlist={listcache}")
    elif mode == "fetch-list":
        try:
            write(listcache, json.dumps(cp.catalog(LIST_URL)["data"]))
            print("status=ok")
        except cp.Refused as error:
            offline = re.search(r"resolve|unreachable|timed out|refused", str(error), re.I)
            print("status=offline" if offline else f"status=error\nreason={error}")
        if listcache.is_file():
            print(f"at={int(listcache.stat().st_mtime)}")
    elif mode == "list":
        if listcache.is_file():
            print(f"at={int(listcache.stat().st_mtime)}\n{listcache.read_text(encoding='utf-8')}")
    elif mode == "look":
        print("status=error\nreason=only plugins on the maker's list can be installed")
    elif mode == "agree":
        cp.run([ITEM, "agree"])
        print("status=ok")
    elif mode == "agreed":
        print(f"agreed={'yes' if cp.run([ITEM, 'list'])['agreed'] else 'no'}")
    elif mode == "switched":
        print(f"off={'yes' if cp.run([ITEM, 'list'])['off'] else 'no'}")
    elif mode == "switch":
        cp.run([ITEM, "off" if args[0] == "off" else "on"])
        print("status=ok")
    elif mode == "install":
        key = args[1]
        name = name_of(key)
        if not listed(key):
            print("status=error\nreason=not on the maker's list")
            return
        if installed(key):
            print("status=exists")
            return
        part = cp.run([ITEM, "install", key, "--name", name])["part"]
        found = records(repos / name)
        if not found:
            cp.run([ITEM, "remove", name])
            print("status=noplugin")
            return
        icons()
        print(f"status=ok\ncommit={part['commit']}\n{found}")
    elif mode == "link":
        key, path, ident = args
        source = repos / name_of(key) / path if path else repos / name_of(key)
        if not ID.fullmatch(ident) or ".." in path.split("/") or path.startswith("/") or not (source / "plugin.json").is_file():
            print("status=error")
            return
        link = plugins / ident
        if link.exists() and not link.is_symlink():
            print("status=exists")
            return
        if link.is_symlink() and link.exists() and repos.resolve() not in link.resolve().parents:
            print("status=exists")
            return
        plugins.mkdir(parents=True, exist_ok=True)
        link.unlink(missing_ok=True)
        link.symlink_to(source)
        print("status=ok")
    elif mode == "check":
        for key in args:
            have = installed(key)
            print(f"\x1e{key}")
            if not have:
                print("status=missing")
                continue
            try:
                newest = cp.run([ITEM, "resolve", have["repo"]])["commit"]
            except cp.Refused as error:
                print("status=offline" if re.search(r"resolve|unreachable|timed out", str(error), re.I) else "status=norepo")
                continue
            behind = 0 if newest == have["commit"] else 1
            print(f"status=ok\nhead={have['commit'][:7]}\nupstream={newest[:7]}\nbehind={behind}")
            if behind:
                print(f"log={newest[:7]}|newer version by its author|")
    elif mode == "update":
        have = installed(args[0])
        move(args[0], cp.run([ITEM, "resolve", have["repo"]])["commit"] if have else "")
    elif mode == "goback":
        have = installed(args[0])
        # only the version that was here before: any other hash could be a fork's
        if have and args[1] != have["previous"]:
            print("status=error\nreason=only the version from before the last update can come back")
            return
        move(args[0], args[1])
    elif mode == "remove":
        name = name_of(args[0])
        folder = (repos / name).resolve()
        for link in plugins.glob("*"):
            if link.is_symlink() and (link.resolve() == folder or folder in link.resolve().parents):
                link.unlink()
                print(f"unlinked={link.name}")
        cp.run([ITEM, "remove", name])
        print("status=ok")
    elif mode == "purge":  # Remove all: every plugin, its settings and secrets, and the consent
        cp.run([ITEM, "purge"])
        shutil.rmtree(state, ignore_errors=True)
        print("status=ok")
    elif mode == "forget":
        if ID.fullmatch(args[0]):
            (state / f"{args[0]}.json").unlink(missing_ok=True)
    elif mode == "needs":
        for program in args:
            if re.fullmatch(r"[A-Za-z0-9._+-]+", program):
                print(f"{program}={'yes' if shutil.which(program) else 'no'}")
    elif mode == "seen":
        if args:
            write(seen, args[0] + "\n")
        elif seen.is_file():
            print(seen.read_text(encoding="utf-8"), end="")
    elif mode == "lock":
        if lockfile.is_file():
            print(lockfile.read_text(encoding="utf-8"), end="")
    elif mode == "lock-save":
        write(lockfile, args[0] + "\n")
    else:
        sys.exit("usage: plugin-repos.py <verb> [args]")


if __name__ == "__main__":
    try:
        main(*sys.argv[1:])
    except (cp.Refused, OSError) as error:
        print(f"status=error\nreason={error}")
