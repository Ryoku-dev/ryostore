import hashlib
import json
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class PrePushLedgerTests(unittest.TestCase):
    def test_a_push_with_a_stale_shortcut_ledger_is_refused(self):
        with tempfile.TemporaryDirectory() as directory:
            repo, hooks = Path(directory, "repo"), Path(directory, "hooks")
            item = repo / "subshells/one"
            (item / "data").mkdir(parents=True)
            (hooks / "scanner").mkdir(parents=True)
            (hooks / "scanner/security-screen.py").write_text("")
            shutil.copy(ROOT / ".githooks/pre-push", hooks / "pre-push")

            def git(*args):
                return subprocess.run(["git", "-C", repo, "-c", "user.name=t", "-c", "user.email=t@t", "-c", "core.hooksPath=/dev/null", *args],
                                      check=True, capture_output=True, text=True).stdout.strip()

            def push():
                git("add", "-A")
                git("commit", "-qm", "x", "--allow-empty")
                tip = git("rev-parse", "HEAD")
                return subprocess.run(["bash", hooks / "pre-push"], cwd=repo, capture_output=True, text=True,
                                      input=f"refs/heads/x {tip} refs/heads/x {'0' * 40}\n")

            git("init", "-q")
            (item / "a b.qml").write_text("Item {}\n")
            digest = hashlib.sha256(b"Item {}\n").hexdigest()
            (item / "data/keybindings.json").write_text(json.dumps({"sources": [
                {"path": "a b.qml", "sha256": digest}, {"path": "gone.qml", "sha256": digest}]}))
            self.assertEqual(push().returncode, 0)
            (item / "a b.qml").write_text("Item { width: 1 }\n")
            refused = push()
            self.assertEqual(refused.returncode, 1)
            self.assertIn("stale shortcut ledger entry: subshells/one/a b.qml", refused.stderr)


if __name__ == "__main__":
    unittest.main()
