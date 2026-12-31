"""Theme pictures: the person's own wallpaper comes back, their later pick stays, others' art is not offered."""
import json
import os
import subprocess
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
# A ryogami that records what it is told in outputs.json, as the real one does: paths under
# HOME with "~", one "*" for every screen, a screen's own entry over it, "*" wiping those.
FAKE = """#!/usr/bin/env python3
import json, os, sys
path = os.path.join(os.environ["XDG_CACHE_HOME"], "ryogami", "outputs.json")
screen, wanted = sys.argv[4], sys.argv[5]
data = {} if screen == "*" else json.load(open(path))
data[screen] = {"path": wanted.replace(os.environ["HOME"], "~", 1)}
json.dump(data, open(path, "w"))
"""


class ThemeBackgroundsTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.home = home = Path(self.tmp.name)
        self.env = {**os.environ, "HOME": str(home), "XDG_CONFIG_HOME": str(home / "config"),
                    "XDG_DATA_HOME": str(home / "data"), "XDG_CACHE_HOME": str(home / "cache"),
                    "XDG_STATE_HOME": str(home / "state"), "PATH": f"{home / 'bin'}:{os.environ['PATH']}",
                    "XDG_RUNTIME_DIR": str(home), "DBUS_SESSION_BUS_ADDRESS": "unix:path=/nonexistent"}
        (home / "bin").mkdir()
        (home / "bin/ryogami").write_text(FAKE)
        (home / "bin/ryogami").chmod(0o755)
        (home / "bin/notify-send").write_text("#!/bin/sh\n")
        (home / "bin/notify-send").chmod(0o755)
        (home / "cache/ryogami").mkdir(parents=True)
        self.outputs = home / "cache/ryogami/outputs.json"
        self.mine = home / "mine.png"
        self.mine.write_bytes(b"x")
        self.outputs.write_text(json.dumps({"*": {"path": "~/mine.png"}}))
        pictures = home / "data/ryoku/community-parts/nomarchy/packs/bg-nord"
        pictures.mkdir(parents=True)
        for name in ("1.webp", "2.webp"):
            (pictures / name).write_bytes(b"x")
        self.first, self.second = str(pictures / "1.webp"), str(pictures / "2.webp")
        (home / "state/ryoku/subshells/nomarchy/current").mkdir(parents=True)
        (home / "state/ryoku/subshells/nomarchy/current/theme.name").write_text("nord\n")

    def run_it(self, *args):
        return subprocess.run([str(ROOT / "bin/omarchy-theme-backgrounds"), *args], env=self.env, capture_output=True, text=True).returncode

    def shown(self, screen="A"):
        data = json.loads(self.outputs.read_text())
        return data.get(screen, data.get("*"))["path"].replace("~", str(self.home), 1)

    def pick(self, screen, name):
        picture = self.home / name
        picture.write_bytes(b"x")
        subprocess.run([str(self.home / "bin/ryogami"), "wallpaper", "set", "--screen", screen, str(picture)], env=self.env, check=True)
        return str(picture)

    def test_the_persons_wallpaper_comes_back(self):
        self.assertEqual(self.run_it("apply", "nord"), 0)
        self.assertEqual(self.shown(), self.first)
        self.assertEqual(self.run_it("next"), 0)
        self.assertEqual(self.shown(), self.second)
        self.assertEqual(self.run_it("restore", "--check"), 1)
        self.assertEqual(self.run_it("restore"), 0)
        self.assertEqual(self.shown(), str(self.mine))

    def test_a_later_pick_stays(self):
        self.run_it("apply", "nord")
        picked = self.pick("*", "picked.png")
        self.assertEqual(self.run_it("restore", "--check"), 0)
        self.assertEqual(self.run_it("restore"), 0)
        self.assertEqual(self.shown(), picked)

    def test_each_screen_still_showing_ours_gets_its_own_back(self):
        # A pick on one screen left our picture on the other after switching away.
        self.run_it("apply", "nord")
        picked = self.pick("B", "picked.png")
        self.run_it("next")
        picked = self.pick("B", "picked.png")
        self.assertEqual(self.run_it("restore", "--check"), 1)
        self.assertEqual(self.run_it("restore"), 0)
        self.assertEqual((self.shown("A"), self.shown("B")), (str(self.mine), picked))

    def test_screens_that_differed_before_differ_again(self):
        other = self.pick("B", "other.png")
        self.run_it("apply", "nord")
        self.run_it("next")
        self.assertEqual(self.run_it("restore"), 0)
        self.assertEqual((self.shown("A"), self.shown("B")), (str(self.mine), other))

    def test_a_screen_set_again_after_our_change_is_remembered(self):
        self.run_it("apply", "nord")
        picked = self.pick("B", "picked.png")
        self.assertEqual(self.run_it("next"), 0)
        self.assertEqual(self.shown("B"), self.second)
        self.assertEqual(self.run_it("restore"), 0)
        self.assertEqual((self.shown("A"), self.shown("B")), (str(self.mine), picked))

    def test_a_theme_without_pictures_changes_nothing(self):
        self.assertEqual(self.run_it("apply", "solitude"), 0)
        self.assertEqual(self.shown(), str(self.mine))

    def test_nothing_of_others_art_is_offered(self):
        catalogue = json.loads((ROOT / "data/backgrounds.json").read_text())
        offered = {f"{theme}/{name}" for theme, rows in catalogue["themes"].items() for name in rows}
        self.assertRegex(catalogue["commit"], "^[0-9a-f]{40}$")
        for theme in ("solitude", "miasma", "starship", "anduril-bluechip"):
            self.assertNotIn(theme, catalogue["themes"])
        self.assertNotIn("catppuccin/1-totoro.webp", offered)
        self.assertNotIn("lumon/01-united-in-severance.webp", offered)


if __name__ == "__main__":
    unittest.main()
