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
from ryostore_tools.upstream.extractors import hakuspace_accents
from ryostore_tools.upstream.extractors.model import DeriveError

# Excerpts of HakuSpace's config/UiCatalog.js and config/Design.qml (hakuimaku/hakuspace 1cc1afb).
CATALOG = '''.pragma library

// Static accentPresets presentation entries.
var accentPresets = [
    { isPicker: true, label: "Pick Color", secondary: "[Press Enter]", icon: "\U000f020a", hex: "" },
    { isPicker: false, label: "Slate Blue", secondary: "#7288AE", icon: "\U000f0111", hex: "#7288AE" },
    { isPicker: false, label: "White", secondary: "#FFFFFF", icon: "\U000f0111", hex: "#FFFFFF" }
]

// Offered font sizes in their visual order.
var fontSizePresets = [10, 12, 14, 16, 18]
'''

DESIGN = '''pragma Singleton
import QtQuick

QtObject {
    readonly property color defaultAccentDark: "#ffffff"
    readonly property color defaultAccentLight: "#414141"
    readonly property color surfaceInkLight: "#ffffff"
    readonly property color surfaceInkDark: "#000000"
    readonly property color surfaceSoftLight: "#d6d6d6"
    readonly property color surfaceSoftDark: "#171717"
    readonly property color surfaceDefaultLight: "#eeeeee"
    readonly property color surfaceDefaultDark: "#0b0b0b"
    readonly property color onAccentLight: "#ffffff"
    readonly property color onAccentDark: "#000000"
    readonly property color fgMutedLight: "#99000000"
    readonly property color hoverSoftLight: "#c0c0c0"
    readonly property color hoverSoftDark: "#333333"
    readonly property color overlayInkLight: "#000000"
    readonly property color overlayInkDark: "#ffffff"
    readonly property color dangerLight: "#b32020"
    readonly property color dangerDark: "#ff6b6b"
    readonly property color fgDescriptionLight: "#595959"
    readonly property real fgDimOpacity: 0.8
}
'''

ROOT = "src/home/.config/quickshell/hakuspace"
INTEGRATION = {
    "schema": 2, "enabled": True, "reason": "", "origin": "upstream",
    "upstreams": [{"repo": "example/hakuspace", "branch": "main", "revision": "a" * 40}],
    "rules": [{"from": f"{ROOT}/**", "to": "qml/hakuspace/**"}],
    "exceptions": {}, "excluded": {}, "adapters": [], "identityExclusions": {}, "bindingSources": [],
}
ENTRY = {"extractor": "hakuspace-accents", "from": f"{ROOT}/config/UiCatalog.js", "design": f"{ROOT}/config/Design.qml"}


def write(root: Path, relative: str, content: str) -> Path:
    path = root / relative
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(content, encoding="utf-8")
    return path


# 7a0659f: the accents are two lists by mode, built by a function.
CATALOG_BY_MODE = '''.pragma library

function accentPresetsForMode(isLight) {
    var palette = isLight ? [
        ["Ink Black", "18181B"]
    ] : [
        ["White (Ink)", "FFFFFF"],
        ["Peach", "FF9E80"]
    ]
    return palette
}

var accentPresets = accentPresetsForMode(false)
'''


class HakuspaceAccentsTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        root = Path(self.temp.name)
        self.upstream = root / "upstream"
        self.item = root / "hakuspace"
        write(self.item, "item.toml", 'id = "hakuspace"\n')
        patcher = mock.patch.dict(derive_module.EXTRACTORS, {"hakuspace-accents": hakuspace_accents})
        patcher.start()
        self.addCleanup(patcher.stop)

    def tearDown(self):
        self.temp.cleanup()

    def materialise(self, catalog=CATALOG, design=DESIGN):
        write(self.item, "qml/hakuspace/config/UiCatalog.js", catalog)
        write(self.item, "qml/hakuspace/config/Design.qml", design)

    def test_reads_both_mode_lists_and_keeps_retired_accents(self):
        source = mock.Mock()
        catalog = write(self.upstream, f"{ROOT}/config/UiCatalog.js", CATALOG_BY_MODE)
        design = write(self.upstream, f"{ROOT}/config/Design.qml", DESIGN)
        source.file = lambda path, local=None: design if path.endswith("Design.qml") else catalog
        found = hakuspace_accents.extract(source, {**ENTRY, "retired": [{"label": "Green", "hex": "#A2CB8B"}]})
        self.assertEqual([p.stem for p in found.palettes if p.mode == "dark"],
                         ["white-ink", "peach", "ink-black", "green"])

    def test_each_fixed_accent_becomes_a_scheme(self):
        self.materialise()
        result = derive(self.item, dict(INTEGRATION, derive=[ENTRY]), None)
        self.assertEqual(result["colorschemes"], [
            {"id": "hakuspace-slate-blue", "name": "HakuSpace Slate Blue", "file": "data/colorschemes/hakuspace-slate-blue.json"},
            {"id": "hakuspace-white", "name": "HakuSpace White", "file": "data/colorschemes/hakuspace-white.json"},
        ])
        scheme = json.loads((self.item / "data/colorschemes/hakuspace-slate-blue.json").read_text())
        self.assertEqual(list(scheme), ["dark", "light"])
        self.assertEqual(scheme["dark"], {
            "mPrimary": "#7288ae", "mOnPrimary": "#000000", "mSecondary": "#7288ae", "mOnSecondary": "#000000",
            "mTertiary": "#7288ae", "mOnTertiary": "#000000", "mError": "#ff6b6b", "mOnError": "#000000",
            "mSurface": "#0b0b0b", "mOnSurface": "#ffffff", "mSurfaceVariant": "#171717",
            "mOnSurfaceVariant": "#909090", "mOutline": "#333333", "mShadow": "#000000",
        })
        # accent_palette.py darkens the seed until it reaches contrast 7 on the light soft surface.
        self.assertEqual(scheme["light"]["mPrimary"], "#34415a")
        self.assertEqual(scheme["light"]["mSurface"], "#eeeeee")
        self.assertEqual(scheme["light"]["mOnSurfaceVariant"], "#595959")
        white = json.loads((self.item / "data/colorschemes/hakuspace-white.json").read_text())
        self.assertEqual((white["dark"]["mPrimary"], white["light"]["mPrimary"]), ("#ffffff", "#414141"))
        again = derive(self.item, dict(INTEGRATION, derive=[ENTRY]), None, write=False)
        self.assertEqual(again["changed"], [])

    def test_matches_upstream_accent_palette(self):
        cases = {"#a2cb8b": "#2e4820", "#ffb399": "#7c2000", "#efbf04": "#4f3f01",
                 "#f9b2d7": "#800a48", "#bfc9d1": "#37424c"}
        for seed, light in cases.items():
            self.assertEqual(hakuspace_accents.accent_variant(seed, "#171717", 1, 4.5), seed)
            self.assertEqual(hakuspace_accents.accent_variant(seed, "#d6d6d6", 0, 7), light)

    def test_reads_upstream_tree(self):
        write(self.upstream, f"{ROOT}/config/UiCatalog.js", CATALOG)
        write(self.upstream, f"{ROOT}/config/Design.qml", DESIGN)
        result = derive(self.item, {"derive": [ENTRY]}, self.upstream, write=False)
        self.assertEqual([row["id"] for row in result["colorschemes"]], ["hakuspace-slate-blue", "hakuspace-white"])

    def test_unknown_preset_key_fails(self):
        self.materialise(CATALOG.replace('label: "White",', 'label: "White", mode: "dark",'))
        with self.assertRaisesRegex(DeriveError, "mode"):
            derive(self.item, dict(INTEGRATION, derive=[ENTRY]), None, write=False)

    def test_bad_hex_fails(self):
        self.materialise(CATALOG.replace('hex: "#7288AE"', 'hex: "slate"'))
        with self.assertRaisesRegex(DeriveError, "hex"):
            derive(self.item, dict(INTEGRATION, derive=[ENTRY]), None, write=False)

    def test_missing_design_token_fails(self):
        self.materialise(design=DESIGN.replace("surfaceSoftLight", "surfaceSofterLight"))
        with self.assertRaisesRegex(DeriveError, "surfaceSoftLight"):
            derive(self.item, dict(INTEGRATION, derive=[ENTRY]), None, write=False)

    def test_entry_needs_design(self):
        self.materialise()
        entry = {key: value for key, value in ENTRY.items() if key != "design"}
        with self.assertRaisesRegex(DeriveError, "design"):
            derive(self.item, dict(INTEGRATION, derive=[entry]), None, write=False)


if __name__ == "__main__":
    unittest.main()
