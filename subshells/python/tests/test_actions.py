"""Keep literal UI actions inside Python's public routing vocabulary."""
import json
from pathlib import Path
import re
import unittest

QML = Path(__file__).resolve().parents[1] / "qml"
TARGETS = {"", "guide", "settings", "network", "volume", "calendar", "music", "system", "notifications", "launcher", "clipboard", "applauncher", "agents"}


class ActionRouting(unittest.TestCase):
    def test_visual_controls_use_valid_in_process_commands(self):
        checked = 0
        for path in QML.rglob("*.qml"):
            # Upstream command names may be documented on their own comment lines.
            # Keep inline comments and all strings in scope, including URLs.
            source = "\n".join(line for line in path.read_text().splitlines()
                               if not line.lstrip().startswith("//"))
            self.assertNotIn("qs_manager.sh", source, str(path))
            for args in re.findall(r'Runtime\.command\(("(?:\\.|[^"\\])*"\s*,\s*"(?:\\.|[^"\\])*"\s*,\s*"(?:\\.|[^"\\])*")\)', source):
                values = json.loads("[" + args + "]")
                self.assertEqual(len(values), 3, str(path))
                self.assertIn(values[0], {"open", "toggle", "close"}, str(path))
                self.assertIn(values[1], TARGETS, str(path))
                checked += 1
            # Upstream's faces and panels route through ShellRouter, directly or through BarFaceBase.togglePanel.
            for target in re.findall(r'(?:ShellRouter\.(?:open|toggle|close)|togglePanel)\("((?:\\.|[^"\\])*)"', source):
                self.assertIn(target, TARGETS, str(path))
                checked += 1
        self.assertGreater(checked, 20)


if __name__ == "__main__":
    unittest.main()
