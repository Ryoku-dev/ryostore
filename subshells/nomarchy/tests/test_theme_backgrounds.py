"""Theme pictures: the person's own wallpaper comes back, their later pick stays, others' art is not offered."""
import json
import os
import socket
import subprocess
import tempfile
import time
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
# And a moment later it moves Ryoku to the wallpaper's colours, unless the person fixed them.
if not os.path.exists(os.environ["HOME"] + "/fixed") and os.fork() == 0:
    import subprocess, time
    os.closerange(0, 3)
    time.sleep(0.6)
    subprocess.run(["ryoku-shell", "theme", "Wallpaper"])
"""
SHELL = """#!/usr/bin/env python3
import json, os, sys
with open(os.environ["XDG_CONFIG_HOME"] + "/ryoku/shell.json", "w") as f:
    json.dump({"theme": {"theme": sys.argv[2]}}, f)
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
        (home / "bin/ryoku-shell").write_text(SHELL)
        (home / "bin/ryoku-shell").chmod(0o755)
        (home / "config/ryoku").mkdir(parents=True)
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

    def scheme(self, name=None):
        if name:
            subprocess.run(["ryoku-shell", "theme", name], env=self.env, check=True)
        time.sleep(2)  # past Ryogami's late move
        return json.loads((self.home / "config/ryoku/shell.json").read_text())["theme"]["theme"]

    def test_the_themes_colours_stay_with_its_picture(self):
        self.run_it("apply", "nord")
        self.assertEqual(self.scheme(), "nomarchy-nord")
        self.run_it("next")
        self.assertEqual(self.scheme(), "nomarchy-nord")
        time.sleep(3)
        self.assertEqual(self.scheme("Wallpaper"), "Wallpaper", "a choice made by hand was undone")
        self.run_it("login")
        self.assertEqual(self.scheme(), "nomarchy-nord")
        self.pick("*", "picked.png")
        self.assertEqual(self.scheme(), "Wallpaper", "their own picture did not get its colours")

    def test_a_scheme_picked_by_hand_stays(self):
        self.run_it("apply", "nord")
        self.assertEqual(self.scheme(), "nomarchy-nord")
        time.sleep(3)
        self.scheme("Tokyo Night")
        self.run_it("next")
        self.assertEqual(self.scheme(), "Tokyo Night")

    def test_the_persons_scheme_comes_back(self):
        (self.home / "fixed").touch()
        self.scheme("Gruvbox")
        self.run_it("remember")
        self.scheme("nomarchy-nord")
        self.run_it("apply", "nord")
        self.run_it("restore")
        self.assertEqual(self.scheme(), "Gruvbox")

    def test_their_scheme_outlasts_their_pictures_colours(self):
        self.scheme("Gruvbox")
        self.run_it("remember")
        self.scheme("nomarchy-nord")
        self.run_it("apply", "nord")
        time.sleep(1.5)
        self.run_it("restore")
        time.sleep(1.5)
        self.assertEqual(self.scheme(), "Gruvbox")

    def test_wallpaper_colours_come_back_when_no_picture_was_ours(self):
        self.scheme("Wallpaper")
        self.run_it("remember")
        self.scheme("nomarchy-nord")
        self.run_it("restore")
        self.assertEqual(self.scheme(), "Wallpaper")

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

    def videos(self):
        """A loop and an intro for the first picture, and an mpv that only notes what it was given."""
        (self.home / "bin/mpv").write_text('#!/bin/sh\nfor a; do last=$a; done; echo "$last" >>"$HOME/played"\n')
        (self.home / "bin/mpv").chmod(0o755)
        folder = self.home / "data/ryoku/community-parts/nomarchy/packs/video-nord"
        folder.mkdir(parents=True)
        for name in ("intro-1.mp4", "loop-1.mp4"):
            (folder / name).write_bytes(b"x")
        return folder

    def played(self):
        log = self.home / "played"
        return [Path(line).name for line in log.read_text().split()] if log.exists() else []

    def test_a_loop_takes_its_stills_place_and_the_intro_plays_once(self):
        folder = self.videos()
        self.run_it("apply", "nord")
        self.assertEqual(self.shown(), str(folder / "loop-1.mp4"))
        self.assertEqual(self.played(), ["intro-1.mp4"])
        self.run_it("apply", "nord")
        self.assertEqual(self.played(), ["intro-1.mp4"], "choosing the same theme again replayed it")
        self.run_it("next")
        self.assertEqual(self.shown(), self.second)
        self.run_it("next")
        self.assertEqual(self.shown(), str(folder / "loop-1.mp4"))
        self.assertEqual(self.played(), ["intro-1.mp4", "intro-1.mp4"])
        self.run_it("restore")
        self.assertEqual(self.shown(), str(self.mine))

    def test_switching_away_ends_an_intro_still_playing(self):
        with socket.socket(socket.AF_UNIX) as mpv:
            mpv.bind(str(self.home / "nomarchy-intro.sock"))
            mpv.listen()
            mpv.settimeout(10)
            self.assertEqual(self.run_it("restore"), 0)
            heard, _ = mpv.accept()
            with heard:
                self.assertEqual(heard.recv(64), b"quit\n")

    def test_intros_can_be_turned_off(self):
        self.videos()
        self.run_it("intros", "off")
        self.run_it("apply", "nord")
        self.assertEqual(self.played(), [])
        self.run_it("intros", "on")
        self.run_it("next")
        self.run_it("next")
        self.assertEqual(self.played(), ["intro-1.mp4"])

    def test_no_video_is_downloaded_without_a_yes(self):
        result = subprocess.run([str(ROOT / "bin/omarchy-theme-backgrounds"), "videos"], input="n\n", env=self.env,
                                capture_output=True, text=True, timeout=60)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("MB", result.stdout)
        self.assertFalse((self.home / "data/ryoku/community-parts/nomarchy/packs/video-nord").exists())

    def test_the_pointer_over_an_intro_does_not_end_it(self):
        keys = dict(line.split(None, 1) for line in (ROOT / "data/intro-keys.conf").read_text().splitlines()
                    if line and not line.startswith("#"))
        for event in ("MOUSE_ENTER", "MOUSE_LEAVE", "MOUSE_MOVE"):
            self.assertEqual(keys.get(event), "ignore", event)
        for press in ("ESC", "SPACE", "ANY_UNICODE", "MBTN_LEFT"):
            self.assertEqual(keys.get(press), "quit", press)

    def test_every_offered_video_belongs_to_an_offered_still(self):
        stills = json.loads((ROOT / "data/backgrounds.json").read_text())["themes"]
        videos = json.loads((ROOT / "data/videos.json").read_text())
        for source in videos.values():
            for theme, files in source["themes"].items():
                for name in files:
                    self.assertIn(Path(name).stem, [Path(still).stem for still in stills.get(theme, {})], f"{theme}/{name}")


if __name__ == "__main__":
    unittest.main()
