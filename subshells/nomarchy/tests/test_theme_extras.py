"""A retro theme's cursors, icons and fonts are there only while it is on; the person's own come back."""
import json
import os
import struct
import subprocess
import sys
import tempfile
import time
import unittest
import zlib
from importlib.machinery import SourceFileLoader
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
EXTRAS = ROOT / "bin/omarchy-theme-extras"
THEME = "omadore-64"
# gsettings keeps what it is told in a file; no other desktop command does anything.
GSETTINGS = """#!/usr/bin/env python3
import json, os, sys
path = os.path.join(os.environ["HOME"], "gsettings.json")
data = json.load(open(path))
if sys.argv[1] == "get":
    print(repr(data[sys.argv[3]]))
else:
    data[sys.argv[3]] = sys.argv[4]
    tmp = f"{path}.{os.getpid()}"  # two can write at once, and a half-written mix is no JSON
    with open(tmp, "w") as out:
        json.dump(data, out)
    os.replace(tmp, path)
"""


def chunk(kind, body):
    return struct.pack(">I", len(body)) + kind + body + struct.pack(">I", zlib.crc32(kind + body))


def png(size, rows):
    head = struct.pack(">IIBBBBB", size, size, 8, 6, 0, 0, 0)
    return b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", head) + chunk(b"IDAT", zlib.compress(rows)) + chunk(b"IEND", b"")


class ThemeExtrasTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.home = home = Path(self.tmp.name)
        self.env = {**os.environ, "HOME": str(home), "XDG_CONFIG_HOME": str(home / "config"),
                    "XDG_DATA_HOME": str(home / "data"), "XDG_STATE_HOME": str(home / "state"),
                    "XDG_RUNTIME_DIR": str(home), "PATH": f"{home / 'bin'}:{os.environ['PATH']}",
                    "DBUS_SESSION_BUS_ADDRESS": "unix:path=/nonexistent", "PYTHONDONTWRITEBYTECODE": "1"}
        (home / "bin").mkdir()
        (home / "png").mkdir()
        fakes = {"gsettings": GSETTINGS, "notify-send": '#!/bin/sh\necho "$@" >>"$HOME/said.log"\n',
                 "ryoku": '#!/bin/sh\necho "$@" >>"$HOME/ryoku.log"\n',
                 # $HOME/late stands for another theme chosen while this one is still being drawn
                 "rsvg-convert": '#!/bin/sh\ncat >/dev/null; [ -f "$HOME/broken" ] && exit 1; [ -f "$HOME/late" ] && printf nord >"$XDG_STATE_HOME/ryoku/subshells/nomarchy/cursor-wanted"; cat "$HOME/png/$2.png"\n'}
        for name, body in fakes.items():
            (home / "bin" / name).write_text(body)
            (home / "bin" / name).chmod(0o755)
        for size in (24, 32, 48, 64, 96):
            (home / f"png/{size}.png").write_bytes(png(size, (b"\0" + b"\xff" * size * 4) * size))
        self.settings = home / "gsettings.json"
        self.settings.write_text(json.dumps({"cursor-theme": "Bibata", "cursor-size": "32"}))
        self.art = home / f"data/ryoku/community-parts/nomarchy/packs/art-{THEME}"
        (self.art / "icons").mkdir(parents=True)
        for name in ("foot.svg", "kitty.svg"):
            (self.art / "icons" / name).write_text("<svg/>")
        self.apps = home / "data/icons/hicolor/scalable/apps"
        self.apps.mkdir(parents=True)
        (self.apps / "kitty.svg").write_text("the person's own")

    def run_it(self, *args):
        return subprocess.run([str(EXTRAS), *args], env=self.env, capture_output=True, text=True, timeout=120)

    def cursor(self):
        return json.loads(self.settings.read_text())["cursor-theme"]

    def test_a_theme_change_keeps_its_cursor_and_frees_the_lock(self):
        # Ryoku sets your own pointer again while it applies the theme's preset, a moment late.
        for name, body in {"omarchy-shell": "#!/bin/sh\n",
                           "ryoku-shell": '#!/bin/sh\n(sleep 1; gsettings set org.gnome.desktop.interface cursor-theme Bibata) >/dev/null 2>&1 9>&- &\n'}.items():
            (self.home / "bin" / name).write_text(body)
            (self.home / "bin" / name).chmod(0o755)
        self.env["OMARCHY_PATH"] = str(EXTRAS.parent.parent / "data")
        theme_set = [str(EXTRAS.with_name("omarchy-theme-set")), THEME]
        for _ in range(2):  # the second one waits for the first one's lock
            began = time.monotonic()
            done = subprocess.run(theme_set, env=self.env, capture_output=True, text=True, timeout=60)
            self.assertEqual(done.returncode, 0, done.stderr)
            self.assertLess(time.monotonic() - began, 5)
        time.sleep(9)
        self.assertEqual(self.cursor(), f"nomarchy-{THEME}")

    def test_a_retro_theme_shows_its_own_and_gives_yours_back(self):
        self.assertEqual(self.run_it("apply", THEME).returncode, 0)
        self.assertEqual(self.cursor(), f"nomarchy-{THEME}")
        drawn = self.home / f"data/icons/nomarchy-{THEME}/cursors"
        self.assertEqual((drawn / "default").read_bytes()[:4], b"Xcur")
        self.assertEqual(os.readlink(drawn / "left_ptr"), "default")
        self.assertTrue((self.apps / "foot.svg").is_symlink())
        self.assertEqual((self.apps / "kitty.svg").read_text(), "the person's own")
        self.assertEqual(self.run_it("restore", "--check").returncode, 1)

        self.assertEqual(self.run_it("apply", "nord").returncode, 0)
        self.assertEqual(self.cursor(), "Bibata")
        self.assertFalse((self.apps / "foot.svg").is_symlink())
        self.assertFalse(drawn.parent.exists())
        self.assertEqual(self.run_it("restore", "--check").returncode, 0)

    def ryoku(self):
        return (self.home / "ryoku.log").read_text().splitlines()

    def saved_in_settings(self, theme):
        store = self.home / "config/ryoku/desktop.json"
        store.parent.mkdir(parents=True, exist_ok=True)
        store.write_text(json.dumps({"desktop": {"cursor": {"theme": theme, "size": 32}}}))

    def test_the_compositor_is_told_through_ryoku_and_its_settings_have_the_last_word(self):
        self.run_it("apply", THEME)
        self.assertEqual(self.ryoku(), [f"wm act cursor.set nomarchy-{THEME} 32"])
        self.run_it("restore")
        self.assertEqual(self.ryoku()[1:], ["wm act cursor.set Bibata 32", "wm act cursor.reassert"])

    def test_a_cursor_picked_in_settings_survives_the_next_login(self):
        self.saved_in_settings("Bibata")
        self.run_it("apply", THEME)
        self.run_it("login")  # no theme.name yet: nothing is on
        (self.home / "state/ryoku/subshells/nomarchy/current").mkdir(parents=True)
        (self.home / "state/ryoku/subshells/nomarchy/current/theme.name").write_text(THEME)
        self.run_it("apply", THEME)
        self.run_it("login")
        self.assertEqual(self.cursor(), f"nomarchy-{THEME}")
        self.saved_in_settings("Adwaita")
        self.settings.write_text(json.dumps({"cursor-theme": "Adwaita", "cursor-size": "32"}))
        for _ in range(2):
            self.run_it("login")
            self.assertEqual(self.cursor(), "Adwaita")
        self.run_it("apply", THEME)  # the next theme change
        self.assertEqual(self.cursor(), f"nomarchy-{THEME}")

    def test_a_theme_drawn_too_late_changes_nothing(self):
        (self.home / "late").touch()
        self.assertEqual(self.run_it("apply", THEME).returncode, 0)
        self.assertEqual(self.cursor(), "Bibata")
        self.assertFalse((self.home / f"data/icons/nomarchy-{THEME}").exists())

    def test_a_cursor_that_cannot_be_drawn_is_said(self):
        (self.home / "broken").touch()
        self.assertEqual(self.run_it("apply", THEME).returncode, 1)
        self.assertIn("could not be applied", (self.home / "said.log").read_text())
        self.assertEqual(self.cursor(), "Bibata")

    def test_the_theme_cursor_goes_back_on_after_ryoku_sets_yours_again(self):
        current = self.home / "state/ryoku/subshells/nomarchy/current"
        current.mkdir(parents=True)
        (current / "theme.name").write_text(THEME)
        self.run_it("apply", THEME)
        self.settings.write_text(json.dumps({"cursor-theme": "Bibata", "cursor-size": "32"}))  # Ryoku's reassert
        self.run_it("again")
        self.assertEqual(self.cursor(), f"nomarchy-{THEME}")
        self.run_it("restore")
        self.run_it("again")  # a late one after the switch away changes nothing
        self.assertEqual(self.cursor(), "Bibata")

    def test_a_cursor_picked_during_the_theme_stays(self):
        self.run_it("apply", THEME)
        self.settings.write_text(json.dumps({"cursor-theme": "Adwaita", "cursor-size": "24"}))
        self.assertEqual(self.run_it("restore").returncode, 0)
        self.assertEqual(self.cursor(), "Adwaita")
        self.assertEqual((self.apps / "kitty.svg").read_text(), "the person's own")

    def test_applying_twice_still_remembers_your_cursor(self):
        self.run_it("apply", THEME)
        self.run_it("apply", THEME)
        self.run_it("restore")
        self.assertEqual(self.cursor(), "Bibata")

    def test_fonts_are_named_only_once_they_are_here(self):
        toml = self.home / "shell.toml"
        toml.write_text("[bar]\n")
        self.run_it("stage", THEME, str(toml))
        self.assertNotIn("[fonts]", toml.read_text())
        (self.art / "fonts").mkdir()
        self.run_it("stage", THEME, str(toml))
        self.assertIn(f'folder = "{THEME}"', toml.read_text())

    def test_every_png_row_filter_is_undone(self):
        sys.dont_write_bytecode = True
        extras = SourceFileLoader("extras", str(EXTRAS)).load_module()
        size = 5
        picture = bytes((x * 37 + y * 11 + c * 90) & 255 for y in range(size) for x in range(size) for c in range(4))
        stride, rows = size * 4, b""
        for kind in range(size):
            line, above = picture[kind * stride:][:stride], picture[(kind - 1) * stride:][:stride] if kind else bytes(stride)
            rows += bytes([kind])
            for i in range(stride):
                a, b, c = line[i - 4] if i >= 4 else 0, above[i], above[i - 4] if i >= 4 else 0
                paeth = min((a, b, c), key=lambda v: abs(a + b - c - v))
                rows += bytes([(line[i] - (0, a, b, (a + b) // 2, paeth)[kind]) & 255])
        want = b"".join(bytes(((v * a + 127) // 255 for v in (b, g, r))) + bytes([a])
                        for r, g, b, a in (picture[i:i + 4] for i in range(0, len(picture), 4)))
        self.assertEqual(extras.pixels(png(size, rows), size), want)


if __name__ == "__main__":
    unittest.main()
