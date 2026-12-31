from __future__ import annotations

from pathlib import Path
import re
import unittest


QML = Path(__file__).resolve().parent.parent / "subshells" / "tansu" / "qml"


class TansuPaletteTests(unittest.TestCase):
    def test_every_folder_import_is_in_the_port(self):
        # The Palette card imported "../palette" while the folder was left out, so the card never loaded.
        missing = [f"{source.relative_to(QML)}: {folder}"
                   for source in QML.rglob("*.qml")
                   for folder in re.findall(r'^import "(\.[^"]*)"', source.read_text(), re.M)
                   if not (source.parent / folder).exists()]
        self.assertEqual(missing, [])

    def test_the_palette_tool_buttons_build_the_tool(self):
        # Settings and the card ask PaletteService; upstream's shell.qml, which answered, is not ported.
        service = (QML / "services" / "PaletteService.qml").read_text()
        self.assertIn("toolEntry.open(toolEntry.focusedScreen())", service)
        source = re.search(r'source: "([^"]*PaletteTool\.qml)"', service).group(1)
        self.assertTrue((QML / "services" / source).is_file())


if __name__ == "__main__":
    unittest.main()
