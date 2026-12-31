"""Public packaging boundaries that keep Python's designs mixable."""
import pathlib
import tomllib
import unittest

ITEM = pathlib.Path(__file__).resolve().parents[1]


class ComponentContracts(unittest.TestCase):
    def setUp(self):
        self.item = tomllib.loads((ITEM / "item.toml").read_text())

    def test_full_subshell_and_bar_have_distinct_entries(self):
        shell = self.item["shell"]
        self.assertEqual(shell.get("barEntry"), "qml/components/bar/python/Main.qml")
        self.assertNotEqual(shell["entry"], shell.get("barEntry"))
        self.assertTrue(shell.get("standaloneBar"))
        self.assertIn("polkit", shell.get("subshellOwns", []))
        self.assertNotIn("polkit", shell["owns"])

    def test_full_preset_names_existing_independent_contributions(self):
        preset = self.item["shell"].get("preset", {})
        self.assertEqual(preset, {"dock": "python", "launcher": "python"})
        for kind, selected in preset.items():
            provided = next(p for p in self.item["provides"][kind] if p["id"] == selected)
            self.assertTrue((ITEM / provided["entry"]).is_file())

    def test_super_period_opens_the_items_own_window(self):
        # without this Ryoku Settings opens instead (the owner found it on 31 December)
        controller = (ITEM / self.item["shell"]["settingsWindow"]).read_text()
        for part in ("property bool shown", "function show(mon)", "function hide()", "function toggle(mon)"):
            self.assertIn(part, controller)
        self.assertIn("Runtime.settingsHost.open", controller, "the window the item's own buttons open")

    def test_downloads_are_open(self):
        self.assertNotIn("downloadPaused", self.item)


if __name__ == "__main__":
    unittest.main()
