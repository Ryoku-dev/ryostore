"""Per-item stable pins (stable.json on unstable-dev) and the stable view generated onto main.

main is never edited by hand. It is the unstable-dev tree with each item folder replaced by
the folder at its pinned commit, the registries rebuilt from the pinned rows in the old
schema, and tracks.json for clients that know both tracks. Nothing pinned is rebuilt: every
byte comes from the pinned commit, so stable machines get exactly what was tried on unstable.
"""

from __future__ import annotations

import hashlib
import json
from pathlib import Path
import re
import subprocess
import tomllib
from typing import Any

from .catalogue import json_bytes


STABLE_FILE = "stable.json"
CATEGORIES = ("subshells", "rices", "bundles")
SHA = re.compile(r"^[0-9a-f]{40}$")
ITEM_ID = re.compile(r"^[a-z][a-z0-9-]{1,30}$")
PIN_KEYS = {"commit", "version", "paused"}

# Registry row fields every stable client accepts: ryostore-app main 87a738d3 and the desktop
# backend at b54dc68c3, the oldest copies that read today's main. They reject the whole
# registry over one unknown field, so the view drops the rest (`license` is the desktop gap).
STABLE_ROW_FIELDS = frozenset({
    "id", "name", "version", "path", "author", "summary", "description", "tags", "screenshots",
    "accent", "surface", "preview", "previewRaw", "manifest", "manifestSha256", "official",
    "upstreamTracked", "origin", "tagline", "icon", "hosts", "lastUpdated", "downloadPaused",
    "downloadPauseReason", "windowManager", "windowManagerReason", "packageManagers",
    "packageManagersReason", "upstream", "discord", "provides", "requiresQmlModules", "parts",
    "widgets", "metadata",
})
# The same clients decode these strictly too, but a filter would change hashed bytes, so a
# pin that breaks them is refused instead. None means any value.
STABLE_METADATA = {
    "resourceTier": None, "standaloneBar": None, "componentsOnly": None,
    "resourceDelta": {"pssMB": None, "gpuMB": None, "cpuPct": None, "wakeupsPerSec": None, "launchesPerMin": None},
}
STABLE_MANIFEST = {key: None for key in ("schema", "id", "category", "version", "destination", "files", "shell", "parts")}
STABLE_FILE_FIELDS = frozenset({"source", "destination", "sha256", "mode", "size", "install"})
STABLE_PRESET = {
    "components": None, "settings": None,
    "system": {
        "mode": None, "colorscheme": None, "wallpaper": None,
        "fonts": {"ui": None, "uiSize": None, "mono": None, "monoSize": None},
        "windows": {
            "gapsIn": None, "gapsOut": None, "rounding": None, "borderSize": None, "activeBorder": None, "inactiveBorder": None,
            "shadow": {"enabled": None, "range": None, "opacity": None, "color": None},
            "blur": {"enabled": None, "size": None, "passes": None},
        },
    },
}


# The same clients' value rules for a row (ryostore-app 87a738d3 validateProductEntry): one
# row that fails them makes the app drop the whole subshells registry.
ROW_ID = re.compile(r"^[a-z0-9]+(?:-[a-z0-9]+)*$")
ROW_KIND = re.compile(r"^[a-z][A-Za-z0-9]*$")
ROW_COLOR = re.compile(r"^#[0-9A-Fa-f]{6}$")
ROW_HASH = re.compile(r"^[0-9a-f]{64}$")
TIERS = {"light", "standard", "heavy"}


class TrackError(ValueError):
    pass


def unknown_keys(value: Any, shape: dict, where: str) -> list[str]:
    if not isinstance(value, dict):
        return [f"{where}: expected an object"]
    problems = []
    for key in sorted(value):
        if key not in shape:
            problems.append(f"{where}.{key}: a stable client rejects this field")
        elif shape[key] is not None:
            problems.extend(unknown_keys(value[key], shape[key], f"{where}.{key}"))
    return problems


