"""The Hub settings descriptor edits the preferences Ricelin reads from its settings file."""
import json
from pathlib import Path
import re
import unittest

ITEM = Path(__file__).resolve().parents[1]
FLAGS = (ITEM / "qml/Singletons/Flags.qml").read_text()
DESCRIPTOR = json.loads((ITEM / "data/settings/ricelin-settings.json").read_text())


def adapter(adapter_id):
    """name -> literal default of the JsonAdapter with this id."""
    start = FLAGS.index(f"id: {adapter_id}")
    body = FLAGS[start:FLAGS.index("}", start)]
    found = {}
    for kind, name, value in re.findall(r"property (bool|int|real|string) (\w+): (.+)", body):
        found[name] = json.loads(value.strip())
    return found


class SettingsContract(unittest.TestCase):
    def test_rows_edit_settings_file_preferences(self):
        prefs = adapter("prefs")
        for page in DESCRIPTOR["pages"]:
            for row in page["rows"]:
                self.assertIn(row["key"], prefs, row["id"])
                self.assertEqual(row["default"], prefs[row["key"]], row["id"])

    def test_preferences_read_the_item_settings_file(self):
        self.assertIn('"/ryoku/subshells/ricelin/settings.json"', FLAGS)
        self.assertEqual(DESCRIPTOR["store"], "item")

    def test_state_file_keeps_its_preference_copies(self):
        prefs, session = adapter("prefs"), adapter("session")
        for name, value in prefs.items():
            self.assertEqual(session.get(name), value, name)

    def test_legacy_copy_never_replaces_the_settings_file(self):
        script = FLAGS[FLAGS.index("id: migrate"):]
        self.assertIn('[ -e \\"$new\\" ] && exit 0', script)
        self.assertIn('ln \\"$tmp\\" \\"$new\\"', script)
        self.assertNotIn("ln -f", script)
        self.assertNotIn("rm -f \\\"$old", script)

    def test_notification_settings_drive_the_pill(self):
        osd = (ITEM / "qml/Osd.qml").read_text()
        for flag in ("flashVolume", "flashBrightness", "flashWorkspace",
                     "flashBattery", "flashRecord", "osdTime"):
            self.assertIn(f"Flags.{flag}", osd)
        notifications = (ITEM / "qml/Singletons/Notifs.qml").read_text()
        self.assertIn("Flags.notifSecs", notifications)

    def test_shape_settings_drive_pill_and_reserve(self):
        pill = (ITEM / "qml/Pill.qml").read_text()
        bar = (ITEM / "qml/components/bar/ricelin/Main.qml").read_text()
        for name in ("pillHeight", "pillRounding", "idleWidth"):
            self.assertIn(f"Flags.{name}", pill)
        self.assertIn("Flags.pillHeight", bar)

    def test_preference_updates_are_coalesced(self):
        self.assertIn("onAdapterUpdated: if (!root.migrating) settingsWrite.restart()", FLAGS)
        self.assertIn("onTriggered: settingsFile.writeAdapter()", FLAGS)

    def test_sound_page_uses_shared_equalizer(self):
        page = (ITEM / "qml/App/PageSound.qml").read_text()
        pages = (ITEM / "qml/App/pages.js").read_text()
        self.assertIn('file: "PageSound.qml"', pages)
        self.assertIn("Services.Equalizer.bandLabels", page)
        self.assertEqual(page.count("enabled: Services.Equalizer.on"), 2)
        self.assertIn("Services.Equalizer.setBand(band.index, gain)", page)
        self.assertIn("Services.Equalizer.setOn(enabled)", page)
        self.assertIn("Services.Equalizer.applyPreset(preset)", page)


if __name__ == "__main__":
    unittest.main()
