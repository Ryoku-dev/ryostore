"""Freshness checks for an item's precompiled settings search index."""
from __future__ import annotations

import hashlib
import json
from pathlib import Path


def problems(item: Path, label: str) -> list[str]:
    generator = item / "data/scripts/ai/ai_settings_index.py"
    index = item / "data/scripts/ai/settings_source_index.json"
    if not generator.exists() and not index.exists() and not generator.is_symlink() and not index.is_symlink():
        return []
    root = item / "qml"
    configs = root / "modules/settings/configs"
    try:
        if not configs.is_dir() or any(path.is_symlink() for path in (root, root / "modules", root / "modules/settings", configs)):
            raise ValueError("settings sources must be a regular directory")
        paths = [
            root / "modules/common/SettingsPageRegistry.qml",
            root / "settings/SettingsPagePaths.js",
            generator,
            *sorted(configs.rglob("*.qml")),
        ]
        def regular_file(path: Path) -> bool:
            relative = path.relative_to(item)
            return path.is_file() and not any(item.joinpath(*relative.parts[:i]).is_symlink() for i in range(1, len(relative.parts) + 1))

        if any(not regular_file(path) for path in [*paths, index]):
            raise ValueError("source files and index must be regular files")
        data = json.loads(index.read_text(encoding="utf-8"))
        if not isinstance(data, dict) or not isinstance(data.get("entries"), list) or not isinstance(data.get("pages"), dict):
            raise ValueError("invalid index structure")
        content_hash = data.pop("contentHash", "")
        canonical = json.dumps(data, ensure_ascii=False, sort_keys=True, separators=(",", ":")).encode("utf-8")
        if content_hash != hashlib.sha256(canonical).hexdigest():
            raise ValueError("compiled index content changed")
        digest = hashlib.sha256()
        for path in sorted(paths):
            digest.update(str(path.relative_to(item)).encode("utf-8") + b"\0")
            digest.update(hashlib.sha256(path.read_bytes()).digest())
        if data.get("sourceHash") != digest.hexdigest():
            raise ValueError("source files changed")
    except (OSError, ValueError, json.JSONDecodeError) as error:
        return [f"{label}/data/scripts/ai/settings_source_index.json: {error}; regenerate with python3 data/scripts/ai/ai_settings_index.py compile"]
    return []
