"""Validate the independent component and recorded native-media contract."""
import json
from pathlib import Path
import tomllib
import unittest

ITEM = Path(__file__).resolve().parents[1]


class ComponentContract(unittest.TestCase):
    def test_unset_xdg_paths_fall_back_to_home(self):
        for name, variable, suffix in [
            ("SettingsStore.qml", "XDG_CONFIG_HOME", ".config"),
            ("settings/pages/ConfigPage.qml", "XDG_STATE_HOME", ".local/state"),
        ]:
            qml = (ITEM / "qml/chroma" / name).read_text()
            self.assertIn(f'Quickshell.env("{variable}") || Quickshell.env("HOME") + "/{suffix}"', qml)

    def test_focused_bar_entry(self):
        metadata = tomllib.loads((ITEM / "item.toml").read_text())
        shell = metadata["shell"]
        self.assertEqual(shell["entry"], "qml/components/bar/chroma/Main.qml")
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
        for contribution in metadata.get("provides", {}).get("launcher", []):
            paths.extend(contribution["screenshots"])
            self.assertTrue((ITEM / contribution["entry"]).is_file())
            self.assertTrue((ITEM / contribution["preview"]).is_file())
            evidence = json.loads((ITEM / "screenshots/launcher-capture.json").read_text())
            self.assertFalse(evidence["initial"]["bar"])
            self.assertTrue(evidence["initial"]["launcher"]["shown"])
            self.assertEqual(evidence["states"]["launcher-search"]["report"]["launcher"]["query"], "term")
        for path in paths:
            self.assertTrue((ITEM / path).is_file(), path)

    def test_default_preset_selects_every_part(self):
        metadata = tomllib.loads((ITEM / "item.toml").read_text())
        item = metadata["id"]
        provides = metadata.get("provides", {})
        default = {row["id"]: row for row in provides.get("preset", [])}[f"{item}-default"]
        preset = json.loads((ITEM / default["file"]).read_text())
        parts = {"bar": item}
        for kind, rows in provides.items():
            if kind not in {"preset", "settings", "colorscheme"}:
                self.assertEqual(len(rows), 1, kind)
                parts[kind] = rows[0]["id"]
        for entry in sorted((ITEM / "qml/components").glob("*/*/Main.qml")):
            kind, ident = entry.parent.parent.name, entry.parent.name
            # The bar and the hand-written rows live in their own part folders too.
            if parts.get(kind) == ident:
                continue
            self.assertNotIn(kind, parts)
            parts[kind] = ident
        # Widget sets are switched on per widget, not by a preset: Ryoku
        # refuses the whole preset when it names one.
        parts.pop("desktopWidgets", None)
        self.assertEqual(preset["components"], parts)
        self.assertEqual(preset["settings"], {})
        self.assertNotIn("componentsOnly", metadata["shell"])


if __name__ == "__main__":
    unittest.main()
