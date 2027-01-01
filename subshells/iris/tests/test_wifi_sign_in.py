"""Network.qml runs the sign-in script; a port that leaves it out cannot join a protected network."""

import os
import subprocess
import unittest
from pathlib import Path

INIR = Path(__file__).resolve().parents[1] / "qml/inir"
SCRIPT = INIR / "scripts/lib/wifi-sign-in.sh"


class WifiSignIn(unittest.TestCase):
    def test_the_script_network_runs_is_shipped_and_executable(self) -> None:
        self.assertIn('Directories.scriptsPath + "/lib/wifi-sign-in.sh"', (INIR / "services/Network.qml").read_text())
        self.assertTrue(SCRIPT.is_file() and os.access(SCRIPT, os.X_OK))

    def test_the_password_goes_to_nmcli_on_stdin_only(self) -> None:
        # A PATH with a stand-in nmcli and the plain tools only: no system journal, as on Void.
        import shutil
        import tempfile
        with tempfile.TemporaryDirectory() as tmp:
            for tool in ("cat", "sed", "tail", "sleep"):
                Path(tmp, tool).symlink_to(shutil.which(tool))
            log = Path(tmp, "log")
            fake = Path(tmp, "nmcli")
            fake.write_text(f'#!/bin/sh\necho "argv: $*" >>"{log}"\n'
                            f'case "$*" in *passwd-file*) sed "s/^/stdin: /" >>"{log}";; '
                            '*"connection add"*) echo "Connection \'n\' (00000000-0000-0000-0000-000000000000) added.";; esac\n')
            fake.chmod(0o755)
            run = subprocess.run([str(SCRIPT), "Cafe", "", "wifi-sec.key-mgmt", "wpa-psk"],
                                 input="802-11-wireless-security.psk:hunter2secret", text=True, timeout=30,
                                 env={"PATH": tmp}, capture_output=True)
            said = log.read_text()
        self.assertEqual(run.returncode, 0, run.stderr)
        self.assertIn("stdin: 802-11-wireless-security.psk:hunter2secret", said)
        self.assertEqual([line for line in said.splitlines() if "hunter2secret" in line and line.startswith("argv:")], [])


if __name__ == "__main__":
    unittest.main()
