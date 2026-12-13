"""Tansu's public component and compatibility contract."""
import json
from pathlib import Path
import re
import tomllib
import unittest

ITEM = Path(__file__).resolve().parents[1]
QML = ITEM / "qml"
COMPONENTS = {
    "dock": "tansu-dock",
    "osd": "tansu-osd",
    "notification": "tansu-notification",
    "polkit": "tansu-polkit",
    "lockscreen": "tansu-lock",
    "overview": "tansu-overview",
    "cheatsheet": "tansu-cheatsheet",
    "recording": "tansu-recording",
    "powerMenu": "tansu-power",
    "wallpaperPicker": "tansu-wallpapers",
}
CONTROLLERS = {"overview", "cheatsheet", "powerMenu", "wallpaperPicker"}
RYOKU_TARGETS = {"shell", "desktop", "visualizer", "stage-settings", "keypresses", "camera", "phone", "hub", "kit"}


def code(path):
    """The file without comments or regular-expression literals (upstream labels and notes, never run)."""
    text = path.read_text(errors="replace")
    if path.suffix == ".sh":
        return re.sub(r"(?m)^\s*#.*$", "", text)
    text = re.sub(r"/\*.*?\*/", "", text, flags=re.S)
    text = re.sub(r"(?m)(^|[^:\"'\\])//[^\n]*", r"\1", text)
    return re.sub(r"([(,=]\s*)/(?:\\.|[^/\n])+/[a-z]*", r"\1", text)


class ComponentContract(unittest.TestCase):
    def setUp(self):
        self.item = tomllib.loads((ITEM / "item.toml").read_text())

    def test_entries_exist_and_the_bar_stands_alone(self):
        shell = self.item["shell"]
        self.assertEqual(shell["barEntry"], "qml/components/bar/tansu/Main.qml")
        self.assertNotEqual(shell["entry"], shell["barEntry"])
        self.assertTrue(shell["standaloneBar"])
        self.assertEqual(shell["subshellOwns"], ["notifications"])
        self.assertTrue(shell["settings"]["requiresSubshell"])
        launcher, = self.item["provides"]["launcher"]
        for entry in (shell["entry"], shell["barEntry"], launcher["entry"], launcher["preview"]):
            self.assertTrue((ITEM / entry).is_file(), entry)

    def test_every_part_has_a_component_folder(self):
        for kind, ident in COMPONENTS.items():
            folder = QML / "components" / kind / ident
            self.assertTrue((folder / "Main.qml").is_file(), ident)
            self.assertTrue((folder / "component.toml").is_file(), ident)

    def test_controllers_follow_the_controller_contract(self):
        for kind in CONTROLLERS:
            text = (QML / "components" / kind / COMPONENTS[kind] / "Main.qml").read_text()
            self.assertIn("readonly property bool shown", text, kind)
            for function in ("show(mon)", "hide()", "toggle(mon)", "stateDump()"):
                self.assertIn("function " + function, text, f"{kind} {function}")
        launcher = (QML / "components/launcher/tansu-phone/Main.qml").read_text()
        for function in ("show(mon)", "hide()", "toggle(mon)", "stateDump()"):
            self.assertIn("function " + function, launcher)

    def test_default_preset_selects_every_part(self):
        preset = json.loads((ITEM / "data/presets/tansu-default.json").read_text())
        expected = dict(COMPONENTS, bar="tansu", launcher="tansu-phone")
        self.assertEqual(preset["components"], expected)
        self.assertEqual(preset["settings"], {})

    def test_downloads_open_on_a_current_measurement(self):
        self.assertNotIn("downloadPaused", self.item)
        record = json.loads((ITEM.parents[1] / "measurements/tansu.json").read_text())
        self.assertEqual(record["version"], self.item["version"])
        self.assertTrue(self.item.get("official"))
        self.assertNotIn("requires", self.item)

    def test_ipc_targets_never_take_ryoku_names(self):
        for path in QML.rglob("*.qml"):
            for block in re.findall(r"IpcHandler\s*\{[^{}]*?\btarget:([^\n]*)", path.read_text()):
                for target in re.findall(r'"([^"]*)"', block):
                    if target:
                        self.assertNotIn(target, RYOKU_TARGETS, path)

    def test_no_compositor_calls_outside_the_wm_facade(self):
        for path in list(QML.rglob("*.qml")) + list(QML.rglob("*.js")) + list(QML.rglob("*.sh")):
            if "compat/wm" in path.as_posix():
                continue
            self.assertNotRegex(code(path), r"\bhyprctl\b|^\s*import\s+Quickshell\.Hyprland\b|NIRI_SOCKET|systemctl", path)

    def test_component_imports_do_not_reach_sibling_entries(self):
        bar = (QML / "components/bar/tansu/Main.qml").read_text()
        launcher = (QML / "components/launcher/tansu-phone/Main.qml").read_text()
        self.assertNotIn("QuickPanel {", bar)
        self.assertNotIn("LauncherFace {", bar)
        self.assertNotIn("QuickPanel {", launcher)
        self.assertNotIn("Bar {", launcher)


if __name__ == "__main__":
    unittest.main()
