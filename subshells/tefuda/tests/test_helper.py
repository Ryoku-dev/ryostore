"""Checks of bin/tefuda against a throwaway home folder."""
import importlib.machinery
import importlib.util
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

HELPER = Path(__file__).resolve().parents[1] / "bin/tefuda"


def load():
    loader = importlib.machinery.SourceFileLoader("tefuda", str(HELPER))
    module = importlib.util.module_from_spec(importlib.util.spec_from_loader("tefuda", loader))
    loader.exec_module(module)
    return module


class Helper(unittest.TestCase):
    def test_only_wallhaven_images_download(self):
        allowed = load().DOWNLOAD.fullmatch
        self.assertTrue(allowed("https://w.wallhaven.cc/full/ab/wallhaven-ab12cd.png"))
        for url in ("https://w.wallhaven.cc/full/ab/../../x.png", "https://evil.test/full/ab/wallhaven-ab12cd.png",
                    "https://w.wallhaven.cc/full/ab/wallhaven-ab12cd.png?x=/../a.sh", "file:///etc/passwd"):
            self.assertFalse(allowed(url), url)

    def test_results_skip_what_cannot_be_saved(self):
        good = {"id": "ab12cd", "path": "https://w.wallhaven.cc/full/ab/wallhaven-ab12cd.jpg", "colors": ["#424153", "#cc3333", "bad"],
                "dimension_x": 3840, "dimension_y": 2160, "thumbs": {"large": "https://th.wallhaven.cc/lg/ab/ab12cd.jpg"}}
        found = load().results({"data": [good, {"path": None}], "meta": {"last_page": 3}}, {"wallhaven-ab12cd"})
        self.assertEqual((len(found["cards"]), found["pages"]), (1, 3))
        self.assertEqual(found["cards"][0]["colors"], ["#cc3333", "#424153"])
        self.assertTrue(found["cards"][0]["owned"])

    @unittest.skipUnless(shutil.which("magick"), "needs ImageMagick")
    def test_folder_becomes_cards(self):
        with tempfile.TemporaryDirectory() as home:
            walls = Path(home, "my walls")
            walls.mkdir()
            Path(home, ".config/ryoku").mkdir(parents=True)
            Path(home, ".config/ryoku/ryogami.json").write_text(json.dumps({"paths": {"wallpaper": str(walls)}}))
            subprocess.run(["magick", "-size", "320x180", "xc:#c03030", str(walls / "red_sea #1.png")], check=True)
            (walls / "broken.jpg").write_text("not a picture")
            (walls / "notes.txt").write_text("ignored")
            env = {"HOME": home, "PATH": os.environ["PATH"]}
            subprocess.run([str(HELPER), "prepare"], env=env, check=True)
            cards = json.loads(subprocess.run([str(HELPER), "list"], env=env, check=True, capture_output=True).stdout)
            self.assertEqual([c["name"] for c in cards["cards"]], ["Broken", "Red sea #1"])
            self.assertEqual(cards["missing"], 0)
            red = cards["cards"][1]
            self.assertEqual((red["width"], red["height"], red["colors"][0].lower()), (320, 180, "#c03030"))
            self.assertNotIn("#1", red["thumb"])


if __name__ == "__main__":
    unittest.main()
