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

    def test_enhancement_is_owned_by_the_full_catalogue_bundle(self):
        manifest = json.loads((ITEM / "manifest.json").read_text())
        runtime = (ITEM / "qml/gokko/runtime/Runtime.qml").read_text()
        self.assertIn('Qt.resolvedUrl("../enhanced/Enhanced.qml")', runtime)
        self.assertNotIn("Shells.gokkoEnhancement", runtime)
        module = ITEM / "qml/gokko/enhanced"
        installed = set(manifest["parts"]["desktop"]["files"]) | set(manifest["parts"]["core"]["files"])
        for file in module.iterdir():
            if file.is_file():
                self.assertTrue(str(file.relative_to(ITEM)) in installed, str(file.relative_to(ITEM)))
            if file.suffix == ".qml":
                self.assertNotIn('import "../../../', file.read_text())
                self.assertNotIn('Bus.call("weather.city"', file.read_text())
        self.assertIn("singleton CityWeather 1.0 CityWeather.qml", (module / "qmldir").read_text())
        self.assertTrue((module / "LICENSE").is_file())
        self.assertTrue((module / "LICENSE-MacShell").is_file())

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

    def test_settings_only_exposes_supported_pages(self):
        dock = (ITEM / "qml/macshell/MacDock.qml").read_text()
        sidebar = dock.split("readonly property var panes: [", 1)[1].split("readonly property var filtered:", 1)[0]
        pages = re.findall(r'id: "([^"]+)"', sidebar)
        self.assertEqual(pages, ["general", "appearance", "wallpaper", "displays", "dock",
                                "menubar", "controlcenter", "notifications", "sound", "focus",
                                "mouse", "trackpad", "apps", "about"])
        about = dock.split("id: paneAbout", 1)[1]
        self.assertNotIn('title: I18n.tr("Open configuration folder")', about)
        self.assertNotIn('title: I18n.tr("Configuration")', about)
        bar = (ITEM / "qml/macshell/MacBar.qml").read_text()
        self.assertNotIn('root.openSettings("wifi")', bar)
        self.assertNotIn('root.openSettings("bluetooth")', bar)
        desktop = (ITEM / "qml/macshell/Desktop.qml").read_text()
        self.assertNotIn('openPrefs("widgets")', desktop)

    def test_shared_glass_backdrop_is_neutral_while_loading(self):
        card = (ITEM / "qml/macshell/CardWidget.qml").read_text()
        backdrop = card.split("id: backdrop", 1)[1].split("ShaderEffectSource", 1)[0]
        self.assertIn('color: w.dark ? "#363636" : "#e5e5e5"', backdrop)
        for colour in ("#2f6bff", "#b44cff", "#ff8a3d"):
            self.assertNotIn(colour, backdrop)
        self.assertIn("gl.recap(); settle.restart();", backdrop)

    def test_spotlight_glass_shows_the_windows_behind_it(self):
        bar = (ITEM / "qml/macshell/MacBar.qml").read_text()
        spotlight = bar[bar.index("id: spotWin"):]
        self.assertRegex(spotlight, r"id: spotBackdrop\s+active: root\.liquidActive")
        self.assertEqual(spotlight.count("GGlass { anchors.fill: parent; gx: spg;"), 6)
        # the widget material samples the wallpaper only
        self.assertNotIn("WidgetMaterial.qml", bar)

    def test_menu_bar_has_no_background_surface(self):
        bar = (ITEM / "qml/macshell/MacBar.qml").read_text()
        self.assertNotIn("id: barGlassStrip", bar)
        self.assertNotIn("id: barBgWin", bar)
        self.assertNotIn("id: barFeather", bar)
        self.assertNotIn("root.barGlass", bar)
        self.assertIn('color: "transparent"', bar.split("id: barBg", 1)[1].split("MouseArea", 1)[0])
        dock = (ITEM / "qml/macshell/MacDock.qml").read_text()
        self.assertNotIn('title: I18n.tr("Liquid Glass bar")', dock)
        self.assertNotIn('title: I18n.tr("Bar background")', dock)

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

    def test_network_rounds_listen_before_they_poll(self):
        """#297: asking nmcli and bluetoothctl every 6 s was about 176 programs a minute."""
        bar = (ITEM / "qml/macshell/MacBar.qml").read_text()
        for watch, refresh in (("wifiWatch", "refreshWifi"), ("btWatch", "refreshBt")):
            self.assertIn(f"EventWatch {{ id: {watch};", bar)
            self.assertRegex(bar, rf"interval: {watch}\.alive \? 60000 : 6000;[^\n]*root\.{refresh}\(\)")
        self.assertTrue((ITEM / "qml/macshell/EventWatch.qml").is_file())
        manifest = (ITEM / "manifest.json").read_text()
        self.assertIn("qml/macshell/EventWatch.qml", manifest)

    def test_full_bundle_identity_owns_icon_changes(self):
        script = (ITEM / "bin" / "gokko-icons.py").read_text()
        self.assertIn("get('subshell')", script)
        self.assertNotIn("get('barStyle')", script)


if __name__ == "__main__":
    unittest.main()
