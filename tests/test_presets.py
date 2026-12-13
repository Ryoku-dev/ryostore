from __future__ import annotations

import json

from test_build import TreeTest
from ryostore_tools.catalogue import generate_category


def add_modular(tree):
    item = tree.add("subshells", "modular-shell")
    path = item / "item.toml"
    path.write_text(path.read_text().replace("frameHost =", "standaloneBar = true\nframeHost =", 1) + '''
[shell.preset]
launcher = "modular-search"
[[provides.launcher]]
id = "modular-search"
name = "Modular Search"
entry = "qml/Scene.qml"
''')
    return item


class PresetTests(TreeTest):
    def test_subshell_and_bar_entries_have_separate_ownership(self):
        item = self.add_modular()
        (item / "qml/bar.qml").write_text("import QtQuick\nItem {}\n")
        path = item / "item.toml"
        path.write_text(path.read_text().replace("standaloneBar = true", 'standaloneBar = true\nbarEntry = "qml/bar.qml"\nsubshellOwns = ["widgets"]'))
        output = generate_category(self.root, "subshells")
        shell = json.loads(output[item / "manifest.json"])["shell"]
        self.assertEqual(shell["entry"], "qml/Scene.qml")
        self.assertEqual(shell["barEntry"], "qml/bar.qml")
        self.assertEqual(shell["subshellOwns"], ["widgets"])

    def test_full_extras_ownership_can_follow_a_daemon_setting(self):
        item = self.add_modular()
        (item / "qml/bar.qml").write_text("import QtQuick\nItem {}\n")
        path = item / "item.toml"
        path.write_text(path.read_text().replace("standaloneBar = true", 'standaloneBar = true\nbarEntry = "qml/bar.qml"\nsubshellOwns = ["notifications"]') + '\n[shell.ownsSetting]\nnotifications = "example.notifications"\n')
        output = generate_category(self.root, "subshells")
        shell = json.loads(output[item / "manifest.json"])["shell"]
        self.assertEqual(shell["ownsSetting"], {"notifications":"example.notifications"})

    def add_modular(self):
        return add_modular(self.tree)

    def test_preset_and_independent_bar_are_emitted(self):
        item = self.add_modular()
        output = generate_category(self.root, "subshells")
        manifest = json.loads(output[item / "manifest.json"])
        self.assertTrue(manifest["shell"]["standaloneBar"])
        self.assertEqual(manifest["shell"]["preset"], {"launcher": "modular-search"})
        self.assertTrue(json.loads(output[self.root / "subshells/registry.json"])["subshells"][0]["metadata"]["standaloneBar"])

    def test_preset_rejects_a_contribution_it_does_not_supply(self):
        item = self.add_modular()
        path = item / "item.toml"
        path.write_text(path.read_text().replace('launcher = "modular-search"', 'launcher = "foreign-search"'))
        self.assertFails("subshells", r"shell.preset.launcher.*not provided")

    def test_bar_opt_in_must_be_boolean(self):
        item = self.add_modular()
        path = item / "item.toml"
        path.write_text(path.read_text().replace("standaloneBar = true", 'standaloneBar = "yes"'))
        self.assertFails("subshells", r"standaloneBar")
