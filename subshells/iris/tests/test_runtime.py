"""What the running shell needs from the merged tree, checked without starting one."""
import json
from pathlib import Path
import re
import tomllib
import unittest

ITEM = Path(__file__).resolve().parents[1]
INIR = ITEM / "qml/inir"


def qml_files():
    return INIR.rglob("*.qml")


class RuntimeContract(unittest.TestCase):
    def test_every_module_import_resolves(self):
        # A family whose panel file imports an absent module (the unlicensed mascot) does not load at all.
        missing = set()
        for path in qml_files():
            for module in re.findall(r"^import inir\.([\w.]+)", path.read_text(), re.M):
                folder = INIR.joinpath(*module.split("."))
                if not ((folder / "qmldir").is_file() or any(folder.glob("*.qml"))):
                    missing.add(f"inir.{module} in {path.relative_to(INIR)}")
        self.assertEqual(sorted(missing), [])

    def test_shell_code_never_ends_the_process(self):
        # Qt.quit() in Ryoku's shell process ends the whole desktop shell. WebWallpaperHost is a process of its own.
        hits = [str(p.relative_to(INIR)) for p in qml_files()
                if p.name != "WebWallpaperHost.qml" and re.search(r"(?m)^(?!\s*//).*\bQt\.quit\b", p.read_text())]
        self.assertEqual(hits, [])

    def test_shell_never_switches_the_file_watcher(self):
        hits = [str(p.relative_to(INIR)) for p in qml_files()
                if re.search(r"Quickshell\.watchFiles\s*=[^=]", p.read_text())]
        self.assertEqual(hits, [])

    def test_directories_are_shimas_own(self):
        source = (INIR / "modules/common/Directories.qml").read_text()
        self.assertIn("property bool ready", source)
        self.assertIn("/ryoku/subshells/iris", source)
        self.assertNotIn("illogical-impulse", source)

    def test_gates_read_the_merged_shell(self):
        # iRiS panels load only if the shell it reads through Host.shellPath("shell.qml") loads families by manifest.
        self.assertIn('"shell.qml": "ShimaShell.qml"', (INIR / "host/Host.qml").read_text())
        self.assertIn("Plugins.part(family.modelData", (INIR / "ShimaShell.qml").read_text())

    def test_iris_is_the_family_when_none_is_chosen(self):
        options = (INIR / "modules/common/ConfigOptions.qml").read_text()
        self.assertIn('property string panelFamily: "iris"', options)
        # A fresh profile that carried Material's panel list showed no iRiS bar; empty is seeded from the family.
        self.assertIn("property list<string> enabledPanels: []", options)

    def test_one_place_lists_a_familys_panels(self):
        # A second list among the defaults left a fresh iRiS profile without the panels only plugin.json names.
        self.assertNotIn("enabledPanels", (INIR / "services/ryoku/RyokuDefaults.js").read_text())
        self.assertIn('Plugins.panels("iris")', (INIR / "RyokuRuntime.qml").read_text())

    def test_a_family_written_by_ryoku_settings_turns_its_panels_on(self):
        source = (INIR / "ShimaShell.qml").read_text()
        self.assertRegex(source, r"on_StoredFamilyChanged:.*_ensureFamilyPanels\(_storedFamily\)")

    def test_ryoku_settings_offers_every_family(self):
        rows = json.loads((ITEM / "data/settings/shima.json").read_text())["pages"][0]["rows"]
        family = next(row for row in rows if row["key"] == "panelFamily")
        installed = {json.loads(p.read_text())["id"]: json.loads(p.read_text())["name"]
                     for p in INIR.glob("modules/*/plugin.json") if json.loads(p.read_text()).get("kind") == "family"}
        self.assertEqual({o["value"]: o["label"] for o in family["options"]}, installed)
        provided = tomllib.loads((ITEM / "item.toml").read_text())["provides"]["settings"]
        self.assertIn("data/settings/shima.json", [c["file"] for c in provided])

    def test_settings_name_ryokus_command(self):
        for folder in ('ii', 'iris', 'waffle'):
            for path in (ITEM / 'qml/inir/modules' / folder).rglob('*.qml'):
                if 'settings' in str(path):
                    with self.subTest(path.name):
                        self.assertNotRegex(path.read_text(), r'inir (ipc|orbit|customWidgets) ')

    def test_a_shown_command_is_one_ryoku_runs(self):
        source = (INIR / "services/deferred/ShellCommands.qml").read_text()
        self.assertIn('return "ryoku-shell ipc call " + words', source)
        self.assertNotIn('return "inir " + words', source)
        self.assertNotIn('"$ inir "', (INIR / "modules/ansi/settings/CommandsView.qml").read_text())

    def test_bug_reports_reach_the_port(self):
        hits = [str(p.relative_to(INIR)) for p in qml_files() if "snowarch/inir/issues" in p.read_text()]
        self.assertEqual(hits, [])

    def test_panel_list_is_settled_when_config_was_ready_first(self):
        source = (INIR / "ShimaShell.qml").read_text()
        completed = source[source.index("    Component.onCompleted: {"):source.index("    function _openBootGreeting")]
        self.assertIn("root._settlePanels", completed)

    def test_kit_lists_every_type_it_carries(self):
        # An earlier port dropped two Material kit types; both sidebars then failed to load.
        kit = INIR / "modules/ii/kit"
        listed = (kit / "qmldir").read_text()
        self.assertEqual([f.name for f in kit.glob("*.qml") if f"{f.name}\n" not in listed], [])
        for name in ("DotGridCanvas", "StyledComboBox"):
            self.assertIn(f"{name} 1.0 {name}.qml", listed)

    def test_bar_alone_seeds_its_panel_list(self):
        # No ShimaShell runs for the bar alone, so a fresh profile would show no bar.
        source = (INIR / "RyokuRuntime.qml").read_text()
        self.assertIn('setNestedValue("enabledPanels"', source)
        self.assertIn('Plugins.panels("iris")', source)

    def test_spotlight_sets_only_properties_the_palette_has(self):
        # One unknown property makes the whole standalone launcher unavailable.
        surface = (ITEM / "qml/components/launcher/spotlight/StandaloneSurface.qml").read_text()
        palette = (INIR / "modules/iris/palette/IrisPalette.qml").read_text() + (INIR / "modules/iris/palette/IrisSearchModel.qml").read_text()
        block = surface[surface.index("IrisPalette {"):]
        for name in re.findall(r"^            (\w+):", block, re.M):
            if name not in ("id", "anchors"):
                self.assertRegex(palette, rf"property \S+ {name}\b")

    def test_one_dock_under_the_complete_subshell(self):
        # Every family draws a dock or a taskbar; unowned, Ryoku's own dock stays up beside it.
        shell = tomllib.loads((ITEM / "item.toml").read_text())["shell"]
        self.assertIn("dock", shell["subshellOwns"])
        self.assertEqual(shell["ownsSetting"]["dock"], "inir.iris.dock.enable")

    def test_part_entries_hand_over_to_the_family(self):
        # A family with no task view has an overview; the sidebar part has no Island to hang from on its own.
        overview = (ITEM / "qml/components/overview/iris-orbit/Main.qml").read_text()
        self.assertIn('familyVerb("taskview", "toggle") ?? GlobalStates.familyVerb("overview", "toggle")', overview)
        sidebar = (ITEM / "qml/components/sidebar/iris-control-center/Main.qml").read_text()
        panel = (INIR / "modules/iris/control/IrisControlCenter.qml").read_text()
        block = sidebar[sidebar.index("IrisControlCenter {"):]
        for name in re.findall(r"^                (\w+):", block[:block.index("}")], re.M):
            if name not in ("id", "anchors"):
                self.assertRegex(panel, rf"property \S+ {name}\b")
        self.assertIn('IrisState.morphOwner === "stage"', panel)
        self.assertIn('IrisState.morphOwner = "stage"', sidebar)

    def test_no_message_names_a_command_of_upstreams(self):
        # There is no `inir` on PATH here, so a person told to run it finds nothing.
        said = re.compile(r'Translation\.tr\("(?:\\.|[^"\\])*?(?:\b[Rr]un:? `?inir [a-z]|the inir command)')
        files = [path for folder in ("modules", "services") for path in sorted((INIR / folder).rglob("*.qml"))
                 if path.name not in ("MascotConfig.qml", "WMascotPage.qml")]
        self.assertEqual([], [path.name for path in files if said.search(path.read_text(errors="replace"))])


if __name__ == "__main__":
    unittest.main()
