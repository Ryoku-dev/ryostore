"""Rules for upstream changes behind files Ryoku owns, each from a row an update really left."""
from __future__ import annotations

import json
import unittest

from test_upstream import HEAD, PIN, REPO, Source, UpstreamTests as Base
from ryostore_tools.upstream.merge import plan_update
from ryostore_tools.upstream.model import LOCK, UNCARRIED, Integration
from ryostore_tools.upstream.report import markdown, record


class CarryTests(Base):
    def run_plan(self, before, after, adapters, held=None):
        self.config["adapters"] = [{"target": target, "reason": "Ryoku's own"} for target in adapters]
        return plan_update(self.item, Integration.parse(self.config), {REPO: Source(before, after)}, held)

    def put(self, path, data):
        target = self.item / path
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_bytes(data)


# The base class's own tests run in test_upstream.py.
for name in [name for name in dir(Base) if name.startswith("test_")]:
    setattr(CarryTests, name, None)


class QmldirRules(CarryTests):
    def test_new_lines_are_added_for_files_the_port_has(self):
        self.put("qml/qmldir", b"HostedPanel 1.0 HostedPanel.qml\n")
        self.put("qml/singletons/Privacy.qml", b"pragma Singleton\n")
        self.put("qml/popouts/PrivacyPopout.qml", b"Item {}\n")
        upstream = b"HostedPanel 1.0 HostedPanel.qml\nPrivacyPopout 1.0 popouts/PrivacyPopout.qml\nsingleton Privacy 1.0 singletons/Privacy.qml\n"
        result = self.run_plan({"src/qmldir": b"HostedPanel 1.0 HostedPanel.qml\n"}, {"src/qmldir": upstream}, ["qml/qmldir"])
        self.assertEqual(result.conflicts, [])
        self.assertEqual(result.writes["qml/qmldir"], upstream)
        self.assertEqual([row["file"] for row in result.settled], ["qml/qmldir"])
        self.assertIn("qml/qmldir", json.loads(result.writes[LOCK])["files"])

    def test_a_line_whose_file_is_missing_keeps_the_row(self):
        self.put("qml/qmldir", b"")
        self.put("qml/Osd.qml", b"Item {}\n")
        upstream = b"Osd 1.0 Osd.qml\nsingleton PluginManager 1.0 plugins/PluginManager.qml\n"
        result = self.run_plan({"src/qmldir": b""}, {"src/qmldir": upstream}, ["qml/qmldir"])
        self.assertEqual(result.writes["qml/qmldir"], b"Osd 1.0 Osd.qml\n")
        self.assertEqual([row["kind"] for row in result.conflicts], ["carry"])

    def test_a_changed_line_ryoku_still_has_is_left_alone(self):
        self.put("qml/qmldir", b"Section 1.0 Section.qml\n")
        self.put("qml/Section.qml", b"Item {}\n")
        result = self.run_plan({"src/qmldir": b"Section 1.0 Section.qml\n"}, {"src/qmldir": b"singleton Section 1.0 Section.qml\n"}, ["qml/qmldir"])
        self.assertNotIn("qml/qmldir", result.writes)
        self.assertEqual([row["kind"] for row in result.conflicts], ["carry"])

    def test_a_held_file_that_lands_later_reaches_every_qmldir(self):
        self.put("qml/qmldir", b"module port\n")
        upstream = b"singleton PluginManager 1.0 plugins/PluginManager.qml\n"
        before = {"src/qmldir": upstream}
        after = {"src/qmldir": upstream, "src/plugins/PluginManager.qml": b"pragma Singleton\nimport QtQuick\nQtObject {}\n"}
        result = self.run_plan(before, after, ["qml/**/qmldir", "qml/qmldir"])
        self.assertEqual(result.writes["qml/qmldir"], b"module port\n" + upstream)
        held = self.run_plan(before, after, ["qml/**/qmldir", "qml/qmldir"], {"qml/plugins/PluginManager.qml": "refused"})
        self.assertNotIn("qml/qmldir", held.writes)


