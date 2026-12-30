"""Upstream draws the air quality on the US 0..500 scale; the daemon's index is European."""
from pathlib import Path
import unittest

ITEM = Path(__file__).resolve().parents[1]


class AirQualityScale(unittest.TestCase):
    def test_drawn_on_the_european_scale(self):
        for name in ("bar/AqiPanel.qml", "desktopWidgets/WeatherCardWidget.qml"):
            text = (ITEM / "qml/modules/tansu" / name).read_text()
            self.assertIn("scaleMax", text, name)
            self.assertNotRegex(text, r"(aqi|sub|from|to - from)\)? / \d", name)


if __name__ == "__main__":
    unittest.main()
