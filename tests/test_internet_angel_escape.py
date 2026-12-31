"""Internet Angel's Control Panel closes on Escape: under another bar's sidebar it stays open (ryoku#1369)."""
import re
import unittest
from pathlib import Path

PANEL = Path(__file__).resolve().parents[1] / "subshells/internet-angel/qml/modules/controlCenter/ControlCenterPanel.qml"


class ControlPanelEscape(unittest.TestCase):
    def test_window_takes_focus_and_closes_on_escape(self):
        window = re.search(r"WindoseWindow \{.*?ColumnLayout \{", PANEL.read_text(), re.S).group(0)
        self.assertIn("focus: true", window)
        self.assertIn("Keys.onEscapePressed: panel.closeRequested()", window)


if __name__ == "__main__":
    unittest.main()
