"""The audio panels count themselves open, so the port list is read only while one is."""
from __future__ import annotations

import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
import unittest

QML = Path(__file__).resolve().parents[1] / "subshells/nomarchy/qml"
RUNNER = shutil.which("qml6") or shutil.which("qml", path="/usr/lib/qt6/bin")

HARNESS = """import QtQuick
Item {
  id: audio
  %(counter)s
  Component { id: panel; Item { id: root; property bool opened: false
%(holder)s
  } }
  property var first
  property var second
  function check(want, step) { if (audio.panelOpen !== want) console.log("FAIL " + step) }
  // Stepped by a timer: Qt.exit is ignored before the event loop, and destroy() waits for it.
  Timer {
    property int step: 0
    interval: 20; running: true; repeat: true
    onTriggered: {
      step++
      if (step === 1) {
        first = panel.createObject(audio); second = panel.createObject(audio)
        first.opened = true; second.opened = true; first.opened = false
        check(true, "closing one of two panels stops the reading")
        second.destroy()
      } else {
        check(false, "a destroyed panel keeps it running")
        console.log("DONE")
        Qt.quit()
      }
    }
  }
}
"""


class AudioPortsTest(unittest.TestCase):
    @unittest.skipUnless(RUNNER, "needs the Qt qml runner")
    def test_reading_follows_open_panels(self):
        singleton = (QML / "nomarchy/Commons/PulseAudio.qml").read_text()
        counter = "\n  ".join(re.findall(r"^  (?:readonly )?property (?:int|bool) panel.*$", singleton, re.M))
        source = (QML / "plugins/panels/audio/Panel.qml").read_text()
        holder = re.search(r"^  QtObject \{\n    property bool held:.*?^  \}$", source, re.M | re.S)
        self.assertIsNotNone(holder, "Panel.qml no longer counts itself open")
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "harness.qml"
            path.write_text(HARNESS % {"counter": counter.replace("  property", "property"),
                                       "holder": holder.group(0).replace("PulseAudio.", "audio.")})
            run = subprocess.run([RUNNER, str(path)], capture_output=True, text=True, timeout=60,
                                 env={**os.environ, "QT_QPA_PLATFORM": "offscreen", "QT_FORCE_STDERR_LOGGING": "1"})
        out = run.stdout + run.stderr
        self.assertIn("DONE", out)
        self.assertNotIn("FAIL", out)


if __name__ == "__main__":
    unittest.main()
