"""Super+. opens a subshell's own window through `[shell] settingsWindow`: the desktop calls these four on that file."""
import re
import tomllib
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class SettingsWindows(unittest.TestCase):
    def test_every_settings_window_answers_the_desktop(self):
        # Items whose controller is this plain Scope; others build theirs on a type of their own.
        for name in ("imi", "end-4-pc", "minflair"):
            item = ROOT / "subshells" / name / "item.toml"
            entry = tomllib.loads(item.read_text(encoding="utf-8"))["shell"]["settingsWindow"]
            with self.subTest(item=item.parent.name):
                text = (item.parent / entry).read_text(encoding="utf-8")
                self.assertRegex(text, r"property\s+bool\s+shown\b")
                for name in ("show", "hide", "toggle"):
                    self.assertTrue(re.search(rf"function\s+{name}\s*\(", text), f"{entry} has no {name}()")


if __name__ == "__main__":
    unittest.main()
