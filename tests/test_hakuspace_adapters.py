"""HakuSpace's adapters are what the next upstream merge copies over qml/.

An edit made only in the copy, such as the HakuThemes line in the service
qmldir, is lost at that merge.
"""
from pathlib import Path
import unittest

ITEM = Path(__file__).resolve().parents[1] / "subshells" / "hakuspace"


class HakuSpaceAdapters(unittest.TestCase):
    def test_singletons_are_listed(self):
        for qmldir in ITEM.glob("qml/**/qmldir"):
            listed = {line.split()[-1] for line in qmldir.read_text().splitlines() if line.startswith("singleton ")}
            for path in qmldir.parent.glob("*.qml"):
                if path.read_text().startswith("pragma Singleton"):
                    self.assertIn(path.name, listed, qmldir)

    def test_shipped_qmldir_is_the_adapter(self):
        adapter = ITEM / "adapters/qml/hakuspace/services/qmldir"
        self.assertEqual(adapter.read_text(), (ITEM / "qml/hakuspace/services/qmldir").read_text())


if __name__ == "__main__":
    unittest.main()
