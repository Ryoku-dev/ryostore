import hashlib
import importlib.util
import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
ITEM = ROOT / "subshells/ii-p3drovfx"
QML = ITEM / "qml"
sys.path.insert(0, str(ROOT / "tools"))
from ryostore_tools.settings_index import problems

spec = importlib.util.spec_from_file_location("ii_settings_index", ITEM / "data/scripts/ai/ai_settings_index.py")
indexer = importlib.util.module_from_spec(spec)
spec.loader.exec_module(indexer)


class SettingsIndexTests(unittest.TestCase):
    def test_compiled_index_is_deterministic_and_fresh(self):
        self.assertEqual(problems(ITEM, "ii"), [])
        with tempfile.TemporaryDirectory() as temp:
            generated = Path(temp) / "index.json"
            indexer.compile_source_index(QML, generated)
            self.assertEqual(generated.read_bytes(), indexer.source_index_path(QML).read_bytes())

    def test_freshness_rejects_changes_and_missing_index(self):
        with tempfile.TemporaryDirectory() as temp:
            item = Path(temp)
            self.assertEqual(problems(item, "test"), [])
            paths = ["data/scripts/ai/ai_settings_index.py", "qml/modules/common/SettingsPageRegistry.qml",
                     "qml/settings/SettingsPagePaths.js", "qml/modules/settings/configs/Test.qml"]
            for path in paths:
                target = item / path
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_text(path)
            asset = item / "data/scripts/ai/settings_source_index.json"
            data = {"schema": 6, "entries": [], "pages": {}, "sourceHash": indexer.source_tree_fingerprint(item / "qml")}
            canonical = json.dumps(data, ensure_ascii=False, sort_keys=True, separators=(",", ":")).encode()
            data["contentHash"] = hashlib.sha256(canonical).hexdigest()
            asset.write_text(json.dumps(data))
            self.assertEqual(problems(item, "test"), [])
            (item / paths[-1]).write_text("changed")
            self.assertTrue(problems(item, "test"))
            (item / paths[-1]).write_text(paths[-1])
            added = item / "qml/modules/settings/configs/New.qml"
            added.write_text("new")
            self.assertTrue(problems(item, "test"))
            added.unlink()
            data["entries"].append({"key": "tampered"})
            asset.write_text(json.dumps(data))
            self.assertTrue(problems(item, "test"))
            asset.unlink()
            self.assertTrue(problems(item, "test"))

    def test_static_entries_match_live_source_and_offline_config(self):
        compiled = json.loads(indexer.source_index_path(QML).read_text())
        pages = indexer.parse_pages(QML / "modules/common/SettingsPageRegistry.qml")
        self.assertEqual(compiled["pages"], {page["id"]: {"subPages": page["subPages"]} for page in pages})
        with tempfile.TemporaryDirectory() as temp:
            temp = Path(temp)
            config = temp / "settings.json"
            config.write_text(json.dumps({"dock": {"showOverviewButton": True}, "customProof": {"limit": 42}}))
            for language in ("en_US", "de_DE", "pt_BR"):
                translations = json.loads((QML / "translations" / f"{language}.json").read_text())
                expected = {}
                for record in indexer.source_records(QML):
                    for entry in indexer.extract_entries(record, QML, translations):
                        existing = expected.get(entry["key"])
                        if existing is None:
                            expected[entry["key"]] = entry
                        else:
                            location = {"pageId": entry["pageId"], "subPage": entry["subPage"]}
                            if location != {"pageId": existing["pageId"], "subPage": existing["subPage"]}:
                                existing.setdefault("alsoIn", []).append(location)
                result = indexer.build_index(root=QML, config_path=config, language=language, output_path=temp / "out.json")
                actual = {entry["key"]: entry for entry in result["entries"]}
                self.assertEqual(actual["customProof.limit"]["currentValue"], 42)
                self.assertEqual(actual["customProof.limit"]["type"], "int")
                for key, entry in expected.items():
                    observed = dict(actual[key])
                    observed.pop("keywords")
                    observed.pop("currentValue")
                    self.assertEqual(observed, entry, (language, key))
            offline = temp / "offline"
            for relative in ("data/scripts/ai/ai_settings_index.py", "data/scripts/ai/settings_source_index.json",
                             "data/scripts/ai/settings_synonyms.json", "qml/translations/de_DE.json"):
                destination = offline / relative
                destination.parent.mkdir(parents=True, exist_ok=True)
                shutil.copyfile(ITEM / relative, destination)
            output = temp / "offline-index.json"
            subprocess.run([sys.executable, str(offline / "data/scripts/ai/ai_settings_index.py"), "--root", str(offline / "qml"),
                            "--config", str(config), "--lang", "de_DE", "--out", str(output), "build"], check=True, capture_output=True)
            offline_data = json.loads(output.read_text())
            german = indexer.build_index(root=QML, config_path=config, language="de_DE", output_path=temp / "german.json")
            self.assertEqual(offline_data["entries"], german["entries"])
            self.assertEqual(offline_data["pages"], german["pages"])
            config.write_text(json.dumps({"customProof": {"limit": 77, "newFlag": True}}))
            subprocess.run([sys.executable, str(offline / "data/scripts/ai/ai_settings_index.py"), "--root", str(offline / "qml"),
                            "--config", str(config), "--lang", "de_DE", "--out", str(output), "build"], check=True, capture_output=True)
            updated = {entry["key"]: entry for entry in json.loads(output.read_text())["entries"]}
            self.assertEqual(updated["customProof.limit"]["currentValue"], 77)
            self.assertIs(updated["customProof.newFlag"]["currentValue"], True)


if __name__ == "__main__":
    unittest.main()