def load_pins(text: str) -> dict[str, dict[str, dict[str, str]]]:
    try:
        data = json.loads(text)
    except json.JSONDecodeError as error:
        raise TrackError(f"{STABLE_FILE}: not JSON: {error}") from error
    if isinstance(data, dict):
        data.setdefault("bundles", {})  # left out until a bundle is stable, so older pins files stay valid
    if not isinstance(data, dict) or set(data) != {"schema", *CATEGORIES} or data["schema"] != 1:
        raise TrackError(f'{STABLE_FILE}: expected {{"schema": 1, "subshells": {{...}}, "rices": {{...}}}}')
    problems = []
    for category in CATEGORIES:
        if not isinstance(data[category], dict):
            problems.append(f"{STABLE_FILE}: {category} must be an object of id -> pin")
            continue
        for item_id, pin in data[category].items():
            where = f"{STABLE_FILE}: {category}/{item_id}"
            if not ITEM_ID.fullmatch(item_id):
                problems.append(f"{where}: invalid item id")
            elif not isinstance(pin, dict) or not {"commit", "version"} <= set(pin) <= PIN_KEYS:
                problems.append(f"{where}: expected commit and version, and optionally paused")
            elif not isinstance(pin["commit"], str) or not SHA.fullmatch(pin["commit"]):
                problems.append(f"{where}: commit must be a full 40-character commit")
            elif not isinstance(pin["version"], str) or not pin["version"]:
                problems.append(f"{where}: version must be a string")
            elif "paused" in pin and (not isinstance(pin["paused"], str) or not pin["paused"].strip()):
                problems.append(f"{where}: paused must say why")
    if problems:
        raise TrackError("\n".join(problems))
    return {category: data[category] for category in CATEGORIES}


def format_pins(pins: dict[str, dict[str, dict[str, str]]]) -> str:
    """One item per line, so a promotion is a one-line diff a code owner can read."""
    lines = ['{', '  "schema": 1,']
    shown = [category for category in CATEGORIES if category != "bundles" or pins.get(category)]
    for index, category in enumerate(shown):
        rows = [f"    {json.dumps(item_id)}: {json.dumps(pins[category][item_id], ensure_ascii=False)}" for item_id in sorted(pins[category])]
        tail = "," if index < len(shown) - 1 else ""
        lines.append(f'  "{category}": {{' + ("\n" + ",\n".join(rows) + "\n  " if rows else "") + "}" + tail)
    return "\n".join(lines) + "\n}\n"


class Git:
    def __init__(self, root: Path):
        self.root = root

    def run(self, *args: str, data: bytes | None = None, ok: tuple[int, ...] = (0,)) -> subprocess.CompletedProcess:
        result = subprocess.run(["git", "-C", str(self.root), *args], input=data, capture_output=True)
        if result.returncode not in ok:
            raise TrackError(f"git {' '.join(args)}: {result.stderr.decode(errors='replace').strip()}")
        return result

    def text(self, *args: str) -> str:
        return self.run(*args).stdout.decode().strip()

    def resolve(self, rev: str) -> str | None:
        result = self.run("rev-parse", "--verify", "--quiet", rev + "^{commit}", ok=(0, 1))
        return result.stdout.decode().strip() if result.returncode == 0 else None

    def show(self, rev: str, path: str) -> bytes | None:
        result = self.run("cat-file", "blob", f"{rev}:{path}", ok=(0, 128))
        return result.stdout if result.returncode == 0 else None

    def is_ancestor(self, commit: str, head: str) -> bool:
        return self.run("merge-base", "--is-ancestor", commit, head, ok=(0, 1)).returncode == 0

    def entries(self, treeish: str) -> list[tuple[str, str, str, str]]:
        """(mode, type, object, name) for each entry of one tree level, or [] when absent."""
        result = self.run("ls-tree", "-z", treeish, ok=(0, 128))
        if result.returncode:
            return []
        rows = []
        for line in result.stdout.decode().split("\0"):
            if line:
                meta, name = line.split("\t", 1)
                mode, kind, obj = meta.split()
                rows.append((mode, kind, obj, name))
        return rows

    def files(self, treeish: str) -> dict[str, str]:
        """Every blob under a tree, relative path -> object."""
        result = self.run("ls-tree", "-r", "-z", treeish)
        rows = {}
        for line in result.stdout.decode().split("\0"):
            if line:
                meta, name = line.split("\t", 1)
                rows[name] = meta.split()[2]
        return rows

    def blobs(self, objects: list[str]) -> dict[str, bytes]:
        if not objects:
            return {}
        out = self.run("cat-file", "--batch", data="".join(obj + "\n" for obj in objects).encode()).stdout
        result, at = {}, 0
        for obj in objects:
            header_end = out.index(b"\n", at)
            header = out[at:header_end].decode().split()
            if len(header) != 3:
                raise TrackError(f"git cat-file: cannot read {obj}")
            size = int(header[2])
            result[obj] = out[header_end + 1:header_end + 1 + size]
            at = header_end + 2 + size
        return result

    def blob(self, data: bytes) -> str:
        return self.run("hash-object", "-w", "--stdin", data=data).stdout.decode().strip()

    def tree(self, entries: list[tuple[str, str, str, str]]) -> str:
        lines = "".join(f"{mode} {kind} {obj}\t{name}\0" for mode, kind, obj, name in entries)
        return self.run("mktree", "-z", data=lines.encode()).stdout.decode().strip()


