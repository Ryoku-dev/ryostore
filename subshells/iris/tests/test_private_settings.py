"""Legacy private state is copied once; canonical user edits always win."""
import json
import os
from pathlib import Path
import subprocess
import tempfile
import unittest

ITEM = Path(__file__).resolve().parents[1]
ID = ITEM.name
class SettingsMigration(unittest.TestCase):
    def test_preserve_legacy_and_existing_canonical_files(self):
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            config = root / "config"
            state = root / "state"
            source = config / ("ryoku/inir" if ID == "iris" else "omarchy")
            source.mkdir(parents=True)
            (source / "kept.json").write_text('{"legacy":true}')
            env = dict(os.environ, HOME=str(root), XDG_CONFIG_HOME=str(config), XDG_STATE_HOME=str(state))
            script = ITEM / "bin/migrate-settings"
            self.assertTrue(script.is_file(), "Item needs a safe private-path migration")
            subprocess.run(["python3", str(script)], env=env, check=True)
            target = config / "ryoku/subshells" / ID
            self.assertEqual((target / "kept.json").read_bytes(), (source / "kept.json").read_bytes())
            (target / "kept.json").write_text('{"canonical":true}')
            subprocess.run(["python3", str(script)], env=env, check=True)
            self.assertEqual((target / "kept.json").read_text(), '{"canonical":true}')
            self.assertEqual((source / "kept.json").read_text(), '{"legacy":true}')
            (source / "nested").mkdir()
            (source / "nested/new.json").write_text('"missing"')
            (target / "nested").mkdir()
            (target / "nested/own.json").write_text('"preserved"')
            legacy_state = state / ("ryoku/inir" if ID == "iris" else "omarchy")
            legacy_state.mkdir(parents=True)
            (legacy_state / "states.json").write_text('{"legacy":true}')
            qt_legacy_state = state / "quickshell/ryoku/inir"
            qt_legacy_state.mkdir(parents=True)
            (qt_legacy_state / "qt-only.json").write_text('{"qt":true}')
            (qt_legacy_state / "states.json").write_text('{"qt":true}')
            subprocess.run(["python3", str(script)], env=env, check=True)
            self.assertEqual((target / "nested/new.json").read_text(), '"missing"')
            self.assertEqual((target / "nested/own.json").read_text(), '"preserved"')
            self.assertEqual((state / "ryoku/subshells" / ID / "states.json").read_bytes(), (legacy_state / "states.json").read_bytes())
            self.assertEqual((state / "ryoku/subshells" / ID / "qt-only.json").read_bytes(), (qt_legacy_state / "qt-only.json").read_bytes())


class KeepRyokuDesktop(unittest.TestCase):
    def run_once(self, root):
        env = dict(os.environ, HOME=str(root), XDG_CONFIG_HOME=str(root / "config"), XDG_STATE_HOME=str(root / "state"))
        subprocess.run(["python3", str(ITEM / "bin/migrate-settings")], env=env, check=True)
        return json.loads((root / "config/ryoku/shell.json").read_text()).get("inir", {})

    def profile(self, temporary, widgets, inir=None, updating=True):
        root = Path(temporary)
        (root / "config/ryoku").mkdir(parents=True)
        (root / "config/ryoku/widgets.json").write_text(json.dumps(widgets))
        (root / "config/ryoku/shell.json").write_text(json.dumps({"subshell": "iris", "inir": inir or {}}))
        (root / "state/ryoku/subshells/iris/screentime").mkdir(parents=True)  # the starting shell's own
        if updating:
            (root / "state/ryoku/subshells/iris/states.json").write_text("{}")
        return root

    def test_an_update_with_stage_widgets_keeps_them_once(self):
        with tempfile.TemporaryDirectory() as temporary:
            root = self.profile(temporary, {"irisClockEnabled": True}, {"enabledPanels": ["irisBar"]})
            inir = self.run_once(root)
            self.assertIs(inir["ownDesktop"], False)
            self.assertEqual(inir["enabledPanels"], ["irisBar", "irisBackground"])
            self.assertEqual(json.loads((root / "config/ryoku/shell.json").read_text())["subshell"], "iris")
            # The person turns it on again (Reset drops the key): it is theirs from here.
            (root / "config/ryoku/shell.json").write_text('{"inir": {}}')
            self.assertNotIn("ownDesktop", self.run_once(root))

    def test_an_update_with_the_whole_set_gets_the_clipboard(self):
        for designs, clipboard in (({"cheatsheet": "iris-cheatsheet"}, "iris-clipboard"),
                                   ({"cheatsheet": "iris-cheatsheet", "clipboard": "other"}, "other"), ({"osd": "iris"}, None)):
            with self.subTest(designs=designs), tempfile.TemporaryDirectory() as temporary:
                root = self.profile(temporary, {})
                shell = root / "config/ryoku/shell.json"
                shell.write_text(json.dumps({"subshell": "iris", "designs": designs}))
                self.run_once(root)
                self.assertEqual(json.loads(shell.read_text())["designs"].get("clipboard"), clipboard)

    def test_no_widgets_a_choice_or_a_new_install_is_left_alone(self):
        for widgets, inir, updating, expected in (
                ({"clockEnabled": False}, {}, True, None),
                ({"clockEnabled": True}, {"ownDesktop": True}, True, True),
                ({"clockEnabled": True}, {}, False, None)):
            with self.subTest(widgets=widgets, inir=inir, updating=updating), tempfile.TemporaryDirectory() as temporary:
                root = self.profile(temporary, widgets, inir, updating)
                self.assertEqual(self.run_once(root).get("ownDesktop"), expected)
                # A new install's own folders appear after the first start; that must not flip it later.
                self.assertEqual(self.run_once(root).get("ownDesktop"), expected)


if __name__ == "__main__": unittest.main()
