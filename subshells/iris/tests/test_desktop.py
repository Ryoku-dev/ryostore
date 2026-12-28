"""One desktop: the family's, or Ryoku's stage behind one switch. stage_check.py draws the stage half."""
import json
import re
import tomllib
import unittest
from pathlib import Path

ITEM = Path(__file__).resolve().parents[1]
INIR = ITEM / "qml/inir"
# Every window that is a family's desktop.
DESKTOPS = ("modules/shared/background/Background.qml", "modules/waffle/background/WaffleBackground.qml",
            "modules/iris/background/IrisBackground.qml")


def read(path):
    return (INIR / path).read_text()


class OwnDesktopTest(unittest.TestCase):
    def test_the_full_subshell_owns_widgets_behind_the_switch(self):
        shell = tomllib.loads((ITEM / "item.toml").read_text())["shell"]
        self.assertIn("widgets", shell["subshellOwns"])
        self.assertNotIn("widgets", shell["owns"])
        self.assertEqual("inir.ownDesktop", shell["ownsSetting"]["widgets"])
        self.assertRegex(read("modules/common/ConfigOptions.qml"), r"property bool ownDesktop: true")

    def test_the_switch_frees_the_windows(self):
        for path in DESKTOPS:
            with self.subTest(path):
                self.assertIn("model: (Config.options?.ownDesktop ?? true) ? Quickshell.screens : []", read(path))
        self.assertIn("if (enabled && !(Config.options?.ownDesktop ?? true)) return", read("GlobalStates.qml"))

    def test_nothing_draws_a_second_wallpaper(self):
        background = read(DESKTOPS[0])
        for name in ("wallpaperIsVideo", "wallpaperIsGif"):
            self.assertIn(f"property bool {name}: false", background)
        self.assertIn("externalMainWallpaperActive: !bgRoot.glyphsActive\n", background)
        for path in ("modules/shared/background/Backdrop.qml", "modules/waffle/backdrop/WaffleBackdrop.qml",
                     "modules/nihil/overview/OverviewBackdrop.qml"):
            self.assertRegex(read(path), r"model: \[\] //")

    def test_the_default_panels_bring_the_desktop(self):
        self.assertIn('"irisBackground"', read("modules/iris/plugin.json"))

    def test_every_family_with_a_widgets_page_has_the_switch(self):
        for path in ("modules/shared/background/widgets/DesktopWidgetOptions.qml",  # iRiS, NiHiL, ANSi
                     "modules/ii/settings/DesktopWidgetsConfig.qml", "modules/waffle/settings/pages/WWidgetsPage.qml"):
            with self.subTest(path):
                self.assertRegex(read(path), r'"ownDesktop"')


class StageRosterTest(unittest.TestCase):
    WIDGETS = INIR / "modules/shared/background/widgets"
    ROSTER = ITEM / "qml/components/desktopWidgets/inir/roster.json"

    def test_the_roster_is_upstreams_widget_list(self):
        listed = (self.WIDGETS / "widgets.list").read_text().split()
        roster = json.loads(self.ROSTER.read_text())
        # The mascot is upstream's brand, does not ship, and so must not be listed: the registry reads every line.
        self.assertEqual(listed, [entry["id"] for entry in roster])
        for entry in roster:
            with self.subTest(entry["id"]):
                manifest = json.loads((self.WIDGETS / entry["id"] / "widget.json").read_text())
                self.assertEqual(manifest.get("sizes"), entry["sizes"])
                self.assertTrue((self.WIDGETS / entry["id"] / manifest["main"]).is_file())

    def test_the_stage_answers_a_widgets_reads(self):
        base = (self.WIDGETS / "AbstractBackgroundWidget.qml").read_text()
        self.assertRegex(base, r"if \(root\.hostValues\?\.\[key\] !== undefined\)\s+return root\.hostValues\[key\]")
        self.assertIn("hostValues: adapter.hostValues",
                      (self.ROSTER.parent / "Widget.qml").read_text())

    def test_the_options_page_keeps_its_rows_and_reads_what_the_widget_reads(self):
        page = (self.ROSTER.parent / "options/Options.qml").read_text()
        # A row taken as modelData loses its arrays, and every row with a list in `when` stays hidden.
        self.assertIn("model: opts.rows.length", page)
        # A face's own keys are stored per screen; a base read showed the old value after a write.
        self.assertNotIn("DesktopWidgetLayout.baseValue", page)


if __name__ == "__main__":
    unittest.main()
