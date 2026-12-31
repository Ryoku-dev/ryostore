"""end-4-PC's lock was black on a fresh apply: its own wallpaper path starts empty and nothing lay behind."""
from pathlib import Path
import unittest

ITEM = Path(__file__).resolve().parents[1] / "subshells/end-4-pc/qml"


class EndFourLock(unittest.TestCase):
    def test_the_persons_wallpaper_lies_under_the_surface(self):
        main = (ITEM / "components/lockscreen/end-4-pc-lock/Main.qml").read_text()
        self.assertIn("/shell/modules/wallpaper/Wallpaper.qml", main)
        self.assertLess(main.index("source: feed.item?.wallpaperUrl"), main.index("LockSurface {"))
        self.assertNotIn("videoUrl", main)

    def test_the_field_says_what_it_wants_in_a_readable_colour(self):
        surface = (ITEM / "end4pc/modules/ii/lock/LockSurface.qml").read_text()
        self.assertIn("placeholderTextColor: GlobalStates.screenUnlockFailed ? Appearance.colors.colError", surface)


if __name__ == "__main__":
    unittest.main()
