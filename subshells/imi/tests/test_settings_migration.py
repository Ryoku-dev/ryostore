"""Protect existing preferences while moving Imi's subshell-owned state."""
import os
from pathlib import Path
import subprocess
import tempfile
import unittest

SCRIPT=Path(__file__).resolve().parents[1]/"bin/migrate-settings"

class SettingsMigration(unittest.TestCase):
    def setUp(self):
        self.temp=tempfile.TemporaryDirectory()
        self.base=Path(self.temp.name)
        self.state=self.base/"state"
        self.old=self.base/"ryoku/barstyle-imi"
        self.new=self.base/"ryoku/subshells/imi"
    def tearDown(self):self.temp.cleanup()
    def migrate(self):
        subprocess.run(["python3",str(SCRIPT)],env=dict(os.environ,XDG_CONFIG_HOME=str(self.base),XDG_STATE_HOME=str(self.state)),check=True,capture_output=True)
    def test_existing_preferences_and_presets_are_copied_without_removing_original(self):
        (self.old/"presets").mkdir(parents=True)
        (self.old/"config.json").write_text('{"bar":{"vertical":false}}')
        (self.old/"presets/desk.json").write_text('desk')
        self.migrate()
        self.assertEqual((self.new/"config.json").read_text(),'{"bar":{"vertical":false}}')
        self.assertEqual((self.new/"presets/desk.json").read_text(),'desk')
        self.assertTrue((self.old/"config.json").exists())
    def test_new_location_is_never_overwritten_by_an_old_copy(self):
        self.old.mkdir(parents=True)
        self.new.mkdir(parents=True)
        (self.old/"config.json").write_text('old')
        (self.new/"config.json").write_text('new')
        self.migrate(); self.migrate()
        self.assertEqual((self.new/"config.json").read_text(),'new')
    def test_private_state_copies_legacy_data_without_rewriting_platform_state(self):
        source=self.state/"quickshell/states.json"
        source.parent.mkdir(parents=True)
        original='{"sidebar":{"policies":{"tab":2}},"phone":{"kept":true}}'
        source.write_text(original)
        self.migrate()
        self.assertEqual((self.new/"states.json").read_text(),original)
        self.assertEqual(source.read_text(),original)
        (self.new/"states.json").write_text('{"private":true}')
        self.migrate()
        self.assertEqual((self.new/"states.json").read_text(),'{"private":true}')
        self.assertEqual(source.read_text(),original)

    def test_keyring_state_is_copied_without_overwriting_or_removing_secrets(self):
        source=self.state/"ryoku/barstyles/imi/keyring.json"
        target=self.state/"ryoku/subshells/imi/keyring.json"
        source.parent.mkdir(parents=True)
        source.write_bytes(b'{"data":{"lyrics":"private"}}')
        self.migrate()
        self.assertEqual(target.read_bytes(),source.read_bytes())
        self.assertEqual(target.stat().st_mode & 0o777,0o600)
        target.write_bytes(b'{"data":{"lyrics":"new"}}')
        self.migrate()
        self.assertEqual(target.read_bytes(),b'{"data":{"lyrics":"new"}}')
        self.assertTrue(source.exists())

    def test_fresh_install_creates_only_the_canonical_directory(self):
        self.migrate()
        self.assertTrue(self.new.is_dir())
        self.assertFalse(self.old.exists())

if __name__=="__main__":unittest.main()
