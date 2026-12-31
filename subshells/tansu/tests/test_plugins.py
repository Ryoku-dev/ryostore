"""Tansu's plugin scripts: only the maker's list installs, and off and Remove all really do it."""
import importlib.util
import io
import json
import os
import subprocess
import sys
import tempfile
import unittest
from contextlib import redirect_stdout
from pathlib import Path

STATE = Path(__file__).resolve().parents[1] / "qml/scripts/state"


class TansuPlugins(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.base = Path(tmp.name)
        old = {k: os.environ.get(k) for k in ("XDG_DATA_HOME", "XDG_STATE_HOME")}
        os.environ.update(XDG_DATA_HOME=str(self.base / "data"), XDG_STATE_HOME=str(self.base / "state"))
        self.addCleanup(lambda: [os.environ.pop(k) if v is None else os.environ.__setitem__(k, v) for k, v in old.items()])
        path, bytecode = list(sys.path), sys.dont_write_bytecode
        self.addCleanup(lambda: (sys.path.__setitem__(slice(None), path), setattr(sys, "dont_write_bytecode", bytecode)))
        sys.path.insert(0, str(STATE))
        for name in ("plugin_paths", "community_parts"):
            sys.modules.pop(name, None)
            self.addCleanup(sys.modules.pop, name, None)
        self.repos_py = self.load("plugin-repos")
        self.state_py = self.load("plugin-state")
        self.paths = sys.modules["plugin_paths"]
        self.paths.cp.REMOTE = f"file://{self.base}/remotes/{{}}"
        self.paths.cp.PROTOCOLS = "file"

    def load(self, name):
        spec = importlib.util.spec_from_file_location(name.replace("-", "_"), STATE / f"{name}.py")
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        return module

    def repo(self, key, files):
        path = self.base / "remotes" / key
        path.mkdir(parents=True)
        for name, text in files.items():
            (path / name).write_text(text)
        for args in (["init", "-q"], ["config", "uploadpack.allowAnySHA1InWant", "true"], ["add", "-A"],
                     ["-c", "user.name=t", "-c", "user.email=t@t", "commit", "-qm", "x"]):
            subprocess.run(["git", "-C", str(path), *args], check=True, capture_output=True)

    def out(self, module, *args):
        buffer = io.StringIO()
        with redirect_stdout(buffer):
            module.main(*args)
        return buffer.getvalue()

    def test_install_link_off_and_remove_all(self):
        manifest = json.dumps({"id": "clock", "name": "Clock"})
        self.repo("ann/clock", {"plugin.json": manifest, "Widget.qml": "Item {}\n"})
        self.repo("bob/other", {"plugin.json": manifest})
        self.repo("ann/empty", {"README.md": "nothing"})
        self.paths.listcache.parent.mkdir(parents=True)
        self.paths.listcache.write_text(json.dumps([{"repo": "ann/clock"}, {"repo": "ann/empty"}]))

        with self.assertRaises(self.paths.cp.Refused):
            self.out(self.repos_py, "install", "--", "ann/clock")  # not agreed yet
        self.out(self.repos_py, "agree")
        self.assertIn("not on the maker's list", self.out(self.repos_py, "install", "--", "bob/other"))
        self.assertIn("only plugins on the maker's list", self.out(self.repos_py, "look", "bob/other"))
        self.assertIn("status=noplugin", self.out(self.repos_py, "install", "--", "ann/empty"))
        self.assertIn("status=ok", self.out(self.repos_py, "install", "--", "ann/clock"))
        self.assertIn("status=ok", self.out(self.repos_py, "link", "ann/clock", "", "clock"))
        self.assertIn("\x1eclock\x1fWidget.qml", self.out(self.state_py, "scan"))

        self.out(self.repos_py, "switch", "off")
        self.assertEqual(self.out(self.state_py, "scan"), "")
        self.out(self.repos_py, "switch", "on")
        self.assertIn("clock", self.out(self.state_py, "scan"))

        self.out(self.state_py, "save", "clock", "{}")
        self.out(self.repos_py, "purge")
        self.assertFalse(self.paths.home.exists())
        self.assertFalse(self.paths.state.exists())


if __name__ == "__main__":
    unittest.main()
