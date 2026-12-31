"""EasyEffects is python's only while python is in use: what python started ends, what was there stays.

Runs media/equalizer.sh in a throwaway home with a stand-in easyeffects; nothing real is started or stopped.
"""
import json
import os
from pathlib import Path
import shutil
import signal
import subprocess
import tempfile
import time
import unittest

SCRIPT = Path(__file__).resolve().parents[1] / "qml/media/equalizer.sh"

# Named easyeffects, so /proc/PID/comm reads like the real one. -w runs as the instance, -l and -a are its clients.
EASYEFFECTS = """#!/bin/bash
case $1 in
  -a) cat "$STUB/preset" 2>/dev/null; echo ;;  # the real one ends with a blank line
  -l) echo "$2" > "$STUB/preset" ;;
  *)  echo $$ >> "$STUB/pids"; [ "$2" != -l ] || echo "$3" > "$STUB/preset"
      while :; do sleep 0.2; done ;;
esac
"""
PGREP = """#!/bin/bash
for p in $(cat "$STUB/pids" 2>/dev/null); do [ "$(cat /proc/$p/comm 2>/dev/null)" = easyeffects ] && exit 0; done
exit 1
"""
HOST = """#!/bin/bash
[ -e "$STUB/has-service" ] || exit 1
case "$3" in
  start) setsid -f easyeffects -w >/dev/null 2>&1 ;;
  stop) echo stopped > "$STUB/service-stopped"; kill $(cat "$STUB/pids") 2>/dev/null ;;
esac
"""


def until(check, seconds=8):
    end = time.monotonic() + seconds
    while time.monotonic() < end:
        if check():
            return True
        time.sleep(0.1)
    return False


class EqualizerRelease(unittest.TestCase):
    def setUp(self):
        self.tmp = Path(tempfile.mkdtemp())
        self.stub = self.tmp / "stub"
        bin_dir = self.tmp / "bin"
        for path in (self.stub, bin_dir, self.tmp / "run"):
            path.mkdir()
        for name, body in (("easyeffects", EASYEFFECTS), ("pgrep", PGREP), ("ryoku-host", HOST),
                           ("inotifywait", "#!/bin/bash\nsleep 0.2\nexit 2\n")):
            (bin_dir / name).write_text(body)
            (bin_dir / name).chmod(0o755)
        self.env = {
            "PATH": f"{bin_dir}:{os.environ['PATH']}", "HOME": str(self.tmp), "STUB": str(self.stub),
            "XDG_RUNTIME_DIR": str(self.tmp / "run"), "XDG_STATE_HOME": str(self.tmp / "state"),
            "XDG_CACHE_HOME": str(self.tmp / "cache"), "XDG_DATA_HOME": str(self.tmp / "data"),
            "XDG_CONFIG_HOME": str(self.tmp / "config"),
        }
        self.index = self.tmp / "state/ryoku/store/shells.json"
        self.index.parent.mkdir(parents=True)
        self.in_use(True)

    def tearDown(self):
        self.in_use(False)
        until(lambda: not list(self.tmp.glob("run/*/music/eq_owned")))
        # only our own stand-ins, each checked to still run from this test's folder
        for pid in self.pids():
            try:
                if str(self.tmp).encode() in Path(f"/proc/{pid}/cmdline").read_bytes():
                    os.kill(pid, signal.SIGKILL)
            except OSError:
                pass
        time.sleep(0.3)
        shutil.rmtree(self.tmp, ignore_errors=True)

    def in_use(self, value, listed=True):
        items = [{"id": "orpheus", "inUse": not value}] + ([{"id": "python", "inUse": value}] if listed else [])
        new = self.index.with_suffix(".new")
        new.write_text(json.dumps({"schema": 1, "items": items}))
        new.replace(self.index)

    def eq(self, *args):
        subprocess.run([str(SCRIPT), *args], env=self.env, check=True, timeout=30,
                       stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

    def pids(self):
        try:
            return [int(line) for line in (self.stub / "pids").read_text().split()]
        except OSError:
            return []

    def running(self):
        def comm(pid):
            try:
                stat = Path(f"/proc/{pid}/stat").read_text()
            except OSError:
                return ""
            return "" if stat.rsplit(")", 1)[1].split()[0] == "Z" else stat[stat.find("(") + 1:stat.rfind(")")]
        return [pid for pid in self.pids() if comm(pid) == "easyeffects"]

    def preset(self):
        return (self.stub / "preset").read_text().strip()

    def state(self):
        return json.loads(next(self.tmp.glob("run/*/music/eq_state.json")).read_text())

    def test_what_python_started_ends_and_comes_back(self):
        self.eq("preset", "Bass")
        self.assertTrue(until(lambda: len(self.running()) == 1))
        self.eq("resume")  # a shell reload: the same one keeps running
        time.sleep(0.6)
        first = self.running()
        self.assertEqual(len(first), 1)

        self.in_use(False)
        self.assertTrue(until(lambda: not self.running()), "EasyEffects stayed after python was switched away")
        self.assertEqual(self.state()["preset"], "Bass")

        (self.stub / "preset").unlink()
        self.in_use(True)
        self.eq("resume")
        self.assertTrue(until(lambda: len(self.running()) == 1), "the equalizer did not come back")
        self.assertTrue(until(lambda: self.preset() == "live_eq"))

    def test_removing_python_ends_it(self):
        self.eq("preset", "Rock")
        self.assertTrue(until(lambda: len(self.running()) == 1))
        self.in_use(False, listed=False)
        self.assertTrue(until(lambda: not self.running()), "EasyEffects stayed after python was removed")

    def selected(self, **parts):
        config = self.tmp / "config/ryoku"
        config.mkdir(parents=True, exist_ok=True)
        (config / "shell.json").write_text(json.dumps(parts))

    def test_a_widget_alone_does_not_keep_it(self):
        self.selected(bar="python", theme="python")
        self.eq("preset", "Rock")
        self.assertTrue(until(lambda: len(self.running()) == 1))
        time.sleep(0.6)
        self.assertEqual(len(self.running()), 1, "a selected python bar did not keep it")
        # switched away, but a python widget placed by hand keeps the item in use
        self.selected(bar="orpheus", theme="python", themePalette="python-night")
        self.assertTrue(until(lambda: not self.running()), "EasyEffects stayed for a widget alone")

    def test_the_service_python_started_is_stopped(self):
        (self.stub / "has-service").touch()
        self.eq("preset", "Pop")
        self.assertTrue(until(lambda: len(self.running()) == 1))
        self.in_use(False)
        self.assertTrue(until(lambda: (self.stub / "service-stopped").exists() and not self.running()))

    def test_easyeffects_that_was_already_running_stays(self):
        own = subprocess.Popen(["easyeffects", "-w"], executable=str(self.tmp / "bin/easyeffects"), env=self.env)
        self.addCleanup(own.wait)
        self.addCleanup(own.kill)
        self.assertTrue(until(lambda: self.running() == [own.pid]))
        (self.stub / "preset").write_text("My Speakers\n")

        self.eq("preset", "Jazz")
        self.assertTrue(until(lambda: self.preset() == "live_eq"))
        self.in_use(False)
        self.assertTrue(until(lambda: self.preset() == "My Speakers"), "their preset did not come back")
        time.sleep(0.5)
        self.assertIsNone(own.poll(), "their EasyEffects was stopped")


if __name__ == "__main__":
    unittest.main()
