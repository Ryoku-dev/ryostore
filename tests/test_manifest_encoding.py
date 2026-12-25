import hashlib
import json
from pathlib import Path
import sys
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from ryostore_tools import catalogue
from test_build import TreeTest


class ManifestEncodingTests(unittest.TestCase):
    def test_small_manifest_preserves_existing_bytes(self):
        value = {"unicode": "緑", "items": ["a", "b"]}
        self.assertEqual(catalogue.manifest_bytes(value, "item"), catalogue.json_bytes(value))

    def test_threshold_compacts_without_changing_data_and_rejects_overflow(self):
        empty = {"a": "", "b": []}
        compact_overhead = len((json.dumps(empty, sort_keys=True, ensure_ascii=False, separators=(",", ":")) + "\n").encode())
        value = {"a": "x" * (catalogue.MAX_MANIFEST_BYTES - compact_overhead - 1), "b": []}
        self.assertGreater(len(catalogue.json_bytes(value)), catalogue.MAX_MANIFEST_BYTES)
        encoded = catalogue.manifest_bytes(value, "item")
        self.assertEqual(len(encoded), catalogue.MAX_MANIFEST_BYTES - 1)
        self.assertEqual(json.loads(encoded), value)
        self.assertEqual(catalogue.manifest_bytes(value, "item"), encoded)
        value["a"] += "xx"
        with self.assertRaisesRegex(catalogue.CatalogueError, "over the store limit even when compact"):
            catalogue.manifest_bytes(value, "item")
        # the upstream bot's pull request keeps the files, so a person can choose which to leave out
        self.assertEqual(json.loads(catalogue.manifest_bytes(value, "item", draft := [])), value)
        self.assertIn("carry fewer files", draft[0])


class ManifestDigestTests(TreeTest):
    def test_registry_digest_matches_compacted_manifest_bytes(self):
        item = self.tree.add("subshells", "compact-test")
        before = catalogue.generate_category(self.root, "subshells")
        path = item / "manifest.json"
        value = json.loads(before[path])
        compact = (json.dumps(value, sort_keys=True, ensure_ascii=False, separators=(",", ":")) + "\n").encode()
        self.assertLess(len(compact), len(before[path]))
        with patch.object(catalogue, "MAX_MANIFEST_BYTES", len(compact)):
            after = catalogue.generate_category(self.root, "subshells")
        self.assertEqual(after[path], compact)
        registry = json.loads(after[self.root / "subshells/registry.json"])
        self.assertEqual(registry["subshells"][0]["manifestSha256"], hashlib.sha256(compact).hexdigest())
        self.assertEqual(json.loads(after[path]), value)


if __name__ == "__main__":
    unittest.main()
