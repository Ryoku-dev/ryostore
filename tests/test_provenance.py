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

    def test_credits_and_origin_are_independent_of_team_and_tracking(self) -> None:
        edit_toml(self.item("port", official=True),
                  top='upstream = "https://github.com/example/shell"\nporters = ["Ada", "Bo"]')
        edit_toml(self.item("own"), top='repo = "https://github.com/example/ryoku-subshell-own"')
        rows = self.rows()
        self.assertEqual(rows["port"]["origin"], "upstream")
        self.assertEqual(rows["port"]["author"], "Test")
        self.assertIn("Ported by Ada and Bo.", rows["port"]["description"])
        self.assertNotIn("portedBy", rows["port"])
        self.assertNotIn("upstreamTracked", rows["port"])
        self.assertNotIn("origin", rows["own"])
        self.assertNotIn("Ported by", rows["own"]["description"])

    def test_legacy_port_keeps_its_manifest_and_separates_the_team_credit(self) -> None:
        item = self.item("legacy")
        edit_toml(item, top='upstream = "https://example.org/project"')
        path = item / "item.toml"
        source = path.read_text().replace('authors = ["Test"]', 'authors = ["Test", "Ryoku Team"]')
        path.write_text(source)
        row = self.rows()["legacy"]
        self.assertEqual(row["author"], "Test")
        self.assertIn("Ported by the Ryoku team.", row["description"])
        self.assertEqual(path.read_text(), source)

    def test_porters_require_an_upstream(self) -> None:
        edit_toml(self.item("original"), top='origin = "ryoku-original"\nporters = ["Ada"]')
        self.assertFails("subshells", r"item.toml:porters: .*upstream")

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
    def test_port_credits_keep_the_original_creators_first(self) -> None:
        registry = json.loads((REPO_ROOT / "subshells/registry.json").read_text(encoding="utf-8"))
        rows = {row["id"]: row for row in registry["subshells"]}
        for item_id, author in {
            "ii-p3drovfx": "P3DROVFX, Scrimas, vaguesyntax, end-4",
            "iris": "snowarch and the iNiR contributors",
            "python": "ilyamiro",
        }.items():
            with self.subTest(item=item_id):
                self.assertEqual(rows[item_id].get("origin"), "upstream")
                self.assertEqual(rows[item_id]["author"], author)
                self.assertIn("Ported by the Ryoku team.", rows[item_id]["description"])
        self.assertEqual(rows["valentines"]["author"], "dodo986")
        self.assertEqual(rows["valentines"]["origin"], "ryoku-original")
        self.assertNotIn("Ported by", rows["valentines"]["description"])

    def test_committed_registry_carries_provenance(self) -> None:
        registry = json.loads((REPO_ROOT / "subshells/registry.json").read_text(encoding="utf-8"))
        for row in registry["subshells"]:
            item = REPO_ROOT / row["path"]
            config = item / "data/upstream/integration.json"
            tracked = config.is_file() and Integration.load(item).origin == "upstream"
            with self.subTest(item=row["id"]):
                self.assertIn(row.get("origin"), {"ryoku-original", "upstream"})
                self.assertIsInstance(row.get("official"), bool)
                self.assertEqual(row.get("upstreamTracked", False), tracked)


if __name__ == "__main__":
    unittest.main()
