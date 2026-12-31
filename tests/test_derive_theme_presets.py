from __future__ import annotations

import json
from pathlib import Path
import sys
import tempfile
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from ryostore_tools.upstream.derive import derive
from ryostore_tools.upstream.extractors import caelestia_schemes, iris_looks, scheme_presets
from ryostore_tools.upstream.extractors.model import DeriveError

ROLES = {
    "primary": "7AA2F7", "onPrimary": "1A1B26", "secondary": "9ECE6A", "onSecondary": "1A1B26",
    "tertiary": "BB9AF7", "onTertiary": "1A1B26", "error": "F7768E", "onError": "1A1B26",
    "surface": "24283B", "onSurface": "C0CAF5", "surfaceVariant": "2A2F41", "onSurfaceVariant": "A9B1D6",
    "outline": "565F89", "shadow": "000000", "term0": "1A1B26",
}
LIGHT = dict(ROLES, surface="FBF1C7", onSurface="3C3836")

# Excerpts of iNiR's modules/iris/settings/IrisThemes.qml and IrisOptions.qml, in their forms.
THEMES = '''Singleton {
    readonly property var excludedPaths: ["iris.bar.position"]
    readonly property var extraPaths: [
        { path: "iris.appearance.preset", fallback: "iris" },
        { path: "iris.dock.notch", fallback: true },
        { path: "iris.dock.iconSize", fallback: 44 },
    ]
    function values(pairs: var): var { return pairs }
    readonly property var curated: [
        { id: "iris", name: "Shima", author: "snowarch", tags: ["dark"], description: "The signature.", values: ({}) },
        { id: "frost", name: "Frost", author: "snowarch", tags: ["glass", "calm"],
            values: root.values({ "iris.appearance.preset": "soft", "theme.lines": 35, "iris.dock.notch": false,
                "glass.mode": "wallpaper", "iris.bar.position": "bottom", "iris.bar.layout": "full" }) }
    ]
}
'''
OPTIONS = '''Singleton {
    readonly property var studioRows: [
        { target: "material", label: "Lines", path: "iris.appearance.theme.lines", kind: "range", fallback: 100, min: 0, max: 200 },
        { target: "material", label: "Glass", showIf: () => root.shown("x"), path: "iris.appearance.glass.mode", kind: "choice", fallback: "off",
            choices: [{label:"Off",value:"off",get swatch() { return Qt.color("#000") }}] },
        { target: "bar", label: "Position", path: "iris.bar.position", kind: "choice", fallback: "top" },
        { target: "bar", label: "Blocks", path: "iris.bar.blocks", kind: "pieces", fallback: ["a"] },
        { target: "bar", label: "Layout", path: "iris.bar.layout", kind: "choice", fallback: "cluster" },
        { target: "bar", label: "Modules", path: "iris.bar.modules", kind: "widgets", fallback: ["clock", "tray"] },
        { target: "desktop", label: "Organic", path: "background.organic", kind: "switch", fallback: true },
        { target: "bar", label: "Run", kind: "action" }
    ]
}
'''


class Files:
    def __init__(self, root: Path):
        self.root = root

    def files(self, pattern, local=None):
        found = sorted(p for p in self.root.glob(local or pattern) if p.is_file())
        if not found:
            raise DeriveError(f"{pattern}: matches no file")
        return found

    def file(self, path, local=None):
        target = self.root / (local or path)
        if not target.is_file():
            raise DeriveError(f"{path}: file not found")
        return target


