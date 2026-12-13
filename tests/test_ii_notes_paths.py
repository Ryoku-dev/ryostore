import json
from pathlib import Path
import subprocess
import tempfile
import unittest

ITEM = Path(__file__).resolve().parents[1] / "subshells/ii-p3drovfx"
SCRIPTS = ITEM / "data/scripts/notes"


class NotesMigrationPathTests(unittest.TestCase):
    def test_migration_uses_the_store_supplied_index_name(self):
        script = r'''
const loader = require(process.argv[1]);
const migration = loader.loadQmlJs(process.argv[2]);
const plan = {index: {v: 2}, documents: [{noteId: "one", document: {text: "hello"}}]};
console.log(JSON.stringify(migration.filesFor(plan, "renamed-index.json")));
'''
        result = subprocess.run(["node", "-e", script, str(SCRIPTS / "qml_js.js"),
                                 str(ITEM / "qml/services/notes/NotesMigration.js")],
                                check=True, capture_output=True, text=True)
        self.assertEqual(json.loads(result.stdout), [
            {"path": "renamed-index.json", "contents": {"v": 2}},
            {"path": "docs/one.json", "contents": {"text": "hello"}},
        ])

    def test_dry_run_reports_the_same_index_filename(self):
        with tempfile.TemporaryDirectory() as temp:
            legacy = Path(temp) / "legacy.json"
            legacy.write_text('{"tabs":[]}')
            result = subprocess.run(["node", str(SCRIPTS / "migrate_dry_run.js"), "--input", str(legacy), "--json"],
                                    check=True, capture_output=True, text=True)
            self.assertEqual(json.loads(result.stdout)["files"], ["index.json"])


if __name__ == "__main__":
    unittest.main()
