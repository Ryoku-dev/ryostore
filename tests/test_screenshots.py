import json
from test_build import TreeTest
from test_presets import add_modular
from ryostore_tools.catalogue import generate_category


class ComponentScreenshotTests(TreeTest):
    def add_screenshots(self):
        item = add_modular(self.tree)
        (item / "screenshots").mkdir()
        (item / "screenshots/bar.png").write_bytes(b"bar")
        (item / "screenshots/launcher.png").write_bytes(b"launcher")
        path = item / "item.toml"
        path.write_text(path.read_text().replace("standaloneBar = true", 'standaloneBar = true\nbarScreenshots = ["screenshots/bar.png"]').replace('name = "Modular Search"', 'name = "Modular Search"\nscreenshots = ["screenshots/launcher.png"]'))
        return item

    def test_component_media_stays_attached_to_its_component(self):
        item = self.add_screenshots()
        result = generate_category(self.root, "subshells")
        shell = json.loads(result[item / "manifest.json"])["shell"]
        self.assertEqual(shell["barScreenshots"], ["screenshots/bar.png"])
        self.assertEqual(shell["provides"]["launcher"][0]["screenshots"], ["screenshots/launcher.png"])

    def test_component_media_must_exist_under_screenshots(self):
        item = self.add_screenshots()
        path = item / "item.toml"
        path.write_text(path.read_text().replace("screenshots/bar.png", "qml/Scene.qml"))
        self.assertFails("subshells", r"barScreenshots.*screenshots")