class Base(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = Path(self.tmp.name)

    def tearDown(self):
        self.tmp.cleanup()

    def scheme(self, name, flavour, mode, roles):
        path = self.root / "schemes" / name / flavour / f"{mode}.txt"
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text("".join(f"{key} {value}\n" for key, value in roles.items()))


class CaelestiaSchemesTest(Base):
    def extract(self):
        return caelestia_schemes.extract(Files(self.root), {"extractor": "caelestia-schemes", "from": "schemes/*/*/*.txt"})

    def test_flavours_modes_and_roles(self):
        self.scheme("gruvbox", "medium", "dark", ROLES)
        self.scheme("gruvbox", "medium", "light", LIGHT)
        self.scheme("gruvbox", "hard", "dark", ROLES)
        self.scheme("nord", "medium", "dark", ROLES)
        self.scheme("catppuccin", "latte", "light", LIGHT)
        self.scheme("catppuccin", "mocha", "dark", ROLES)
        palettes = [(p.stem, p.name, p.mode) for p in self.extract().palettes]
        self.assertIn(("gruvbox", "Gruvbox", "dark"), palettes)
        self.assertIn(("gruvbox", "Gruvbox", "light"), palettes)
        self.assertIn(("gruvbox-hard", "Gruvbox Hard", "dark"), palettes)
        self.assertIn(("nord", "Nord", "dark"), palettes)
        self.assertIn(("catppuccin-latte", "Catppuccin Latte", "light"), palettes)
        first = self.extract().palettes[0]
        self.assertEqual(set(first.colors), set(caelestia_schemes.ROLE_MAP))
        self.assertEqual(first.colors["mPrimary"], "#7aa2f7")

    def test_the_roles_material_retired_have_stand_ins(self):
        # The maker's library ships neither surfaceVariant nor shadow.
        roles = {k: v for k, v in ROLES.items() if k not in ("surfaceVariant", "shadow")}
        self.scheme("nord", "default", "dark", {**roles, "surfaceContainerHighest": "4C566A"})
        colors = self.extract().palettes[0].colors
        self.assertEqual((colors["mSurfaceVariant"], colors["mShadow"]), ("#4c566a", "#000000"))

    def test_malformed_and_missing(self):
        self.scheme("bad", "default", "dark", ROLES)
        (self.root / "schemes/bad/default/dark.txt").write_text("primary #7AA2F7\n")
        with self.assertRaisesRegex(DeriveError, "expected `<role> <RRGGBB>`"):
            self.extract()
        (self.root / "schemes/bad/default/dark.txt").write_text("primary 7AA2F7\n")
        with self.assertRaisesRegex(DeriveError, "missing role"):
            self.extract()
        (self.root / "schemes/bad/default/dark.txt").unlink()
        self.scheme("bad", "default", "dim", ROLES)
        with self.assertRaisesRegex(DeriveError, "dark.txt or light.txt"):
            self.extract()


class SchemePresetsTest(Base):
    def test_one_preset_per_palette_with_light_suffix(self):
        self.scheme("gruvbox", "medium", "dark", ROLES)
        self.scheme("gruvbox", "medium", "light", LIGHT)
        self.scheme("rosepine", "dawn", "light", LIGHT)
        found = scheme_presets.extract(Files(self.root), {"extractor": "scheme-presets", "schemes": "caelestia-schemes",
                                                          "from": "schemes/*/*/*.txt"})
        presets = {p.stem: p for p in found.presets}
        self.assertEqual(set(presets), {"gruvbox", "gruvbox-light", "rosepine"})
        self.assertEqual(presets["gruvbox"].system, {"mode": "dark", "colorscheme": "Gruvbox"})
        self.assertEqual(presets["gruvbox-light"].system, {"mode": "light", "colorscheme": "Gruvbox"})
        self.assertEqual(presets["gruvbox-light"].name, "Gruvbox Light")
        self.assertEqual(presets["rosepine"].system, {"mode": "light", "colorscheme": "Rosepine"})
        self.assertEqual(presets["rosepine"].settings, {})

    def test_schemes_must_name_a_colour_extractor(self):
        with self.assertRaisesRegex(DeriveError, "not a colour scheme extractor"):
            scheme_presets.extract(Files(self.root), {"extractor": "scheme-presets", "schemes": "json-presets", "from": "x"})

    def test_derive_links_renamed_schemes_and_components(self):
        item = self.root / "subshells" / "demo"
        (item / "data/upstream").mkdir(parents=True)
        (item / "item.toml").write_text('id = "demo"\n')
        for mode, roles in (("dark", ROLES), ("light", LIGHT)):
            path = item / "data/source/schemes/demo/default" / f"{mode}.txt"
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text("".join(f"{key} {value}\n" for key, value in roles.items()))
        source = {"from": "schemes/*/*/*.txt", "local": "data/source/schemes/*/*/*.txt"}
        integration = {"derive": [
            {"extractor": "caelestia-schemes", **source, "rename": {"demo": "signature"}},
            {"extractor": "scheme-presets", "schemes": "caelestia-schemes", **source,
             "rename": {"Demo": "signature", "Demo Light": "signature-light"}, "components": {"recording": "demo-recording"}},
        ]}
        result = derive(item, integration)
        self.assertEqual([row["id"] for row in result["colorschemes"]], ["demo-signature"])
        self.assertEqual(sorted(row["id"] for row in result["presets"]), ["demo-signature", "demo-signature-light"])
        light = json.loads((item / "data/presets/demo-signature-light.json").read_text())
        self.assertEqual(light, {"components": {"recording": "demo-recording"}, "settings": {},
                                 "system": {"mode": "light", "colorscheme": "demo-signature"}})
        scheme = json.loads((item / "data/colorschemes/demo-signature.json").read_text())
        self.assertEqual(set(scheme), {"dark", "light"})


class IrisLooksTest(Base):
    ENTRY = {"extractor": "iris-looks", "from": "IrisThemes.qml", "options": "IrisOptions.qml", "prefix": "inir",
             "design": "shima", "dock": {"iris.dock.notch": "notch"}, "drop": {"iris.dock.iconSize": "The shared dock size."}}

    def extract(self, entry=None, themes=THEMES):
        (self.root / "IrisThemes.qml").write_text(themes)
        (self.root / "IrisOptions.qml").write_text(OPTIONS)
        return iris_looks.extract(Files(self.root), dict(entry or self.ENTRY))

    def test_themes_resolve_every_owned_path(self):
        found = self.extract()
        presets = {p.stem: p for p in found.presets}
        self.assertEqual(set(presets), {"iris", "frost"})
        frost = presets["frost"].settings
        self.assertEqual(frost, {
            "dock.shima.notch": False,
            "inir.iris.appearance.glass.mode": "wallpaper",
            "inir.iris.appearance.preset": "soft",
            "inir.iris.appearance.theme.lines": 35,
            "inir.iris.appearance.themeId": "frost",
            "inir.iris.bar.layout": "full",
            "inir.iris.bar.modules": ["clock", "tray"],
        })
        signature = presets["iris"].settings
        self.assertEqual(signature["inir.iris.appearance.preset"], "iris")
        self.assertEqual(signature["inir.iris.bar.layout"], "cluster")
        self.assertEqual(signature["dock.shima.notch"], True)
        self.assertIn("By snowarch.", presets["frost"].description)
        self.assertEqual(presets["frost"].name, "Frost")
        self.assertTrue(any("iris.bar.position is not a theme path" in w for w in found.warnings))

    def test_shared_dock_paths_need_a_reason(self):
        entry = dict(self.ENTRY)
        entry["drop"] = {}
        with self.assertRaisesRegex(DeriveError, "iris.dock.iconSize is a dock path"):
            self.extract(entry)

    def test_unreadable_theme_values_fail(self):
        with self.assertRaisesRegex(DeriveError, "root.values"):
            self.extract(themes=THEMES.replace("root.values({", "root.other({"))


if __name__ == "__main__":
    unittest.main()
