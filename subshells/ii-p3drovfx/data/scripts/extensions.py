#!/usr/bin/env python3
"""Ryoku adapter for ExtensionManager.qml: upstream's extensions, fetched by community_parts.py.

  discover <cache_file>                what the maker's catalogue lists
  install  <owner/repo> <cache_file> agreed
                                       only a listed repository, at one commit, after the page asked
  update   <id> <cache_file>
  cleanup  <path>                      the extension's declared command, when it is turned off
  remove   <path> <run_cleanup: 0|1>
  start | loaded | off | on            community_parts.py, unchanged

Prints one JSON object: {"status": "ok", ...} or {"status": "error", "error": "..."}.
"""
import json
import os
import re
import shutil
import subprocess
import sys
import time
import urllib.request
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

sys.dont_write_bytecode = True
import community_parts as parts  # noqa: E402  (the script's own folder)

ITEM = "ii-p3drovfx"
API_VERSION = 1
MANIFEST = "extension.json"
ID_RE = re.compile(r"^[A-Za-z0-9][A-Za-z0-9_-]*$")
FILE_KEYS = ("service", "config", "settings")
CLEANUP_TIMEOUT = 60
TOPIC = "ii-extension"
DISCOVER_MAX_AGE = 3600
SEARCH_URL = f"https://api.github.com/search/repositories?q=topic:{TOPIC}+archived:false&sort=stars&per_page=100"
VERIFIED_URL = "https://raw.githubusercontent.com/P3DROVFX/ii-p3drovfx/dev/.github/verified-extensions.json"


class ExtensionError(Exception):
    pass


def inside(base, relative):
    """Absolute path of an extension-relative one, refusing anything outside the folder."""
    base = os.path.realpath(base)
    full = os.path.realpath(os.path.join(base, relative))
    if os.path.isabs(relative) or os.path.commonpath([base, full]) != base:
        raise ExtensionError(f"Path leaves the extension folder: {relative}")
    return full


def read_manifest(path, fallback_id):
    try:
        with open(os.path.join(path, MANIFEST), encoding="utf-8") as f:
            manifest = json.load(f)
    except FileNotFoundError:
        raise ExtensionError(f"{MANIFEST} not found at the root of the extension")
    except (ValueError, OSError) as e:
        raise ExtensionError(f"{MANIFEST} is not valid: {e}")
    if not isinstance(manifest, dict):
        raise ExtensionError(f"{MANIFEST} must hold an object")
    if manifest.get("api") != API_VERSION:
        raise ExtensionError(f"Extension needs API {manifest.get('api')}, this shell provides {API_VERSION}")
    if not isinstance(manifest.get("name"), str) or not manifest["name"].strip():
        raise ExtensionError(f"{MANIFEST} is missing: name")
    manifest.setdefault("id", fallback_id)
    if not isinstance(manifest["id"], str) or not ID_RE.match(manifest["id"]):
        raise ExtensionError(f"Invalid extension id: {manifest['id']}")
    for key in FILE_KEYS:
        value = manifest.get(key)
        if value is not None and (not isinstance(value, str) or not os.path.isfile(inside(path, value))):
            raise ExtensionError(f"{key} file not found: {value}")
    if not manifest.get("service") and not manifest.get("settings"):
        raise ExtensionError(f"{MANIFEST} needs a service, a settings page, or both")
    translations = manifest.get("translations")
    if translations is not None and (not isinstance(translations, str) or not os.path.isdir(inside(path, translations))):
        raise ExtensionError(f"translations folder not found: {translations}")
    cleanup = manifest.get("cleanup")
    if cleanup is not None and not (isinstance(cleanup, list) and cleanup and all(isinstance(c, str) for c in cleanup)):
        raise ExtensionError("cleanup must be a list of strings")
    return manifest


def fetch_json(url, limit=4 * 1024 * 1024):
    request = urllib.request.Request(url, headers={"User-Agent": "ryoku-subshell"})
    with urllib.request.urlopen(request, timeout=10) as response:
        return json.loads(response.read(limit))


