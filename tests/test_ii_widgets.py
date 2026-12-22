from __future__ import annotations

import json
from pathlib import Path
import re
import unittest


ITEM = Path(__file__).resolve().parents[1] / "subshells/ii-p3drovfx/qml"
SET = ITEM / "components/desktopWidgets/ii-p3drovfx-widgets"
FACES = ITEM / "modules/ii/background/widgets"


class LiveWidgetTests(unittest.TestCase):
    """Up to 1.2.1 Ryoku created every face as a Settings preview: 42 of them
    had an input shield over them and 16 more never started their data."""

    def test_the_desktop_creates_faces_live(self) -> None:
        host = (SET / "Widget.qml").read_text(encoding="utf-8")
        self.assertIn('"hosted": true', host)
        self.assertNotIn("isPreview", host)

    def test_a_hosted_face_leaves_placement_to_the_slot(self) -> None:
        base = (FACES / "AbstractBackgroundWidget.qml").read_text(encoding="utf-8")
        self.assertIn("hostPlaced: root.isPreview || root.hosted", base)
        # An upstream merge that brings the plain check back would let a hosted
        # face place, drag and save itself again.
        uses = [line.strip() for line in base.splitlines() if re.search(r"\bisPreview\b", line)]
        self.assertEqual(len(uses), 2, uses)

    def test_root_clicks_reach_a_hosted_face(self) -> None:
        for name in ("ExpressiveCardWidget.qml", "utility/AtAGlanceWidget.qml"):
            self.assertIn("function tapAt(x, y)", (FACES / name).read_text(encoding="utf-8"), name)

    def test_faces_that_draw_their_own_card_start_without_a_plate(self) -> None:
        roster = json.loads((SET / "roster.json").read_text(encoding="utf-8"))
        self.assertEqual([row["id"] for row in roster if row.get("style") != "original"], [])

    def test_a_hosted_face_counts_as_active(self) -> None:
        # The Disk pill's own page said "disabled" while the pill was on screen.
        config = (ITEM / "modules/common/Config.qml").read_text(encoding="utf-8")
        self.assertIn("root.hostedFaces[widgetId]", config)
        self.assertIn("Config.hostFace(id, 1)", (SET / "Widget.qml").read_text(encoding="utf-8"))

    def test_pill_ink_belongs_to_the_pill(self) -> None:
        colours = (ITEM / "services/WidgetColorScheme.qml").read_text(encoding="utf-8")
        self.assertNotRegex(colours, r"textColorOnPillFill: getOnAccentColor")

    def test_search_buttons_open_the_tool_they_name(self) -> None:
        # Clipboard, Emojis and Files all opened the workspace overview.
        host = (ITEM / "ryoku/PanelHost.qml").read_text(encoding="utf-8")
        self.assertIn("GlobalStates.consumePendingSearchPanel()", host)
        actions = (FACES / "utility/SearchActions.qml").read_text(encoding="utf-8")
        self.assertNotIn("ipc", actions)


if __name__ == "__main__":
    unittest.main()
