"""Rules for upstream changes behind files Ryoku owns, each from a row an update really left."""
from __future__ import annotations

import json
import unittest

from test_upstream import HEAD, PIN, REPO, Source, UpstreamTests as Base
from ryostore_tools.upstream.merge import plan_update
from ryostore_tools.upstream.model import LOCK, Integration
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


class BrokenRule(CarryTests):
    def setUp(self):
        super().setUp()
        self.put("qml/qmldir", b"Sizes 1.0 Sizes.qml\nSidebar 1.0 Sidebar.qml\n")
        self.put("qml/Sizes.qml", b"Item {}\n")
        self.put("qml/Sidebar.qml", b"Item { Sizes {} }\n")

    def plan_sidebar(self, new):
        before = {"src/Sizes.qml": b"Item {}\n", "src/Sidebar.qml": b"Item { Sizes {} }\n"}
        return self.run_plan(before, {"src/Sidebar.qml": new}, ["qml/**/qmldir", "qml/qmldir"], {"qml/Sidebar.qml": "refused"})

    def test_a_held_file_whose_new_text_drops_the_type_gets_no_second_row(self):
        result = self.plan_sidebar(b"Item { Tokens {} }\n")
        self.assertNotIn("broken", [row["kind"] for row in result.conflicts])
        self.assertIn("qml/Sidebar.qml", [row["file"] for row in result.settled])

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
