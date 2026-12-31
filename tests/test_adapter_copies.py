"""The upstream bot copies `adapters/` over the item at every merge, so an edit made only in the shipped file
is lost without a word (HakuSpace's theme singleton, and four of end-4-pc's services)."""
from pathlib import Path
import unittest

SUBSHELLS = Path(__file__).resolve().parents[1] / "subshells"


class AdapterCopies(unittest.TestCase):
    def test_every_shipped_file_is_its_adapter(self):
        for copy in sorted(SUBSHELLS.glob("*/adapters/**/*")):
            if not copy.is_file():
                continue
            item = SUBSHELLS / copy.relative_to(SUBSHELLS).parts[0]
            shipped = item / copy.relative_to(item / "adapters")
            with self.subTest(file=shipped.relative_to(SUBSHELLS).as_posix()):
                self.assertTrue(shipped.is_file() and shipped.read_bytes() == copy.read_bytes(),
                                "differs from its adapter: put the change in both")
