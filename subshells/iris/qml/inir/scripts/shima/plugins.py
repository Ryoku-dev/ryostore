#!/usr/bin/env python3
"""Launchable plugin entries: the desktop files that make a plugin reachable."""
from __future__ import annotations

from html.parser import HTMLParser
import http.client
import json
import os
from pathlib import Path
import re
import shutil
import urllib.parse
import urllib.request

from . import core

PLUGIN_ID = re.compile(r"^[a-z0-9][a-z0-9-]*$")
MIME_TYPE = re.compile(r"^[a-z]+/[a-z0-9.+-]+$")
PREFIX = "shima-plugin-"


def _value(text: str) -> str:
    table = {"\\": "\\\\", "\r": " ", "\n": " ", "\t": " "}
    return "".join(table.get(char, char) for char in text)


def _override(plugin_dir: Path) -> dict:
    try:
        manifest = json.loads((plugin_dir / "plugin.json").read_text())
    except (OSError, ValueError):
        return {}
    desktop = manifest.get("desktop") if isinstance(manifest, dict) else None
    return desktop if isinstance(desktop, dict) else {}


def entries(args):
    """__plugin-entries <id> <name> <summary> <path> ...: publish and retire entries."""
    if len(args) % 4:
        return core.fail("shima plugin entries: expected plugin id, name, summary and path", 1)
    directory = Path(core.data_dir()) / "applications"
    keep, written = set(), []
    for index in range(0, len(args), 4):
        plugin_id, name, summary, path = args[index:index + 4]
        if not PLUGIN_ID.match(plugin_id) or not os.path.isabs(path) or "\0" in path:
            return core.fail(f"shima plugin entries: invalid plugin entry {plugin_id!r}", 1)
        file = PREFIX + plugin_id + ".desktop"
        if file in keep:
            return core.fail(f"shima plugin entries: duplicate plugin {plugin_id!r}", 1)
        keep.add(file)
        icon = "applications-other"
        for candidate in ("icon.svg", "icon.png"):
            full = Path(path) / candidate
            if full.is_file():
                icon = str(full)
                break
        desktop = _override(Path(path))
        exec_line = f"{core.SCRIPTS / 'inir'} {plugin_id} toggle"
        mime = ""
        if desktop.get("fileOpen"):
            valid = [item for item in desktop.get("mimetype", [])
                     if isinstance(item, str) and MIME_TYPE.match(item)]
            if valid:
                exec_line = f"{core.SCRIPTS / 'inir'} {plugin_id} openFile %F"
                mime = ";".join(valid) + ";"
        body = ("[Desktop Entry]\nType=Application\n"
                f"Name={_value(name)}\nComment={_value(summary)}\nIcon={_value(icon)}\n"
                f"Exec={_value(exec_line)}\n")
        if mime:
            body += f"MimeType={_value(mime)}\n"
        body += "Categories=Utility;\nTerminal=false\n"
        written.append((directory / file, body))
    directory.mkdir(parents=True, exist_ok=True)
    for target, body in written:
        try:
            core.write_private(target, body.encode(), mode=0o644)
        except OSError as error:
            return core.fail(f"shima plugin entries: {error.strerror or error}", 1)
    try:
        names = os.listdir(directory)
    except OSError:
        names = []
    for name in names:
        if name in keep or not name.startswith(PREFIX) or not name.endswith(".desktop"):
            continue
        try:
            os.unlink(directory / name)
        except OSError:
            pass
    return 0


def plugins_dir() -> Path:
    """Where PluginsTab.qml removes them from."""
    return Path(core.config_dir()) / "illogical-impulse" / "plugins"


def _inside(folder: Path, relative: str):
    """A file the manifest names, only when it stays inside its own folder."""
    path = folder / relative
    if path.is_file() and path.resolve().is_relative_to(folder.resolve()):
        return path
    return None


