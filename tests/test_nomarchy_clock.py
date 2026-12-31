"""Nomarchy's clocks re-read the time when told to, and a system clock jump does not fill the battery history."""
from __future__ import annotations

import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

QML = Path(__file__).resolve().parents[1] / "subshells/nomarchy/qml"
RUNNER = shutil.which("qml6") or shutil.which("qml", path="/usr/lib/qt6/bin")
NODE = shutil.which("node")

# A minute clock holding yesterday's reading, as after a suspend or a timezone change.
CLOCK = """import QtQuick
import "."
Item {
  WallClock { id: clock }
  Timer {
    interval: 20; running: true
    onTriggered: {
      clock.date = new Date(0)
      ClockSync.resync()
      console.log(clock.date.getTime() > 0 ? "DONE" : "FAIL the clock kept its old reading")
      Qt.quit()
    }
  }
}
"""

BATTERY = """
const assert = require("assert")
const M = require(process.argv[1])
const hour = 500000 * 3600
const old = { [hour - 3600]: { screen: 60, plugged: 0, used: 1, level: 80 } }
const held = { at: hour + 100, boot: 1000, plugged: true, screenOn: true, level: 80 }
const later = (at, boot) => ({ at, boot, plugged: true, screenOn: true, level: 80 })
const run = (now, was = held) => M.recordUsage(old, was, now, 90, was, false)
const credited = history => Object.values(history).reduce((sum, h) => sum + h.screen, 0)

// An ordinary half minute keeps the history and adds what passed.
assert.strictEqual(credited(run(later(hour + 130, 1030)).history), 90)

// The clock jumps a day forward, then an hour back, while 30 real seconds pass.
for (const step of [86400, -3600]) {
  const jumped = run(later(hour + 130 + step, 1030))
  assert.strictEqual(credited(jumped.history), 30, "a jump of " + step)
  assert.strictEqual(jumped.persist, true, "a jump is saved at once")
}

// Without /proc/uptime the wall clock is all there is.
assert.strictEqual(M.parseUptime(""), -1)
assert.strictEqual(M.parseUptime("1030.52 4000.1\\n"), 1030)
assert.strictEqual(credited(run(later(hour + 130, -1), { ...held, boot: -1 }).history), 90)
"""


class ClockTest(unittest.TestCase):
    @unittest.skipUnless(RUNNER, "needs the Qt qml runner")
    def test_resync_reaches_a_live_clock(self):
        with tempfile.TemporaryDirectory() as tmp:
            for name in ("ClockSync.qml", "WallClock.qml"):
                # The item imports QtQuick 6.11; the runner here may be older.
                text = (QML / "nomarchy/Commons" / name).read_text().replace("import QtQuick 6.11", "import QtQuick")
                (Path(tmp) / name).write_text(text)
            (Path(tmp) / "qmldir").write_text("singleton ClockSync 1.0 ClockSync.qml\nWallClock 1.0 WallClock.qml\n")
            (Path(tmp) / "harness.qml").write_text(CLOCK)
            run = subprocess.run([RUNNER, str(Path(tmp) / "harness.qml")], capture_output=True, text=True, timeout=60,
                                 env={**os.environ, "QT_QPA_PLATFORM": "offscreen", "QT_FORCE_STDERR_LOGGING": "1"})
        self.assertIn("DONE", run.stderr, run.stderr)
        for call in ("plugins/panels/clock/BarWidget.qml", "Host.qml"):
            self.assertIn("ClockSync.resync()", (QML / call).read_text(), call)

    @unittest.skipUnless(NODE, "needs node")
    def test_a_clock_jump_credits_only_the_real_time(self):
        model = QML / "plugins/services/battery/BatteryModel.js"
        run = subprocess.run([NODE, "-e", BATTERY, str(model)], capture_output=True, text=True, timeout=60)
        self.assertEqual(run.returncode, 0, run.stderr)


if __name__ == "__main__":
    unittest.main()
