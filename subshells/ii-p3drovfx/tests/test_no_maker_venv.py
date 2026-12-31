"""Ryoku has no Python environment of the maker's: a feature runs on the system's Python or says what it needs."""

import json
import os
import subprocess
import tempfile
import unittest
from pathlib import Path

SCRIPTS = Path(__file__).resolve().parents[1] / "data/scripts"


class NoVenv(unittest.TestCase):
    def test_depth_says_which_packages_are_missing(self):
        with tempfile.TemporaryDirectory() as tmp:
            # a python3 that finds none of the packages
            fake = Path(tmp) / "python3"
            fake.write_text('#!/bin/sh\necho "python-numpy python-opencv"\n')
            fake.chmod(0o755)
            env = {"PATH": f"{tmp}:/usr/bin:/bin", "HOME": tmp}
            out = subprocess.run(["bash", str(SCRIPTS / "depth/depth.sh"), "--root", tmp, "status"],
                                 env=env, check=True, capture_output=True, text=True).stdout
            self.assertEqual(json.loads(out), {"event": "missing", "packages": "python-numpy python-opencv"})

    def test_generator_does_not_start_in_the_maker_venv(self):
        self.assertNotIn("ILLOGICAL", (SCRIPTS / "colors/generate_colors_material.py").read_text().splitlines()[0])


if __name__ == "__main__":
    unittest.main()