def registry_rows(git: Git, rev: str, category: str, cache: dict | None = None) -> dict[str, dict[str, Any]]:
    if cache is not None:
        if (rev, category) not in cache:
            cache[(rev, category)] = registry_rows(git, rev, category)
        return cache[(rev, category)]
    raw = git.show(rev, f"{category}/registry.json")
    if raw is None:
        return {}
    data = json.loads(raw)
    return {row["id"]: row for row in data.get(category, [])}


def pinned_row(row: dict[str, Any], pin: dict[str, str]) -> dict[str, Any]:
    row = dict(row)
    if "paused" in pin:
        row["downloadPaused"] = True
        row["downloadPauseReason"] = pin["paused"]
    return row


def stable_row(category: str, row: dict[str, Any]) -> dict[str, Any]:
    # Rices are retired in the oldest Store app and have no strict row contract there.
    return {key: value for key, value in row.items() if key in STABLE_ROW_FIELDS} if category == "subshells" else row


def check(git: Git, pins: dict, head: str, previous: str | None = None) -> tuple[list[str], list[str]]:
    """Errors and warnings for every pin against the history it must come from."""
    errors: list[str] = []
    warnings: list[str] = []
    registries: dict = {}
    old_rows = {category: registry_rows(git, previous, category) for category in CATEGORIES} if previous else {}
    for category in CATEGORIES:
        for item_id, pin in sorted(pins[category].items()):
            label, commit = f"{category}/{item_id}", pin["commit"]
            where = f"{label}@{commit[:10]}"
            if git.resolve(commit) != commit:
                errors.append(f"{where}: commit is not in this repository")
                continue
            if not git.is_ancestor(commit, head):
                errors.append(f"{where}: commit is not in unstable-dev's history; pin a commit that is already there")
                continue
            about = git.show(commit, f"{label}/item.toml")
            if about is None:
                errors.append(f"{where}: no {label}/item.toml at that commit")
                continue
            version = str(tomllib.loads(about.decode("utf-8")).get("version", ""))
            if version != pin["version"]:
                errors.append(f"{where}: item.toml says version {version}, the pin says {pin['version']}")
            row = registry_rows(git, commit, category, registries).get(item_id)
            if row is None:
                errors.append(f"{where}: not listed in {category}/registry.json at that commit")
                continue
            if row.get("version") != pin["version"] or row.get("path") != label:
                errors.append(f"{where}: the registry row there is {row.get('path')} {row.get('version')}")
            manifest_raw = git.show(commit, f"{label}/{row.get('manifest', 'manifest.json')}") or b""
            if hashlib.sha256(manifest_raw).hexdigest() != row.get("manifestSha256"):
                errors.append(f"{where}: manifest.json does not match the registry's manifestSha256")
                continue
            manifest = json.loads(manifest_raw)
            errors.extend(file_problems(git, commit, label, manifest))
            if category == "subshells":
                errors.extend(f"{where}: {problem}" for problem in client_problems(stable_row(category, pinned_row(row, pin)), manifest))
                # Contributors never measure, so this is where an unmeasured version stops.
                if not pinned_row(row, pin).get("downloadPaused") and not (row.get("metadata") or {}).get("resourceTier"):
                    errors.append(f"{where}: {pin['version']} has no lab measurement at that commit; measure it, then pin the commit that adds the record")
            if git.show(head, f"{label}/item.toml") is None:
                warnings.append(f"{label}: gone from unstable-dev; stable keeps {pin['version']} until the pin is removed")
            old = old_rows.get(category, {}).get(item_id)
            if old and old.get("version") == pin["version"] and old.get("manifestSha256") != row["manifestSha256"]:
                warnings.append(f"{label}: re-pinned at the same version {pin['version']} with different files; raise the version so installed copies update")
    return errors, warnings


