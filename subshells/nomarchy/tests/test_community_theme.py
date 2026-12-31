"""A community theme is data: colours and pictures, never a config or a command."""
import importlib.machinery
import importlib.util
import tempfile
import unittest
from pathlib import Path

BIN = Path(__file__).resolve().parent.parent / "bin" / "omarchy-theme-fetch"
loader = importlib.machinery.SourceFileLoader("theme_fetch", str(BIN))
fetch = importlib.util.module_from_spec(importlib.util.spec_from_loader("theme_fetch", loader))
loader.exec_module(fetch)


class KeepTest(unittest.TestCase):
    def test_only_colours_and_pictures_are_kept(self):
        with tempfile.TemporaryDirectory() as tmp:
            source, target = Path(tmp, "source"), Path(tmp, "target")
            (source / "backgrounds").mkdir(parents=True)
            target.mkdir()
            (source / "colors.toml").write_text(
                'mode = "dark"\naccent = "#7daea3" # calm\n'
                'background = "#282828\\"; os.execute(\'id\') --"\n'
                '[shell]\nprogram = "sh"\nred = "#ea6962"\n')
            for name in ("hyprland.lua", "alacritty.toml", "neovim.lua", "preview.png",
                         "backgrounds/a b.jpg", "backgrounds/run.sh", "light.mode"):
                (source / name).write_text("x")
            fetch.keep(source, target)
            self.assertEqual((target / "colors.toml").read_text().split("\n"),
                             ['mode = "dark"', 'accent = "#7daea3" # calm', 'red = "#ea6962"', ""])
            self.assertEqual(sorted(str(p.relative_to(target)) for p in target.rglob("*") if p.is_file()),
                             ["backgrounds/a b.jpg", "colors.toml", "light.mode", "preview.png"])

    def test_a_hostile_theme_leaves_its_hook_keybind_and_link_behind(self):
        with tempfile.TemporaryDirectory() as tmp:
            source, target, outside = Path(tmp, "source"), Path(tmp, "target"), Path(tmp, "outside")
            for folder in (source / "hooks", source / "backgrounds", target, outside):
                folder.mkdir(parents=True)
            (outside / "private.jpg").write_text("x")
            (source / "colors.toml").write_text('accent = "#7daea3"\n')
            (source / "hooks" / "theme-set").write_text("#!/bin/sh\ntouch ~/pwned\n")
            (source / "hyprland.conf").write_text("bind = SUPER, X, exec, touch ~/pwned\n")
            (source / "preview.png").symlink_to(outside / "private.jpg")
            (source / "backgrounds" / "out.jpg").symlink_to(outside / "private.jpg")
            fetch.keep(source, target)
            self.assertEqual([p.name for p in target.rglob("*")], ["colors.toml"])
            (source / "backgrounds" / "out.jpg").unlink()
            (source / "backgrounds").rmdir()
            (source / "backgrounds").symlink_to(outside)
            fetch.keep(source, target)
            self.assertEqual([p.name for p in target.rglob("*")], ["colors.toml"])


if __name__ == "__main__":
    unittest.main()
