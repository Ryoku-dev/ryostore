"""Legacy private state is copied once; canonical user edits always win."""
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
if __name__ == "__main__": unittest.main()
