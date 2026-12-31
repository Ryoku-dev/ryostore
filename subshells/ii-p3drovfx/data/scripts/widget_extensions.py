#!/usr/bin/env python3
"""Ryoku adapter for WidgetExtensionManager.qml: upstream's desktop widgets, fetched by community_parts.py.

  discover <cache_file>                     GitHub's ii-desktop-widget topic
  install  <clone_url> <cache_file> agreed  only a listed repository, at one commit, after the page asked
  update   <path>
  remove   <path>

Prints one JSON object, upstream's shape: {"status": "ok", ...} or {"status": "error", "error": "..."}.
"""
import json
import os
import re
import sys
from pathlib import Path

sys.dont_write_bytecode = True
import community_parts as parts  # noqa: E402  (the script's own folder)
from extensions import ITEM, ExtensionError, adapt, fetch_json, inside, installed, listed, plain  # noqa: E402

SEARCH_URL = "https://api.github.com/search/repositories?q=topic:ii-desktop-widget+archived:false&sort=stars&per_page=30"


def slug(url):
    return re.sub(r"^https://github\.com/|\.git$|/$", "", url.strip())


def check(path):
    """widget.json names a component inside the widget's own folder."""
    try:
        with open(os.path.join(path, "widget.json"), encoding="utf-8") as f:
            meta = json.load(f)
        component = meta.get("component") or meta.get("widget", {}).get("component") or "main.qml"
        if not meta["name"] or not os.path.isfile(inside(path, component)):
            raise ExtensionError("widget.json names no component file")
    except (OSError, ValueError, KeyError, TypeError, AttributeError):
        raise ExtensionError("widget.json is missing or not valid")
    return meta


def discover(cache_file):
    try:
        repos = fetch_json(SEARCH_URL)["items"]
        found = [{
            "name": plain(r["name"], 60), "fullName": r["full_name"], "description": plain(r.get("description"), 200),
            "stars": int(r.get("stargazers_count") or 0), "author": r["full_name"].split("/")[0],
            "avatarUrl": r.get("owner", {}).get("avatar_url", ""), "repoUrl": "https://github.com/" + r["full_name"],
            "cloneUrl": f"https://github.com/{r['full_name']}.git", "updatedAt": r.get("updated_at", ""),
        } for r in repos if parts.REPO.fullmatch(r["full_name"])]
    except (OSError, ValueError, KeyError, TypeError, AttributeError) as e:
        raise ExtensionError(f"Could not reach GitHub: {e}")
    os.makedirs(os.path.dirname(cache_file), exist_ok=True)
    with open(cache_file, "w", encoding="utf-8") as f:
        json.dump({"extensions": [{"repo": w["fullName"]} for w in found]}, f)
    return {"results": found}


def fetch(repo, name):
    part = parts.install(ITEM, repo, name=name)["part"]
    try:
        meta = check(part["path"])
    except ExtensionError:
        if part["previous"]:
            parts.install(ITEM, repo, part["previous"], name)
        else:
            parts.remove(ITEM, name)
        raise
    return part, meta


def install(url, cache_file, answer):
    if answer != "agreed":
        raise ExtensionError("The warning was not accepted")
    repo = slug(url).lower()
    found = next((e["repo"] for e in listed(cache_file) if e["repo"].lower() == repo), None)
    if not found:
        raise ExtensionError("Only widgets the list shows can be installed")
    name = found.split("/")[1]
    parts.run([ITEM, "agree"])
    return {"extId": name, "installedPath": fetch(found, name)[0]["path"], "isLocal": False}


def part_at(path):
    name = os.path.basename(path.rstrip("/"))
    part = next((p for p in installed() if p["name"] == name), None)
    if not part or Path(part["path"]) != Path(path):
        raise ExtensionError(f"Not an installed widget: {path}")
    return part


def update(path):
    part = part_at(path)
    return {"version": str(fetch(part["repo"], part["name"])[1].get("version", ""))}


def remove(path):
    parts.remove(ITEM, part_at(path)["name"])
    return {}


def main(argv):
    commands = {"discover": (discover, 1), "install": (install, 3), "update": (update, 1), "remove": (remove, 1)}
    command = commands.get(argv[0]) if argv else None
    if not command or len(argv) - 1 != command[1]:
        out = {"status": "error", "error": "Unknown command"}
    else:
        try:
            out = {"status": "ok", **command[0](*argv[1:])}
            if argv[0] != "discover":
                adapt()
        except (ExtensionError, parts.Refused, OSError) as e:
            out = {"status": "error", "error": str(e)}
    print(json.dumps(out))
    return 0 if out["status"] == "ok" else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
