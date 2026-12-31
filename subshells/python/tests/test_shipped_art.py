import unittest
from pathlib import Path

ASSETS = Path(__file__).resolve().parents[1] / "qml/assets"


class ShippedArtTests(unittest.TestCase):
    def test_no_copy_of_somebody_elses_character(self):
        self.assertEqual([], sorted(p.name for p in ASSETS.rglob("push*.gif")))


if __name__ == "__main__":
    unittest.main()
