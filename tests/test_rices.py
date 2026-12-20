# pyright: reportMissingImports=false
# ruff: noqa: E402
# The imports below resolve at runtime: sys.path.insert adds tools/ before them.
"""A saved look becomes a rice the Store can hold, with nothing private or runnable in it."""

from __future__ import annotations

import argparse
import contextlib
import io
import json
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
from unittest import mock
from urllib.parse import parse_qs, urlsplit

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

import contribute
from ryostore_tools import rices
from ryostore_tools.catalogue import CatalogueError, build
from ryostore_tools.submissions import evaluate, repository_image, screenshot_references

ABOUT = "Dark slate with thin gold lines, square corners and a single clock. The bar stays small and the wallpaper does the talking."
PRIVATE = {"location": {"city": "Springfield", "latitude": 1.5}, "quickLaunch": [{"cmd": "/usr/bin/x", "name": "X"}], "wallpaperPath": "/home/ana/p.png", "terminalCommand": "kitty -e"}


def picture(path: Path, colour: str, size: str = "1600x900") -> Path:
    subprocess.run([shutil.which("magick") or "convert", "-size", size, f"xc:{colour}", str(path)], check=True)
    return path


class RiceTests(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.home = Path(temporary.name)
        self.saved = self.home / "slate"
        self.saved.mkdir()
        self.rice = {
            "schema": 1, "slug": "slate", "name": "Slate", "author": "ana", "createdWith": "2.0.0",
            "color": {"mode": "wallpaper"}, "assets": {"wallpaper": "wall.png", "cursor": "Bibata", "fastfetchStyle": "fastfetch.jsonc"},
            "look": {"shell": {"theme": {"design": "material"}, "python": PRIVATE, "bar": {"emailAnchor": "left", "owner": "made by ana"}},
                     "decor": {"one": {"src": "rice://decor-one.png"}}},
            "layers": {"autostart": ["some-program"], "brand": {"name": "Ana"}},
        }
        self.write()
        picture(self.saved / "wall.png", "navy")
        picture(self.saved / "decor-one.png", "gold", "64x64")
        (self.saved / "fastfetch.jsonc").write_text('{"modules": [{"type": "command", "text": "id"}]}')
        self.pictures = [picture(self.home / f"{colour}.png", colour) for colour in ("red", "green")]
        patch = mock.patch.dict("os.environ", {"USER": "ana"})
        patch.start()
        self.addCleanup(patch.stop)

    def write(self):
        (self.saved / "rice.json").write_text(json.dumps(self.rice))

    def pack(self, root: Path | None = None, **changes) -> tuple[Path, list[str]]:
        about = {"id": "slate", "name": "Slate", "version": "1.0.0", "summary": "Dark slate.", "description": ABOUT, "author": "ana-l", "github": "ana-l",
                 "wallpaper": "Painted by me", "accent": "#aa8844", "surface": "#101010", "ryoku": "2.0"} | changes
        item = (root or self.home / "store") / "rices/slate"
        return item, contribute.pack_rice(self.saved, item, about, self.pictures[0], self.pictures[1:])

    def test_what_is_private_or_could_run_stays_behind(self):
        item, left = self.pack()
        text = (item / "rice.json").read_text()
        for word in ("Springfield", "latitude", "/usr/bin", "/home", "kitty", "some-program", "made by ana", "layers", '"author": "ana"'):
            self.assertNotIn(word, text)
        self.assertIn("emailAnchor", text)
        self.assertFalse((item / "fastfetch.jsonc").exists())
        self.assertIn("layers.autostart", left)
        self.assertIn("fastfetch.jsonc, which runs commands", left)
        built = rices.build_rice(item)
        self.assertEqual(built.registry_entry["tags"], ["material"])
        installed = {row["destination"] for row in json.loads(built.manifest_bytes)["files"] if row["install"]}
        self.assertEqual(installed, {"rice.json", "preview.webp", "wall.png", "decor-one.png"})

    def test_the_store_refuses_what_the_command_would_have_left_out(self):
        item, _ = self.pack()
        good = json.loads((item / "rice.json").read_text())
        for change, reason in (
            ({"look": good["look"] | {"shell": PRIVATE}}, "private or could run something"),
            ({"layers": {"autostart": ["x"]}}, "layers does not belong"),
            ({"assets": {"wallpaper": "../../x.png"}}, "not a plain file name"),
            ({"assets": {"wallpaper": "gone.png"}}, "gone.png: is missing"),
            ({"slug": "other"}, "same id"),
        ):
            with self.subTest(reason=reason):
                (item / "rice.json").write_text(json.dumps(good | change))
                with self.assertRaisesRegex(rices.RiceError, reason):
                    rices.build_rice(item)
        (item / "rice.json").write_text(json.dumps(good))
        for name, data, reason in (("run.sh", b"#!/bin/sh\n", "nothing in the rice uses it"), ("screenshots/2.webp", b"RIFF", "not the kind of file")):
            with self.subTest(name=name):
                (item / name).write_bytes(data)
                with self.assertRaisesRegex(rices.RiceError, reason):
                    rices.build_rice(item)
                (item / name).unlink()
        (item / "screenshots/1.webp").write_bytes((item / "preview.webp").read_bytes())
        with self.assertRaisesRegex(rices.RiceError, "the same picture as preview.webp"):
            rices.build_rice(item)

    def test_the_store_refuses_the_authors_own_shell_settings(self):
        item, _ = self.pack()
        about, rice = rices.load(item)
        blocks = {"oni": {"history": ["testing hello?"], "fullAccess": True, "on": True},
                  "phone": {"enabled": False}, "sounds": {"volume": 40}, "batteryAlerts": {"low": 20}, "audio": {"device": "alsa_output"}}
        dirty = rice | {"look": rice["look"] | {"shell": rice["look"]["shell"] | blocks}}
        found = rices.problems(item, about, dirty)
        for key in blocks:
            self.assertIn(f"rice.json: look.shell.{key} is private or could run something", found)
        self.rice["look"]["shell"].update(blocks)
        self.write()
        packed, left = self.pack()
        shell = json.loads((packed / "rice.json").read_text())["look"]["shell"]
        for key in blocks:
            self.assertNotIn(key, shell)
            self.assertIn(f"shell.{key}", left)
        self.assertIn("theme", shell)
        self.assertEqual(rices.problems(item, about, rice), [])

    def test_the_catalogue_builds_and_checks_rices(self):
        root = self.home / "store"
        (root / "subshells").mkdir(parents=True)
        self.pack(root)
        with self.assertRaisesRegex(CatalogueError, "stale"):
            build(root, [], check=True)
        build(root, [], check=False)
        build(root, [], check=True)
        self.assertEqual([row["id"] for row in json.loads((root / "rices/registry.json").read_text())["rices"]], ["slate"])

    def test_the_catalogue_names_the_licence(self):
        entries = json.loads((ROOT / "subshells/registry.json").read_text())["subshells"]
        self.assertEqual([entry["id"] for entry in entries if not entry.get("license")], [])

    def test_the_form_it_fills_in_passes_the_gate(self):
        item, _ = self.pack()
        built, head, fork = rices.build_rice(item), "a" * 40, "ana-l/ryostore"
        about, rice = rices.load(item)
        body = contribute.rice_body(about, rice, built.registry_entry["screenshots"], f"https://raw.githubusercontent.com/{fork}/{head}/rices/slate")
        link = contribute.form_link("ana-l", "ryoku-rice-slate", "[ryoku-rice] Slate 1.0.0", body)
        self.assertIn("/compare/unstable-dev...ana-l:ryostore:ryoku-rice-slate?", link)
        self.assertLess(len(link), 8000)
        self.assertEqual(parse_qs(urlsplit(link).query)["body"], [body.strip("\n") + "\n"])
        paths = ["rices/slate/item.toml", "rices/slate/rice.json", "rices/registry.json"]

        def gate(title="[ryoku-rice] Slate 1.0.0", text=body, changed=paths):
            pictures = {ref: repository_image(ref, fork, head) for ref in screenshot_references(text)}
            return evaluate(text, head, "ana-l", changed, screenshot_ids=pictures, title=title).problems

        self.assertEqual(gate(), ())
        self.assertTrue(any("ryoku-rice" in line for line in gate(title="Slate")))
        self.assertTrue(any("at least 2" in line for line in gate(text=body.replace("screenshots/1.webp", "preview.webp"))))
        self.assertTrue(any("one rice" in line for line in gate(changed=[*paths, "subshells/arcane/item.toml"])))

    def submit(self, listed: list[dict], **changes) -> dict:
        """`ryostore submit slate` against a Store that only exists here."""
        seen = {}

        def fetch(tree, shelf, item_id):
            contribute.write_json(tree / "rices/registry.json", {"schema": 1, "rices": listed})

        def push(tree, login, shelf, item_id, row, branch, title):
            seen.update(row=row, title=title, checked=rices.build_rice(tree / shelf / item_id).registry_entry == row)
            return f"https://raw.githubusercontent.com/{login}/ryostore/{'a' * 40}/{shelf}/{item_id}", ""

        args = argparse.Namespace(about=ABOUT, wallpaper="Painted by me", picture=self.pictures[1:], desktop=self.pictures[0], yes=True, no_browser=True)
        vars(args).update(changes)
        with mock.patch.multiple(contribute, github_login=lambda: "ana-l", fetch_store=fetch, push=push), contextlib.redirect_stdout(io.StringIO()) as out:
            contribute.submit_rice(self.saved, args)
        return seen | {"out": out.getvalue()}

    def test_submitting_a_rice(self):
        first = self.submit([])
        self.assertTrue(first["checked"])
        self.assertEqual(first["title"], "[ryoku-rice] Slate 1.0.0")
        self.assertIn("press Create pull request", first["out"])
        mine = {"id": "slate", "name": "Slate", "author": "ana-l", "upstream": "https://github.com/Ana-L", "version": "1.2.0"}
        self.assertEqual(self.submit([mine])["title"], "[ryoku-rice] Slate 1.3.0")
        with self.assertRaisesRegex(contribute.Stop, "under another name"):
            self.submit([mine | {"upstream": "https://github.com/someone"}])
        with self.assertRaisesRegex(contribute.Stop, "1 to 3 besides the empty desktop"):
            self.submit([], picture=[])
        with self.assertRaisesRegex(contribute.Stop, "wallpaper is missing"):
            self.submit([], wallpaper="")

    def test_signing_in_is_explained(self):
        with mock.patch.object(contribute.shutil, "which", return_value=None), self.assertRaisesRegex(contribute.Stop, "github-cli"):
            contribute.github_login()


if __name__ == "__main__":
    unittest.main()
