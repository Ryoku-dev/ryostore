from __future__ import annotations

import json
from pathlib import Path
import sys
import tempfile
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from ryostore_tools.upstream.extractors import ii_named_schemes
from ryostore_tools.upstream.extractors.model import DeriveError


def block(surface: str) -> dict:
    keys = ["surface_dim", "surface", "surface_bright", "surface_container_lowest", "surface_container_low",
            "surface_container", "surface_container_high", "surface_container_highest", "on_surface",
            "on_surface_variant", "outline", "outline_variant", "error", "on_accent"]
    value = {key: "#101010" for key in keys}
    value.update(surface=surface, on_surface="#eeeeee", surface_container_high="#303030", on_accent="#000000")
    value["accents"] = {"cyan": "#00ffff", "blue": "#0000ff", "purple": "#800080"}
    value["term"] = ["#000000"] * 16
    return value


SCHEME = {"name": "Nord", "defaults": {"primary": "cyan", "secondary": "blue", "tertiary": "purple"},
          "dark": block("#2e3440"), "light": block("#eceff4")}


class Source:
    def __init__(self, folder: Path):
        self.folder = folder

    def files(self, pattern, local=None):
        return sorted(self.folder.glob("*.json"))


class NamedSchemeTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.folder = Path(self.temp.name)

    def tearDown(self):
        self.temp.cleanup()

    def extract(self):
        return ii_named_schemes.extract(Source(self.folder), {"from": "scripts/colors/schemes/*.json"})

    def test_dark_and_light_schemes_follow_upstream_roles(self):
        (self.folder / "nord.json").write_text(json.dumps(SCHEME))
        (self.folder / "_template.json").write_text(json.dumps(dict(SCHEME, _help="copy me")))
        palettes = self.extract().palettes
        self.assertEqual([(p.stem, p.name, p.mode) for p in palettes], [("nord", "Nord", "dark"), ("nord-light", "Nord Light", "light")])
        dark = palettes[0].colors
        self.assertEqual(dark["mPrimary"], "#00ffff")
        self.assertEqual(dark["mSecondary"], "#0000ff")
        self.assertEqual(dark["mOnPrimary"], "#000000")
        self.assertEqual(dark["mSurface"], "#2e3440")
        self.assertEqual(dark["mSurfaceVariant"], "#303030")
        self.assertEqual(len(dark), 14)

    def test_default_accent_must_exist(self):
        broken = dict(SCHEME, defaults={"primary": "teal", "secondary": "blue", "tertiary": "purple"})
        (self.folder / "nord.json").write_text(json.dumps(broken))
        with self.assertRaises(DeriveError):
            self.extract()

    def test_unknown_keys_fail(self):
        (self.folder / "nord.json").write_text(json.dumps(dict(SCHEME, author="me")))
        with self.assertRaises(DeriveError):
            self.extract()


if __name__ == "__main__":
    unittest.main()
