"""Bundles: a ready-made setup for one kind of person, kept as `bundles/<id>/`. A bundle is a list of
choices and the mise files that install them. It holds no programs of its own."""

from __future__ import annotations

import hashlib
import json
from pathlib import Path
import re
import tomllib
from typing import Any

from .images import webp_dimensions
from .security import SecurityError, payload_files, screen_item
from .standards import DESCRIPTION_LENGTH, PREVIEW_MIN, RYOKU_PATTERN


# the names `ryoku-host pkgmgr` prints; the app adds the computer's own one after the choices
HOSTS = ("pacman", "dnf", "xbps")
# mise has no xbps, and an AUR package would build someone else's script on the user's computer
MANAGERS = ("pacman", "dnf", "flatpak")
ID_PATTERN = re.compile(r"[a-z0-9]+(?:-[a-z0-9]+)*")
VERSION_PATTERN = re.compile(r"(?:0|[1-9][0-9]*)(?:\.(?:0|[1-9][0-9]*)){2}")
COLOUR = re.compile(r"#[0-9A-Fa-f]{6}")
TEXT = ("id", "name", "version", "summary", "description", "author", "accent", "surface", "ryoku", "packageManagersReason")
BESIDE = ("LICENSE", "README.md", "preview.webp")
CHOICE_TEXT = ("id", "name", "summary", "group")


class BundleError(ValueError):
    pass


def hosts(value: Any) -> bool:
    return isinstance(value, list) and bool(value) and all(name in HOSTS for name in value) and len(set(value)) == len(value)


def about_problems(directory: Path, about: dict[str, Any]) -> list[str]:
    found = [f"item.toml: {field} is missing" for field in TEXT if not isinstance(about.get(field), str) or not about[field].strip()]
    found += [f"item.toml: {field} is not a field of a bundle" for field in about if field not in (*TEXT, "packageManagers", "choices")]
    if not hosts(about.get("packageManagers")):
        found.append(f"item.toml: packageManagers names one or more of {', '.join(HOSTS)}")
    choices = about.get("choices")
    if not isinstance(choices, list) or not choices or not all(isinstance(choice, dict) for choice in choices):
        found.append("item.toml: a bundle needs [[choices]]")
    if found:
        return found
    for field, pattern in (("id", ID_PATTERN), ("version", VERSION_PATTERN), ("accent", COLOUR), ("surface", COLOUR), ("ryoku", RYOKU_PATTERN)):
        if not pattern.fullmatch(about[field]):
            found.append(f"item.toml: {field} is not valid")
    if about["id"] != directory.name:
        found.append("item.toml: id must be the folder's name")
    low, high = DESCRIPTION_LENGTH
    if not low <= len(about["description"].strip()) <= high:
        found.append(f"item.toml: description is {len(about['description'].strip())} characters; use {low} to {high}")
    seen: set[str] = set()
    for choice in choices:
        name = f"item.toml: choice {choice.get('id')!r}"
        found += [f"{name}: {field} is missing" for field in CHOICE_TEXT if not isinstance(choice.get(field), str) or not choice[field].strip()]
        found += [f"{name}: {field} is not a field of a choice" for field in choice if field not in (*CHOICE_TEXT, "default", "packageManagers")]
        if not isinstance(choice.get("default"), bool):
            found.append(f"{name}: default says whether it starts turned on")
        if "packageManagers" in choice and not (hosts(choice["packageManagers"]) and set(choice["packageManagers"]) <= set(about["packageManagers"])):
            found.append(f"{name}: packageManagers must be some of the bundle's own")
        if not ID_PATTERN.fullmatch(str(choice.get("id"))) or choice["id"] in HOSTS or choice["id"] in seen:
            found.append(f"{name}: id is not valid, or is used twice")
        seen.add(str(choice.get("id")))
    return found


