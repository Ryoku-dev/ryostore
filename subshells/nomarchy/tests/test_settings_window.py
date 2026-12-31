"""Super+. opens the subshell's settings: the desktop asks item.toml for a controller with these members."""
import re
import tomllib
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


class SettingsWindowTest(unittest.TestCase):
    def test_controller_has_the_four_members(self):
        shell = tomllib.loads((ROOT / "item.toml").read_text())["shell"]
        source = (ROOT / shell["settingsWindow"]).read_text()
        for member in (r"property bool shown\b", r"function show\(", r"function hide\(", r"function toggle\("):
            self.assertRegex(source, member)

    def test_opens_setup_even_before_the_menu_files_load(self):
        # The first open ran before the rows existed and showed the root menu.
        self.assertIn('openSettings("setup")', (ROOT / "qml/settings/Main.qml").read_text())
        self.assertIn("onItemsChanged: if (!routed", (ROOT / "qml/components/bar/nomarchy/Settings.qml").read_text())


if __name__ == "__main__":
    unittest.main()
