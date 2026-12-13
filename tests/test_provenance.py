from __future__ import annotations

import json
from pathlib import Path
import unittest

from test_build import REPO_ROOT, TreeTest, edit_toml, write
from ryostore_tools.upstream.model import Integration


PIN = "a" * 40
SCHEMA_2 = {
    "schema": 2, "enabled": True, "reason": "", "origin": "upstream",
    "upstreams": [{"repo": "example/shell", "branch": "main", "revision": PIN}],
    "rules": [{"from": "src/**", "to": "qml/**"}],
    "exceptions": {}, "excluded": {}, "adapters": [], "identityExclusions": {}, "bindingSources": [],
}
SCHEMA_1 = {
    "schema": 1, "enabled": True, "reason": "", "repository": "example/shell", "branch": "main", "revision": PIN,
    "roots": ["src/"], "mappings": {}, "protected": [], "excluded": {}, "bindingSources": [],
}


class ProvenanceTests(TreeTest):
    def item(self, item_id: str, integration: dict | None = None, official: bool | None = None) -> Path:
        item = self.tree.add("subshells", item_id)
        if official is not None:
            edit_toml(item, top=f"official = {str(official).lower()}")
        if integration is not None:
            write(item / "data/upstream/integration.json", json.dumps(integration))
        return item

    def rows(self) -> dict[str, dict]:
        return {row["id"]: row for row in self.registry("subshells")["subshells"]}

    def test_upstream_tracked_marks_exactly_the_bot_tracked_items(self) -> None:
        self.item("plain")
        self.item("modern", SCHEMA_2)
        self.item("legacy", SCHEMA_1)
        self.item("paused-sync", dict(SCHEMA_2, enabled=False, reason="Waiting for a repair."))
        self.item("original", dict(SCHEMA_2, origin="ryoku-original", upstreams=[], rules=[]))
        tracked = {item_id for item_id, row in self.rows().items() if "upstreamTracked" in row}
        self.assertEqual(tracked, {"modern", "legacy", "paused-sync"})
        self.assertTrue(all(self.rows()[item_id]["upstreamTracked"] is True for item_id in tracked))

    def test_official_is_always_emitted(self) -> None:
        self.item("default")
        self.item("community", official=False)
        self.item("team", SCHEMA_2, official=True)
        rows = self.rows()
        self.assertEqual({item_id: row["official"] for item_id, row in rows.items()},
                         {"default": False, "community": False, "team": True})
        self.assertTrue(rows["team"]["upstreamTracked"])


class CommittedRegistryTests(unittest.TestCase):
    def test_committed_registry_carries_provenance(self) -> None:
        registry = json.loads((REPO_ROOT / "subshells/registry.json").read_text(encoding="utf-8"))
        for row in registry["subshells"]:
            item = REPO_ROOT / row["path"]
            config = item / "data/upstream/integration.json"
            tracked = config.is_file() and Integration.load(item).origin == "upstream"
            with self.subTest(item=row["id"]):
                self.assertIsInstance(row.get("official"), bool)
                self.assertEqual(row.get("upstreamTracked", False), tracked)


if __name__ == "__main__":
    unittest.main()
