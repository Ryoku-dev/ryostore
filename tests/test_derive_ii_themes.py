from __future__ import annotations

import json
from pathlib import Path
import sys
import tempfile
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from ryostore_tools.upstream.extractors import ii_themes
from ryostore_tools.upstream.extractors.model import DeriveError

# ii-p3drovfx dev 3086c28f4, defaults/themes/dracula.json (abridged to the roles the map reads plus extras).
DRACULA = {
    "background": "#282a36", "surface": "#282a36", "surface_container_high": "#44475a",
    "surface_variant": "#44475a", "on_surface": "#f8f8f2", "on_surface_variant": "#d6d6cf",
    "primary": "#bd93f9", "on_primary": "#282a36", "secondary": "#50fa7b", "on_secondary": "#282a36",
    "tertiary": "#8be9fd", "on_tertiary": "#282a36", "error": "#ff5555", "on_error": "#282a36",
    "outline": "#ffb86c", "shadow": "#000000", "success": "#50fa7b",
}
LATTE = dict(DRACULA, background="#eff1f5", surface="#eff1f5", on_surface="#4c4f69")


class Files:
    def __init__(self, root: Path):
        self.root = root

    def files(self, pattern, local=None):
        found = sorted(self.root.glob(local or pattern))
        if not found:
            raise DeriveError(f"{pattern}: matches no file")
        return found


class IiThemesTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = Path(self.tmp.name)
        (self.root / "themes").mkdir()

    def tearDown(self):
        self.tmp.cleanup()

    def write(self, name, value):
        (self.root / "themes" / name).write_text(json.dumps(value))

    def extract(self):
        return ii_themes.extract(Files(self.root), {"extractor": "ii-m3-themes", "from": "themes/*.json"})

    def test_roles_map_to_noctalia_and_mode_follows_background(self):
        self.write("dracula.json", DRACULA)
        self.write("catppuccin_latte_light.json", LATTE)
        palettes = {p.stem: p for p in self.extract().palettes}
        self.assertEqual(palettes["dracula"].mode, "dark")
        self.assertEqual(palettes["dracula"].name, "Dracula")
        self.assertEqual(palettes["dracula"].colors["mPrimary"], "#bd93f9")
        self.assertEqual(palettes["dracula"].colors["mSurfaceVariant"], "#44475a")
        self.assertEqual(palettes[ii_themes.stem_for("catppuccin_latte_light")].mode, "light")
        self.assertEqual(set(palettes["dracula"].colors), set(ii_themes.ROLE_MAP))

    def test_long_names_fit_a_contribution_id_and_stay_stable(self):
        self.write("teenage_engineering_light.json", LATTE)
        stem = self.extract().palettes[0].stem
        self.assertLessEqual(len("ii-p3drovfx-" + stem), 31)
        self.assertEqual(stem, ii_themes.stem_for("teenage_engineering_light"))
        self.assertNotEqual(ii_themes.stem_for("teenage_engineering_light"), ii_themes.stem_for("teenage_engineering_dark1"))

    def test_unknown_or_missing_roles_fail(self):
        self.write("odd.json", dict(DRACULA, sparkle="#ffffff"))
        with self.assertRaisesRegex(DeriveError, "unrecognised role 'sparkle'"):
            self.extract()
        (self.root / "themes" / "odd.json").unlink()
        broken = dict(DRACULA)
        del broken["primary"]
        self.write("broken.json", broken)
        with self.assertRaisesRegex(DeriveError, "missing role 'primary'"):
            self.extract()

    def test_bad_colours_fail(self):
        self.write("bad.json", dict(DRACULA, primary="purple"))
        with self.assertRaisesRegex(DeriveError, "expected #rrggbb"):
            self.extract()

    def test_real_upstream_files_parse(self):
        themes = Path(__file__).resolve().parents[1] / "subshells/ii-p3drovfx/data/defaults/themes"
        if not themes.is_dir():
            self.skipTest("ii-p3drovfx not materialised")
        palettes = ii_themes.extract(Files(themes.parent), {"extractor": "ii-m3-themes", "from": "themes/*.json"}).palettes
        self.assertEqual(len(palettes), len(list(themes.glob("*.json"))))
        self.assertEqual(len({p.stem for p in palettes}), len(palettes))


if __name__ == "__main__":
    unittest.main()
