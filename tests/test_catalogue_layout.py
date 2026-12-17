from pathlib import Path
import importlib.util
import json
import shutil
import sys
import tempfile
import tomllib
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from ryostore_tools.catalogue import CATEGORIES, SHELL_CATEGORIES, CatalogueError, build, load_item
from ryostore_tools.standards import interpreter_problems

spec = importlib.util.spec_from_file_location("unified_scaffold", ROOT / "tools/new.py")
scaffold = importlib.util.module_from_spec(spec)
spec.loader.exec_module(scaffold)


class UnifiedCatalogueTests(unittest.TestCase):
    def test_there_is_one_content_category(self):
        self.assertEqual(CATEGORIES, ("subshells",))
        self.assertEqual(SHELL_CATEGORIES, {"subshells"})
        self.assertEqual(sorted(p.name for p in (ROOT / "templates").iterdir()), ["subshell", "widget"])
        for name in ("barstyles", "profiles"):
            self.assertFalse((ROOT / name).exists(), name)
        self.assertFalse((ROOT / "docs/superpowers").exists())

    def test_all_shell_items_are_in_the_single_tree(self):
        ids = {p.parent.name for p in (ROOT / "subshells").glob("*/item.toml")}
        self.assertTrue({"caelestia", "chroma", "dynamic-island", "gokko", "imi", "iris", "karuma", "lumania", "nomarchy", "orbit", "python", "qsbar", "ricelin", "sukunabikona", "tansu"} <= ids)

    def test_scripts_find_their_interpreter_through_env(self):
        # NixOS has no /bin/bash: Nomarchy's helpers failed there with "bad interpreter".
        for item in sorted((ROOT / "subshells").glob("*/item.toml")):
            with self.subTest(item.parent.name):
                self.assertEqual(interpreter_problems(item.parent), [])
        with tempfile.TemporaryDirectory() as temporary:
            folder = Path(temporary)
            (folder / "a.sh").write_text("#!/bin/bash\n")
            (folder / "b.py").write_text("#!/usr/bin/python3\n")
            (folder / "c.sh").write_text("#!/usr/bin/env bash\n#!/bin/bash\n")
            (folder / "d.sh").write_text("#!/bin/sh\n")
            self.assertEqual([line.split(":")[0] for line in interpreter_problems(folder)], ["a.sh", "b.py"])

    def test_item_tests_do_not_require_a_measurement(self):
        # Contributors never measure, so a version bump must not fail an item's own tests in CI.
        for test in sorted((ROOT / "subshells").glob("*/tests/**/*.py")):
            with self.subTest(test.relative_to(ROOT).as_posix()):
                self.assertNotIn("measurements/", test.read_text(encoding="utf-8"))

    def test_bar_only_starter_is_a_component_in_the_same_catalogue(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            shutil.copytree(ROOT / "templates", root / "templates")
            shutil.copytree(ROOT / "schema", root / "schema")
            item = scaffold.scaffold(root, "subshell", "a-bar", only="bar")
            self.assertEqual(item, root / "subshells/a-bar")
            metadata = tomllib.loads((item / "item.toml").read_text())
            self.assertTrue(metadata["shell"]["componentsOnly"])
            self.assertNotIn("preset", metadata["shell"])
            self.assertEqual(set(metadata["provides"]), {"settings"})
            self.assertEqual([path.name for path in (item / "qml/components").iterdir()], ["bar"])
            self.assertTrue((item / "qml/components/bar/a-bar/Main.qml").is_file())
            self.assertFalse((item / "data/presets").exists())
            manifest = json.loads(load_item(root, "subshells", item).manifest_bytes)
            self.assertEqual(manifest["category"], "subshells")
            self.assertEqual(manifest["destination"], "ryoku/subshells/a-bar")
            self.assertTrue(manifest["shell"]["componentsOnly"])
            self.assertEqual(set(manifest["shell"]["provides"]), {"settings"})

    def test_components_only_rejects_full_preset_claims(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            shutil.copytree(ROOT / "templates", root / "templates")
            shutil.copytree(ROOT / "schema", root / "schema")
            item = scaffold.scaffold(root, "subshell", "component", only="bar")
            path = item / "item.toml"
            original = path.read_text()
            for change in (
                # an entry names the bar, so it goes when the bar does
                lambda text: text.replace("standaloneBar = true", "standaloneBar = false"),
                lambda text: text.replace("componentsOnly = true", 'componentsOnly = "yes"'),
                lambda text: text + '\n[shell.preset]\nlauncher = "foreign"\n',
                lambda text: text + '\n[shell.settings]\nrequiresSubshell = true\n',
                lambda text: text.replace('entry = "qml/components/bar/component/Main.qml"', 'entry = "qml/components/bar/component/Main.qml"\nbarEntry = "qml/components/bar/component/Main.qml"'),
            ):
                with self.subTest(change=change):
                    path.write_text(change(original))
                    with self.assertRaises(CatalogueError):
                        load_item(root, "subshells", item)

    def test_retired_roots_are_rejected_instead_of_silently_ignored(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / "subshells").mkdir()
            (root / "barstyles").mkdir()
            (root / "profiles").mkdir()
            with self.assertRaisesRegex(CatalogueError, "subshells"):
                build(root, [], check=False)


if __name__ == "__main__":
    unittest.main()
