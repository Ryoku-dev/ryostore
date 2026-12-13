"""The parts Imi offers on their own and the preset that selects them together."""
import json
from pathlib import Path
import re
import tomllib
import unittest

ITEM = Path(__file__).resolve().parents[1]
PARTS = {
    "notification": "imi-notification",
    "osd": "imi-osd",
    "polkit": "imi-polkit",
    "powerMenu": "imi-session",
    "recording": "imi-recording",
}
CONTROLLER = ("readonly property bool shown", "function show(mon)", "function hide()",
              "function toggle(mon)", "function stateDump()")


class ComponentParts(unittest.TestCase):
    def entry(self, kind):
        return (ITEM / "qml/components" / kind / PARTS[kind] / "Main.qml").read_text()

    def test_default_preset_selects_every_part(self):
        metadata = tomllib.loads((ITEM / "item.toml").read_text())
        self.assertNotIn("preset", metadata["shell"])
        self.assertNotIn("subshellOwns", metadata["shell"])
        self.assertEqual(metadata["upstream"], "https://github.com/P3DROVFX/ii-p3drovfx")
        preset = json.loads((ITEM / "data/presets/imi-default.json").read_text())
        self.assertEqual(preset["components"], {"bar": "imi", "dock": "ii", **PARTS})
        for kind, part in PARTS.items():
            self.assertTrue((ITEM / "qml/components" / kind / part / "Main.qml").is_file(), part)

    def test_surface_props(self):
        for prop in ("notification", "us", "lifespanMs", "position", "showImages"):
            self.assertRegex(self.entry("notification"), rf"property \w+ {prop}\b")
        osd = self.entry("osd")
        for prop in ("kind", "screen", "us", "shown", "value", "maxValue", "muted", "icon", "iconSource", "label"):
            self.assertRegex(osd, rf"property \w+ {prop}\b")
        self.assertIn("property string placement", osd)
        self.assertIn("property real reveal", osd)

    def test_session_is_a_controller(self):
        session = self.entry("powerMenu")
        for member in CONTROLLER:
            self.assertIn(member, session)

    def test_parts_left_the_entries(self):
        scene = (ITEM / "qml/Scene.qml").read_text()
        self.assertIsNone(re.search(r"^\s*(SessionScreen|Polkit) \{", scene, re.M))
        bar = (ITEM / "qml/components/bar/imi/Main.qml").read_text()
        self.assertEqual(bar.count('Runtime.barDraws("osd")'), 2)
        self.assertIn('Runtime.barDraws("notification")', bar)


if __name__ == "__main__":
    unittest.main()
