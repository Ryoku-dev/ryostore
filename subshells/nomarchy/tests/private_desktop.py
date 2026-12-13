"""Reuse the shared desktop and Imi capture harnesses with retained logs."""
from pathlib import Path
import sys
sys.path.insert(0, str(Path(__file__).resolve().parents[3] / "tools"))
sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "imi/tests"))
from ryostore_tools.desktop import Desktop
from desktop import ImiDesktop

class PrivateDesktop(Desktop):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.artifacts = self.root

class CaptureDesktop(ImiDesktop, PrivateDesktop):
    pass