def scan(args):
    """scan-plugins [--defaults DIR]: the installed web apps; an empty folder gets the defaults."""
    directory = plugins_dir()
    defaults = args[args.index("--defaults") + 1] if "--defaults" in args[:-1] else ""
    if defaults and Path(defaults).is_dir() and not (directory.is_dir() and any(directory.iterdir())):
        for source in Path(defaults).iterdir():
            if source.is_dir():
                shutil.copytree(source, directory / source.name, dirs_exist_ok=True)
    found = []
    for folder in sorted(directory.iterdir()) if directory.is_dir() else ():
        try:
            data = json.loads((folder / "manifest.json").read_text())
        except (OSError, ValueError):
            continue
        if not isinstance(data, dict) or not isinstance(data.get("id"), str) or "url" not in data:
            continue
        for key, value in (("name", data["id"]), ("icon", "language"), ("display", "tab"),
                           ("version", "1.0")):
            data.setdefault(key, value)
        icon = _inside(folder, str(data.get("iconPath") or ""))
        if icon:
            data["faviconPath"] = str(icon)
        scripts = data.get("userscripts")
        if isinstance(scripts, list):
            files = [f for f in (_inside(folder, s) for s in scripts if isinstance(s, str)) if f]
            data["userscriptPaths"] = [str(f) for f in files]
            data["userscriptSources"] = [f.read_text(errors="replace") for f in files]
        found.append(data)
    core.say(json.dumps(found))
    return 0


class _Page(HTMLParser):
    def __init__(self):
        super().__init__()
        self.title, self.icons, self._inside_title = "", [], False

    def handle_starttag(self, tag, attrs):
        values = dict(attrs)
        if tag == "title":
            self._inside_title = True
        elif tag == "link" and "icon" in (values.get("rel") or "").lower():
            href = (values.get("href") or "").strip()
            if href:
                self.icons.append(href)

    def handle_endtag(self, tag):
        if tag == "title":
            self._inside_title = False

    def handle_data(self, data):
        if self._inside_title:
            self.title += data


def _fetch(url: str):
    """(final url, bytes) or None; web pages only, and never more than 4 MiB."""
    if not url.startswith(("http://", "https://")):
        return None
    request = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0 (X11; Linux x86_64)"})
    try:
        with urllib.request.urlopen(request, timeout=8) as response:
            return response.geturl(), response.read(4 << 20)
    except (OSError, ValueError, http.client.HTTPException):
        return None


def add(args):
    """add-plugin --url URL [--name N] [--icon I]: its title and favicon, then manifest.json."""
    options = {"--url": "", "--name": "", "--icon": ""}
    for flag, value in zip(args[::2], args[1::2]):
        if flag not in options:
            break
        options[flag] = value
    url = options["--url"]
    if len(args) % 2 or not url or set(args[::2]) - set(options):
        return core.fail("usage: shima-accel add-plugin --url URL [--name NAME] [--icon ICON]", 2)
    if not url.startswith(("http://", "https://")):
        url = "https://" + url
    parts = urllib.parse.urlsplit(url)
    host = (parts.hostname or parts.netloc or "plugin").removeprefix("www.")
    slug = re.sub(r"[^A-Za-z0-9_-]", "_", host.split(".")[0]) or "plugin"
    page = _Page()
    fetched = _fetch(url)
    if fetched:
        page.feed(fetched[1].decode("utf-8", "replace"))
    name = options["--name"] or page.title.strip() or slug.capitalize()
    directory = plugins_dir() / slug
    directory.mkdir(parents=True, exist_ok=True)
    manifest = {"id": slug, "name": name, "url": url, "icon": options["--icon"] or "language",
                "version": "1.0", "display": "tab"}
    found = _fetch(f"{parts.scheme or 'https'}://{parts.netloc}/favicon.ico")
    if not found or len(found[1]) <= 16:
        base = fetched[0] if fetched else url
        found = next((r for r in (_fetch(urllib.parse.urljoin(base, h)) for h in page.icons)
                      if r and len(r[1]) > 16), None)
    if found:
        core.write_private(directory / "icon.png", found[1], mode=0o644)
        manifest["iconPath"] = "icon.png"
    text = json.dumps(manifest)
    core.write_private(directory / "manifest.json", (text + "\n").encode(), mode=0o644)
    core.say(text)
    return 0
