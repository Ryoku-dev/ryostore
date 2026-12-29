from __future__ import annotations

import json
import importlib.util
from pathlib import Path
import shutil
import sys
import tempfile
import unittest
from unittest import mock


REPO_ROOT = Path(__file__).resolve().parent.parent
TOOLS = REPO_ROOT / "tools"
sys.path.insert(0, str(TOOLS))


def load_tool(name: str, filename: str):
    spec = importlib.util.spec_from_file_location(name, TOOLS / filename)
    assert spec and spec.loader
    module = importlib.util.module_from_spec(spec)
    sys.modules[name] = module
    spec.loader.exec_module(module)
    return module


new_tool = load_tool("ryostore_new", "new.py")
test_tool = load_tool("ryostore_test", "test.py")

from ryostore_tools.catalogue import build
from measurement_fixture import write_measurement


class CommandTests(unittest.TestCase):
    def setUp(self) -> None:
        self.temp = tempfile.TemporaryDirectory()
        self.root = Path(self.temp.name)
        shutil.copytree(REPO_ROOT / "templates", self.root / "templates")
        shutil.copytree(REPO_ROOT / "schema", self.root / "schema")

    def tearDown(self) -> None:
        self.temp.cleanup()

    def test_scaffold_fills_subshell_identity(self) -> None:
        destination = new_tool.scaffold(self.root, "subshell", "new-shell")
        item = (destination / "item.toml").read_text(encoding="utf-8")
        self.assertIn('id = "new-shell"', item)
        self.assertIn('name = "New Shell"', item)

    def test_scaffolded_items_pass_build(self) -> None:
        for category in ("subshell",):
            new_tool.scaffold(self.root, category, f"fresh-{category}")
        build(self.root, [], check=False)
        for item_id in ("fresh-subshell",):
            write_measurement(self.root, item_id, "0.1.0")
        build(self.root, [], check=False)
        self.assertEqual(build(self.root, [], check=True), [])

    def shell(self, destination: Path) -> dict:
        from ryostore_tools.catalogue import load_item
        return json.loads(load_item(self.root, "subshells", destination).manifest_bytes)["shell"]

    def test_subshell_template_has_independent_components_with_unique_ids(self) -> None:
        for name in ("first-shell", "second-shell"):
            destination = new_tool.scaffold(self.root, "subshell", name)
            shell = self.shell(destination)
            self.assertTrue(shell["standaloneBar"])
            preset, = shell["provides"]["preset"]
            self.assertEqual(preset["id"], name + "-default")
            self.assertEqual(preset["data"]["components"]["bar"], name)
            for kind in ("dock", "launcher"):
                part, = shell["provides"][kind]
                self.assertEqual(part["id"], name + "-" + kind)
                self.assertEqual(part["entry"], f"qml/components/{kind}/{name}-{kind}/Main.qml")
                self.assertEqual(preset["data"]["components"][kind], part["id"])
                source = (destination / part["entry"]).read_text()
                self.assertNotIn("../bar", source)
                self.assertNotIn('color: "#', source)
            self.assertEqual(shell["provides"]["launcher"][0]["preview"], f"qml/components/launcher/{name}-launcher/Preview.qml")
            settings, = shell["provides"]["settings"]
            self.assertEqual(settings["data"]["store"], "item")
            self.assertIn(f"/ryoku/subshells/{name}/settings.json", (destination / f"qml/components/bar/{name}/Main.qml").read_text())

    def test_scaffold_refuses_existing_item(self) -> None:
        new_tool.scaffold(self.root, "subshells", "twice")
        with self.assertRaisesRegex(ValueError, "already exists"):
            new_tool.scaffold(self.root, "subshells", "twice")

    def test_long_subshell_names_produce_valid_distinct_components(self) -> None:
        from ryostore_tools.catalogue import ID_PATTERN

        ids = ["a-valid-long-subshell-name", "a-valid-long-subshell-other", "a" * 31,
               "example-subshell", "example-subshell-foo", "example-subshell-very-long-name"]
        seen = {"dock": set(), "launcher": set(), "settings": set()}
        for item_id in ids:
            destination = new_tool.scaffold(self.root, "subshell", item_id)
            shell = self.shell(destination)
            for kind in seen:
                component_id = shell["provides"][kind][0]["id"]
                self.assertNotIn(component_id, seen[kind])
                seen[kind].add(component_id)
            presets = shell["provides"].get("preset", [])
            if ID_PATTERN.fullmatch(item_id + "-default"):
                self.assertEqual(presets[0]["data"]["components"]["launcher"], shell["provides"]["launcher"][0]["id"])
            else:
                self.assertEqual(presets, [])

    def test_port_scaffold_writes_a_schema_two_integration(self) -> None:
        from ryostore_tools.upstream.model import Integration

        destination = new_tool.scaffold(self.root, "subshell", "ported", upstream="owner/repo", revision="a" * 40)
        value = json.loads((destination / "data/upstream/integration.json").read_text())
        self.assertEqual(value["schema"], 2)
        self.assertEqual(value["origin"], "upstream")
        self.assertEqual(value["upstreams"], [{"repo": "owner/repo", "branch": "main", "revision": "a" * 40}])
        item = (destination / "item.toml").read_text()
        self.assertIn('upstream = "https://github.com/owner/repo"', item)
        self.assertNotIn("origin =", item)
        self.assertFalse((destination / "NOTICE").exists())
        Integration.load(destination)
        self.shell(destination)
        with self.assertRaisesRegex(ValueError, "revision"):
            new_tool.scaffold(self.root, "subshell", "unpinned", upstream="owner/repo")
        self.assertFalse((self.root / "subshells/unpinned").exists())

    def test_runner_selects_supported_test_commands(self) -> None:
        item = self.root / "subshells/sample/tests"
        item.mkdir(parents=True)
        (item.parent / "item.toml").write_text('id = "sample"\n', encoding="utf-8")
        (item / "logic.test.mjs").write_text("", encoding="utf-8")
        (item / "test_state.py").write_text("", encoding="utf-8")
        (item / "smoke.sh").write_text("", encoding="utf-8")
        commands = test_tool.commands_for(item.parent)
        self.assertEqual([command.argv[0] for command in commands], ["node", "python3", "bash"])

    @mock.patch.object(test_tool.subprocess, "run")
    def test_runner_reports_item_failure(self, run: mock.Mock) -> None:
        item = self.root / "subshells/sample/tests"
        item.mkdir(parents=True)
        (item.parent / "item.toml").write_text('id = "sample"\n', encoding="utf-8")
        (item / "smoke.sh").write_text("", encoding="utf-8")
        run.return_value.returncode = 2
        self.assertEqual(test_tool.run(self.root, ["subshells/sample"]), 1)


if __name__ == "__main__":
    unittest.main()
