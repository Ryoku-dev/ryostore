from __future__ import annotations

import json
from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
sys.path.insert(0, str(Path(__file__).resolve().parent))
from ryostore_tools.upstream import jsonkeys, loads, moves
from ryostore_tools.upstream.merge import merge_bytes
import test_upstream
from test_upstream import Source


class JsonKeys(unittest.TestCase):
    # python's language files: upstream adds guide.plugins right where Ryoku added its own keys
    BASE = b'{\n  "guide": {\n    "about": "About"\n  },\n  "ok": "OK"\n}\n'
    OURS = b'{\n  "guide": {\n    "about": "About",\n    "ryoku": "Ryoku"\n  },\n  "ok": "OK"\n}\n'

    def test_both_sides_keys_are_in_and_ryokus_text_is_not_reserialised(self):
        theirs = self.BASE.replace(b'"About"\n', b'"About",\n    "plugins": {\n      "title": "Plugins"\n    }\n')
        merged = merge_bytes(self.BASE, self.OURS, theirs, "src/assets/languages/en.json")
        self.assertEqual(merged.places, [])
        self.assertEqual(len(merged.settled), 1)
        value = json.loads(merged.content)["guide"]
        self.assertEqual((value["ryoku"], value["plugins"]["title"]), ("Ryoku", "Plugins"))
        for line in self.OURS.splitlines():
            self.assertIn(line.rstrip(b","), merged.content)

    def test_one_key_changed_two_ways_stays_open(self):
        ours, theirs = (self.BASE.replace(b'"OK"', value) for value in (b'"Yes"', b'"Fine"'))
        self.assertIsNone(jsonkeys.merge(self.BASE, ours, theirs))
        self.assertEqual(len(merge_bytes(self.BASE, ours, theirs, "en.json").places), 1)

    def test_a_key_ryoku_deleted_and_upstream_edits_stays_open(self):
        self.assertIsNone(jsonkeys.merge(self.BASE, b'{"guide": {"about": "About"}}',
                                         self.BASE.replace(b'"OK"', b'"Fine"')))

    def test_a_key_upstream_removed_goes(self):
        merged = jsonkeys.merge(b'{"a": 1, "b": 2}', b'{"a": 1, "b": 2, "c": 3}', b'{"a": 1}')
        self.assertEqual(merged, b'{"a": 1, "c": 3}')


class Around(unittest.TestCase):
    def test_lines_added_beside_ryokus_change_come_in(self):
        base = b"Item {\n    readonly property real barOpacity: ThemeBackend.elementOpacity\n}\n"
        ours = base.replace(b"ThemeBackend.elementOpacity", b"Theme.opacity")
        theirs = base.replace(b"    readonly", b"    property real maxLength: Infinity\n    readonly")
        merged = merge_bytes(base, ours, theirs, "qml/bar/BarModule.qml")
        self.assertEqual(merged.places, [])
        self.assertEqual(merged.content, ours.replace(b"    readonly", b"    property real maxLength: Infinity\n    readonly"))

    def test_two_inserts_at_one_point_stay_open(self):
        base = b"Item {\n}\n"
        merged = merge_bytes(base, b"Item {\n    property int a: 1\n}\n", b"Item {\n    property int b: 2\n}\n", "a.qml")
        self.assertEqual(len(merged.places), 1)

    def test_a_dropped_typeof_guard_keeps_ryokus_lines(self):
        base = b'source: (typeof Caching !== "undefined" && Caching.dir)\n'
        ours, theirs = base.replace(b"Caching.dir)", b"Paths.dir)"), b"source: (Caching.dir)\n"
        self.assertEqual(merge_bytes(base, ours, theirs, "a.qml").content, ours)


class TwiceDeclared(unittest.TestCase):
    ONE = b"Item {\n    Rectangle {\n        id: btnShape\n    }\n}\n"

    def test_two_items_with_one_id_are_refused(self):
        # python FlipIcon.qml: upstream's rebuilt button landed beside Ryoku's
        merged = self.ONE.replace(b"}\n}\n", b"}\n    Rectangle {\n        id: btnShape\n    }\n}\n")
        self.assertEqual(loads.repeats("FlipIcon.qml", merged, self.ONE, self.ONE), ["btnShape"])

    def test_an_id_in_another_component_is_fine(self):
        merged = self.ONE.replace(b"}\n}\n", b"}\n    Component {\n        Rectangle {\n            id: btnShape\n        }\n    }\n}\n")
        self.assertEqual(loads.repeats("FlipIcon.qml", merged, self.ONE, self.ONE), [])

    def test_a_binding_both_sides_added_is_not_written_twice(self):
        base = b'Item {\n    color: "a"\n}\n'
        ours = b'Item {\n    color: "r"\n    radius: 8\n}\n'
        theirs = b'Item {\n    color: "a"\n    radius: 4\n}\n'
        merged = merge_bytes(base, ours, theirs, "qml/X.qml")
        self.assertEqual(loads.repeats("qml/X.qml", merged.content, ours, theirs), ["radius"])
        # once per object is normal, also beside a declared property of that name and in another object
        fine = b'Item {\n    property int radius\n    radius: 4\n    Item {\n        radius: 8\n        id: a\n    }\n}\n'
        self.assertEqual(loads.repeats("qml/X.qml", fine, b"", b""), [])