class UncarriedRules(CarryTests):
    def test_a_new_script_nothing_names_is_listed_and_not_asked_about(self):
        after = {"src/scripts/update/cli.py": b"import engine\n", "src/scripts/update/engine.py": b"x = 1\n", "src/scripts/qmldir": b"Gone 1.0 Gone.qml\n"}
        result = self.run_plan({}, after, ["qml/scripts/**"])
        self.assertEqual(result.uncarried, ["qml/scripts/update/cli.py", "qml/scripts/update/engine.py"])
        self.assertEqual([row["target"] for row in result.conflicts], ["qml/scripts/qmldir"])  # qmldirs are exempt
        body = markdown("test-shell", record(result, Integration.parse(self.config), []))
        self.assertIn("2 new upstream files not carried", body)
        self.assertIn("qml/scripts/update/engine.py", body)

    def test_a_new_script_that_something_names_stays_a_row(self):
        after = {"src/Privacy.qml": b'Process { command: ["python3", dir + "/camera_watch.py"] }\n',
                 "src/scripts/camera_watch.py": b"import procs\n", "src/scripts/procs.py": b"x = 1\n"}
        result = self.run_plan({}, after, ["qml/scripts/**"])
        self.assertEqual(result.uncarried, [])
        self.assertEqual(sorted(row["target"] for row in result.conflicts), ["qml/scripts/camera_watch.py", "qml/scripts/procs.py"])

    def later(self, before, after):
        """The run after one that left qml/scripts/watch.py out."""
        self.put(UNCARRIED, b'{"schema": 1, "files": ["qml/scripts/watch.py"]}\n')
        self.put("qml/Privacy.qml", b"Item {}\n")
        before = {"src/Privacy.qml": b"Item {}\n", "src/scripts/watch.py": b"x = 1\n", **before}
        return self.run_plan(before, {**before, **after}, ["qml/scripts/**", "qml/Privacy.qml"])

    def test_the_files_left_out_are_remembered(self):
        result = self.run_plan({}, {"src/scripts/watch.py": b"x = 1\n"}, ["qml/scripts/**"])
        self.assertEqual(json.loads(result.writes[UNCARRIED])["files"], ["qml/scripts/watch.py"])

    def test_a_later_change_that_names_a_left_out_file_gets_it_asked_about(self):
        result = self.later({}, {"src/Privacy.qml": b'Process { command: ["python3", "watch.py"] }\n'})
        self.assertEqual(sorted(row["target"] for row in result.conflicts), ["qml/Privacy.qml", "qml/scripts/watch.py"])
        self.assertIsNone(result.writes[UNCARRIED])

    def test_a_left_out_file_upstream_edits_is_still_not_asked_about(self):
        result = self.later({}, {"src/scripts/watch.py": b"x = 2\n"})
        self.assertEqual((result.conflicts, result.uncarried), ([], []))
        self.assertNotIn(UNCARRIED, result.writes)

    def test_a_left_out_file_upstream_removes_is_forgotten(self):
        self.put(UNCARRIED, b'{"schema": 1, "files": ["qml/scripts/watch.py"]}\n')
        result = self.run_plan({"src/scripts/watch.py": b"x = 1\n"}, {}, ["qml/scripts/**"])
        self.assertEqual(result.conflicts, [])
        self.assertIsNone(result.writes[UNCARRIED])

    def test_a_script_the_port_runs_by_a_computed_name_stays_a_row(self):
        self.put("qml/Updater.qml", b'command: ["bash", root + "/migrations/" + name]\n')
        result = self.run_plan({}, {"src/scripts/migrations/one.sh": b"true\n"}, ["qml/scripts/**"])
        self.assertEqual(result.uncarried, [])

    def test_a_new_file_ryoku_names_as_its_adapter_stays_a_row(self):
        result = self.run_plan({}, {"src/Weather.qml": b"Item {}\n"}, ["qml/Weather.qml"])
        self.assertEqual([row["target"] for row in result.conflicts], ["qml/Weather.qml"])


