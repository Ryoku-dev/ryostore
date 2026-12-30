"""Python keeps Ryoku's own WallpaperBlur and Caching, while its popups and pickers follow upstream.

What the new pages call or read on them must exist there: a missing one only shows as a TypeError or an empty
path once that page runs, some of them only with liquid glass on.
"""
import re
import unittest
from pathlib import Path

QML = Path(__file__).resolve().parents[1] / "subshells/python/qml"
ITEM_METHODS = {"mapToItem", "mapFromItem", "forceActiveFocus"}


class RyokuFilesKeepUpWithTheirCallers(unittest.TestCase):
    def pages(self) -> str:
        return "\n".join(page.read_text(encoding="utf-8") for page in sorted(QML.rglob("*.qml")))

    def test_calls_on_a_glass_backdrop_exist(self) -> None:
        blur = (QML / "reusables/display/WallpaperBlur.qml").read_text(encoding="utf-8")
        called = set(re.findall(r"\b(?:bgBlur|notifBlur|mainBgBlur|\w+\.backdrop)\.(\w+)\(", self.pages()))
        self.assertIn("pokeTrack", called)
        self.assertEqual(called - ITEM_METHODS - set(re.findall(r"function\s+(\w+)", blur)), set())

    def test_every_caching_folder_a_page_reads_exists(self) -> None:
        caching = (QML / "singletons/system/Caching.qml").read_text(encoding="utf-8")
        read = set(re.findall(r"\bCaching\.(\w+)", self.pages()))
        declared = set(re.findall(r"(?:property\s+[\w<>]+|function)\s+(\w+)", caching))
        self.assertEqual(read - declared, set())


if __name__ == "__main__":
    unittest.main()