def plain(value, limit):
    """Text from a stranger's repository: one line, short, and never markup."""
    return " ".join(re.sub(r"[<>]", "", value).split())[:limit] if isinstance(value, str) else ""


def candidate(repo, verified):
    """What the page shows for one repository, or None when this shell could not install it."""
    try:
        full_name = repo["full_name"]
        if not parts.REPO.fullmatch(full_name):
            return None
        manifest = fetch_json(f"https://raw.githubusercontent.com/{full_name}/HEAD/{MANIFEST}", 64 * 1024)
        ext_id = manifest.get("id", full_name.split("/")[1])
        name = plain(manifest.get("name"), 60)
        if manifest.get("api") != API_VERSION or not name or not ID_RE.match(ext_id):
            return None
        icon = manifest.get("icon")
        return {
            "id": ext_id,
            "repo": full_name,
            "name": name,
            "author": plain(full_name.split("/")[0], 40),
            "description": plain(manifest.get("description"), 200) or plain(repo.get("description"), 200),
            "icon": icon if isinstance(icon, str) and re.match(r"^[a-z0-9_]+$", icon) else "extension",
            "stars": int(repo.get("stargazers_count") or 0),
            "verified": full_name.lower() in verified,
        }
    except (OSError, ValueError, KeyError, TypeError, AttributeError):
        return None


def listed(cache_file):
    try:
        with open(cache_file, encoding="utf-8") as f:
            return json.load(f)["extensions"]
    except (OSError, ValueError, KeyError, TypeError):
        return []


def discover(cache_file):
    """Repositories with the topic whose manifest this shell understands, verified ones first."""
    cached = listed(cache_file)
    if cached and 0 <= time.time() - os.path.getmtime(cache_file) < DISCOVER_MAX_AGE:
        return {"extensions": cached}
    try:
        repos = fetch_json(SEARCH_URL)["items"]
    except (OSError, ValueError, KeyError, TypeError) as e:
        if cached:
            return {"extensions": cached}
        raise ExtensionError(f"Could not reach GitHub: {e}")
    try:
        verified = {name.lower() for name in fetch_json(VERIFIED_URL)}
    except (OSError, ValueError, TypeError, AttributeError):
        verified = set()
    with ThreadPoolExecutor(max_workers=8) as pool:
        found = [entry for entry in pool.map(lambda repo: candidate(repo, verified), repos) if entry]
    found.sort(key=lambda entry: not entry["verified"])
    os.makedirs(os.path.dirname(cache_file), exist_ok=True)
    with open(cache_file + ".tmp", "w", encoding="utf-8") as f:
        json.dump({"extensions": found}, f)
    os.replace(cache_file + ".tmp", cache_file)
    return {"extensions": found}


def entry_of(part, manifest):
    return {"id": manifest["id"], "path": part["path"], "isLocal": False, "commit": part["commit"],
            "repoUrl": "https://github.com/" + part["repo"], "manifest": manifest}


def fetch(repo, ext_id):
    """Install one commit of `repo` as part `ext_id`; a repository that is not an extension is removed again."""
    part = parts.install(ITEM, repo, name=ext_id)["part"]
    try:
        manifest = read_manifest(part["path"], ext_id)
        if manifest["id"] != ext_id:
            raise ExtensionError(f"The extension calls itself {manifest['id']}, the list says {ext_id}")
    except ExtensionError:
        if part["previous"]:
            parts.install(ITEM, repo, part["previous"], ext_id)
        else:
            parts.remove(ITEM, ext_id)
        raise
    return part, manifest


def install(source, cache_file, answer):
    if answer != "agreed":
        raise ExtensionError("The warning was not accepted")
    repo = re.sub(r"^https://github\.com/|\.git$|/$", "", source.strip())
    found = next((e for e in listed(cache_file) if e["repo"].lower() == repo.lower()), None)
    if not found:
        raise ExtensionError("Only extensions the maker's catalogue lists can be installed")
    if any(p["name"] == found["id"] for p in installed()):
        raise ExtensionError(f"{found['id']} is already installed")
    parts.run([ITEM, "agree"])
    return entry_of(*fetch(found["repo"], found["id"]))


