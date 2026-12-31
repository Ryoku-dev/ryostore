#!/usr/bin/env python3
"""The maker's community widgets: installed on a click, never over a person's own, gone when removed."""

import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from unittest import mock

ITEM = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ITEM / "qml/inir/scripts"))
sys.dont_write_bytecode = True
from shima import makerhub  # noqa: E402


class MakerHubTest(unittest.TestCase):
    """Against a local repository standing in for the maker's: the helper's own unpack runs."""

    def setUp(self):
        scratch = tempfile.TemporaryDirectory()
        self.addCleanup(scratch.cleanup)
        self.home = Path(scratch.name)
        maker = self.home / "maker"
        widget = maker / "widgets/countdown"
        widget.mkdir(parents=True)
        (widget / "widget.json").write_text("{}")
        (widget / "tick.sh").write_text("#!/bin/sh\n")
        (widget / "Countdown.qml").write_text(
            "import QtQuick\nimport qs\nimport qs.modules.common\nimport qsynth.x\n// qs.services\n")
        (widget / "out").symlink_to("/etc/hostname")
        (maker / "families").mkdir()
        (maker / "families/big.qml").write_text("not a widget")
        git = ["git", "-C", str(maker), "-c", "user.name=t", "-c", "user.email=t@t", "-c", "core.hooksPath=/dev/null"]
        for words in (["init", "-q"], ["add", "-A"], ["commit", "-qm", "widgets"], ["config", "uploadpack.allowAnySHA1InWant", "true"]):
            subprocess.run(git + words, check=True)
        commit = subprocess.run(git + ["rev-parse", "HEAD"], check=True, capture_output=True, text=True).stdout.strip()
        book = makerhub.catalogue()
        book.update(commit=commit)
        for patch in (mock.patch.dict(os.environ, {"XDG_CONFIG_HOME": str(self.home / "config"),
                                                   "XDG_DATA_HOME": str(self.home / "data")}),
                      mock.patch.object(makerhub.community_parts, "REMOTE", str(maker)),
                      mock.patch.object(makerhub.community_parts, "PROTOCOLS", "file"),
                      mock.patch.object(makerhub, "catalogue", lambda: json.loads(json.dumps(book)))):
            patch.start()
            self.addCleanup(patch.stop)
        self.widgets = self.home / "config/inir/widgets"

    def test_nothing_is_fetched_before_the_warning_is_accepted(self):
        with self.assertRaises(RuntimeError):
            makerhub.install("countdown")
        self.assertFalse(makerhub._part().exists())
        self.assertFalse(self.widgets.exists())

    def test_install_takes_only_widgets_and_remove_takes_the_download_too(self):
        makerhub.install("countdown", agreed=True)
        installed = self.widgets / "countdown"
        self.assertEqual((installed / "Countdown.qml").read_text(),
                         "import QtQuick\nimport inir\nimport inir.modules.common\nimport qsynth.x\n// qs.services\n")
        self.assertTrue(os.access(installed / "tick.sh", os.X_OK))
        self.assertFalse((installed / "out").is_symlink())
        self.assertEqual(sorted(f.name for f in next(makerhub._part().iterdir()).iterdir()), ["countdown"])
        self.assertTrue(json.loads((installed / makerhub.MARK).read_text())["version"])
        makerhub.remove("countdown")
        self.assertFalse(installed.exists())
        self.assertFalse(makerhub._part().exists())

    def test_a_persons_own_widget_is_never_replaced_or_removed(self):
        own = self.widgets / "countdown"
        own.mkdir(parents=True)
        (own / "widget.json").write_text("mine")
        with self.assertRaises(RuntimeError):
            makerhub.install("countdown", agreed=True)
        with self.assertRaises(RuntimeError):
            makerhub.remove("countdown")
        self.assertEqual((own / "widget.json").read_text(), "mine")

    def test_only_names_from_the_makers_list_are_taken(self):
        for name in ("../x", "nothing", ""):
            with self.assertRaises(RuntimeError):
                makerhub.install(name, agreed=True)
        self.assertFalse(makerhub._part().exists())


if __name__ == "__main__":
    unittest.main()
