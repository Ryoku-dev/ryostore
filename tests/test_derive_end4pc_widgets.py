from __future__ import annotations

from pathlib import Path
import sys
import tempfile
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from ryostore_tools.upstream.extractors import end4pc_widgets
from ryostore_tools.upstream.extractors.model import DeriveError

LOADER = '''Item {
    Repeater {
        model: [
            { key: "clock", alwaysOnLock: true },
            { key: "notes" },
            { key: "ghost" },
        ]
        delegate: FadeLoader {
            sourceComponent: {
                switch (key) {
                    case "clock": return clockComp
                    case "notes": return notesComp
                }
            }
        }
    }
    Component {
        id: clockComp
        ClockWidget { screenWidth: 1 }
    }
    Component {
        id: notesComp
        NotesWidget { screenWidth: 1 }
    }
}
'''


class Source:
    def __init__(self, path: Path):
        self.path = path

    def file(self, origin, local=None):
        return self.path


class End4pcWidgetsTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.root = Path(self.temp.name) / "modules/ii/background"
        for face in ("clock/ClockWidget.qml", "notes/NotesWidget.qml", "media/MediaWidget.qml", "AbstractBackgroundWidget.qml"):
            (self.root / "widgets" / face).parent.mkdir(parents=True, exist_ok=True)
            (self.root / "widgets" / face).write_text("Item {}\n")
        self.loader = self.root / "WidgetsLoader.qml"

    def tearDown(self):
        self.temp.cleanup()

    def run_extract(self, text: str):
        self.loader.write_text(text)
        return end4pc_widgets.extract(Source(self.loader), {"from": "modules/ii/background/WidgetsLoader.qml"})

    def test_reads_model_and_faces(self):
        result = self.run_extract(LOADER)
        self.assertEqual([w.id for w in result.widgets], ["clock", "notes"])
        clock = result.widgets[0]
        self.assertEqual(clock.label, "Clock")
        self.assertEqual(clock.extra, {"face": "modules/ii/background/widgets/clock/ClockWidget.qml"})
        self.assertTrue(any("ghost" in w for w in result.warnings))
        self.assertTrue(any("MediaWidget" in w for w in result.warnings))
        self.assertFalse(any("AbstractBackgroundWidget" in w for w in result.warnings))

    def test_rejects_unknown_record_keys(self):
        with self.assertRaises(DeriveError):
            self.run_extract(LOADER.replace('{ key: "notes" }', '{ key: "notes", size: 2 }'))

    def test_needs_one_model(self):
        with self.assertRaises(DeriveError):
            self.run_extract("Item {}\n")


if __name__ == "__main__":
    unittest.main()
