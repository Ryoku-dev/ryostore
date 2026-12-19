"""Rices: a saved desktop look, kept as `rices/<id>/`. A rice is data. Nothing in one runs, and
nothing in one says who or where its author is."""

from __future__ import annotations

from dataclasses import dataclass
import hashlib
import json
from pathlib import Path
import re
import tomllib
from typing import Any

from .images import webp_dimensions
from .security import SecurityError, payload_files, screen_item
from .standards import DESCRIPTION_LENGTH, PREVIEW_MIN, RYOKU_PATTERN


# the empty desktop, plus this many of the author's own pictures
PICTURES = (1, 3)
MAX_SIZE = 30 * 1024 * 1024
FIELDS = ("id", "name", "version", "summary", "description", "author", "github", "wallpaper", "accent", "surface", "ryoku")
TEXT_FILES = ("item.toml", "rice.json", "palette.json", "fastfetch.jsonc")
RICE_KEYS = ("schema", "slug", "name", "author", "blurb", "tags", "createdWith", "color", "assets", "look")
ID_PATTERN = re.compile(r"[a-z0-9]+(?:-[a-z0-9]+)*")
LOGIN_PATTERN = re.compile(r"[A-Za-z0-9](?:[A-Za-z0-9-]{0,38})")
VERSION_PATTERN = re.compile(r"(?:0|[1-9][0-9]*)(?:\.(?:0|[1-9][0-9]*)){2}")
ASSET_PATTERN = re.compile(r"[A-Za-z0-9][A-Za-z0-9._-]{0,80}")
MEDIA = {
    ".png": lambda head: head.startswith(b"\x89PNG\r\n\x1a\n"),
    ".jpg": lambda head: head.startswith(b"\xff\xd8\xff"),
    ".jpeg": lambda head: head.startswith(b"\xff\xd8\xff"),
    ".gif": lambda head: head.startswith(b"GIF8"),
    ".webp": lambda head: head[:4] == b"RIFF" and head[8:12] == b"WEBP",
    ".mp4": lambda head: head[4:8] == b"ftyp",
    ".mov": lambda head: head[4:8] == b"ftyp",
    ".webm": lambda head: head.startswith(b"\x1a\x45\xdf\xa3"),
    ".mkv": lambda head: head.startswith(b"\x1a\x45\xdf\xa3"),
}
VIDEO = {".mp4", ".mov", ".webm", ".mkv"}

# Settings whose last word is one of these are about the person, their machine or what gets run, never
# the look. Anchors and colours of, say, an email widget end in another word and stay.
PRIVATE = {
    "location", "city", "country", "address", "latitude", "longitude", "lat", "lon", "lng", "timezone", "locale", "language", "translator",
    "email", "username", "password", "token", "secret", "key", "credentials", "account", "accounts", "history",
    "command", "commands", "cmd", "exec", "script", "args", "argv", "env", "apps", "terminal", "launch",
    "path", "paths", "dir", "directory", "folder", "file", "url", "uri", "endpoint", "hostname", "ip", "agent", "networking", "search",
}
# unless the whole setting is one of these
LOOKS = {("ryogami", "launch"), ("ryogami", "components", "wallpaperSelector", "lastAppliedKey")}
# Whole shell blocks that are the author's machine, never the look: their agent chats and access,
# phone bridge, sounds, battery alerts and audio devices. Applying one would overwrite the
# recipient's own settings, so a rice may not carry them at all.
PRIVATE_SHELL = {"oni", "phone", "sounds", "batteryAlerts", "audio"}
UNSAFE_TEXT = re.compile(r"^\s*[/~]|^file:|://|[`\x00-\x1f]|\$\(|[\w.+-]+@[\w-]+\.\w|\b\d{1,3}(?:\.\d{1,3}){3}\b")
RUNS_COMMANDS = re.compile(r"\"command(?:-raw)?\"", re.IGNORECASE)


class RiceError(ValueError):
    pass


@dataclass(frozen=True)
class BuiltRice:
    item_id: str
    directory: Path
    manifest_bytes: bytes
    registry_entry: dict[str, Any]


def last_word(key: str) -> str:
    return re.findall(r"[A-Z]?[a-z0-9]+|[A-Z]+(?![a-z])", key)[-1].lower() if re.search(r"[A-Za-z0-9]", key) else ""


