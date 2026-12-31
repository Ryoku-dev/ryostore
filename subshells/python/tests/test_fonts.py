import json
import unittest
from pathlib import Path

ITEM = Path(__file__).resolve().parents[1]


class MakerFontsTests(unittest.TestCase):
    def test_no_font_whose_licence_forbids_it_is_offered(self):
        fonts = json.loads((ITEM / "qml/assets/fonts.json").read_text(encoding="utf-8"))["fonts"]
        for font in fonts:
            self.assertNotIn("not free", font["licence"], font["file"])
            self.assertNotRegex(font["family"], r"^(SF |FONTSPRING|TT Commons)", font["file"])
        row = (ITEM / "qml/guide/theme/ThemeMakerFonts.qml").read_text(encoding="utf-8")
        self.assertIn(f'"{len(fonts)} fonts, ', row)


if __name__ == "__main__":
    unittest.main()
