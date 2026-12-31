#!/usr/bin/env python3
"""What upstream's `serpantinum-core plugins` does for the plugin system, on Ryoku's community helper.

Only plugins on Serpantinum's own list install, at the commit the list names. Nothing of a
plugin runs here, and everything lands in the folders the shell passes in.
"""
import argparse
import json
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
import time
import urllib.request

import community_parts as parts

REGISTRY = "https://raw.githubusercontent.com/ilyamiro/serpantinum-plugins/HEAD/registry.json"
ID = re.compile(r"[a-z0-9-]{1,40}(\.[a-z0-9-]{1,40})+")
MANIFEST = "serpantinum-plugin.json"
LIMIT = 50 * 1024 * 1024
NAMED = (".qml", ".js", ".svg", ".png", ".jpg", ".jpeg", ".webp")


class Problem(Exception):
    pass


def read(path, default):
    try:
        return json.loads(Path(path).read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return default


def write(path, data):
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    new = path.with_name(path.name + ".new")
    new.write_text(json.dumps(data, indent=2) + "\n", encoding="utf-8")
    new.replace(path)


def download(url):
    with urllib.request.urlopen(url, timeout=15) as answer:
        body = answer.read(5 * 1024 * 1024 + 1)
    if len(body) > 5 * 1024 * 1024:
        raise ValueError("the list is too large")
    return body


def registry(options, fresh=True):
    cached = Path(options.registry_cache) / "registry.json"
    old = read(cached, None)
    if old is not None and not fresh and time.time() - cached.stat().st_mtime < 6 * 3600:
        return listed(old)
    try:
        data = json.loads(download(REGISTRY))
        listed(data)
    except (OSError, ValueError, TypeError, AttributeError) as error:
        if old is None:
            raise Problem(f"Could not read the plugin list: {error}")
        return listed(old)
    write(cached, data)
    return listed(data)


def listed(data):
    plugins = {}
    for entry in data["plugins"]:
        if (ID.fullmatch(str(entry.get("id"))) and parts.REPO.fullmatch(str(entry.get("repo")))
                and parts.COMMIT.fullmatch(str(entry.get("commit"))) and entry.get("version") and entry.get("name")):
            plugins[entry["id"]] = entry
    return plugins, [r for r in data.get("revoked", []) if isinstance(r, dict)]


def revoked(entry, gone):
    for row in gone:
        if row.get("id") == entry["id"] and row.get("commit") in (None, entry["commit"]):
            return {"reason": str(row.get("reason") or "")}
    return None


def lookup(target, options):
    plugins, gone = registry(options)
    entry = plugins.get(target)
    if entry is None:
        raise Problem("Only plugins on Serpantinum's list can be installed.")
    return entry, revoked(entry, gone)


def named_files(value):
    if isinstance(value, str) and value.lower().endswith(NAMED):
        yield value
    for child in value.values() if isinstance(value, dict) else value if isinstance(value, list) else ():
        yield from named_files(child)


def check(folder, entry):
    """The manifest of a downloaded plugin, or what is wrong with it."""
    manifest = read(folder / MANIFEST, None)
    if not isinstance(manifest, dict):
        raise Problem(f"The plugin has no readable {MANIFEST}.")
    if manifest.get("schema") != 1 or manifest.get("api") != 1 or not manifest.get("name"):
        raise Problem("The plugin is written for another version of the plugin system.")
    if manifest.get("id") != entry["id"] or str(manifest.get("version")) != str(entry["version"]):
        raise Problem("The plugin is not the one on the list: its id or version differs.")
    wanted = list(named_files(manifest.get("contributes"))) + [manifest.get("main")]
    if "." in str(manifest.get("icon") or ""):
        wanted.append(manifest["icon"])
    for name in filter(None, wanted):
        if not isinstance(name, str) or name.startswith("/") or ".." in name.split("/") or not (folder / name).is_file():
            raise Problem(f"The plugin names a file it does not have: {str(name)[:120]}")
    if sum(f.stat().st_size for f in folder.rglob("*") if f.is_file()) > LIMIT:
        raise Problem("The plugin is larger than 50 MB.")
    return manifest


def stage(entry, options):
    """The listed commit of a plugin, downloaded and checked: (folder, manifest)."""
    home = Path(options.staging_dir)
    folder, mark = home / entry["id"], home / (entry["id"] + ".commit")
    if not (folder.is_dir() and mark.is_file() and mark.read_text() == entry["commit"]):
        shutil.rmtree(folder, ignore_errors=True)
        home.mkdir(parents=True, exist_ok=True)
        with tempfile.TemporaryDirectory(dir=home) as scratch:
            fresh = Path(scratch) / "files"
            parts.unpack(entry["repo"], entry["commit"], fresh, Path(scratch) / "git")
            fresh.rename(folder)
        mark.write_text(entry["commit"])
    return folder, check(folder, entry)


QS_IMPORT = re.compile(r"^(\s*import\s+)qs((?:\.\w+)*)(?=[\s;]|$)", re.M)


def run_copy(source, copy):
    """The copy of a plugin that runs, with its `qs.` imports pointed at this copy of Serpantinum.

    Upstream's shell is its own config root; in Ryoku `qs.` is Ryoku's. The
    installed files stay as downloaded.
    """
    qml = Path(__file__).resolve().parent.parent
    shutil.rmtree(copy, ignore_errors=True)
    shutil.copytree(source, copy, symlinks=True)
    for file in Path(copy).rglob("*.qml"):
        if file.is_symlink():
            continue
        text = file.read_bytes()
        new = QS_IMPORT.sub(lambda found: found[1] + '"' + (qml / found[2].replace(".", "/")[1:]).as_uri() + '"',
                            text.decode("utf-8", "surrogateescape")).encode("utf-8", "surrogateescape")
        if new != text:
            file.write_bytes(new)


def lock_of(options):
    lock = read(options.lock, None)
    return lock if isinstance(lock, dict) and isinstance(lock.get("plugins"), dict) else {"schema": 1, "plugins": {}}


def put(entry, options):
    folder, manifest = stage(entry, options)
    target = Path(options.plugins_dir) / entry["id"]
    target.parent.mkdir(parents=True, exist_ok=True)
    old = target.with_name(".old-" + entry["id"])
    shutil.rmtree(old, ignore_errors=True)
    if target.exists():
        target.rename(old)
    try:
        folder.rename(target)
        lock = lock_of(options)
        now = time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime())
        lock["plugins"][entry["id"]] = {
            "source": "github", "repo": entry["repo"], "url": "https://github.com/" + entry["repo"], "ref": None,
            "commit": entry["commit"], "version": str(entry["version"]), "approved": True,
            "installedAt": lock["plugins"].get(entry["id"], {}).get("installedAt", now), "updatedAt": now,
        }
        write(options.lock, lock)
    except OSError:
        shutil.rmtree(target, ignore_errors=True)
        if old.exists():
            old.rename(target)
        raise
    shutil.rmtree(old, ignore_errors=True)


