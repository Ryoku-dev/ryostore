# pyright: reportMissingImports=false
# ruff: noqa: E402
"""A bundle offers only choices mise can install, and says what is wrong before it reaches anyone."""

from __future__ import annotations

import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import tomllib
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from ryostore_tools import bundles


class BundleTests(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.root = Path(temporary.name)
        self.item = self.root / "bundles/gamer"
        shutil.copytree(ROOT / "bundles/gamer", self.item)

    def edit(self, name: str, old: str, new: str):
        text = (self.item / name).read_text()
        self.assertIn(old, text)
        (self.item / name).write_text(text.replace(old, new, 1))

    def refused(self, reason: str):
        with self.assertRaisesRegex(bundles.BundleError, reason):
            bundles.generate(self.root)

    def test_the_gamer_bundle_is_listed_with_its_choices(self):
        outputs = bundles.generate(self.root)
        row = json.loads(outputs[self.root / "bundles/registry.json"])["bundles"][0]
        self.assertEqual(row["choices"][0]["id"], "steam")
        self.assertTrue(row["choices"][0]["default"])
        manifest = json.loads(outputs[self.item / "manifest.json"])
        installed = {file["source"] for file in manifest["files"] if file["install"]}
        # mise reads every mise.*.toml it is asked for, so exactly those are put on the computer
        self.assertEqual(installed, {path.name for path in self.item.glob("mise*.toml")})

    def test_a_choice_and_its_mise_file_need_each_other(self):
        (self.item / "mise.heroic.toml").rename(self.item / "mise.epic.toml")
        self.refused(r"mise\.heroic\.toml: is missing[\s\S]*mise\.epic\.toml: nothing in the bundle uses it")

    def test_a_choice_installs_something_on_every_edition_it_is_offered_on(self):
        self.edit("mise.lutris.toml", '"dnf", "xbps"', '"dnf"')
        self.refused(r"mise\.lutris\.toml: installs nothing on xbps")

    def test_packages_come_from_the_named_sources_only(self):
        self.edit("mise.heroic.toml", "flatpak:com.heroicgameslauncher.hgl", "aur:heroic-games-launcher-bin")
        self.refused("aur:heroic-games-launcher-bin: use pacman, dnf, flatpak")

    def test_a_choice_may_not_change_the_rest_of_the_computer(self):
        (self.item / "mise.heroic.toml").write_text('[env]\nPATH = "/tmp"\n[bootstrap.dotfiles]\n"~/.bashrc" = "x"\n[tools]\nnode = "latest"\n')
        self.refused(r"env is not used in this file[\s\S]*bootstrap\.dotfiles is not used in this file")

    @unittest.skipUnless(shutil.which("jq"), "the hooks read mise's answer with jq")
    def test_missing_packages_go_through_ryoku_and_flathub_is_added(self):
        # what `mise bootstrap packages status --json` answers: managers at the top, unlike `bootstrap status`
        status = {name: {"available": True, "packages": [{"package": f"{name}-gone", "state": "missing"}, {"package": f"{name}-here", "state": "installed"}]}
                  for name in ("pacman", "flatpak")}
        binaries = self.root / "bin"
        binaries.mkdir()
        for name, body in {"mise": f"echo '{json.dumps(status)}'", "ryoku-pkg-multilib": ":", "ryoku-pkg-add": 'echo "add $*"',
                           "flatpak": 'if [ "$1" = remotes ]; then echo fedora; else echo "flatpak $*"; fi'}.items():
            (binaries / name).write_text(f"#!/bin/sh\n{body}\n")
            (binaries / name).chmod(0o755)

        def run(name: str) -> str:
            hook = tomllib.loads((self.item / name).read_text())["bootstrap"]["hooks"]["pre-packages"]["run"]
            return subprocess.run(["sh", "-o", "errexit", "-c", hook], env={"PATH": f"{binaries}:/usr/bin:/bin"}, capture_output=True, text=True, check=True).stdout

        self.assertEqual(run("mise.pacman.toml"), "add pacman-gone\n")
        self.assertIn("remote-add --system --if-not-exists flathub", run("mise.toml"))


if __name__ == "__main__":
    unittest.main()