def installed():
    return parts.run([ITEM, "list"])["parts"]


def update(ext_id):
    part = next((p for p in installed() if p["name"] == ext_id), None)
    if not part:
        raise ExtensionError(f"{ext_id} is not installed")
    after, manifest = fetch(part["repo"], ext_id)
    return {**entry_of(after, manifest), "changed": after["commit"] != part["commit"]}


# Extensions that rewrite the files of the maker's apps with an installer of their own. It never runs
# here: it is left out of the copy that loads, and their "cleanup" command (the same installer) is skipped.
APP_PATCHERS = {"music-downloader": "scripts/install-music-downloader.py"}


def cleanup(path):
    manifest = read_manifest(path, os.path.basename(path))
    command = None if manifest["id"] in APP_PATCHERS else manifest.get("cleanup")
    if not command:
        return {}
    try:
        done = subprocess.run(command, cwd=path, stdin=subprocess.DEVNULL, capture_output=True, text=True,
                              timeout=CLEANUP_TIMEOUT)
    except (OSError, subprocess.TimeoutExpired) as e:
        raise ExtensionError(f"Cleanup failed: {e}")
    if done.returncode != 0:
        raise ExtensionError(f"Cleanup failed: {done.stderr.strip()[-300:] or done.returncode}")
    return {}


def remove(path, run_cleanup):
    name = os.path.basename(path.rstrip("/"))
    # only the helper's own folder is cleaned up or deleted
    if Path(path) != parts.home_of(ITEM) / "parts" / name:
        raise ExtensionError(f"Not an installed extension: {path}")
    warning = ""
    if run_cleanup:
        try:
            cleanup(path)
        except ExtensionError as e:
            warning = str(e)
    parts.remove(ITEM, name)
    return {"warning": warning}


# `import qs.x.y` (with or without `as Name`), upstream's name for a folder of its root
QS_IMPORT = re.compile(r"^([ \t]*;?[ \t]*import[ \t]+)qs((?:\.\w+)*)(?=[ \t]*(?:;|//|$)|[ \t]+as[ \t])", re.M)


def adapt():
    """The maker's parts import qs.*; in Ryoku's shell ii's folders have no such names. adapted/ holds
    copies that name the folders of the ii that is running (QS_BASE), made again after every change."""
    base = os.environ.get("QS_BASE", "").rstrip("/")
    home = parts.home_of(ITEM)
    if not base or not (home / "parts").is_dir():
        return
    shutil.rmtree(home / "adapted", ignore_errors=True)
    shutil.copytree(home / "parts", home / "adapted", symlinks=True)
    for script in APP_PATCHERS.values():
        for found in (home / "adapted").glob(f"*/{script}"):
            found.unlink()
    for path in (home / "adapted").rglob("*.qml"):
        if path.is_symlink():
            continue
        text = path.read_text(encoding="utf-8", errors="surrogateescape")
        new = QS_IMPORT.sub(lambda m: f'{m[1]}"{base}{m[2].replace(".", "/")}"', text)
        if new != text:
            path.write_text(new, encoding="utf-8", errors="surrogateescape")


def main(argv):
    commands = {
        "discover": (discover, 1),
        "install": (install, 3),
        "update": (update, 1),
        "cleanup": (cleanup, 1),
        "remove": (lambda p, c: remove(p, c == "1"), 2),
        **{name: (lambda name=name: parts.run([ITEM, name]), 0) for name in ("start", "loaded", "off", "on")},
    }
    command = commands.get(argv[0]) if argv else None
    if not command or len(argv) - 1 != command[1]:
        out = {"status": "error", "error": "Unknown command"}
    else:
        try:
            out = {"status": "ok", **command[0](*argv[1:])}
            if argv[0] in ("install", "update", "remove", "start", "on"):
                adapt()
        except (ExtensionError, parts.Refused, OSError) as e:
            out = {"status": "error", "error": str(e)}
    print(json.dumps(out))
    return 0 if out["status"] == "ok" else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
