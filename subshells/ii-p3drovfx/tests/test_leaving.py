"""Leaving ii reloads Hyprland a moment later, unless ii is back by then."""
import os
import subprocess
import tempfile
import time
import unittest
from pathlib import Path

BIN = Path(__file__).resolve().parents[1] / "bin"


class Leaving(unittest.TestCase):
    def reloads(self, steps, hyprland="sig"):
        with tempfile.TemporaryDirectory() as tmp:
            home = Path(tmp)
            (home / "hyprctl").write_text(f'#!/bin/sh\necho "$@" >>"{home}/said"\n')
            (home / "sleep").write_text("#!/bin/sh\nexec /bin/sleep 0.5\n")  # the four seconds, shortened
            for fake in ("hyprctl", "sleep"):
                (home / fake).chmod(0o755)
            env = {"PATH": f"{home}:{os.environ['PATH']}", "XDG_RUNTIME_DIR": tmp}
            if hyprland:
                env["HYPRLAND_INSTANCE_SIGNATURE"] = hyprland
            for step in steps:
                subprocess.run([str(BIN / step)], env=env, check=True)
            time.sleep(1.5)
            said = home / "said"
            return said.read_text().splitlines() if said.exists() else []

    def test_leaving_reloads_once(self):
        self.assertEqual(self.reloads(["deactivate"]), ["reload"])

    def test_back_in_time_or_updated_keeps_what_ii_set(self):
        self.assertEqual(self.reloads(["deactivate", "activate"]), [])

    def test_left_again_reloads_once(self):
        self.assertEqual(self.reloads(["deactivate", "activate", "deactivate"]), ["reload"])

    def test_nothing_on_another_compositor(self):
        self.assertEqual(self.reloads(["deactivate"], hyprland=None), [])


if __name__ == "__main__":
    unittest.main()
