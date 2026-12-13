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
from ryostore_tools.upstream.extractors import minflair_theme
from ryostore_tools.upstream.extractors.model import DeriveError

# Excerpt of minflair's Core/Theme.qml (t4lentles5/minflair 0410b148).
THEME = '''import QtQuick
import Quickshell
pragma Singleton

QtObject {
    id: root

    property var themes: [{
        "name": "Default",
        "dark": {
            "name": "Default",
            "bg": '#030107',
            "fg": '#d1d1d1',
            "accent": '#a77ef5',
            "accentComplementary": '#f57eb6'
        },
        "light": {
            "name": "Default Light",
            "bg": '#e8dbff',
            "fg": '#1e1a2e',
            "accent": '#7040e8',
            "accentComplementary": '#e840a1'
        }
    }]
    property string currentScheme: "Default"
}
'''

INTEGRATION = {
    "schema": 2, "enabled": True, "reason": "", "origin": "upstream",
    "upstreams": [{"repo": "example/minflair", "branch": "main", "revision": "a" * 40}],
    "rules": [{"from": "config/quickshell/Core/**", "to": "qml/Core/**"}],
    "exceptions": {}, "excluded": {}, "adapters": [], "identityExclusions": {}, "bindingSources": [],
}
ENTRY = {"extractor": "minflair-theme", "from": "config/quickshell/Core/Theme.qml"}


def write(root: Path, relative: str, content: str) -> Path:
    path = root / relative
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(content, encoding="utf-8")
    return path


class MinflairThemeTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        root = Path(self.temp.name)
        self.upstream = root / "upstream"
        self.item = root / "minflair"
        write(self.item, "item.toml", 'id = "minflair"\n')
        patcher = mock.patch.dict(derive_module.EXTRACTORS, {"minflair-theme": minflair_theme})
        patcher.start()
        self.addCleanup(patcher.stop)

    def tearDown(self):
        self.temp.cleanup()

    def test_each_variant_becomes_a_scheme(self):
        write(self.item, "qml/Core/Theme.qml", THEME)
        result = derive(self.item, dict(INTEGRATION, derive=[ENTRY]), None)
        self.assertEqual(result["colorschemes"], [
            {"id": "minflair-default", "name": "Default", "file": "data/colorschemes/minflair-default.json"},
            {"id": "minflair-default-light", "name": "Default Light", "file": "data/colorschemes/minflair-default-light.json"},
        ])
        dark = json.loads((self.item / "data/colorschemes/minflair-default.json").read_text())
        self.assertEqual(dark, {"dark": {"mSurface": "#030107", "mOnSurface": "#d1d1d1",
                                         "mPrimary": "#a77ef5", "mTertiary": "#f57eb6"}})
        light = json.loads((self.item / "data/colorschemes/minflair-default-light.json").read_text())
        self.assertEqual(list(light), ["light"])
        self.assertEqual(light["light"]["mSurface"], "#e8dbff")
        again = derive(self.item, dict(INTEGRATION, derive=[ENTRY]), None, write=False)
        self.assertEqual(again["changed"], [])

    def test_reads_upstream_tree(self):
        write(self.upstream, "config/quickshell/Core/Theme.qml", THEME)
        result = derive(self.item, {"derive": [ENTRY]}, self.upstream, write=False)
        self.assertEqual([row["id"] for row in result["colorschemes"]], ["minflair-default", "minflair-default-light"])

    def test_unknown_variant_key_fails(self):
        write(self.upstream, "config/quickshell/Core/Theme.qml", THEME.replace('"fg": \'#d1d1d1\',', '"fg": \'#d1d1d1\', "muted": \'#777777\','))
        with self.assertRaisesRegex(DeriveError, "muted"):
            derive(self.item, {"derive": [ENTRY]}, self.upstream, write=False)

    def test_bad_colour_fails(self):
        write(self.upstream, "config/quickshell/Core/Theme.qml", THEME.replace("#a77ef5", "purple"))
        with self.assertRaisesRegex(DeriveError, "accent"):
            derive(self.item, {"derive": [ENTRY]}, self.upstream, write=False)

    def test_missing_variant_fails(self):
        broken = THEME.split('"light": {')[0].rstrip().rstrip(",") + "\n    }]\n}\n"
        write(self.upstream, "config/quickshell/Core/Theme.qml", broken)
        with self.assertRaisesRegex(DeriveError, "light"):
            derive(self.item, {"derive": [ENTRY]}, self.upstream, write=False)


if __name__ == "__main__":
    unittest.main()
