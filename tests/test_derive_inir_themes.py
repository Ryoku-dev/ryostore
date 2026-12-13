from __future__ import annotations

import json
from pathlib import Path
import sys
import tempfile
import unittest
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from ryostore_tools.upstream import derive as derive_module
from ryostore_tools.upstream.derive import derive
from ryostore_tools.upstream.extractors import inir_themes
from ryostore_tools.upstream.extractors.model import DeriveError

ROLES = '''        m3primary: "#e8b882",
        m3onPrimary: "#2a1c0e",
        m3secondary: "#d4c4aa",
        m3onSecondary: "#1e1a14",
        m3tertiary: "#b8c4d8",
        m3onTertiary: "#141820",
        m3error: "#f0a090",
        m3onError: "#2a1410",
        m3surface: "#08070a",
        m3onSurface: "#e6dfd6",
        m3surfaceVariant: "#2a2630",
        m3onSurfaceVariant: "#c8c0b4",
        m3outline: "#5c5466",
        m3shadow: "#000000ff",
        m3surfaceTint: "#e8b882"'''

# Excerpt of iNiR's modules/common/ThemePresets.qml (snowarch/iNiR 48cdcecb).
THEMES = '''pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir.modules.common

Singleton {
    id: root

    readonly property var presets: [
        {
            id: "auto",
            name: "Auto (Wallpaper)",
            description: "Colors generated from your wallpaper",
            icon: "wallpaper",
            colors: null,
            tags: []
        },
        {
            id: "custom",
            name: "Custom",
            description: "Your personalized color palette",
            icon: "edit",
            colors: "custom",
            tags: []
        },
        {
            id: "angel",
            name: "Angel",
            description: "Celestial twilight with warm golden halos",
            icon: "brightness_7",
            colors: angelColors,
            tags: ["dark", "pastel"],
            meta: {
                roundingScale: 1.2,
                fontStyle: "serif"
            }
        },
        {
            id: "angel-light",
            name: "Angel Light",
            description: "Ethereal dawn with warm cream tones",
            icon: "wb_twilight",
            colors: angelLightColors,
            tags: ["light", "pastel"]
        }
    ]

    readonly property var angelColors: ({
        darkmode: true,
''' + ROLES + '''
    })

    readonly property var angelLightColors: ({
        darkmode: false,
''' + ROLES + '''
    })
}
'''

INTEGRATION = {
    "schema": 2, "enabled": True, "reason": "", "origin": "upstream",
    "upstreams": [{"repo": "example/iNiR", "branch": "main", "revision": "a" * 40}],
    "rules": [{"from": "modules/common/**", "to": "qml/inir/modules/common/**"}],
    "exceptions": {}, "excluded": {}, "adapters": [], "identityExclusions": {}, "bindingSources": [],
}
ENTRY = {"extractor": "inir-theme-presets", "from": "modules/common/ThemePresets.qml"}
SOURCE = "qml/inir/modules/common/ThemePresets.qml"


def write(root: Path, relative: str, content: str) -> Path:
    path = root / relative
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(content, encoding="utf-8")
    return path


class InirThemesTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.item = Path(self.temp.name) / "iris"
        write(self.item, "item.toml", 'id = "iris"\n')
        patcher = mock.patch.dict(derive_module.EXTRACTORS, {"inir-theme-presets": inir_themes})
        patcher.start()
        self.addCleanup(patcher.stop)

    def tearDown(self):
        self.temp.cleanup()

    def run_derive(self, content: str) -> dict:
        write(self.item, SOURCE, content)
        return derive(self.item, dict(INTEGRATION, derive=[ENTRY]), None)

    def test_fixed_themes_become_schemes(self):
        result = self.run_derive(THEMES)
        self.assertEqual(result["colorschemes"], [
            {"id": "iris-angel", "name": "Angel", "file": "data/colorschemes/iris-angel.json"},
            {"id": "iris-angel-light", "name": "Angel Light", "file": "data/colorschemes/iris-angel-light.json"},
        ])
        dark = json.loads((self.item / "data/colorschemes/iris-angel.json").read_text())
        light = json.loads((self.item / "data/colorschemes/iris-angel-light.json").read_text())
        self.assertEqual(set(dark), {"dark"})
        self.assertEqual(set(light), {"light"})
        self.assertEqual(dark["dark"]["mPrimary"], "#e8b882")
        self.assertEqual(dark["dark"]["mSurface"], "#08070a")
        self.assertEqual(dark["dark"]["mOnSurfaceVariant"], "#c8c0b4")
        # an opaque alpha is dropped, so the scheme stays #rrggbb
        self.assertEqual(dark["dark"]["mShadow"], "#000000")
        self.assertEqual(len(dark["dark"]), 14)

    def test_wallpaper_and_custom_themes_are_warnings(self):
        result = self.run_derive(THEMES)
        warnings = [w for w in result["warnings"] if "no colour scheme" in w]
        self.assertEqual(len(warnings), 2)
        self.assertTrue(any("(auto): wallpaper-generated" in w for w in warnings))
        self.assertTrue(any("(custom)" in w for w in warnings))

    def test_unknown_preset_key_fails(self):
        with self.assertRaisesRegex(DeriveError, "unrecognised key 'accent'"):
            self.run_derive(THEMES.replace('icon: "wb_twilight",', 'icon: "wb_twilight",\n            accent: "#ffffff",'))

    def test_missing_role_fails(self):
        broken = THEMES.replace('        m3outline: "#5c5466",\n', "", 1)
        with self.assertRaisesRegex(DeriveError, r"angelColors\.m3outline"):
            self.run_derive(broken)

    def test_translucent_role_fails(self):
        broken = THEMES.replace('m3shadow: "#000000ff"', 'm3shadow: "#00000080"', 1)
        with self.assertRaisesRegex(DeriveError, "translucent"):
            self.run_derive(broken)

    def test_colors_must_name_a_property(self):
        with self.assertRaisesRegex(DeriveError, "palette property"):
            self.run_derive(THEMES.replace("colors: angelColors,", "colors: { m3primary: \"#000000\" },"))

    def test_darkmode_must_be_boolean(self):
        with self.assertRaisesRegex(DeriveError, "darkmode"):
            self.run_derive(THEMES.replace("darkmode: true,", 'darkmode: "yes",', 1))


if __name__ == "__main__":
    unittest.main()
