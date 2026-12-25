"""The Ryoku platform facts pinned in tools/platform.json (Ryoku's own modules, component
kinds, owned surfaces and the names Ryoku keeps for itself) and tools/shipped.json (what
every fresh install has from its distro, measured by tools/shipped.py)."""
from __future__ import annotations

import json
from pathlib import Path


PLATFORM_FILE = Path(__file__).resolve().parent.parent / "platform.json"
_PLATFORM = json.loads(PLATFORM_FILE.read_text(encoding="utf-8"))

SHIPPED_FILE = PLATFORM_FILE.with_name("shipped.json")
_SHIPPED = json.loads(SHIPPED_FILE.read_text(encoding="utf-8"))

PLATFORM_MODULES = frozenset(_PLATFORM["modules"]).union(*_SHIPPED["qmlModules"].values())
SHIPPED_PROGRAMS = frozenset(_SHIPPED["programs"].split())
SHIPPED_PYTHON = frozenset(_SHIPPED["python"].split())
PLATFORM_EXPORTS = {uri: frozenset(names) for uri, names in _PLATFORM["exports"].items()}
RESERVED_MODULE = _PLATFORM["reserved"]

# Mirror of Ryoku's components.json: kind id -> family, in table order.
KIND_FAMILIES = {row["id"]: row["family"] for row in _PLATFORM["kinds"]}
DATA_KINDS = frozenset(kind for kind, family in KIND_FAMILIES.items() if family == "data")
OWNED_SURFACES = frozenset(_PLATFORM["ownedSurfaces"])
PROTECTED_SETTINGS = tuple(_PLATFORM["protectedSettings"])
RYOKU_IPC_TARGETS = frozenset(_PLATFORM["ipcTargets"])
RYOKU_SHORTCUT_APPID = _PLATFORM["shortcuts"]["appid"]
RYOKU_SHORTCUTS = frozenset(_PLATFORM["shortcuts"]["names"])
# Desktop widget prefixes: Ryoku's own widgets, and prefix starts one item owns.
RYOKU_WIDGET_PREFIXES = frozenset(_PLATFORM["widgetPrefixes"]["ryoku"])
OWNED_WIDGET_PREFIXES = dict(_PLATFORM["widgetPrefixes"]["owned"])


def protected_setting(key: str) -> bool:
    """True for shell.json keys a preset or settings page may not write: palette,
    light/dark and design live in Settings, selections go through components."""
    return any(key == root or key.startswith(root + ".") for root in PROTECTED_SETTINGS)