def mise_problems(name: str, config: dict[str, Any], choice: dict[str, Any] | None, about: dict[str, Any]) -> list[str]:
    """`choice` is None for mise.toml and the files named after a package manager."""
    allowed = {"bootstrap", "tools"} if choice else {"min_version", "bootstrap", "tasks"} if name == "mise.toml" else {"bootstrap"}
    found = [f"{name}: {key} is not used in this file" for key in config if key not in allowed]
    bootstrap = config.get("bootstrap", {})
    parts = {"packages", "hooks"} if choice else {"hooks"}
    found += [f"{name}: bootstrap.{key} is not used in this file" for key in bootstrap if key not in parts]
    if name == "mise.toml" and not config.get("min_version"):
        found.append(f"{name}: min_version is missing")
    if not choice:
        return found
    reach: set[str] = set(HOSTS) if config.get("tools") else set()
    for package, options in bootstrap.get("packages", {}).items():
        manager = package.partition(":")[0]
        if manager not in MANAGERS:
            found.append(f"{name}: {package}: use {', '.join(MANAGERS)}")
            continue
        env = options.get("env", []) if isinstance(options, dict) else []
        env = [env] if isinstance(env, str) else env
        if any(host not in HOSTS for host in env):
            found.append(f"{name}: {package}: env names package managers only")
        reach |= set(env or HOSTS) & (set(HOSTS) if manager == "flatpak" else {manager})
    # a choice with nothing to install on some edition would be offered there and never show as installed
    found += [f"{name}: installs nothing on {host}" for host in choice.get("packageManagers", about["packageManagers"]) if host not in reach]
    return found


def build_bundle(directory: Path) -> tuple[bytes, dict[str, Any]]:
    """The manifest and the registry row."""
    label = f"bundles/{directory.name}"
    try:
        files = [(relative, path) for relative, path in payload_files(directory, label)]
        screen_item(directory, label, files, None)
        configs = {relative: tomllib.loads(path.read_text(encoding="utf-8")) for relative, path in files if path.suffix == ".toml"}
        about = configs.pop("item.toml", {})
    except (SecurityError, OSError, ValueError) as error:
        raise BundleError(f"{label}: {error}") from error
    found = about_problems(directory, about)
    if not found:
        wanted = {f"mise.{choice['id']}.toml": choice for choice in about["choices"]}
        known = {"mise.toml", *wanted, *(f"mise.{host}.toml" for host in about["packageManagers"])}
        found += [f"{name}: is missing" for name in sorted({"mise.toml", *BESIDE, *wanted} - {name for name, _ in files})]
        found += [f"{name}: nothing in the bundle uses it" for name, _ in files if name not in known | {"item.toml", *BESIDE}]
        for name in sorted(known & set(configs)):
            found += mise_problems(name, configs[name], wanted.get(name), about)
        try:
            width, height = webp_dimensions(directory / "preview.webp")
            if width < PREVIEW_MIN[0] or height < PREVIEW_MIN[1]:
                found.append(f"preview.webp: {width}x{height}; it is at least {PREVIEW_MIN[0]}x{PREVIEW_MIN[1]}")
        except (OSError, ValueError):
            found.append("preview.webp: is not a WebP picture")
    if found:
        raise BundleError("\n".join(f"{label}/{problem}" for problem in found))
    manifest = {
        "schema": 1, "id": about["id"], "category": "bundles", "version": about["version"], "destination": f"ryoku/bundles/{about['id']}",
        "files": [{
            "source": relative, "destination": relative, "mode": "0644", "size": path.stat().st_size,
            "sha256": hashlib.sha256(path.read_bytes()).hexdigest(), "install": relative in configs,
        } for relative, path in files],
    }
    raw = (json.dumps(manifest, indent=2, sort_keys=True, ensure_ascii=False) + "\n").encode()
    row = {key: about[key] for key in (*TEXT, "packageManagers", "choices") if key != "ryoku"}
    return raw, row | {
        "path": label, "manifest": "manifest.json", "manifestSha256": hashlib.sha256(raw).hexdigest(), "preview": "preview.webp", "screenshots": [],
        "tags": [], "upstream": "https://github.com/Ryoku-dev/ryostore",
        "official": True, "origin": "ryoku-original",
    }


def generate(root: Path) -> dict[Path, bytes]:
    """The generated files under bundles/, or a BundleError with everything that is wrong."""
    shelf = root / "bundles"
    if not shelf.is_dir():
        return {}
    outputs, rows, errors = {}, [], []
    for directory in sorted(path for path in shelf.iterdir() if path.is_dir() and not path.name.startswith(".")):
        try:
            outputs[directory / "manifest.json"], row = build_bundle(directory)
            rows.append(row)
        except BundleError as error:
            errors.append(str(error))
    if errors:
        raise BundleError("\n".join(errors))
    outputs[shelf / "registry.json"] = (json.dumps({"schema": 1, "bundles": rows}, indent=2, sort_keys=True, ensure_ascii=False) + "\n").encode()
    return outputs
