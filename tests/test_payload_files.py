from __future__ import annotations

from pathlib import Path
import subprocess
import sys
import tempfile
import unittest


REPO_ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(REPO_ROOT / "tools"))

from ryostore_tools.security import payload_files


class PayloadFilesTest(unittest.TestCase):
    def item(self, root: Path) -> Path:
        item = root / "subshells" / "demo"
        (item / "bin" / "__pycache__").mkdir(parents=True)
        (item / "qml").mkdir()
        (item / "bin" / "tool.py").write_text("print(1)\n")
        (item / "bin" / "__pycache__" / "tool.cpython-314.pyc").write_bytes(b"\x00\x01")
        (item / "qml" / "Main.qml").write_text("import QtQuick\nItem {}\n")
        (item / "qml" / "scratch.log").write_text("run output\n")
        return item

    def test_files_git_ignores_are_not_packed(self) -> None:
        # A run leaves bytecode beside the sources; a clean checkout never has it,
        # so packing it would make the local manifest differ from CI's.
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            item = self.item(root)
            subprocess.run(["git", "init", "-q", str(root)], check=True)
            (root / ".gitignore").write_text("__pycache__/\n*.log\n")
            names = [name for name, _ in payload_files(item, "subshells/demo")]
            self.assertEqual(names, ["bin/tool.py", "qml/Main.qml"])

    def test_outside_git_every_file_is_packed(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            item = self.item(Path(tmp))
            names = [name for name, _ in payload_files(item, "subshells/demo")]
            self.assertIn("bin/__pycache__/tool.cpython-314.pyc", names)
            self.assertIn("qml/scratch.log", names)


if __name__ == "__main__":
    unittest.main()
