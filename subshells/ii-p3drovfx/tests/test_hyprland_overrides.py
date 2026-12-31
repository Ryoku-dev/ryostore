"""The settings this shell changes on Hyprland have to reach the compositor Ryoku runs."""

import json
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

    def test_a_value_is_never_code(self):
        value = 'a"}}) os.execute("x") --$(touch pwned)`id`'
        with tempfile.TemporaryDirectory() as tmp:
            file = Path(tmp) / "o.lua"
            self.run_configurator(file, "--set", "decoration:screen_shader", value)
            self.assertIn(json.dumps(value), file.read_text())
            with self.assertRaises(subprocess.CalledProcessError):
                self.run_configurator(file, "--set", "a=os.execute('x')", "1")

    def test_service_runs_it_with_python_quoted_and_applies_it(self):
        self.assertIn("python3 ${root._shellQuote(root.configuratorScriptPath)}", SERVICE)
        self.assertEqual(SERVICE.count("root.configuratorScriptPath"), 1)
        self.assertIsNone(re.search(r'--(set|reset) "', SERVICE))
        self.assertIn("Directories.shellConfig}/hypr-overrides.lua", SERVICE)
        self.assertIn("hyprctl eval", SERVICE)

    def test_a_mode_s_options_outlast_the_shell_s_own(self):
        # tried in a hidden session: rounding went 0 and back to 21 half a second later
        rules = (ITEM / "qml/modules/common/Appearance.qml").read_text().split("function applyHyprlandRules()")[1]
        rules = rules.split("\n    function ")[0]
        self.assertLess(rules.index("gaps_out"), rules.index("HyprlandConfig.overridesGoLast()"))

    def test_unlock_takes_over_the_daemon(self):
        # tried on a real keyring: a plain --unlock exits 0 and leaves it locked
        self.assertIn("gnome-keyring-daemon --replace --daemonize --unlock", (ITEM / "data/scripts/keyring/unlock.sh").read_text())

    def test_unlock_leaves_another_secrets_service_alone(self):
        with tempfile.TemporaryDirectory() as tmp:
            ran = Path(tmp) / "ran"
            (Path(tmp) / "busctl").write_text('#!/bin/sh\n[ "$2" = status ] && echo "Comm=$OWNER"\nexit 0\n')
            (Path(tmp) / "gnome-keyring-daemon").write_text(f'#!/bin/sh\ntouch {ran}\n')
            for fake in Path(tmp).iterdir():
                fake.chmod(0o755)
            for owner, runs in (("keepassxc", False), ("kwalletd6", False), ("", False), ("gnome-keyring-d", True)):
                env = {"PATH": f"{tmp}:/usr/bin:/bin", "OWNER": owner, "UNLOCK_PASSWORD": "made-up"}
                subprocess.run(["bash", str(ITEM / "data/scripts/keyring/unlock.sh")], env=env, check=True, capture_output=True)
                self.assertEqual(ran.exists(), runs, owner)

    def test_nothing_ends_a_process_by_name(self):
        for name in ("qml/services/LocalSend.qml", "data/scripts/keyring/unlock.sh"):
            code = [line for line in (ITEM / name).read_text().splitlines() if not line.lstrip().startswith(("//", "#"))]
            self.assertFalse([line for line in code if re.search(r"\b(pkill|killall)\b", line)], name)


if __name__ == "__main__":
    unittest.main()
