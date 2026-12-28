from __future__ import annotations

import json
from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from ryostore_tools.upstream import jsonkeys, loads
from ryostore_tools.upstream.merge import merge_bytes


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


class TwiceDeclared(unittest.TestCase):
    ONE = b"Item {\n    Rectangle {\n        id: btnShape\n    }\n}\n"

    def test_two_items_with_one_id_are_refused(self):
        # python FlipIcon.qml: upstream's rebuilt button landed beside Ryoku's
        merged = self.ONE.replace(b"}\n}\n", b"}\n    Rectangle {\n        id: btnShape\n    }\n}\n")
        self.assertEqual(loads.repeats("FlipIcon.qml", merged, self.ONE, self.ONE), ["btnShape"])

    def test_an_id_in_another_component_is_fine(self):
        merged = self.ONE.replace(b"}\n}\n", b"}\n    Component {\n        Rectangle {\n            id: btnShape\n        }\n    }\n}\n")
        self.assertEqual(loads.repeats("FlipIcon.qml", merged, self.ONE, self.ONE), [])


if __name__ == "__main__":
    unittest.main()
