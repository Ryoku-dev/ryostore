"""What the plugin core installs, refuses and rewrites. Nothing is downloaded: unpack is stood in."""
import contextlib
import io
import json
from pathlib import Path
import sys
import tempfile
import unittest
from unittest import mock

SCRIPTS = Path(__file__).resolve().parents[1] / "qml" / "scripts"
sys.path.insert(0, str(SCRIPTS))
sys.dont_write_bytecode = True
import plugin_core  # noqa: E402

COMMIT = "a" * 40
MANIFEST = {"schema": 1, "api": 1, "id": "me.good", "name": "Good", "version": "1.0.0",
            "main": "Main.qml", "permissions": [], "contributes": {}}


class PluginCoreTest(unittest.TestCase):
    def setUp(self):
        scratch = tempfile.TemporaryDirectory()
        self.addCleanup(scratch.cleanup)
        self.home = Path(scratch.name)
        self.manifest = dict(MANIFEST)
        self.list = {"plugins": [{"id": "me.good", "name": "Good", "repo": "me/good", "commit": COMMIT, "version": "1.0.0"}],
                     "revoked": []}

    def unpack(self, repo, commit, into, scratch):
        Path(into).mkdir(parents=True)
        (Path(into) / plugin_core.MANIFEST).write_text(json.dumps(self.manifest))
        (Path(into) / "Main.qml").write_text("import QtQuick\nimport qs.sdk\nItem {}\n")

    def run_core(self, *words):
        flags = []
        for name in ("plugins-dir", "staging-dir", "data-dir", "cache-dir", "registry-cache"):
            flags += ["--" + name, str(self.home / name)]
        flags += ["--lock", str(self.home / "lock.json")]
        out, err = io.StringIO(), io.StringIO()
        with mock.patch.object(plugin_core, "download", lambda url: json.dumps(self.list).encode()), \
                mock.patch.object(plugin_core.parts, "unpack", self.unpack), \
                contextlib.redirect_stdout(out), contextlib.redirect_stderr(err):
            code = plugin_core.main(["plugins", *words, *flags])
        return code, json.loads(out.getvalue() or "null"), err.getvalue()

    def installed(self):
        return (self.home / "plugins-dir" / "me.good").is_dir()

    def test_installs_the_listed_commit_and_removes_it_again(self):
        code, answer, err = self.run_core("install", "me.good", "--commit", COMMIT)
        self.assertEqual((code, err), (0, ""))
        self.assertTrue(self.installed())
        self.assertEqual(json.loads((self.home / "lock.json").read_text())["plugins"]["me.good"]["commit"], COMMIT)
        self.assertEqual(self.run_core("remove", "me.good", "--purge")[0], 0)
        self.assertFalse(self.installed())
        self.assertEqual(json.loads((self.home / "lock.json").read_text())["plugins"], {})

    def test_refuses_what_is_not_on_the_list_or_not_the_listed_commit(self):
        for words in (["install", "me.other", "--commit", COMMIT], ["install", "me.good", "--commit", "b" * 40],
                      ["install", "../me.good", "--commit", COMMIT]):
            self.assertEqual(self.run_core(*words)[0], 1, words)
        self.assertFalse(self.installed())

    def test_refuses_a_revoked_plugin(self):
        self.list["revoked"] = [{"id": "me.good", "reason": "steals"}]
        code, _, err = self.run_core("install", "me.good", "--commit", COMMIT)
        self.assertEqual(code, 1)
        self.assertIn("steals", err)

    def test_refuses_a_manifest_that_reaches_outside_or_names_nothing(self):
        for bad in ({"main": "../Main.qml"}, {"main": "/etc/passwd"}, {"main": "Gone.qml"},
                    {"id": "me.else"}, {"version": "9.0.0"}, {"api": 2}):
            self.manifest = {**MANIFEST, **bad}
            self.assertEqual(self.run_core("install", "me.good", "--commit", COMMIT)[0], 1, bad)
            self.assertFalse(self.installed(), bad)

    def test_the_run_copy_points_qs_imports_at_this_shell(self):
        source = self.home / "source"
        source.mkdir()
        text = 'import qs.sdk\nimport qs as Shell\n  import qs.reusables\nimport Quickshell\nText { text: "import qs.sdk" }\n'
        (source / "Main.qml").write_text(text)
        self.assertEqual(plugin_core.main(["copy", str(source), str(self.home / "run" / "rev-0")]), 0)
        qml = SCRIPTS.parent.as_uri()
        self.assertEqual((self.home / "run" / "rev-0" / "Main.qml").read_text(),
                         f'import "{qml}/sdk"\nimport "{qml}" as Shell\n  import "{qml}/reusables"\n'
                         'import Quickshell\nText { text: "import qs.sdk" }\n')
        self.assertEqual((source / "Main.qml").read_text(), text)


if __name__ == "__main__":
    unittest.main()
