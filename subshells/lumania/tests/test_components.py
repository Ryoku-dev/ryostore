"""Validate the independent component and recorded native-media contract."""
import json
from pathlib import Path
import tomllib
import unittest

ITEM = Path(__file__).resolve().parents[1]


class ComponentContract(unittest.TestCase):
    def test_focused_bar_entry(self):
        metadata = tomllib.loads((ITEM / "item.toml").read_text())
        shell = metadata["shell"]
        self.assertEqual(shell["entry"], "qml/components/bar/lumania/Main.qml")
        self.assertTrue(shell["standaloneBar"])
        self.assertNotIn("barEntry", shell)
        self.assertNotIn("preset", shell)
        self.assertNotIn("dock", metadata.get("provides", {}))
        self.assertNotIn("downloadPaused", metadata)

    def test_native_unload_evidence(self):
        evidence = json.loads((ITEM / "screenshots/capture.json").read_text())
        self.assertTrue(evidence["passed"])
        self.assertFalse(evidence["initial"]["launcher"])
        self.assertFalse(any(evidence["unloadedAll"]["report"]["resources"].values()))
        self.assertEqual([row["namespace"] for row in evidence["unloadedAll"]["layers"]], ["bar-native-wallpaper"])

    def test_declared_media_exists(self):
        metadata = tomllib.loads((ITEM / "item.toml").read_text())
        paths = [*metadata["screenshots"], *metadata["shell"]["barScreenshots"]]
        launcher, = metadata["provides"]["launcher"]
        self.assertEqual(launcher["id"], "lumania-search")
        paths.append(launcher["entry"])
        paths.extend(launcher.get("screenshots", []))
        if "preview" in launcher:
            paths.append(launcher["preview"])
        capture = ITEM / "screenshots/launcher-capture.json"
        if launcher.get("screenshots") or capture.exists():
            evidence = json.loads(capture.read_text())
            self.assertFalse(evidence["initial"]["bar"])
            self.assertTrue(evidence["initial"]["launcher"]["shown"])
            self.assertEqual(evidence["states"]["launcher-search"]["report"]["launcher"]["query"], "term")
        for path in paths:
            self.assertTrue((ITEM / path).is_file(), path)

    def test_search_is_a_standalone_launcher(self):
        metadata = tomllib.loads((ITEM / "item.toml").read_text())
        launcher, = metadata["provides"]["launcher"]
        self.assertEqual(launcher["entry"], "qml/components/launcher/lumania-search/Main.qml")
        source = (ITEM / launcher["entry"]).read_text()
        self.assertIn("Search.BottomSearchNotch {", source)
        self.assertTrue((ITEM / "qml/search/BottomSearchNotch.qml").is_file())
        self.assertIn("visible: root.shown", source)
        self.assertIn("isOpen: root.shown", source)
        self.assertIn("onCloseRequested: root.hide()", source)
        self.assertIn("WlrLayershell.keyboardFocus: root.shown ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None", source)
        for member in ("function show(mon)", "function hide()", "function toggle(mon)", "function stateDump()"):
            self.assertIn(member, source)
        self.assertNotIn("components/bar", source)

    def test_default_preset_selects_every_part(self):
        metadata = tomllib.loads((ITEM / "item.toml").read_text())
        self.assertNotIn("componentsOnly", metadata["shell"])
        preset = json.loads((ITEM / "data/presets/lumania-default.json").read_text())
        self.assertEqual(preset["components"], {
            "bar": "lumania",
            "launcher": "lumania-search",
            "powerMenu": "lumania-power",
            "wallpaperPicker": "lumania-wallpapers",
        })
        bar = (ITEM / "qml/components/bar/lumania/Main.qml").read_text()
        for kind, part, component in (("powerMenu", "lumania-power", "PowerNotch"),
                                      ("wallpaperPicker", "lumania-wallpapers", "WallpaperStrip")):
            entry = (ITEM / f"qml/components/{kind}/{part}/Main.qml").read_text()
            self.assertIn(component + " {", entry)
            self.assertNotIn(component + " {", bar)
            for member in ("readonly property bool shown", "function show(mon)", "function hide()",
                           "function toggle(mon)", "function stateDump()"):
                self.assertIn(member, entry)


if __name__ == "__main__":
    unittest.main()