def updates(options):
    plugins, gone = registry(options, options.refresh)
    found = []
    for name, have in lock_of(options)["plugins"].items():
        entry = plugins.get(name)
        if entry is None or entry["commit"] == have.get("commit") or revoked(entry, gone):
            continue
        held = read(Path(options.plugins_dir) / name / MANIFEST, {}).get("permissions") or []
        found.append({"id": name, "approved": True, "latest": entry["commit"], "version": str(entry["version"]),
                      "newPermissions": [p for p in entry.get("permissions") or [] if p not in held]})
    return found


def remove(name, options):
    lock = lock_of(options)
    if not ID.fullmatch(name) or lock["plugins"].pop(name, None) is None:
        raise Problem("That plugin is not installed.")
    for root in [options.plugins_dir, options.cache_dir] + ([options.data_dir] if options.purge else []):
        shutil.rmtree(Path(root) / name, ignore_errors=True)
    shutil.rmtree(Path(options.staging_dir) / name, ignore_errors=True)
    write(options.lock, lock)


def plugins(options):
    target = options.targets[0] if options.targets else ""
    if options.sub == "registry":
        listing, gone = registry(options)
        return {"ok": True, "plugins": list(listing.values()), "revoked": gone}
    if options.sub == "inspect":
        entry, gone = lookup(target, options)
        answer = {"id": entry["id"], "commit": entry["commit"], "version": str(entry["version"]), "repo": entry["repo"],
                  "approved": True, "registry": entry, "installed": lock_of(options)["plugins"].get(entry["id"]),
                  "revoked": gone, "manifest": {}, "validation": {"ok": True, "errors": []}}
        try:
            answer["manifest"] = stage(entry, options)[1]
        except Problem as error:
            answer["validation"] = {"ok": False, "errors": [{"message": str(error)}]}
        return answer
    if options.sub == "install":
        entry, gone = lookup(target, options)
        if gone:
            raise Problem("This plugin was removed from Serpantinum's list: " + gone["reason"])
        if options.commit != entry["commit"]:
            raise Problem("The list changed meanwhile. Open the plugin again.")
        put(entry, options)
        return {"installed": True, "id": entry["id"]}
    if options.sub == "update" and options.check:
        return {"updates": updates(options)}
    if options.sub == "update":
        done, failed = [], []
        for name in options.targets:
            try:
                entry, gone = lookup(name, options)
                if gone or name not in lock_of(options)["plugins"]:
                    raise Problem("This plugin cannot be updated.")
                put(entry, options)
                done.append(name)
            except (Problem, parts.Refused, OSError) as error:
                failed.append({"id": name, "error": str(error)})
        return {"updated": done, "failed": failed}
    if options.sub == "remove":
        remove(target, options)
        return {"removed": target}
    raise Problem(f"Not offered here: {options.sub}")


def notify(args):
    """A plugin's notification: upstream's flags, sent with notify-send."""
    words = args[args.index("--") + 1:] if "--" in args else []
    flags = args[:args.index("--")] if "--" in args else args
    command = ["notify-send"]
    for flag, value in zip(flags, flags[1:]):
        if flag == "--app":
            command += ["-a", value]
        elif flag == "--icon":
            command += ["-i", value]
        elif flag == "--action":
            command += ["-A", value]
    return subprocess.run(command + ["--"] + words[:2], check=False).returncode


def main(argv):
    if argv[:1] == ["notify"]:
        return notify(argv[1:])
    if argv[:1] == ["copy"]:
        try:
            run_copy(argv[1], argv[2])
        except OSError as error:
            print(f"serpantinum-core: {error}", file=sys.stderr)
            return 1
        return 0
    parser = argparse.ArgumentParser()
    parser.add_argument("group", choices=["plugins"])
    parser.add_argument("sub")
    parser.add_argument("targets", nargs="*")
    for flag in ("plugins-dir", "lock", "staging-dir", "data-dir", "cache-dir", "registry-cache", "registry",
                 "serpantinum-version", "extra-lock", "commit"):
        parser.add_argument("--" + flag, default="")
    for flag in ("refresh", "check", "approved", "purge"):
        parser.add_argument("--" + flag, action="store_true")
    options = parser.parse_intermixed_args(argv)
    try:
        print(json.dumps(plugins(options)))
    except (Problem, parts.Refused, OSError) as error:
        print(f"serpantinum-core: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
