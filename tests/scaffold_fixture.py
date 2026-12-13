"""Template items for catalogue trees built in tests, made by tools/new.py itself so
component folders, data files and ids are renamed exactly as for a real item."""

from __future__ import annotations

import importlib.util
from pathlib import Path
import shutil
import sys


REPO_ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(REPO_ROOT / "tools"))

_SPEC = importlib.util.spec_from_file_location("ryostore_new_fixture", REPO_ROOT / "tools/new.py")
assert _SPEC and _SPEC.loader
_NEW = importlib.util.module_from_spec(_SPEC)
_SPEC.loader.exec_module(_NEW)


def scaffold(root: Path, item_id: str, **options) -> Path:
    """`subshells/<item_id>` in `root`, from the repo's subshell template."""
    shutil.copytree(REPO_ROOT / "templates", root / "templates", dirs_exist_ok=True)
    return _NEW.scaffold(root, "subshell", item_id, **options)
