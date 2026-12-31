"""The Ryoku extension adapters: nothing is fetched or removed without the list, the yes and the right folder."""
import json
import os
import sys
import tempfile
import unittest
import unittest.mock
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


class QsImports(unittest.TestCase):
    """The maker's parts import qs.*: nothing answers to that name here, so none of them ever loaded."""

    def test_the_copy_that_runs_names_the_running_folders(self):
        with tempfile.TemporaryDirectory() as data, unittest.mock.patch.dict(os.environ, {"XDG_DATA_HOME": data, "QS_BASE": "file:///ii/qml/"}):
            part = parts.home_of(extensions.ITEM) / "parts" / "one"
            part.mkdir(parents=True)
            (part / "Main.qml").write_text('import QtQuick\nimport qs\nimport qs.modules.common\n  import qs.services as S\n'
                                           'Item { property string s: "import qs.services" }\n')
            extensions.adapt()
            ran = (parts.home_of(extensions.ITEM) / "adapted" / "one" / "Main.qml").read_text()
            self.assertIn('import "file:///ii/qml"\nimport "file:///ii/qml/modules/common"\n  import "file:///ii/qml/services" as S\n', ran)
            self.assertIn('property string s: "import qs.services"', ran)
            self.assertIn("import qs.modules.common", (part / "Main.qml").read_text())


class OffMeansOff(unittest.TestCase):
    """Desktop widgets once kept running after "Turn all off" and after a crash-off."""

    def test_widgets_follow_the_one_switch(self):
        qml = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "qml")
        read = lambda f: open(os.path.join(qml, f), encoding="utf-8").read()
        self.assertIn("!entry.enabled || !WidgetExtensionManager.allowed",
                      read("modules/ii/background/widgets/WidgetDelegate.qml"))
        self.assertIn("WidgetExtensionManager.disableAll();", read("services/ExtensionManager.qml"))

    def test_load_starts_once(self):
        qml = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "qml")
        s = open(os.path.join(qml, "services/ExtensionManager.qml"), encoding="utf-8").read()
        self.assertRegex(s, r"function load\(\): void \{\n(\s*//.*\n)*\s*if \(root\.startAsked\)\n\s*return;")

class NoAppPatching(unittest.TestCase):
    """Music Downloader's installer writes into the shell's own files. It must never run."""

    def test_installer_leaves_the_loaded_copy_and_cleanup_is_skipped(self):
        with tempfile.TemporaryDirectory() as tmp:
            home = Path(tmp) / "home"
            part = home / "parts" / "music-downloader"
            (part / "scripts").mkdir(parents=True)
            (part / "scripts" / "install-music-downloader.py").write_text("")
            (part / "extension.json").write_text(json.dumps({
                "api": 1, "id": "music-downloader", "name": "m", "service": "S.qml",
                "cleanup": ["sh", "-c", "touch ran"]}))
            (part / "S.qml").write_text("")
            with mock.patch.object(extensions.parts, "home_of", lambda item: home), \
                    mock.patch.dict(os.environ, {"QS_BASE": "file:///x"}):
                extensions.adapt()
            self.assertFalse((home / "adapted/music-downloader/scripts/install-music-downloader.py").exists())
            extensions.cleanup(str(part))
            self.assertFalse((part / "ran").exists())


if __name__ == "__main__":
    unittest.main()