def file_problems(git: Git, commit: str, label: str, manifest: dict) -> list[str]:
    stored = git.files(f"{commit}:{label}")
    entries = manifest.get("files", [])
    missing = [entry.get("source") for entry in entries if entry.get("source") not in stored]
    if missing:
        return [f"{label}@{commit[:10]}: manifest names files that are not there: {', '.join(map(str, missing[:5]))}"]
    contents = git.blobs(sorted({stored[entry["source"]] for entry in entries}))
    wrong = [
        entry["source"] for entry in entries
        if hashlib.sha256(contents[stored[entry["source"]]]).hexdigest() != entry.get("sha256")
        or len(contents[stored[entry["source"]]]) != entry.get("size")
    ]
    return [f"{label}@{commit[:10]}: files differ from the manifest: {', '.join(wrong[:5])}"] if wrong else []


def product_path(value: Any) -> bool:
    if not isinstance(value, str) or value in ("", ".") or "\\" in value or "\0" in value or value.startswith("/"):
        return False
    return all(part not in ("", ".", "..") and not part.startswith(".ryostore-") for part in value.split("/"))


def part_key(key: str) -> bool:
    if key in ("bar", "desktop"):
        return True
    kind, _, row = key.partition("/")
    return bool(ROW_KIND.fullmatch(kind) and ROW_ID.fullmatch(row))


def row_problems(category: str, row: dict) -> list[str]:
    item_id = row.get("id")
    problems = [] if isinstance(item_id, str) and ROW_ID.fullmatch(item_id) else ["registry id: invalid"]
    problems += [f"registry {name}: missing" for name in ("name", "version", "author", "summary", "description")
                 if not isinstance(row.get(name), str) or not row.get(name)]
    problems += [f"registry {name}: invalid path" for name in ("path", "preview", "manifest") if not product_path(row.get(name))]
    if row.get("path") != f"{category}/{item_id}":
        problems.append(f"registry path: must be {category}/{item_id}")
    for name in ("tags", "screenshots"):
        if not isinstance(row.get(name), list):
            problems.append(f"registry {name}: missing")
    if any(not isinstance(tag, str) or not tag for tag in row.get("tags") or []):
        problems.append("registry tags: empty tag")
    if not all(product_path(shot) for shot in row.get("screenshots") or []):
        problems.append("registry screenshots: invalid path")
    problems += [f"registry {name}: invalid colour" for name in ("accent", "surface")
                 if row.get(name) and not (isinstance(row[name], str) and ROW_COLOR.fullmatch(row[name]))]
    for kind, ids in (row.get("provides") or {}).items():
        if not ROW_KIND.fullmatch(kind) or not isinstance(ids, list) or len(set(map(str, ids))) != len(ids) \
                or not all(isinstance(i, str) and ROW_ID.fullmatch(i) for i in ids):
            problems.append(f"registry provides.{kind}: invalid")
    if any(not isinstance(m, str) or not m or any(c in m for c in "/\\\0") for m in row.get("requiresQmlModules") or []):
        problems.append("registry requiresQmlModules: invalid module")
    meta = row.get("metadata")
    if isinstance(meta, dict) and not (not meta.get("resourceTier") and meta.get("standaloneBar") and meta.get("resourceDelta") is None) \
            and meta.get("resourceTier") not in TIERS:
        problems.append(f"registry metadata.resourceTier: must be one of {', '.join(sorted(TIERS))}")
    for key, part in (row.get("parts") or {}).items():
        if key == "core" or not part_key(key) or not isinstance(part, dict) or part.get("bytes", 0) < 0 or part.get("files", 0) < 0:
            problems.append(f"registry parts.{key}: invalid")
    for widget_set, widgets in (row.get("widgets") or {}).items():
        if not ROW_ID.fullmatch(widget_set) or any(not isinstance(w, dict) or not w.get("id") for w in widgets or []):
            problems.append(f"registry widgets.{widget_set}: invalid")
    if not isinstance(row.get("manifestSha256"), str) or not ROW_HASH.fullmatch(row["manifestSha256"]):
        problems.append("registry manifestSha256: invalid")
    return problems


