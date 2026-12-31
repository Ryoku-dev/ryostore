"""Nomarchy's clear bar turns its text dark over a light wallpaper."""
from __future__ import annotations

import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

HELPER = Path(__file__).resolve().parents[1] / "subshells/nomarchy/bin/omarchy-bar-text-color"


class BarTextTest(unittest.TestCase):
    @unittest.skipUnless(shutil.which("jq"), "needs jq")
    def test_text_takes_the_colour_farther_from_the_wallpaper(self):
        with tempfile.TemporaryDirectory() as tmp:
            (Path(tmp) / "ryoku").mkdir()
            for lstar, want in ((80, "#27241f"), (15, "#e1d5c2")):
                (Path(tmp) / "ryoku/wallpaper-tone.json").write_text(json.dumps({"cols": 2, "rows": 2, "lstar": lstar, "grid": [lstar] * 4}))
                run = subprocess.run(["bash", str(HELPER), "top", "26", "#e1d5c2", "#27241f"], capture_output=True, text=True,
                                     timeout=30, env={**os.environ, "XDG_CACHE_HOME": tmp})
                self.assertEqual(run.stdout.strip(), want, f"wallpaper lightness {lstar}: {run.stderr}")


if __name__ == "__main__":
    unittest.main()
