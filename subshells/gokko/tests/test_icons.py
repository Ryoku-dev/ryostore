import importlib.util
import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch


class IconOwnership(unittest.TestCase):
    def setUp(self):
        spec = importlib.util.spec_from_file_location("gokko_icons", Path(__file__).parents[1] / "bin/gokko-icons.py")
        self.icons = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(self.icons)
        self.temporary = tempfile.TemporaryDirectory()
        self.addCleanup(self.temporary.cleanup)
        base = Path(self.temporary.name)
        self.icons.HOME, self.icons.CONFIG, self.icons.DATA = base, base / "config", base / "data"
        self.icons.STATE = base / "state"
        self.icons.STATE.mkdir()
        self.icons.STATE_FILE = self.icons.STATE / "state.json"
        (self.icons.CONFIG / "ryoku").mkdir(parents=True)

    def select(self, subshell, bar):
        (self.icons.CONFIG / "ryoku/shell.json").write_text(json.dumps({"subshell": subshell, "barStyle": bar}))

    def test_switching_only_the_bar_keeps_bundle_icons(self):
        self.select("gokko", "another-bar")
        self.icons.STATE_FILE.write_text('{"theme":"WhiteSur-dark"}')
        with patch.object(self.icons, "set_gtk") as change:
            self.assertEqual(self.icons.restore(), 0)
            change.assert_not_called()
        self.assertTrue(self.icons.STATE_FILE.exists())

    def test_bar_alone_does_not_change_system_icons(self):
        self.select("", "gokko")
        with patch.object(self.icons, "available") as lookup:
            self.assertEqual(self.icons.activate(), 0)
            lookup.assert_not_called()
        self.assertFalse(self.icons.STATE_FILE.exists())

    def test_leaving_bundle_restores_only_values_still_owned(self):
        self.select("", "gokko")
        self.icons.STATE_FILE.write_text(json.dumps({"theme": "WhiteSur-dark", "gtk": "previous", "qt": "previous", "gtk_owned": True, "qt_owned": True, "qt_file_existed": True}))
        with patch.object(self.icons, "gtk_theme", return_value="WhiteSur-dark"), patch.object(self.icons, "qt_theme", return_value="user-changed"), patch.object(self.icons, "set_gtk", return_value=True) as gtk, patch.object(self.icons, "set_qt") as qt, patch.object(self.icons, "restore_gtk_fallback", return_value=True):
            self.assertEqual(self.icons.restore(), 0)
            gtk.assert_called_once_with("previous")
            qt.assert_not_called()
        self.assertFalse(self.icons.STATE_FILE.exists())


if __name__ == "__main__":
    unittest.main()
