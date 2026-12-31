"""A `settingsWindow` is what Super+. opens: the desktop asks it for shown, show, hide and toggle."""
import tomllib
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
# an item with a settings window of its own declares it, or Super+. opens Ryoku Settings instead
OWN = ("gokko", "internet-angel", "karuma", "qsbar", "valentines")


class SettingsWindow(unittest.TestCase):
    def test_declared_controllers_answer_the_desktop(self):
        declared = {}
        for item in sorted((ROOT / "subshells").glob("*/item.toml")):
            entry = tomllib.loads(item.read_text()).get("shell", {}).get("settingsWindow")
            if entry:
                declared[item.parent.name] = item.parent / entry
        self.assertLessEqual(set(OWN), set(declared))
        for name in OWN:
            path = declared[name]
            text = path.read_text()
            for member in ("property bool shown", "function show(", "function hide(", "function toggle("):
                with self.subTest(item=name, member=member):
                    self.assertIn(member, text)


if __name__ == "__main__":
    unittest.main()