def clean(look: Any, hide: re.Pattern[str] | None = None, at: tuple[str, ...] = ()) -> tuple[Any, list[str]]:
    """The look without what is private or could run, and the settings that were left out.
    `hide` is what the author's own machine adds: their name, their host."""
    if isinstance(look, dict):
        kept, dropped = {}, []
        for key, value in look.items():
            here = (*at, key)
            if not isinstance(value, bool) and value not in (None, "", [], {}) and last_word(key) in PRIVATE and here not in LOOKS:
                dropped.append(".".join(here))
                continue
            value, more = clean(value, hide, here)
            dropped.extend(more)
            if value is not None:
                kept[key] = value
        return kept, dropped
    if isinstance(look, list):
        rows = [clean(value, hide, at) for value in look]
        return [value for value, _ in rows if value is not None], [name for _, more in rows for name in more]
    if isinstance(look, str) and not look.startswith("rice://") and (UNSAFE_TEXT.search(look) or hide and hide.search(look)):
        return None, [".".join(at)]
    return look, []


def assets(rice: dict[str, Any]) -> set[str]:
    """Every file beside rice.json that the rice loads."""
    named = rice.get("assets", {})
    names = {named.get(key) for key in ("wallpaper", "hero", "fastfetch", "fastfetchStyle")} | {rice.get("color", {}).get("palette")}
    hero = rice.get("look", {}).get("profile", {}).get("hero", {})
    if isinstance(hero, dict) and hero.get("kind") == "custom":
        names.add(hero.get("source"))
    names |= set(re.findall(r'"rice://([^"]*)"', json.dumps(rice.get("look", {}))))
    return {name for name in names if name}


def touches(rice: dict[str, Any]) -> str:
    """What putting the rice on changes, as the Store and the pull request say it."""
    look, named = rice["look"], rice["assets"]
    parts = ["colours", "windows"]
    parts += [label for key, label in (("shell", "bar and shell"), ("launcher", "launcher"), ("widgets", "desktop widgets"), ("starship", "terminal prompt")) if look.get(key)]
    parts += [label for key, label in (("wallpaper", "wallpaper"), ("cursor", "cursor"), ("fastfetchStyle", "fastfetch"), ("lock", "lock screen")) if named.get(key)]
    return "Changes your " + ", ".join(parts[:-1]) + " and " + parts[-1] + ". Never your keys, window rules or startup programs. You can undo it."


def load(directory: Path) -> tuple[dict[str, Any], dict[str, Any]]:
    label = f"rices/{directory.name}"
    try:
        return tomllib.loads((directory / "item.toml").read_text(encoding="utf-8")), json.loads((directory / "rice.json").read_text(encoding="utf-8"))
    except (OSError, ValueError) as error:
        raise RiceError(f"{label}: {error}") from error


def problems(directory: Path, about: dict[str, Any], rice: dict[str, Any]) -> list[str]:
    found: list[str] = []
    for field in FIELDS:
        if not isinstance(about.get(field), str) or not about[field].strip():
            found.append(f"item.toml: {field} is missing")
    found.extend(f"item.toml: {field} is not a field of a rice" for field in about if field not in FIELDS)
    if found:
        return found
    for field, pattern in (("id", ID_PATTERN), ("version", VERSION_PATTERN), ("github", LOGIN_PATTERN), ("ryoku", RYOKU_PATTERN),
                           ("accent", re.compile("#[0-9A-Fa-f]{6}")), ("surface", re.compile("#[0-9A-Fa-f]{6}"))):
        if not pattern.fullmatch(about[field]):
            found.append(f"item.toml: {field} is not valid")
    if about["id"] != directory.name or rice.get("slug") != about["id"]:
        found.append("item.toml, rice.json and the folder must use the same id")
    low, high = DESCRIPTION_LENGTH
    if not low <= len(about["description"].strip()) <= high:
        found.append(f"item.toml: description is {len(about['description'].strip())} characters; say what the look is like in {low} to {high}")
    shape = {"look": dict, "assets": dict, "color": dict}
    if rice.get("schema") != 1 or any(not isinstance(rice.get(key), kind) for key, kind in shape.items()):
        return [*found, "rice.json: not a rice saved by Ryoku"]
    found.extend(f"rice.json: {key} does not belong in the Store" for key in rice if key not in RICE_KEYS)
    found.extend(f"rice.json: {name} is private or could run something" for name in clean(rice["look"])[1])
    shell = rice["look"].get("shell")
    if isinstance(shell, dict):
        found.extend(f"rice.json: look.shell.{key} is private or could run something" for key in shell if key in PRIVATE_SHELL)
    loaded = assets(rice)
    found.extend(f"rice.json: {name!r} is not a plain file name" for name in sorted(map(str, loaded)) if not ASSET_PATTERN.fullmatch(str(name)))
    pictures = []
    for relative, path in payload_files(directory, f"rices/{directory.name}"):
        suffix = path.suffix.lower()
        if relative.startswith("screenshots/") and relative.count("/") == 1 and suffix == ".webp":
            pictures.append(relative)
        elif relative not in loaded | {"item.toml", "rice.json", "preview.webp"}:
            found.append(f"{relative}: nothing in the rice uses it")
        if suffix in MEDIA:
            with path.open("rb") as source:
                if not MEDIA[suffix](source.read(16)):
                    found.append(f"{relative}: is not the kind of file its name says")
        elif relative not in TEXT_FILES:
            found.append(f"{relative}: a rice holds pictures, videos and settings only")
        loaded.discard(relative)
    found.extend(f"{name}: is missing" for name in sorted(map(str, loaded)))
    size = sum(path.stat().st_size for _, path in payload_files(directory, f"rices/{directory.name}"))
    if size > MAX_SIZE:
        found.append(f"the rice is {size / 1048576:.0f} MB; keep it under {MAX_SIZE // 1048576} MB, usually with a smaller wallpaper")
    readout = directory / "fastfetch.jsonc"
    if readout.is_file() and RUNS_COMMANDS.search(readout.read_text(encoding="utf-8", errors="replace")):
        found.append("fastfetch.jsonc: runs commands; a rice may not")
    if not PICTURES[0] <= len(pictures) <= PICTURES[1]:
        found.append(f"screenshots/: {len(pictures)} pictures; show {PICTURES[0]} to {PICTURES[1]} besides the empty desktop")
    seen: dict[str, str] = {}
    for name in ["preview.webp", *sorted(pictures)]:
        try:
            width, height = webp_dimensions(directory / name)
        except (OSError, ValueError):
            found.append(f"{name}: is not a WebP picture")
            continue
        if width < PREVIEW_MIN[0] or height < PREVIEW_MIN[1]:
            found.append(f"{name}: {width}x{height}; pictures are at least {PREVIEW_MIN[0]}x{PREVIEW_MIN[1]}")
        digest = hashlib.sha256((directory / name).read_bytes()).hexdigest()
        if digest in seen:
            found.append(f"{name}: the same picture as {seen[digest]}")
        seen[digest] = name
    return found


