"""Super+. opens Tansu's own Settings, not Ryoku's (the owner found it missing on 31 December)."""
import pathlib
import tomllib
import unittest

ITEM = pathlib.Path(__file__).resolve().parents[1]


class SettingsWindow(unittest.TestCase):
    def test_the_item_names_a_controller_for_its_own_settings(self):
        shell = tomllib.loads((ITEM / "item.toml").read_text())["shell"]
        controller = (ITEM / shell["settingsWindow"]).read_text()
        for part in ("property bool shown", "function show(mon)", "function hide()", "function toggle(mon)"):
            self.assertIn(part, controller)
        self.assertIn("panel.openSettings(", controller, "the Settings the phone's own buttons open")


if __name__ == "__main__":
    unittest.main()
