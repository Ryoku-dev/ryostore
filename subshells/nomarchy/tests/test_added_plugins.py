"""Added plugins follow the community rules: one switch, gone with the subshell, earlier ones kept."""
import json
import os
import re
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


@unittest.skipUnless(shutil.which("git") and shutil.which("jq"), "needs git and jq")
class AddedPluginsTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        home = Path(self.tmp.name)
        self.env = {**os.environ, "HOME": str(home), "XDG_CONFIG_HOME": str(home / "config"),
                    "XDG_DATA_HOME": str(home / "data"), "OMARCHY_PATH": str(ROOT),
                    # never the running session: no notification, no shell IPC
                    "XDG_RUNTIME_DIR": str(home), "DBUS_SESSION_BUS_ADDRESS": "unix:path=/nonexistent"}
        self.plugins = home / "config/ryoku/subshells/nomarchy/plugins"
        self.parts = home / "data/ryoku/community-parts/nomarchy/parts"

    def plugin(self, name, origin):
        folder = self.plugins / name
        folder.mkdir(parents=True)
        (folder / "manifest.json").write_text(json.dumps({"id": name}))
        git = ["git", "-C", str(folder), "-c", "user.email=a@b.invalid", "-c", "user.name=t"]
        for args in (["init", "-q"], ["add", "-A"], ["commit", "-qm", "one"], ["remote", "add", "origin", origin]):
            subprocess.run(git + args, check=True, env=self.env)
        return folder

    def load(self, mode="list"):
        run = subprocess.run([str(ROOT / "bin/nomarchy-plugins"), mode], env=self.env, capture_output=True, text=True, check=True)
        return json.loads(run.stdout.splitlines()[-1])

    def test_a_reply_is_clean_outside_a_utf8_locale(self):
        # In a shell without a UTF-8 locale Qt's warning landed in the reply and every
        # plugin command failed with "did not become ready".
        with tempfile.TemporaryDirectory() as tmp:
            qs = Path(tmp, "qs")
            qs.write_text('#!/bin/sh\n[ "$(locale charmap)" = UTF-8 ] || echo "WARN: locale"\necho "[]"\n')
            qs.chmod(0o755)
            (Path(tmp, "om/shell")).mkdir(parents=True)
            (Path(tmp, "om/shell/shell.qml")).touch()
            env = {"PATH": f"{tmp}:{os.environ['PATH']}", "HOME": tmp, "XDG_RUNTIME_DIR": tmp,
                   "OMARCHY_PATH": f"{tmp}/om", "LANG": "C"}
            out = subprocess.run([str(ROOT / "bin/omarchy-shell"), "nomarchy", "listPlugins"],
                                 env=env, capture_output=True, text=True, check=True).stdout
            self.assertEqual(out.strip(), "[]")

    def test_widget_shown_reads_what_a_slot_has(self):
        # Adding a bar widget failed with "did not remain enabled": the bar's own
        # widgetActive reads a property its slot no longer has.
        bar = (ROOT / "qml/plugins/bar/Bar.qml").read_text()
        body = (ROOT / "qml/Host.qml").read_text().split("function widgetShown(id)")[1].split("\n  }\n")[0]
        slot = bar.split("component ModuleSlot: Item {")[1]
        for name in re.findall(r"slot\.(\w+)", body):
            self.assertRegex(slot, rf"property \w+ {name}\b")
        self.assertIn("slot.host.registered", body)
        self.assertRegex(bar, r"property bool registered\b")

    def test_an_earlier_plugin_is_taken_over_and_nothing_is_deleted(self):
        self.plugin("acme.clock", "https://github.com/acme/clock.git")
        mine = self.plugin("mine", "https://example.invalid/mine.git")
        self.assertEqual(self.load()["dirs"], [str(self.plugins), str(self.parts)])
        self.assertTrue((self.parts / "acme.clock/manifest.json").is_file())
        self.assertTrue((self.plugins / ".taken-over/acme.clock/.git").is_dir())
        self.assertTrue((mine / "manifest.json").is_file(), "a folder from elsewhere stays where it is")
        index = json.loads((self.parts.parent / "index.json").read_text())
        self.assertFalse(index["agreed"], "nobody agreed: the notice still comes before the next add")

    def test_a_changed_checkout_stays_as_it_is(self):
        folder = self.plugin("acme.clock", "git@github.com:acme/clock")
        (folder / "manifest.json").write_text("{}")
        self.load()
        self.assertFalse((self.parts / "acme.clock").exists())
        self.assertEqual((folder / "manifest.json").read_text(), "{}")

    def test_the_switch_and_an_unfinished_load_stop_every_added_plugin(self):
        self.plugin("acme.clock", "https://github.com/acme/clock")
        self.assertEqual(self.load("start")["off"], "")
        self.assertEqual(self.load("start")["dirs"], [], "the mark of an unfinished load turns them off")
        subprocess.run([str(ROOT / "bin/omarchy-plugin"), "on"], env=self.env, check=True, capture_output=True)
        self.assertEqual(len(self.load()["dirs"]), 2)
        subprocess.run([str(ROOT / "bin/omarchy-plugin"), "off"], env=self.env, check=True, capture_output=True)
        self.assertEqual(self.load()["dirs"], [])

    def test_remove_all_leaves_no_added_plugin_behind(self):
        self.plugin("acme.clock", "https://github.com/acme/clock")
        self.load()
        subprocess.run([str(ROOT / "bin/omarchy-plugin"), "purge", "--yes"], env=self.env, check=True, capture_output=True)
        self.assertFalse(self.parts.parent.exists())
        self.assertEqual(list(self.plugins.iterdir()), [])

    def test_going_inactive_takes_its_own_links_along(self):
        home = Path(self.tmp.name)
        root = home / "data/ryoku/nomarchy"
        (root / "shell").mkdir(parents=True)
        for link in ("bin", "themes", "shell/shell.qml"):
            (root / link).symlink_to(ROOT / "bin")
        env = {**self.env, "RYOKU_ITEM_DIR": str(ROOT), "XDG_BIN_HOME": str(home / "local-bin")}
        self.assertEqual(subprocess.run([str(ROOT / "bin/deactivate"), "--check"], env=env).returncode, 1)
        subprocess.run([str(ROOT / "bin/deactivate")], env=env, check=True)
        self.assertFalse(root.exists())

    def test_only_what_the_marketplace_lists_is_added(self):
        home = Path(self.tmp.name)
        fake = home / "bin/curl"
        fake.parent.mkdir()
        catalogue = {"plugins": [{"id": "acme.suite", "repo": "https://github.com/acme/suite",
                                  "installAvailable": False, "listingValidatedCommit": "0" * 40}]}
        fake.write_text("#!/bin/sh\nwhile [ \"$1\" != -o ]; do shift; done\ncat > \"$2\" <<'J'\n" + json.dumps(catalogue) + "\nJ\n")
        fake.chmod(0o755)
        env = {**self.env, "PATH": f"{fake.parent}:{os.environ['PATH']}", "XDG_CACHE_HOME": str(home / "cache")}
        for wanted in ("acme.suite", "someone/unlisted", "ssh://example.invalid/x/y", "--upload-pack=x/y"):
            run = subprocess.run([str(ROOT / "bin/omarchy-plugin-add"), "--yes", wanted], env=env, capture_output=True, text=True)
            self.assertNotEqual(run.returncode, 0, wanted)
            if wanted == "acme.suite":
                self.assertIn("cannot be added", run.stderr)
        self.assertFalse(self.parts.exists())


if __name__ == "__main__":
    unittest.main()
