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

    def test_the_only_monitor_is_every_monitor(self):
        # A preset set the picture on "winit": Ryoku's blur and colours kept the old one.
        code = (QML / "singletons/theme/Wallpaper.qml").read_text()
        self.assertIn('Quickshell.screens.length < 2) ? "*"', code)
        self.assertIn('screens.length >= Quickshell.screens.length', code)

    def test_the_editors_colour_square_follows_the_typing(self):
        # Base read #12301f beside a square that stayed black: the same object was put back.
        code = (QML / "guide/theme/ThemeEditor.qml").read_text()
        self.assertIn("Object.assign({}, themeEditorPopup.currentColors)", code)


if __name__ == "__main__":
    unittest.main()
