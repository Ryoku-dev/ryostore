"""The password card names the agent of the prompt on screen, never the one before."""
import re
import runpy
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CARD = ROOT / "qml/components/polkit/nomarchy-polkit"


class PasswordCardTest(unittest.TestCase):
    def test_every_new_prompt_is_identified_again(self):
        # The card stays up between two requests, so the second kept the first one's agent.
        card = (CARD / "Main.qml").read_text()
        self.assertRegex(card, r"function identify\(\) \{\s*root\.agent = null;")
        for change in ("onLabelProgramChanged: root.identify()", "function onAskedChanged() { root.identify()"):
            self.assertIn(change, card)

    def test_the_marks_are_looked_for_where_they_are(self):
        assets = runpy.run_path(str(CARD / "requester.py"))["ASSETS_DIR"]
        self.assertTrue(list(assets.glob("*-light.svg")), assets)


if __name__ == "__main__":
    unittest.main()