def client_problems(row: dict, manifest: dict) -> list[str]:
    problems = row_problems("subshells", row)
    problems += unknown_keys(row.get("metadata", {}), STABLE_METADATA, "registry metadata")
    problems += unknown_keys(manifest, STABLE_MANIFEST, "manifest")
    for entry in manifest.get("files", []):
        if set(entry) != STABLE_FILE_FIELDS:
            problems.append(f"manifest file {entry.get('source')}: needs exactly {', '.join(sorted(STABLE_FILE_FIELDS))}")
    for preset in (manifest.get("shell") or {}).get("provides", {}).get("preset", []):
        if "data" in preset:
            problems += unknown_keys(preset["data"], STABLE_PRESET, f"preset {preset.get('id')}")
    return problems


def build(git: Git, pins: dict, source: str) -> str:
    """The stable view as a tree object; the caller commits it on top of main."""
    tracks: dict[str, Any] = {"schema": 2, "from": source}
    replaced: dict[str, tuple[str, str, str, str] | None] = {}
    registries: dict = {}
    for category in CATEGORIES:
        stable = {item_id: registry_rows(git, pin["commit"], category, registries)[item_id] for item_id, pin in pins[category].items()}
        unstable = registry_rows(git, source, category)
        tracks[category] = [{
            "id": item_id,
            "stable": {"commit": pins[category][item_id]["commit"], "row": pinned_row(stable[item_id], pins[category][item_id])} if item_id in stable else None,
            # the last commit that touched the folder: same bytes as source, steadier caches
            "unstable": {"commit": git.text("log", "-1", "--format=%H", source, "--", f"{category}/{item_id}"), "row": unstable[item_id]} if item_id in unstable else None,
        } for item_id in sorted(stable.keys() | unstable.keys())]
        # No v2 rice goes to old clients' rices/ until one is promoted: v1 desktops read that path.
        # Their bundles/ had another format, so a bundle only ever reaches clients through tracks.json.
        if category == "bundles" or category == "rices" and not stable:
            replaced[category] = None
            continue
        kept = [entry for entry in git.entries(f"{source}:{category}") if entry[1] == "blob" and entry[3] != "registry.json"]
        folders = [("040000", "tree", git.text("rev-parse", f"{pins[category][item_id]['commit']}:{category}/{item_id}"), item_id) for item_id in sorted(stable)]
        rows = [stable_row(category, pinned_row(stable[item_id], pins[category][item_id])) for item_id in sorted(stable)]
        registry = ("100644", "blob", git.blob(json_bytes({"schema": 1, category: rows})), "registry.json")
        replaced[category] = ("040000", "tree", git.tree(kept + folders + [registry]), category)
    root = [entry for entry in git.entries(source) if entry[3] not in replaced and entry[3] != "tracks.json"]
    root += [entry for entry in replaced.values() if entry is not None]
    root.append(("100644", "blob", git.blob(json_bytes(tracks)), "tracks.json"))
    return git.tree(root)
