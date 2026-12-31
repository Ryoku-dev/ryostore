#!/usr/bin/env python3
"""A community preset's own colours were dropped: six greys applied and everything stayed salmon."""
import unittest
from pathlib import Path

QML = Path(__file__).resolve().parents[1] / "qml"


class PresetColours(unittest.TestCase):
    def test_applying_a_preset_sets_pythons_custom_theme(self):
        code = (QML / "singletons/system/CommunityPresets.qml").read_text()
        self.assertIn("root.applyRyokuLook(settings, preset.name)", code)
        self.assertIn('Config.setSetting("theme.customTheme"', code)
        self.assertIn("overrides.customTheme", (QML / "singletons/theme/ThemeBackend.qml").read_text())


if __name__ == "__main__":
    unittest.main()