def build_rice(directory: Path) -> BuiltRice:
    label = f"rices/{directory.name}"
    about, rice = load(directory)
    try:
        files = payload_files(directory, label)
        screen_item(directory, label, files, None)
    except SecurityError as error:
        raise RiceError(str(error)) from error
    found = problems(directory, about, rice)
    if found:
        raise RiceError("\n".join(f"{label}/{problem}" for problem in found))
    pictures = [relative for relative, _ in files if relative.startswith("screenshots/")]
    manifest = {
        "schema": 1, "id": about["id"], "category": "rices", "version": about["version"], "destination": f"ryoku/rices/{about['id']}",
        "files": [{
            "source": relative, "destination": relative, "mode": "0644", "size": path.stat().st_size,
            "sha256": hashlib.sha256(path.read_bytes()).hexdigest(), "install": relative not in {"item.toml", *pictures},
        } for relative, path in files],
    }
    raw = (json.dumps(manifest, indent=2, sort_keys=True, ensure_ascii=False) + "\n").encode()
    live = Path(rice["assets"].get("wallpaper", "")).suffix.lower() in VIDEO
    style = rice["look"].get("shell", {}).get("theme", {}).get("design") or "lithic"
    return BuiltRice(about["id"], directory, raw, {
        "id": about["id"], "name": about["name"], "version": about["version"], "author": about["author"],
        "summary": about["summary"], "description": f"{about['description'].strip()}\n\nWallpaper: {about['wallpaper'].strip()}\n\n{touches(rice)}",
        "path": label, "manifest": "manifest.json", "manifestSha256": hashlib.sha256(raw).hexdigest(),
        "preview": "preview.webp", "screenshots": pictures, "accent": about["accent"], "surface": about["surface"],
        "tags": [style, *(["live wallpaper"] if live else [])], "upstream": f"https://github.com/{about['github']}", "official": False,
    })


def registry_bytes(entries: list[dict[str, Any]]) -> bytes:
    return (json.dumps({"schema": 1, "rices": sorted(entries, key=lambda row: row["id"])}, indent=2, sort_keys=True, ensure_ascii=False) + "\n").encode()


def generate(root: Path) -> dict[Path, bytes]:
    """The generated files under rices/, or a RiceError with everything that is wrong."""
    shelf = root / "rices"
    if not shelf.is_dir():
        return {}
    built, errors = [], []
    for directory in sorted(path for path in shelf.iterdir() if path.is_dir() and not path.name.startswith(".")):
        try:
            built.append(build_rice(directory))
        except RiceError as error:
            errors.append(str(error))
    if errors:
        raise RiceError("\n".join(errors))
    outputs = {item.directory / "manifest.json": item.manifest_bytes for item in built}
    outputs[shelf / "registry.json"] = registry_bytes([item.registry_entry for item in built])
    return outputs