class AlreadyCarriedRule(CarryTests):
    BASE = b"Singleton {\n  id: root\n  property int code: 1\n  property int wind: 0\n  property int rain: 0\n}\n"
    NEW = BASE.replace(b"code: 1", b"code: 2")

    def test_a_change_the_adapter_already_has_is_settled(self):
        self.put("qml/Weather.qml", self.NEW + b"// Ryoku's own\n")
        result = self.run_plan({"src/Weather.qml": self.BASE}, {"src/Weather.qml": self.NEW}, ["qml/Weather.qml"])
        self.assertEqual(result.conflicts, [])
        self.assertEqual([row["file"] for row in result.settled], ["qml/Weather.qml"])

    def test_the_new_line_somewhere_else_does_not_count(self):
        self.put("qml/Weather.qml", self.BASE + b"Item {\n  property int code: 2\n}\n")
        result = self.run_plan({"src/Weather.qml": self.BASE}, {"src/Weather.qml": self.NEW}, ["qml/Weather.qml"])
        self.assertEqual([row["kind"] for row in result.conflicts], ["carry"])

    def test_the_old_line_still_there_does_not_count(self):
        self.put("qml/Weather.qml", self.NEW + self.BASE)
        result = self.run_plan({"src/Weather.qml": self.BASE}, {"src/Weather.qml": self.NEW}, ["qml/Weather.qml"])
        self.assertEqual([row["kind"] for row in result.conflicts], ["carry"])


class BrokenRule(CarryTests):
    def setUp(self):
        super().setUp()
        self.put("qml/qmldir", b"Sizes 1.0 Sizes.qml\nSidebar 1.0 Sidebar.qml\n")
        self.put("qml/Sizes.qml", b"Item {}\n")
        self.put("qml/Sidebar.qml", b"Item { Sizes {} }\n")

    def plan_sidebar(self, new):
        before = {"src/Sizes.qml": b"Item {}\n", "src/Sidebar.qml": b"Item { Sizes {} }\n"}
        return self.run_plan(before, {"src/Sidebar.qml": new}, ["qml/**/qmldir", "qml/qmldir"], {"qml/Sidebar.qml": "refused"})

    def test_a_held_file_whose_new_text_drops_the_type_says_its_copy_is_broken(self):
        result = self.plan_sidebar(b"Item { Tokens {} }\n")
        (row,) = [row for row in result.conflicts if row["target"] == "qml/Sidebar.qml"]
        self.assertIn("its old copy uses Sizes, which upstream removed", row["also"][-1])
        self.assertIn("its old copy uses Sizes", markdown("test-shell", record(result, Integration.parse(self.config), [])))

    def test_a_removed_file_ryoku_edited_says_its_copy_is_broken(self):
        self.put("qml/Sidebar.qml", b"Item { Sizes {} }\n// Ryoku's own\nRectangle {}\n")
        before = {"src/Sizes.qml": b"Item {}\n", "src/Sidebar.qml": b"Item { Sizes {} }\n"}
        result = self.run_plan(before, {}, ["qml/**/qmldir", "qml/qmldir"])
        (row,) = [row for row in result.conflicts if row["target"] == "qml/Sidebar.qml"]
        self.assertEqual(row["kind"], "removed")
        self.assertIn("its old copy uses Sizes, which upstream removed", row["also"][-1])
        self.assertIn("its old copy uses Sizes", markdown("test-shell", record(result, Integration.parse(self.config), [])))

    def test_a_held_file_that_still_uses_the_type_stays_a_row(self):
        result = self.plan_sidebar(b"Item { Sizes { big: true } }\n")
        self.assertIn("broken", [row["kind"] for row in result.conflicts])


class DanglingCallRule(CarryTests):
    def needs(self, path, text):
        result = self.run_plan({}, {path: text}, [])
        return [(need["kind"], need["name"]) for need in result.needs]

    def test_a_call_to_a_configuration_ryoku_lacks_is_named(self):
        for path, text in (("src/PresetStore.qml", b'command: ["qs", "-c", "ii", "ipc", "call", "preset", "begin"]\n'),
                           ("src/presets.sh", b"#!/bin/sh\nqs -c ii ipc call preset begin\n")):
            self.assertEqual(self.needs(path, text), [("Quickshell configuration", "ii")])

    def test_ryokus_own_configuration_and_a_computed_name_are_not(self):
        self.assertEqual(self.needs("src/A.qml", b'command: ["qs", "-c", "shell", "ipc"]\n// qs -c ii\n'), [])
        self.assertEqual(self.needs("src/b.sh", b'#!/bin/sh\n# qs -c ii\nqs -c "$name" ipc show\n'), [])

    def test_a_program_a_python_script_starts_is_named(self):
        self.assertIn(("program", "gcalcli"), self.needs("src/agenda.py", b'import subprocess\nsubprocess.run(["gcalcli", "agenda"])\n'))


if __name__ == "__main__":
    unittest.main()
