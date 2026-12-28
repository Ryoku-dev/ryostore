"""Stopping a voice recording at the worst moment still ends it."""
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

SCRIPTS = Path(__file__).resolve().parents[1] / "qml/inir/scripts"
# The stop arrives in the one spot between subprocess taking its own lock and the `try` that lets go of it.
STOPPED = """
import os, signal, subprocess, sys
sys.dont_write_bytecode = True
sys.path.insert(0, sys.argv[1])
from shima import voice

class Lock:
    def __init__(self, real): self.real, self.sent = real, False
    def acquire(self, *args):
        got = self.real.acquire(*args)
        if got and not self.sent:
            self.sent = True
            signal.raise_signal(signal.SIGTERM)
        return got
    def release(self): self.real.release()
    def __enter__(self): self.acquire()
    def __exit__(self, *_): self.release()

class Popen(subprocess.Popen):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self._waitpid_lock = Lock(self._waitpid_lock)

voice.subprocess.Popen = Popen
sys.exit(voice.record_voice(["20"]))
"""


class StoppedRecording(unittest.TestCase):
    def test_a_stop_inside_subprocess_does_not_hang(self):
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            (root / "bin").mkdir()
            (root / "run").mkdir(mode=0o700)
            recorder = root / "bin/pw-record"
            recorder.write_text('#!/bin/sh\nfor f; do :; done; echo data > "$f"; echo $$ > "$HOME/pid"; exec sleep 30\n')
            recorder.chmod(0o755)
            child = subprocess.Popen([sys.executable, "-c", STOPPED, str(SCRIPTS)], start_new_session=True, env={
                "PATH": f"{root}/bin:/usr/bin:/bin", "HOME": folder, "XDG_RUNTIME_DIR": str(root / "run")})
            try:
                self.assertEqual(child.wait(timeout=10), 1)
            finally:
                child.kill()
                child.wait()
            self.assertFalse((root / "run/shima/voice/recording.wav").exists())
            if (root / "pid").exists():
                self.assertFalse(os.path.exists("/proc/" + (root / "pid").read_text().strip()), "the recorder still runs")


if __name__ == "__main__":
    unittest.main()
