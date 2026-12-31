"""The Ryoku extension adapters: nothing is fetched or removed without the list, the yes and the right folder."""
import json
import os
import sys
import tempfile
import unittest
from pathlib import Path
from unittest import mock

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "data/scripts"))
import community_parts as parts  # noqa: E402
import extensions  # noqa: E402
import widget_extensions  # noqa: E402

MANIFESTS = {"extension.json": {"api": 1, "name": "Demo", "service": "Main.qml"},
             "widget.json": {"name": "Demo", "component": "Main.qml"}}


def fake_unpack(repo, commit, into, scratch):
    for name, value in MANIFESTS.items():
        (into / name).write_text(json.dumps(value))
    (into / "Main.qml").write_text("import QtQuick\nItem {}\n")


class Adapters(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.cache = os.path.join(self.tmp.name, "list.json")
        Path(self.cache).write_text(json.dumps({"extensions": [{"repo": "someone/demo", "id": "demo"}]}))
        for patch in (mock.patch.dict(os.environ, {"XDG_DATA_HOME": self.tmp.name}),
                      mock.patch.object(parts, "resolve", return_value="a" * 40),
                      mock.patch.object(parts, "unpack", side_effect=fake_unpack)):
            patch.start()
            self.addCleanup(patch.stop)

    def test_install_needs_the_yes_and_the_list(self):
        for module, source in ((extensions, "someone/demo"), (widget_extensions, "https://github.com/someone/demo.git")):
            with self.assertRaises(extensions.ExtensionError):
                module.install(source, self.cache, "no")
            with self.assertRaises(extensions.ExtensionError):
                module.install("someone/other", self.cache, "agreed")
        parts.unpack.assert_not_called()

    def test_extension_installs_at_a_commit_and_goes(self):
        entry = extensions.install("someone/demo", self.cache, "agreed")
        self.assertEqual(entry["commit"], "a" * 40)
        extensions.remove(entry["path"], False)
        self.assertFalse(os.path.exists(entry["path"]))

    def test_widget_installs_and_goes(self):
        out = widget_extensions.install("https://github.com/someone/demo.git", self.cache, "agreed")
        widget_extensions.remove(out["installedPath"])
        self.assertFalse(os.path.exists(out["installedPath"]))

    def test_nothing_outside_the_parts_folder_is_removed(self):
        keep = Path(self.tmp.name, "demo")
        keep.mkdir()
        for remove in (lambda: extensions.remove(str(keep), False), lambda: widget_extensions.remove(str(keep))):
            with self.assertRaises(extensions.ExtensionError):
                remove()
        self.assertTrue(keep.is_dir())


class OffMeansOff(unittest.TestCase):
    """Desktop widgets once kept running after "Turn all off" and after a crash-off."""

    def test_widgets_follow_the_one_switch(self):
        qml = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "qml")
        read = lambda f: open(os.path.join(qml, f), encoding="utf-8").read()
        self.assertIn("!entry.enabled || !WidgetExtensionManager.allowed",
                      read("modules/ii/background/widgets/WidgetDelegate.qml"))
        self.assertIn("WidgetExtensionManager.disableAll();", read("services/ExtensionManager.qml"))


if __name__ == "__main__":
    unittest.main()
