from __future__ import annotations

import json
import os
from pathlib import Path
import tempfile
import textwrap
import unittest
from unittest.mock import patch

from test_submissions import HEAD


WORKFLOW = Path(__file__).resolve().parent.parent / ".github/workflows/submissions.yml"


class BootstrapTests(unittest.TestCase):
    def bootstrap(self, event):
        source = WORKFLOW.read_text()
        script = textwrap.dedent(source.split("python3 - <<'PY'\n", 1)[1].split("\n          PY", 1)[0])
        calls = []

        class Response:
            def __enter__(self):
                return self

            def __exit__(self, *args):
                pass

            def read(self):
                return json.dumps({"head": {"sha": HEAD}}).encode()

        def urlopen(request, timeout):
            calls.append((request.method, request.full_url, json.loads(request.data) if request.data else None))
            return Response()

        with tempfile.TemporaryDirectory() as directory:
            payload = Path(directory) / "event.json"
            payload.write_text(json.dumps(event))
            with patch.dict(os.environ, {"GITHUB_EVENT_PATH": str(payload), "GITHUB_REPOSITORY": "example/store", "GH_TOKEN": "test-token", "GITHUB_RUN_ID": "123"}), patch("urllib.request.urlopen", urlopen):
                exec(compile(script, str(WORKFLOW), "exec"), {})
        return calls

    def test_pr_status_is_pending_before_checkout_and_setup(self):
        calls = self.bootstrap({"pull_request": {"head": {"sha": HEAD}}})
        self.assertEqual(calls, [("POST", f"https://api.github.com/repos/example/store/statuses/{HEAD}", {
            "context": "Ryostore submission standards", "state": "pending",
            "description": "Checking contribution evidence and origin",
            "target_url": "https://github.com/example/store/actions/runs/123",
        })])
        source = WORKFLOW.read_text()
        self.assertLess(source.index("Mark the head pending"), source.index("uses: actions/checkout"))

    def test_dispatch_resolves_the_pr_head_before_marking_pending(self):
        calls = self.bootstrap({"inputs": {"number": "12"}})
        self.assertEqual(calls[0], ("GET", "https://api.github.com/repos/example/store/pulls/12", None))
        self.assertEqual(calls[1][2]["state"], "pending")

    def test_invalid_dispatch_number_or_head_is_rejected(self):
        for event in ({"inputs": {"number": "0"}}, {"inputs": {"number": "1/../12"}}, {"pull_request": {"head": {"sha": "not-a-commit"}}}):
            with self.subTest(event=event), self.assertRaises(ValueError):
                self.bootstrap(event)


if __name__ == "__main__":
    unittest.main()
