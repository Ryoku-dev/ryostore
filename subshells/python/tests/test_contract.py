"""Public packaging boundaries that keep Python's designs mixable."""
import json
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

    def test_downloads_open_on_a_current_measurement(self):
        self.assertNotIn("downloadPaused", self.item)
        record = json.loads((ITEM.parents[1] / "measurements/python.json").read_text())
        self.assertEqual(record["version"], self.item["version"])


if __name__ == "__main__":
    unittest.main()