class Gone(unittest.TestCase):
    BASE = b'Item {\n    command: ["hyprctl", "switchxkblayout"]\n    running: true\n}\n'
    OURS = b"Item {\n    onClicked: Wm.cycleKeyboardLayout()\n}\n"

    def test_an_edit_to_a_line_the_port_no_longer_has_stays_out(self):
        merged = merge_bytes(self.BASE, self.OURS, self.BASE.replace(b'"switchxkblayout"', b'"switchxkblayout", "--"'), "a.qml")
        self.assertEqual((merged.places, merged.content), ([], self.OURS))

    def test_growth_counts_as_an_insert(self):
        theirs = self.BASE.replace(b'"switchxkblayout"]\n', b'"switchxkblayout", "--"]\n    onExited: refresh()\n')
        self.assertEqual(len(merge_bytes(self.BASE, self.OURS, theirs, "a.qml").places), 1)

    def test_an_edit_to_a_line_ryoku_rewrote_stays_open(self):
        ours = self.BASE.replace(b'"switchxkblayout"', b'"nextlayout"')
        merged = merge_bytes(self.BASE, ours, self.BASE.replace(b'"switchxkblayout"', b'"switchlayout"'), "a.qml")
        self.assertEqual(len(merged.places), 1)

    def test_a_rewrite_of_the_same_property_stays_open(self):
        base = b"Item {\n    color: Appearance.colors.colLayer0\n    visible: true\n}\n"
        ours = b"Item {\n    color: Theme.base\n}\n"
        self.assertEqual(len(merge_bytes(base, ours, base.replace(b"colLayer0", b"colLayer1"), "a.qml").places), 1)


class Removed(unittest.TestCase):
    # ii-p3drovfx settings tabs: upstream removed them and Ryoku had only added imports
    setUp = test_upstream.UpstreamTests.setUp
    plan = test_upstream.UpstreamTests.plan
    write_json = test_upstream.UpstreamTests.write_json
    OLD = b'Item {\n    text: "a \xe2\x80\x94 b"\n}\n'

    def removed(self, ours: bytes, user: bytes = b""):
        (self.item / "qml/User.qml").write_bytes(user or b"Item {}\n")
        return self.plan(Source({"src/Clock.qml": self.OLD}, {}), ours)

    def test_a_removed_file_with_only_imports_and_escapes_of_ryokus_goes(self):
        result = self.removed(b'import "../x"\n' + self.OLD.replace(b"\xe2\x80\x94", b"\\u2014"))
        self.assertEqual((result.conflicts, result.writes["qml/Clock.qml"]), ([], None))
        self.assertIn("is gone", result.settled[0]["how"])

    def test_a_removed_file_something_still_uses_stays(self):
        result = self.removed(b'import "../x"\n' + self.OLD, b"Item {\n    Clock {}\n}\n")
        self.assertNotIn("qml/Clock.qml", result.writes)
        self.assertIn("removed", [row["kind"] for row in result.conflicts])

    def test_a_removed_file_with_an_edit_of_ryokus_stays(self):
        result = self.removed(self.OLD.replace(b"a ", b"Ryoku "))
        self.assertEqual([row["kind"] for row in result.conflicts], ["removed"])


    def test_a_type_with_its_own_name_in_the_qmldir_is_searched_by_it(self):
        (self.item / "qml/qmldir").write_bytes(b"singleton Time Clock.qml\n")
        (self.item / "qml/User.qml").write_bytes(b"Item { text: Time.now }\n")
        (self.item / "qml/Clock.qml").write_bytes(self.OLD)
        self.assertEqual(moves.unused(self.item, {"qml/Clock.qml"}, {}), set())


class Moved(unittest.TestCase):
    def test_imports_ryoku_added_follow_a_moved_file(self):
        base = b'import "../modules/common"\nItem {}\n'
        ours = b'import "../modules/common"\nimport "."\nimport "./emailService"\nItem {}\n'
        moved = moves.rebase_imports(ours, base, "qml/services/A.qml", "qml/services/calendar/A.qml", lambda place: True)
        self.assertEqual(moved, b'import "../modules/common"\nimport ".."\nimport "../emailService"\nItem {}\n')

    def test_an_import_that_names_nothing_is_left_alone(self):
        ours = b'import "./gone"\nItem {}\n'
        self.assertEqual(moves.rebase_imports(ours, b"Item {}\n", "qml/a/A.qml", "qml/b/A.qml", lambda place: False), ours)


if __name__ == "__main__":
    unittest.main()
