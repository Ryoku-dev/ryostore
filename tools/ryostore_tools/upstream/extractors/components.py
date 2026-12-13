"""Upstream component folders to Ryoku component kinds.

The entry maps folder names under `from` to kind ids (`folders`) and names the
folders that are not components (`ignore`, each with a reason). An optional
`manifest` file inside a folder supplies its `name` and `description`. A folder
in neither table is reported, never guessed.
"""
from __future__ import annotations

from ...platform import KIND_FAMILIES
from .model import Component, DeriveError, Extraction, join, load_json, sentence, text

OUTPUT = "components"
ENTRY_KEYS = {"folders", "ignore", "manifest"}


def _table(entry: dict, name: str) -> dict[str, str]:
    table = entry.get(name, {})
    if not isinstance(table, dict) or any(not isinstance(v, str) or not v.strip() for v in table.values()):
        raise DeriveError(f"derive.{name}: expected an object of strings")
    return table


def extract(source, entry: dict) -> Extraction:
    origin = entry["from"]
    folders, ignore = _table(entry, "folders"), _table(entry, "ignore")
    for folder, kind in folders.items():
        if KIND_FAMILIES.get(kind) in (None, "data"):
            raise DeriveError(f"derive.folders.{folder}: {kind!r} is not a component kind")
    manifest = text(entry["manifest"], "derive.manifest") if "manifest" in entry else ""
    root = source.directory(origin, entry.get("local"))
    present = sorted(p.name for p in root.iterdir() if p.is_dir())
    result = Extraction(components=[])
    # The item vendors only the folders it ports, so a mapped folder missing from
    # the item is normal; missing upstream it means upstream dropped or renamed it.
    if source.tree is not None:
        for folder in sorted(set(folders) - set(present)):
            result.warnings.append(f"{join(origin, folder)}: mapped component folder is missing upstream")
    for folder in present:
        if folder in ignore:
            continue
        if folder not in folders:
            result.warnings.append(f"{join(origin, folder)}: folder is neither a mapped component nor ignored")
            continue
        name, description = sentence(folder), ""
        if manifest and (root / folder / manifest).is_file():
            label = join(join(origin, folder), manifest)
            data = load_json(root / folder / manifest, label)
            if not isinstance(data, dict):
                raise DeriveError(f"{label}: expected an object")
            name = text(data.get("name", name), f"{label}.name")
            description = text(data.get("description", ""), f"{label}.description")
        result.components.append(Component(folder, folders[folder], name, description, join(origin, folder)))
    return result
