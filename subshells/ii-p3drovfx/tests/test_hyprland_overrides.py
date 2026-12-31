"""The settings this shell changes on Hyprland have to reach the compositor Ryoku runs."""

import re
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ITEM = Path(__file__).resolve().parents[1]
CONFIGURATOR = ITEM / "data/scripts/hyprland/hyprconfigurator.py"
SERVICE = (ITEM / "qml/services/HyprlandConfig.qml").read_text()


class Overrides(unittest.TestCase):
    def run_configurator(self, file, *args):
        # python3, never the script itself: its first line activates the maker's own venv
        subprocess.run([sys.executable, str(CONFIGURATOR), "--file", str(file), *args], check=True)

    def test_set_then_reset(self):
        with tempfile.TemporaryDirectory() as tmp:
            file = Path(tmp) / "o.lua"
            self.run_configurator(file, "--set", "decoration:screen_shader", "/a.glsl", "--set", "debug:damage_tracking", "1")
            self.assertIn("/a.glsl", file.read_text())
            self.run_configurator(file, "--reset", "decoration:screen_shader")
            self.assertNotIn("/a.glsl", file.read_text())
            self.assertIn("damage_tracking", file.read_text())

    def test_service_runs_it_with_python_and_applies_it(self):
        self.assertEqual(len(re.findall(r"\$\{root\.configuratorScriptPath\}", SERVICE)),
                         len(re.findall(r"python3 \$\{root\.configuratorScriptPath\}", SERVICE)))
        self.assertIn("Directories.shellConfig}/hypr-overrides.lua", SERVICE)
        self.assertIn("hyprctl eval", SERVICE)

    def test_nothing_ends_a_process_by_name(self):
        for name in ("qml/services/LocalSend.qml", "data/scripts/keyring/unlock.sh"):
            code = [line for line in (ITEM / name).read_text().splitlines() if not line.lstrip().startswith(("//", "#"))]
            self.assertFalse([line for line in code if re.search(r"\b(pkill|killall)\b", line)], name)


if __name__ == "__main__":
    unittest.main()
