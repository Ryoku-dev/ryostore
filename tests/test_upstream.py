from __future__ import annotations

import hashlib
import json
from pathlib import Path
import sys
import tempfile
import unittest
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from ryostore_tools.keybindings import RESERVED
from ryostore_tools.upstream import cli
from ryostore_tools.upstream.cli import derive_inputs, tracked_items, upstream_new
from ryostore_tools.upstream.merge import merge_bytes, plan_update
from ryostore_tools.upstream.model import CONFLICTS, LOCK, Integration, UpstreamError, conflict_problems
from ryostore_tools.upstream.source import blob_id
from ryostore_tools.upstream.status import divergence
from ryostore_tools.upstream.transform import apply as transform

PIN, HEAD, OLDER = "a" * 40, "b" * 40, "c" * 40
REPO = "example/shell"


class Source:
    def __init__(self, before, after, changes=None, older=None):
        self.trees = {PIN: before, HEAD: after, OLDER: older or {}}
        self.head = HEAD
        self._changes = changes

    def ancestor(self, old, new):
        return True

    def changes(self, old, new):
        if self._changes is not None:
            return self._changes
        before, after = self.trees[old], self.trees[new]
        return [{"status": "M" if p in before and p in after else "A" if p in after else "D", "old": p, "new": p}
                for p in sorted(before.keys() | after.keys()) if before.get(p) != after.get(p)]

    def files(self, revision):
        return {path: ("100644", blob_id(data)) for path, data in self.trees[revision].items()}

    def read(self, revision, path):
        return self.trees[revision].get(path)

    def prefetch(self, revision, paths):
        pass

    def commits(self, old, new):
        return [{"sha": "d" * 40, "author": "Upstream Contributor", "subject": "Improve clock", "url": f"https://github.com/{REPO}/commit/" + "d" * 40}]


def ledger_with(*sources, bindings=()):
    rows = [dict(id=v["id"], chord=k, command=v["command"], status="platform", reason="Ryoku owns it") for k, v in RESERVED.items()]
    return {"schema": 1, "sources": list(sources), "bindings": rows + list(bindings)}


class UpstreamTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.root = Path(self.temp.name)
        self.item = self.root / "subshells/test-shell"
        (self.item / "qml").mkdir(parents=True)
        self.config = {"schema": 2, "enabled": True, "reason": "", "origin": "upstream",
                       "upstreams": [{"repo": REPO, "branch": "main", "revision": PIN}],
                       "rules": [{"from": "src/**", "to": "qml/**"}], "exceptions": {}, "excluded": {}, "adapters": [],
                       "identityExclusions": {}, "bindingSources": []}

    def tearDown(self):
        self.temp.cleanup()

    def plan(self, source, ours=b"header\nlocal\nfooter\n"):
        if ours is not None:
            (self.item / "qml/Clock.qml").write_bytes(ours)
        return plan_update(self.item, Integration.parse(self.config), {REPO: source})

    def write_json(self, relative, value):
        path = self.item / relative
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(json.dumps(value))

    # Merging

    def test_three_way_retains_disjoint_local_contribution(self):
        merge = merge_bytes(b"top\n1\n2\n3\nbase\nend\n", b"top\n1\n2\n3\nRyoku\nend\n", b"new top\n1\n2\n3\nbase\nend\n")
        self.assertIsNone(merge.problem)
        self.assertEqual(merge.content, b"new top\n1\n2\n3\nRyoku\nend\n")

    def test_one_overlap_does_not_cost_a_file_its_other_upstream_changes(self):
        result = self.plan(Source({"src/Clock.qml": b"a\nshared\nb\nc\nold\n"}, {"src/Clock.qml": b"a\nupstream\nb\nc\nnew\n"}), b"a\nRyoku\nb\nc\nold\n")
        self.assertEqual(result.writes["qml/Clock.qml"], b"a\nRyoku\nb\nc\nnew\n")
        (row,) = result.conflicts
        self.assertEqual((row["kind"], row["places"]), ("merge", [{"line": 2, "was": "shared\n", "upstream": "upstream\n"}]))
        # the merge base stays put, so the next run still sees upstream's side of the open place
        self.assertEqual(json.loads(result.writes[LOCK])["files"]["qml/Clock.qml"]["since"], PIN)

    def test_a_file_whose_merged_half_does_not_fit_stays_as_it_was(self):
        old = "Item {\n  A { x: 1 }\n  y: 1\n  z: 1\n  B {}\n}\n"
        ours, new = old.replace("x: 1", "x: 9").encode(), b"Item {\n  Box {\n    A { x: 2 }\n  y: 1\n  z: 1\n  B {}\n  }\n}\n"
        result = self.plan(Source({"src/Clock.qml": old.encode()}, {"src/Clock.qml": new}), ours)
        self.assertNotIn("qml/Clock.qml", result.writes)
        (row,) = result.conflicts
        self.assertEqual((row["kind"], len(row["kept"]), "places" in row), ("merge", 1, False))
        self.assertIn("as Ryoku had it", row["reason"])

    def test_a_later_update_replaces_the_places_an_earlier_one_listed(self):
        self.write_json(CONFLICTS, {"schema": 1, "conflicts": [{"path": "src/Clock.qml", "target": "qml/Clock.qml", "reason": "old", "places": []}]})
        result = self.plan(Source({"src/Clock.qml": b"shared\n"}, {"src/Clock.qml": b"upstream\n"}), b"Ryoku\n")
        self.assertEqual([len(row["places"]) for row in result.conflicts], [1])

    def test_a_file_ryoku_dropped_stays_out_when_upstream_edits_it(self):
        self.write_json(LOCK, {"schema": 1, "files": {"qml/Clock.qml": {"upstream": REPO, "path": "src/Clock.qml", "since": PIN}}})
        result = self.plan(Source({"src/Clock.qml": b"a\n"}, {"src/Clock.qml": b"b\n"}), None)
        self.assertEqual(result.conflicts, [])
        self.assertNotIn("qml/Clock.qml", result.writes)
        self.assertEqual(json.loads(result.writes[LOCK])["files"]["qml/Clock.qml"]["since"], HEAD)
        self.assertIn("stays out", result.settled[0]["how"])

    def test_a_file_upstream_dropped_and_ryoku_edited_is_a_decision(self):
        result = self.plan(Source({"src/Clock.qml": b"a\n"}, {}), b"Ryoku\n")
        self.assertEqual([row["kind"] for row in result.conflicts], ["removed"])
        self.assertNotIn("qml/Clock.qml", result.writes)

    def test_conflict_keeps_old_file_lists_it_and_advances_the_pin(self):
        source = Source({"src/Clock.qml": b"header\nbase\nfooter\n", "src/Other.qml": b"a\n"},
                        {"src/Clock.qml": b"header\nupstream\nfooter\n", "src/Other.qml": b"b\n"})
        (self.item / "qml/Other.qml").write_bytes(b"a\n")
        result = self.plan(source)
        self.assertNotIn("qml/Clock.qml", result.writes)
        self.assertEqual(result.writes["qml/Other.qml"], b"b\n")
        self.assertEqual(result.revision, HEAD)
        self.assertTrue(result.advanced)
        self.assertEqual([c["target"] for c in result.conflicts], ["qml/Clock.qml"])
        self.assertIn("qml/Clock.qml", json.loads(result.writes[CONFLICTS])["conflicts"][0]["target"])
        lock = json.loads(result.writes[LOCK])["files"]
        self.assertEqual(lock["qml/Clock.qml"]["since"], PIN)
        self.assertEqual(lock["qml/Other.qml"]["since"], HEAD)
        self.assertEqual((self.item / "qml/Clock.qml").read_bytes(), b"header\nlocal\nfooter\n")

    def test_conflicted_file_merges_against_its_own_since_next_time(self):
        self.write_json(LOCK, {"schema": 1, "files": {"qml/Clock.qml": {"upstream": REPO, "path": "src/Clock.qml", "since": OLDER}}})
        source = Source({"src/Clock.qml": b"header\nbase\nfooter\n"}, {"src/Clock.qml": b"header\nold2\nfooter\n"},
                        older={"src/Clock.qml": b"header\nold\nfooter\n"})
        result = self.plan(source, b"header\nold\nfooter\n")
        self.assertEqual(result.conflicts, [])
        self.assertEqual(result.writes["qml/Clock.qml"], b"header\nold2\nfooter\n")

    def test_import_rename_is_not_a_conflict(self):
        self.config["transform"] = ["imports:qs->nomarchy"]
        source = Source({"src/Clock.qml": b"import qs.Commons\nimport qs.Ui as Ui\nText { text: 'a' }\n"},
                        {"src/Clock.qml": b"import qs.Commons\nimport qs.Ui as Ui\nText { text: 'b' }\n"})
        result = self.plan(source, b"import nomarchy.Commons\nimport nomarchy.Ui as Ui\nText { text: 'a' }\n")
        self.assertEqual(result.conflicts, [])
        self.assertEqual(result.writes["qml/Clock.qml"], b"import nomarchy.Commons\nimport nomarchy.Ui as Ui\nText { text: 'b' }\n")

    def test_transforms(self):
        self.assertEqual(transform(["imports:qs->relative:qml"], "qml/modules/bar/Bar.qml", b"import qs.config\nimport qs.components.controls as C\nimport qs\n"),
                         b'import "../../config"\nimport "../../components/controls" as C\nimport "../.."\n')
        self.assertEqual(transform(["imports:qs->inir"], "qml/inir/A.qml", b"import qs.services\nimport qsextra\n"), b"import inir.services\nimport qsextra\n")
        self.assertEqual(transform(["imports:QtQuick@6.11"], "qml/A.qml", b"import QtQuick\nimport QtQuick.Layouts\nimport QtQuick 2.15\n"),
                         b"import QtQuick 6.11\nimport QtQuick.Layouts\nimport QtQuick 2.15\n")
        self.assertEqual(transform(["imports:qs->inir"], "bin/run", b"import qs.services\n"), b"import qs.services\n")

    def test_same_folder_file_imports_are_dropped(self):
        source = (b'import QtQuick\nimport "./Card.qml"\nimport \'Row.qml\';\nimport "../shared/Other.qml"\n'
                  b'import "./Alias.qml" as A\nimport "./components"\nimport "./Clock.qml" // local\nItem {}\n')
        self.assertEqual(transform(["imports:drop-same-folder-qml"], "qml/panels/Panel.qml", source),
                         b'import QtQuick\nimport "../shared/Other.qml"\nimport "./Alias.qml" as A\nimport "./components"\nItem {}\n')
        self.config["transform"] = ["imports:qs->oxta", "imports:drop-same-folder-qml"]
        result = self.plan(Source({"src/Clock.qml": b'import "./Face.qml"\nimport qs.config\nText { text: "a" }\n'},
                                  {"src/Clock.qml": b'import "./Face.qml"\nimport qs.config\nText { text: "b" }\n'}),
                           b'import oxta.config\nText { text: "a" }\n')
        self.assertEqual(result.conflicts, [])
        self.assertEqual(result.writes["qml/Clock.qml"], b'import oxta.config\nText { text: "b" }\n')

    def test_rule_transform_replaces_the_default(self):
        self.config["transform"] = ["imports:qs->inir"]
        self.config["rules"] = [{"from": "src/raw/**", "to": "qml/raw/**", "transform": []}, {"from": "src/**", "to": "qml/**"}]
        integration = Integration.parse(self.config)
        self.assertEqual(integration.transforms("src/raw/A.qml"), [])
        self.assertEqual(integration.transforms("src/A.qml"), ["imports:qs->inir"])

    def test_new_file_matching_a_rule_is_adopted(self):
        self.config["transform"] = ["imports:qs->inir"]
        result = self.plan(Source({}, {"src/panels/New.qml": b"import qs.services\nItem {}\n"}), None)
        self.assertEqual(result.writes["qml/panels/New.qml"], b"import inir.services\nItem {}\n")
        self.assertEqual(result.adopted, ["qml/panels/New.qml"])
        self.assertEqual(json.loads(result.writes[LOCK])["files"]["qml/panels/New.qml"]["path"], "src/panels/New.qml")

    def test_new_file_outside_every_rule_is_listed_not_adopted(self):
        result = self.plan(Source({}, {"docs/New.md": b"text"}))
        self.assertEqual([r["disposition"] for r in result.changes], ["outside port"])
        self.assertFalse(result.adopted)
        self.assertEqual(result.revision, HEAD)

    def test_excluded_and_identity_paths_are_never_adopted(self):
        self.config["excluded"] = {"src/wallpapers/**": "Ryoku's wallpaper library is separate."}
        self.config["identityExclusions"] = {"src/mascot/**": "Not licensed."}
        result = self.plan(Source({}, {"src/wallpapers/a.png": b"x", "src/mascot/Kira.qml": b"Item {}\n"}), None)
        self.assertFalse(result.adopted)
        self.assertFalse(result.writes.keys() - {LOCK})

    def test_mapped_file_missing_locally_is_materialised(self):
        source = Source({"src/Theme.json": b"{}", "src/Clock.qml": b"same\n"}, {"src/Theme.json": b"{}", "src/Clock.qml": b"same\nnew\n"})
        result = self.plan(source, b"same\n")
        self.assertEqual(result.writes["qml/Theme.json"], b"{}")
        self.assertIn("qml/Theme.json", result.adopted)

    def test_adapter_change_is_a_warning_and_never_written(self):
        self.config["adapters"] = [{"target": "qml/Clock.qml", "reason": "Ryoku entry point"}]
        result = self.plan(Source({"src/Clock.qml": b"old"}, {"src/Clock.qml": b"new"}))
        self.assertIn("adapter", " ".join(result.warnings).lower())
        self.assertNotIn("qml/Clock.qml", result.writes)
        self.assertEqual(result.conflicts, [])

    def gaps(self, adapter, user, before=b""):
        self.config["adapters"] = [{"target": "qml/Config.qml", "reason": "Ryoku settings"}]
        (self.item / "qml/Config.qml").write_bytes(adapter)
        upstream = b"Singleton {\n  property bool old\n  property bool glow\n  signal faded()\n}\n"
        result = self.plan(Source({"src/Clock.qml": before, "src/Config.qml": upstream}, {"src/Clock.qml": user, "src/Config.qml": upstream}), before)
        return [" ".join(c["items"]) for c in result.conflicts if c["target"] == "qml/Config.qml"]

    def test_merged_file_using_what_the_adapter_lacks_is_a_conflict(self):
        adapter = b"Singleton {\n  property bool old\n}\n"
        found = self.gaps(adapter, b"Item { visible: Config.glow && Config.old }\n")
        self.assertEqual(len(found), 1)
        self.assertIn("glow (used by qml/Clock.qml)", found[0])
        self.assertNotIn("old", found[0])
        self.assertIn("faded", self.gaps(adapter, b"Config {\n  onFaded: go()\n}\n")[0])

    def test_adapter_gap_ignores_old_uses_and_nested_objects(self):
        adapter = b"Singleton {\n  property bool old\n}\n"
        self.assertEqual(self.gaps(adapter, b"// new\nItem { visible: Config.glow }\n", b"Item { visible: Config.glow }\n"), [])
        self.assertEqual(self.gaps(adapter, b"Config {\n  Other {\n    glow: true\n  }\n}\n"), [])
        self.assertEqual(self.gaps(adapter + b"// done\nproperty bool glow\n", b"Item { visible: Config.glow }\n"), [])

    def test_held_file_keeps_its_content_and_the_rest_moves_on(self):
        (self.item / "qml/Clock.qml").write_bytes(b"a\n")
        (self.item / "qml/Other.qml").write_bytes(b"a\n")
        source = Source({"src/Clock.qml": b"a\n", "src/Other.qml": b"a\n"}, {"src/Clock.qml": b"b\n", "src/Other.qml": b"b\n"})
        result = plan_update(self.item, Integration.parse(self.config), {REPO: source}, {"qml/Clock.qml": "refused"})
        self.assertNotIn("qml/Clock.qml", result.writes)
        self.assertEqual(result.writes["qml/Other.qml"], b"b\n")
        self.assertEqual([c["reason"] for c in result.conflicts], ["refused"])
        self.assertTrue(result.advanced)

    def test_adapter_overlay_overwrites_its_target(self):
        self.config["adapters"] = [{"target": "qml/Host.qml", "reason": "Ryoku entry point"}]
        (self.item / "adapters/qml").mkdir(parents=True)
        (self.item / "adapters/qml/Host.qml").write_bytes(b"Ryoku host\n")
        result = self.plan(Source({"src/Clock.qml": b"same\n"}, {"src/Clock.qml": b"same\n2\n"}), b"same\n")
        self.assertEqual(result.writes["qml/Host.qml"], b"Ryoku host\n")

    def test_rename_moves_the_port_file(self):
        source = Source({"src/Clock.qml": b"same\n"}, {"src/widgets/Clock.qml": b"same\n"},
                        [{"status": "R100", "old": "src/Clock.qml", "new": "src/widgets/Clock.qml"}])
        result = self.plan(source, b"same\n")
        self.assertEqual(result.conflicts, [])
        self.assertIsNone(result.writes["qml/Clock.qml"])
        self.assertEqual(result.writes["qml/widgets/Clock.qml"], b"same\n")
        lock = json.loads(result.writes[LOCK])["files"]
        self.assertEqual(lock["qml/widgets/Clock.qml"]["path"], "src/widgets/Clock.qml")
        self.assertNotIn("qml/Clock.qml", lock)

    def test_rename_under_an_exception_keeps_the_target_and_records_the_new_path(self):
        self.config["rules"] = []
        self.config["exceptions"] = {"src/Clock.qml": "qml/Clock.qml"}
        source = Source({"src/Clock.qml": b"same\n"}, {"src/Moved.qml": b"same\nnew\n"},
                        [{"status": "R090", "old": "src/Clock.qml", "new": "src/Moved.qml"}])
        result = self.plan(source, b"same\n")
        self.assertEqual(result.writes["qml/Clock.qml"], b"same\nnew\n")
        self.assertEqual(json.loads(result.writes[LOCK])["files"]["qml/Clock.qml"]["path"], "src/Moved.qml")

    def test_deleted_locally_changed_file_is_a_conflict(self):
        result = self.plan(Source({"src/Clock.qml": b"upstream"}, {}), b"local contribution")
        self.assertTrue(result.conflicts)
        self.assertNotIn("qml/Clock.qml", result.writes)

    def test_file_moved_to_a_second_upstream_is_kept(self):
        self.config["upstreams"].append({"repo": "example/hub", "branch": "main", "revision": PIN})
        self.config["rules"].append({"from": "example/hub:iris/**", "to": "qml/**"})
        core = Source({"src/Clock.qml": b"same\n"}, {})
        hub = Source({"iris/Clock.qml": b"same\n"}, {"iris/Clock.qml": b"same\n"})
        (self.item / "qml/Clock.qml").write_bytes(b"same\n")
        result = plan_update(self.item, Integration.parse(self.config), {REPO: core, "example/hub": hub})
        self.assertNotIn("qml/Clock.qml", result.writes)
        self.assertEqual(result.changes[0]["disposition"], "moved to example/hub:iris/Clock.qml")
        self.assertEqual(json.loads(result.writes[LOCK])["files"]["qml/Clock.qml"]["path"], "src/Clock.qml")
        self.assertEqual(result.revisions, {REPO: HEAD, "example/hub": HEAD})

    def test_move_git_did_not_detect_merges_against_the_old_file(self):
        self.config["rules"] = [{"from": "src/shared/**", "to": "qml/**"}, {"from": "src/**", "to": "qml/**"}]
        source = Source({"src/Clock.qml": b"1\n2\n3\n4\n5\n"}, {"src/shared/Clock.qml": b"U\n2\n3\n4\n5\n"})
        result = self.plan(source, b"1\n2\n3\n4\nR\n")
        self.assertEqual(result.conflicts, [])
        self.assertEqual(result.writes["qml/Clock.qml"], b"U\n2\n3\n4\nR\n")
        self.assertEqual(json.loads(result.writes[LOCK])["files"]["qml/Clock.qml"]["path"], "src/shared/Clock.qml")

    def test_matching_delete_is_planned_without_touching_source(self):
        result = self.plan(Source({"src/Clock.qml": b"same"}, {}), b"same")
        self.assertEqual(result.conflicts, [])
        self.assertIsNone(result.writes["qml/Clock.qml"])
        self.assertTrue((self.item / "qml/Clock.qml").exists())

    def listed_folder(self, *lines):
        self.config["adapters"] = [{"target": "qml/**/qmldir", "reason": "Ryoku module registry"}, {"target": "qml/qmldir", "reason": "Ryoku module registry"}]
        (self.item / "qml/qmldir").write_text("module port\n" + "".join(line + "\n" for line in lines))

    def test_ryoku_qmldir_follows_files_that_came_moved_and_went(self):
        self.listed_folder("Clock 1.0 Clock.qml", "Gone 1.0 Gone.qml", "Moved 1.0 Moved.qml")
        for name in ("Gone", "Moved"):
            (self.item / f"qml/{name}.qml").write_bytes(b"import QtQuick\nItem { objectName: \"%s\" }\n" % name.encode())
        moved = b"import QtQuick\nItem { objectName: \"Moved\" }\n"
        before = {"src/Clock.qml": b"same", "src/Gone.qml": b"import QtQuick\nItem { objectName: \"Gone\" }\n", "src/Moved.qml": moved}
        after = {"src/Clock.qml": b"same", "src/deep/Moved.qml": moved, "src/deep/State.qml": b"pragma Singleton\nimport QtQuick\nQtObject {}\n"}
        source = Source(before, after, [{"status": "D", "old": "src/Gone.qml", "new": "src/Gone.qml"}, {"status": "R100", "old": "src/Moved.qml", "new": "src/deep/Moved.qml"},
                                        {"status": "A", "old": "src/deep/State.qml", "new": "src/deep/State.qml"}])
        result = self.plan(source, b"same")
        self.assertEqual(result.conflicts, [])
        self.assertEqual(result.writes["qml/qmldir"], b"module port\nClock 1.0 Clock.qml\n")
        self.assertEqual(result.writes["qml/deep/qmldir"], b"module port.deep\nMoved 1.0 Moved.qml\nsingleton State 1.0 State.qml\n")

    def test_a_file_that_still_uses_a_removed_type_is_a_conflict(self):
        self.listed_folder("Clock 1.0 Clock.qml", "Host 1.0 Host.qml")
        (self.item / "qml/Host.qml").write_text("import QtQuick\nItem { Clock {} }\n")
        result = self.plan(Source({"src/Clock.qml": b"same"}, {}), b"same")
        (row,) = result.conflicts
        self.assertEqual((row["kind"], row["target"], row["reason"]), ("broken", "qml/Host.qml", "uses Clock, which upstream removed"))

    def test_licence_change_is_listed_for_review(self):
        result = self.plan(Source({"LICENSE": b"MIT"}, {"LICENSE": b"GPL"}))
        self.assertIn("licence", " ".join(c["reason"] for c in result.conflicts))
        self.assertEqual(result.revision, HEAD)

    def test_authors_and_commit_links_are_kept(self):
        result = self.plan(Source({"src/Clock.qml": b"same"}, {"src/Clock.qml": b"new"}), b"same")
        self.assertEqual(result.commits[0]["author"], "Upstream Contributor")
        self.assertIn("/commit/", result.commits[0]["url"])

    def test_disabled_integration_refuses_updates(self):
        self.config.update(enabled=False, reason="Awaiting repair and owner testing")
        result = self.plan(Source({"src/Clock.qml": b"same"}, {"src/Clock.qml": b"new"}))
        self.assertTrue(result.disabled)
        self.assertFalse(result.writes)
        self.assertEqual(result.commits, [])

    def test_rewritten_upstream_keeps_the_pin(self):
        source = Source({}, {})
        source.ancestor = lambda old, new: False
        result = self.plan(source)
        self.assertIn("history", " ".join(result.blockers))
        self.assertEqual(result.revision, PIN)
        self.assertFalse(result.advanced)

    def test_symlinked_local_parent_is_refused(self):
        outside = self.root / "outside"
        outside.mkdir()
        (self.item / "qml/link").symlink_to(outside, target_is_directory=True)
        self.config["rules"] = [{"from": "src/**", "to": "qml/link/**"}]
        with self.assertRaises(UpstreamError):
            plan_update(self.item, Integration.parse(self.config), {REPO: Source({"src/Clock.qml": b"a"}, {"src/Clock.qml": b"b"})})

    # Shortcuts

    def test_new_global_shortcut_waits_in_the_ledger_and_not_in_the_file(self):
        self.write_json("data/keybindings.json", ledger_with())
        incoming = b'Item {\n GlobalShortcut { name: "override" }\n}\n'
        result = self.plan(Source({"src/Clock.qml": b"Item {}\n"}, {"src/Clock.qml": incoming}), b"Item {}\n")
        self.assertEqual(result.writes["qml/Clock.qml"], incoming)
        (row,) = result.conflicts
        self.assertEqual((row["kind"], row["target"], row["items"]), ("shortcut", "data/keybindings.json", ["global shortcut override in qml/Clock.qml"]))
        ledger = json.loads(result.writes["data/keybindings.json"])
        self.assertEqual([r["status"] for r in ledger["bindings"] if r.get("sourceId")], ["unported"])

    def test_a_shortcut_decided_before_is_not_asked_about_again(self):
        """The ledger names port files, and the bot looked for upstream paths: every changed file was held back."""
        shipped = b'Item {\n IpcHandler { target: "clock" }\n}\n'
        incoming = b'Item {\n Text {}\n\n IpcHandler { target: "clock" }\n}\n'
        from ryostore_tools.keybindings import binding_inventory, reviewed_source
        for path in ("qml/Clock.qml", "src/Clock.qml"):
            with self.subTest(ledger_names=path):
                (row,) = binding_inventory(path, shipped)
                decision = {"id": "upstream-" + row["id"], "sourceId": row["id"], "chord": "", "command": ["qs", "ipc", "call", "clock", "toggle"], "status": "ported", "reason": "Works."}
                self.write_json("data/keybindings.json", ledger_with({"path": path, "sha256": hashlib.sha256(shipped).hexdigest(), "inventory": [row]}, bindings=[decision]))
                result = self.plan(Source({"src/Clock.qml": shipped}, {"src/Clock.qml": incoming}), shipped)
                self.assertEqual(result.conflicts, [])
                self.assertEqual(result.writes["qml/Clock.qml"], incoming)
                # what the pull request's own shortcut check asks for
                self.assertTrue(reviewed_source(json.loads(result.writes["data/keybindings.json"]), "qml/Clock.qml", incoming))

    def test_in_window_shortcut_merges_without_a_decision(self):
        incoming = b'Item {\n Shortcut { sequence: "Ctrl+U" }\n}\n'
        result = self.plan(Source({"src/Clock.qml": b"Item {}\n"}, {"src/Clock.qml": incoming}), b"Item {}\n")
        self.assertEqual(result.conflicts, [])
        self.assertEqual(result.writes["qml/Clock.qml"], incoming)

    def test_platform_chord_registration_is_a_conflict(self):
        for chord in ("Meta+W", "Meta+K", "Super+Tab"):
            with self.subTest(chord=chord):
                content = ('Item {\n Shortcut { sequence: "%s" }\n}\n' % chord).encode()
                result = self.plan(Source({"src/Clock.qml": b"Item {}\n"}, {"src/Clock.qml": content}), b"Item {}\n")
                self.assertIn("platform chord", " ".join(c["reason"] for c in result.conflicts))
                self.assertNotIn("qml/Clock.qml", result.writes)

    def test_compositor_keymap_change_refreshes_the_ledger_on_its_own(self):
        before, after = b"Mod+T { spawn \"term\"; }\n", b"Mod+T { spawn \"term\"; }\nMod+U { spawn \"files\"; }\n"
        from ryostore_tools.keybindings import binding_inventory
        path = "config/keybinds.kdl"
        self.write_json("data/keybindings.json", ledger_with({"path": path, "sha256": hashlib.sha256(before).hexdigest(), "inventory": binding_inventory(path, before)}))
        result = self.plan(Source({path: before}, {path: after}))
        self.assertEqual(result.conflicts, [])
        ledger = json.loads(result.writes["data/keybindings.json"])
        self.assertEqual(ledger["sources"][0]["sha256"], hashlib.sha256(after).hexdigest())
        self.assertIn("data/KEYBINDINGS.md", result.writes)
        self.assertEqual(result.revision, HEAD)

    # Policy

    def test_schema_one_converts_mappings_to_exceptions(self):
        v1 = {"schema": 1, "enabled": True, "reason": "", "repository": REPO, "branch": "main", "revision": PIN, "roots": ["src/"],
              "mappings": {"src/Clock.qml": "qml/Clock.qml"}, "protected": ["qml/desktop/*", "qml/**/qmldir"], "excluded": {"src/Old.qml": "Dropped"},
              "bindingSources": []}
        integration = Integration.parse(v1)
        self.assertEqual(integration.raw["schema"], 2)
        self.assertEqual(integration.raw["exceptions"], {"src/Clock.qml": "qml/Clock.qml"})
        self.assertEqual([a["target"] for a in integration.raw["adapters"]], ["qml/desktop/**", "qml/**/qmldir"])
        self.assertTrue(integration.adapter("qml/desktop/widgets/Clock.qml"))
        self.assertEqual(integration.target("src/Clock.qml"), "qml/Clock.qml")
        self.assertIsNone(integration.target("src/Old.qml"))
        self.assertEqual(integration.revision, PIN)

    def test_schema_two_rules_exceptions_and_wildcards(self):
        self.config["rules"] = [{"from": "themes/*/colors.toml", "to": "data/themes/*/colors.toml"}, {"from": "src/**", "to": "qml/**"}]
        self.config["exceptions"] = {"src/Main.qml": "qml/Host.qml"}
        self.config["upstreams"].append({"repo": "example/hub", "branch": "main", "revision": OLDER, "subdir": "families/iris"})
        self.config["rules"].append({"from": "example/hub:widgets/**", "to": "qml/hub/**"})
        integration = Integration.parse(self.config)
        self.assertEqual(integration.target("src/Main.qml"), "qml/Host.qml")
        self.assertEqual(integration.target("src/a/b/C.qml"), "qml/a/b/C.qml")
        self.assertEqual(integration.target("themes/nord/colors.toml"), "data/themes/nord/colors.toml")
        self.assertIsNone(integration.target("themes/nord/deep/colors.toml"))
        self.assertEqual(integration.target("example/hub:widgets/Clock.qml"), "qml/hub/Clock.qml")
        self.assertEqual(integration.upstream("example/hub").repo_path("widgets/Clock.qml"), "families/iris/widgets/Clock.qml")

    def test_source_map_rejects_escape_and_owned_metadata(self):
        for value in ["../outside", "item.toml", "NOTICE", "data/upstream/integration.json", "qml/../Scene.qml", "data/keybindings.json"]:
            with self.subTest(value=value):
                with self.assertRaises(UpstreamError):
                    Integration.parse(dict(self.config, exceptions={"src/A.qml": value}))
        for rule in [{"from": "src/**", "to": "**"}, {"from": "src/**", "to": "data/upstream/**"}, {"from": "src/*", "to": "qml/**"},
                     {"from": "src/**", "to": "qml/**", "transform": ["exec:rm"]}]:
            with self.subTest(rule=rule):
                with self.assertRaises(UpstreamError):
                    Integration.parse(dict(self.config, rules=[rule]))

    def test_malformed_policy_fields_have_actionable_errors(self):
        for key, value in [("upstreams", [{"repo": [], "branch": "main", "revision": PIN}]), ("upstreams", [{"repo": REPO, "branch": "main", "revision": None}]),
                           ("upstreams", []), ("origin", "fork"), ("exceptions", {"src/A": {}}), ("schema", True), ("excluded", {"src/A": ""}),
                           ("adapters", [{"target": "qml/A.qml"}]), ("budget", {"maxPatchedLines": -1})]:
            with self.subTest(key=key, value=value):
                with self.assertRaises(UpstreamError):
                    Integration.parse(dict(self.config, **{key: value}))
        original = dict(self.config, origin="ryoku-original", upstreams=[], rules=[])
        self.assertEqual(Integration.parse(original).origin, "ryoku-original")

    def test_conflicts_fail_the_check_until_resolved(self):
        self.assertEqual(conflict_problems(self.item), [])
        self.write_json(CONFLICTS, {"schema": 1, "conflicts": [{"path": "src/Clock.qml", "target": "qml/Clock.qml", "reason": "overlapping upstream and local edits"}]})
        problems = conflict_problems(self.item)
        self.assertEqual(len(problems), 1)
        self.assertIn("qml/Clock.qml", problems[0])

    def test_clean_merge_clears_its_previous_conflict(self):
        self.write_json(CONFLICTS, {"schema": 1, "conflicts": [{"path": "src/Clock.qml", "target": "qml/Clock.qml", "reason": "old"}]})
        result = self.plan(Source({"src/Clock.qml": b"same\n"}, {"src/Clock.qml": b"same\nnew\n"}), b"same\n")
        self.assertIsNone(result.writes[CONFLICTS])

    # Status and listing

    def test_resolving_the_ledger_does_not_track_it_as_an_upstream_file(self):
        self.write_json(CONFLICTS, {"schema": 1, "conflicts": [{"path": "data/keybindings.json", "target": "data/keybindings.json", "kind": "shortcut", "reason": "1 new"},
                                                               {"path": "qml/Host.qml", "target": "qml/Host.qml", "kind": "broken", "reason": "uses Clock"}]})
        args = mock.Mock(paths=["data/keybindings.json", "qml/Host.qml"])
        with mock.patch("builtins.print"):
            self.assertEqual(cli.resolve(args, self.item, Integration.parse(self.config)), 0)
        self.assertEqual(json.loads((self.item / LOCK).read_text())["files"], {})
        self.assertFalse((self.item / CONFLICTS).exists())

    def test_offline_status_classes_files_from_the_lock(self):
        self.config["rules"] = [{"from": "src/widgets/**", "to": "qml/widgets/**"}]
        self.config["exceptions"] = {"src/Gone.qml": "qml/Gone.qml"}
        self.config["adapters"] = [{"target": "qml/Host.qml", "reason": "Ryoku entry point"}]
        files = {"qml/Same.qml": b"same\n", "qml/Renamed.qml": b"import inir.x\n", "qml/Edited.qml": b"edited\n", "qml/Extra.qml": b"extra\n",
                 "qml/Host.qml": b"host\n", "qml/widgets/Clock.qml": b"clock\n"}
        (self.item / "qml/widgets").mkdir()
        for relative, data in files.items():
            (self.item / relative).write_bytes(data)
        digest = lambda data: hashlib.sha256(data).hexdigest()
        entry = lambda path, original, transformed=None: {"upstream": REPO, "path": path, "since": PIN, "sha256": digest(original), "transformed": digest(transformed or original)}
        self.write_json(LOCK, {"schema": 1, "files": {"qml/Same.qml": entry("src/Same.qml", b"same\n"),
                                                      "qml/Renamed.qml": entry("src/Renamed.qml", b"import qs.x\n", b"import inir.x\n"),
                                                      "qml/Edited.qml": entry("src/Edited.qml", b"original\n")}})
        report, _ = divergence(self.item, Integration.parse(self.config))
        classes = {target: row["class"] for target, row in report["files"].items()}
        self.assertEqual(classes, {"qml/Same.qml": "identical", "qml/Renamed.qml": "transformed-only", "qml/Edited.qml": "patched",
                                   "qml/Extra.qml": "ryoku-only", "qml/Host.qml": "adapter", "qml/Gone.qml": "dropped",
                                   "qml/widgets/Clock.qml": "unverified"})
        self.assertFalse(report["linesCounted"])

    # Derive on upstream head

    def test_derive_inputs_cover_folders_files_and_globs(self):
        tree = ["modules/dock/Dock.qml", "modules/dock/manifest.json", "modules/lock/Lock.qml", "modulesExtra/A.qml",
                "src/widgets/WidgetRegistry.qml", "src/widgets/faces/clock/Clock.qml", "src/languages/en.json", "src/languages/de.json",
                "assets/colors/nord/dark.json", "assets/colors/nord/deep/x.json", "assets/presets/calm/bar.json",
                "shell.qml", "README.md", "unrelated/File.qml"]
        entries = [{"extractor": "component-folders", "from": "modules", "local": "qml/modules", "folders": {"dock": "dock"}},
                   {"extractor": "serpantinum-widget-registry", "from": "src/widgets/WidgetRegistry.qml", "translations": "src/languages/en.json"},
                   {"extractor": "ambxst-colour-schemes", "from": "assets/colors/*/*.json"},
                   {"extractor": "ambxst-preset-dirs", "from": "assets/presets/*/*.json", "prefix": "x"},
                   {"extractor": "other", "from": "shell.qml"},
                   {"extractor": "second", "from": "example/hub:widgets/A.qml"}]
        self.assertEqual(derive_inputs(entries, tree), {
            "modules/dock/Dock.qml", "modules/dock/manifest.json", "modules/lock/Lock.qml",
            "src/widgets/WidgetRegistry.qml", "src/widgets/faces/clock/Clock.qml", "src/languages/en.json", "src/languages/de.json",
            "assets/colors/nord/dark.json", "assets/presets/calm/bar.json", "shell.qml"})

    def test_component_folders_on_upstream_head_list_new_components(self):
        head = {"modules/dock/Dock.qml": b"Item {}\n", "modules/dock/manifest.json": b'{"name": "Dock", "description": "A dock."}',
                "modules/bar/Bar.qml": b"Item {}\n", "README.md": b"x"}

        class Head:
            def __init__(self):
                self.head = HEAD

            def files(self, revision):
                return {path: ("100644", blob_id(data)) for path, data in head.items()}

            def extract(self, revision, destination, wanted):
                for path in wanted:
                    (destination / path).parent.mkdir(parents=True, exist_ok=True)
                    (destination / path).write_bytes(head[path])
                return destination

        self.config["derive"] = [{"extractor": "component-folders", "from": "modules", "manifest": "manifest.json",
                                  "folders": {"dock": "dock"}, "ignore": {"bar": "The bar is the item's bar entry."}}]
        new, warnings = upstream_new(self.item, Integration.parse(self.config), {REPO: Head()})
        self.assertFalse([w for w in warnings if "failed" in w], warnings)
        self.assertTrue(any("Dock" in entry or "dock" in entry for entry in new), new)

    def test_list_names_every_item_tracking_an_upstream(self):
        for name, config in (("tracked", self.config), ("original", dict(self.config, origin="ryoku-original", upstreams=[], rules=[]))):
            item = self.root / "subshells" / name
            (item / "data/upstream").mkdir(parents=True)
            (item / "item.toml").write_text('id = "%s"\n' % name)
            (item / "data/upstream/integration.json").write_text(json.dumps(config))
        (self.item / "item.toml").write_text('id = "test-shell"\n')
        self.assertEqual(tracked_items(self.root), ["tracked"])


class UpstreamCliTests(unittest.TestCase):
    def test_drafts_target_unstable_dev_unless_told_otherwise(self):
        # main is generated from stable.json and refuses pull requests
        with mock.patch.object(cli, "run", return_value=0) as run:
            self.assertEqual(cli.main(["list"]), 0)
        self.assertEqual(run.call_args.args[0].base, "unstable-dev")


if __name__ == "__main__":
    unittest.main()
