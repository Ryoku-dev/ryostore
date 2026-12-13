"""Reuse Imi's native compositor and the shared source-module staging."""
from pathlib import Path
import sys
import importlib.util

STORE = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(STORE / "tools"))
sys.path.insert(0, str(STORE / "subshells/imi/tests"))

spec = importlib.util.spec_from_file_location("imi_native_desktop", STORE / "subshells/imi/tests/desktop.py")
native = importlib.util.module_from_spec(spec)
spec.loader.exec_module(native)


class TansuDesktop(native.ImiDesktop):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.artifacts = self.root
