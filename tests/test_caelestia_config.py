from pathlib import Path
import shutil
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from ryostore_tools.upstream.extractors.caelestia_config import HEADERS, TARGET, ConfigError, generate
from ryostore_tools.upstream.generate import GenerateError, generate as regenerate


class CaelestiaConfigTests(unittest.TestCase):
    def setUp(self):
        folder = ROOT / "subshells/caelestia" / HEADERS
        self.headers = {path.name: path.read_text() for path in folder.glob("*.hpp")}
        self.bindings = (folder / "rootnodes.cpp").read_text()

    def generate(self, line: str) -> str:
        osd = self.headers["osdconfig.hpp"]
        changed = osd.replace("    CONFIG_PROPERTY(bool, enabled, true)\n", f"    CONFIG_PROPERTY(bool, enabled, true)\n    {line}\n")
        self.assertNotEqual(osd, changed)
        return generate({**self.headers, "osdconfig.hpp": changed}, self.bindings)["GlobalConfig.qml"]

    def test_a_new_upstream_option_reaches_the_model_with_its_default_and_stored_path(self):
        text = self.generate("CONFIG_PROPERTY(int, fadeDelay, 2 * 150)")
        self.assertIn('property int fadeDelay: root._v(["osd", "fadeDelay"], 300)', text)
        self.assertIn('onFadeDelayChanged: root._w(this, ["osd", "fadeDelay"])', text)

    def test_what_it_cannot_read_stops_it(self):
        for line in ("CONFIG_PROPERTY(QMystery, fadeDelay, 1)", "CONFIG_PROPERTY(int, fadeDelay, someCall())", "CONFIG_WHATEVER(int, fadeDelay)"):
            with self.subTest(line=line), self.assertRaises(ConfigError):
                self.generate(line)

    def test_the_bot_rewrites_what_is_behind_and_names_the_folder_it_cannot_read(self):
        with tempfile.TemporaryDirectory() as temporary:
            item = Path(temporary)
            for folder in (HEADERS, TARGET):
                shutil.copytree(ROOT / "subshells/caelestia" / folder, item / folder)
            self.assertEqual(regenerate(item, ["caelestia-config"], write=True), [])
            header = item / HEADERS / "osdconfig.hpp"
            header.write_text(header.read_text().replace("(bool, enabled, true)", "(bool, enabled, false)"))
            self.assertEqual(regenerate(item, ["caelestia-config"], write=True), [TARGET + "/GlobalConfig.qml"])
            self.assertEqual(regenerate(item, ["caelestia-config"], write=False), [])
            header.write_text(header.read_text().replace("(bool, enabled, false)", "(QMystery, enabled, false)"))
            with self.assertRaises(GenerateError) as caught:
                regenerate(item, ["caelestia-config"], write=False)
            self.assertEqual(caught.exception.folder, HEADERS)


if __name__ == "__main__":
    unittest.main()
