"""The Hub settings descriptor edits keys Karuma reads from its settings file."""
import json
from pathlib import Path
import re
import unittest

ITEM = Path(__file__).resolve().parents[1]
SCHEMA = (ITEM / "qml/KarumaSchema.js").read_text()
DESCRIPTOR = json.loads((ITEM / "data/settings/karuma-settings.json").read_text())


def block(name):
    start = SCHEMA.index(f"function {name}(")
    return SCHEMA[start:SCHEMA.index("\n}\n", start)]


class SettingsContract(unittest.TestCase):
    def test_rows_edit_keys_the_schema_reads(self):
        normalize = block("normalize")
        for page in DESCRIPTOR["pages"]:
            for row in page["rows"]:
                key = row["key"]
                if key.startswith("gap."):
                    pattern = rf"\bg\.{re.escape(key[4:])}\b"
                else:
                    pattern = rf"\br\.{re.escape(key)}\b"
                self.assertRegex(normalize, pattern, row["id"])

    def test_slider_ranges_match_the_schema(self):
        normalize = block("normalize")
        for page in DESCRIPTOR["pages"]:
            for row in page["rows"]:
                if row["control"] != "slider" or row["key"].startswith("gap."):
                    continue
                match = re.search(rf"num\(r\.{re.escape(row['key'])}, ([\w.]+), ([\w.]+),", normalize)
                self.assertIsNotNone(match, row["id"])
                low, high = (float(SCHEMA_CONSTANTS.get(v, v)) for v in match.groups())
                self.assertEqual((row["min"], row["max"]), (low, high), row["id"])

    def test_config_reads_the_item_settings_file(self):
        palette = (ITEM / "qml/KarumaPalette.qml").read_text()
        self.assertIn('"/ryoku/subshells/karuma/settings.json"', palette)
        self.assertIn('"/karuma/style.json"', palette)
        self.assertIn("legacyPath: root.legacyStylePath", palette)
        self.assertEqual(DESCRIPTOR["store"], "item")

    def test_legacy_copy_never_replaces_the_settings_file(self):
        config = (ITEM / "qml/KarumaConfig.qml").read_text()
        script = config[config.index("id: migrate"):]
        self.assertIn('[ -e \\"$new\\" ] && exit 0', script)
        self.assertIn('ln \\"$tmp\\" \\"$new\\"', script)
        self.assertNotIn("ln -f", script)


SCHEMA_CONSTANTS = {"SCALE_MIN": re.search(r"var SCALE_MIN = ([\d.]+);", SCHEMA).group(1),
                    "SCALE_MAX": re.search(r"var SCALE_MAX = ([\d.]+);", SCHEMA).group(1)}


if __name__ == "__main__":
    unittest.main()
