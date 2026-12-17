from __future__ import annotations

import importlib.util
import io
from contextlib import redirect_stdout
from pathlib import Path
import subprocess
import tempfile
import unittest

from test_submissions import BODY


SPEC = importlib.util.spec_from_file_location("submission_command", Path(__file__).resolve().parent.parent / "tools/submissions.py")
command = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(command)


class LocalCommandTests(unittest.TestCase):
    def test_local_check_uses_committed_changes_and_actual_head(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)

            def git(*args):
                return subprocess.run(["git", "-C", directory, *args], capture_output=True, text=True, check=True).stdout.strip()

            git("init", "-b", "main")
            git("config", "user.name", "Test")
            git("config", "user.email", "test@example.com")
            item = root / "subshells/clock"
            item.mkdir(parents=True)
            (item / "item.toml").write_text('id = "clock"\nversion = "1.0.0"\n')
            git("add", ".")
            git("commit", "-m", "fixture")
            base = git("rev-parse", "HEAD")
            (item / "item.toml").write_text('id = "clock"\n')
            git("add", ".")
            git("commit", "-m", "item")
            head = git("rev-parse", "HEAD")
            body = root / "pr.md"
            body.write_text(BODY.replace("Ryoku: v2.0.0", f"Commit: {head}\nRyoku: v2.0.0"))
            original_root = command.ROOT
            command.ROOT = root
            try:
                with redirect_stdout(io.StringIO()):
                    self.assertEqual(command.main(["check", "--body", str(body), "--base", base, "--author", "contributor"]), 0)
                    body.write_text(BODY)
                    self.assertEqual(command.main(["check", "--body", str(body), "--base", base, "--author", "contributor"]), 1)
            finally:
                command.ROOT = original_root


if __name__ == "__main__":
    unittest.main()
