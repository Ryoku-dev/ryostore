import json

from test_build import TreeTest
from ryostore_tools.catalogue import generate_category


class DockOptionsTests(TreeTest):
    def dock(self, options):
        item = self.tree.add("subshells", "paper")
        (item / "qml/Options.qml").write_text("import QtQuick\nItem {}\n")
        path = item / "item.toml"
        with path.open("a") as f:
            f.write('\n[[provides.dock]]\nid = "paper"\nname = "Paper"\nentry = "qml/Scene.qml"\noptions = ' + json.dumps(options) + '\n')
        return item

    def test_optional_dock_settings_are_in_the_installable_manifest(self):
        item = self.dock("qml/Options.qml")
        output = generate_category(self.root, "subshells")
        manifest = json.loads(output[item / "manifest.json"])
        self.assertEqual(manifest["shell"]["provides"]["dock"][0]["options"], "qml/Options.qml")
        self.assertIn("qml/Options.qml", [row["source"] for row in manifest["files"]])

    def test_dock_settings_must_exist_inside_the_item(self):
        self.dock("qml/Missing.qml")
        self.assertFails("subshells", r"options.*(exist|file|missing)")

    def test_dock_settings_cannot_escape_the_item(self):
        self.dock("../Options.qml")
        self.assertFails("subshells", r"options.*(qml|path|travers|relative)")
