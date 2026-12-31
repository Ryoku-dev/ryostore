import runpy
import unittest
from pathlib import Path

NOMARCHY = Path(__file__).resolve().parents[1] / "subshells" / "nomarchy"


class NomarchyThemes(unittest.TestCase):
    def test_only_bound_asks_for_a_solid_bar(self):
        solid = [path.parent.name for path in sorted((NOMARCHY / "data/themes").glob("*/bar-background"))
                 if path.read_text().strip() == "opaque"]
        self.assertEqual(solid, ["bound"])
        color = (NOMARCHY / "qml/nomarchy/Commons/Color.qml").read_text()
        self.assertIn('currentThemePath + "/bar-background"', color)
        self.assertIn("barFile.reload()", color)
        bar = (NOMARCHY / "qml/plugins/bar/Bar.qml").read_text()
        self.assertIn('if (look === "none" && themeBarSolid) look = "opaque"', bar)
        self.assertIn("onThemeBarSolidChanged: applyBarConfig()", bar)

    def test_getting_giants_names_the_authors_of_its_portraits(self):
        script = runpy.run_path(str(NOMARCHY / "bin/omarchy-theme-backgrounds"), run_name="load")
        get, said = script["get"], []
        get.__globals__.update(say=said.append, apply=lambda theme: None, current_theme=lambda: "giants")
        script["CATALOG"]["themes"]["giants"] = {}  # nothing to fetch
        get("giants")
        self.assertIn("Frances E. Allen by Rama, CC BY-SA 2.0 fr", said[-1])
        self.assertIn("CREDITS.md", said[-1])

    def test_the_menu_button_needs_no_font_of_omarchys(self):
        button = (NOMARCHY / "qml/plugins/menu/BarWidget.qml").read_text()
        self.assertNotIn('"omarchy"\n', button)
        self.assertIn('root.themeMark ? "\\ue900" : "\\uf0c9"', button)


if __name__ == "__main__":
    unittest.main()
