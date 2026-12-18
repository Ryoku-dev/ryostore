"""Gokko's public package contract; runtime behaviour needs the nested-compositor lab."""
import json
import pathlib
import re
import tomllib
import unittest

ITEM = pathlib.Path(__file__).resolve().parents[1]


class ComponentContract(unittest.TestCase):
    def setUp(self):
        self.item = tomllib.loads((ITEM / "item.toml").read_text())
        self.integration = json.loads((ITEM / "data/upstream/integration.json").read_text())

    def test_every_part_has_its_entry(self):
        shell = self.item["shell"]
        self.assertNotEqual(shell["entry"], shell["barEntry"])
        self.assertTrue((ITEM / shell["barEntry"]).is_file())
        for kind, rows in self.item["provides"].items():
            for row in rows:
                self.assertTrue(row["id"].startswith("gokko-"), row["id"])
                for key in ("entry", "file", "roster", "widget", "preview"):
                    if key in row:
                        self.assertTrue((ITEM / row[key]).is_file(), f"{kind}: {row[key]}")

    def test_default_preset_selects_every_part(self):
        preset = json.loads((ITEM / "data/presets/gokko-default.json").read_text())
        components = preset["components"]
        self.assertEqual(components.pop("bar"), "gokko")
        provided = {kind: rows[0]["id"] for kind, rows in self.item["provides"].items()
                    if kind not in ("preset", "desktopWidgets")}
        self.assertEqual(components, provided)

    def test_seam_types_resolve(self):
        qmldir = (ITEM / "qml/macshell/qmldir").read_text().split("\n")
        singletons, types = set(), set()
        for line in filter(None, qmldir):
            words = line.split()
            (singletons if words[0] == "singleton" else types).add(words[-3])
            self.assertTrue((ITEM / "qml/macshell" / words[-1]).is_file(), words[-1])
        self.assertEqual(singletons, {"Hyprland", "MacHost"})
        self.assertEqual(types, {"ScreenGeom", "DesktopWatch"})

    def test_forget_goes_through_ryoku(self):
        dock = (ITEM / "qml/macshell/MacDock.qml").read_text()
        self.assertIn("MacHost.forgetWifi(", dock)
        self.assertIn("MacHost.forgetDevice(", dock)
        host = (ITEM / "qml/macshell/ryoku/MacHost.qml").read_text()
        self.assertNotIn("nmcli", host)
        self.assertNotIn("bluetoothctl", host)

    def test_upstream_files_never_name_the_compositor(self):
        banned = re.compile(r"^[ \t]*import[ \t]+Quickshell\.Hyprland\b|\bhyprctl\b|\bsystemctl\b", re.MULTILINE)
        comment = re.compile(r"//[^\n]*")
        for path in (ITEM / "qml").rglob("*.qml"):
            text = comment.sub("", path.read_text())
            self.assertIsNone(banned.search(text), path.relative_to(ITEM))

    def test_apple_marks_are_replaced_by_the_ryoku_logo(self):
        self.assertIn("MacShell/apple-logo-*.svg", self.integration["identityExclusions"])
        for colour, fill in (("white", "#ffffff"), ("black", "#000000")):
            svg = (ITEM / f"qml/macshell/apple-logo-{colour}.svg").read_text()
            self.assertIn('viewBox="0 0 814 1000"', svg)
            self.assertEqual(set(re.findall(r'fill="(#[0-9a-f]{6})"', svg)), {fill})
            self.assertTrue(any(a["target"] == f"qml/macshell/apple-logo-{colour}.svg"
                                for a in self.integration["adapters"]))

    def test_ipc_targets_carry_the_item_prefix(self):
        for path in (ITEM / "qml").rglob("*.qml"):
            for target in re.findall(r'^\s*target:\s*"([^"]+)"', path.read_text(), re.MULTILINE):
                self.assertTrue(target.startswith("macshell-"), f"{path.relative_to(ITEM)}: {target}")

    def test_full_bundle_identity_owns_icon_changes(self):
        script = (ITEM / "bin" / "gokko-icons.py").read_text()
        self.assertIn("get('subshell')", script)
        self.assertNotIn("get('barStyle')", script)


if __name__ == "__main__":
    unittest.main()
