from __future__ import annotations

import json
from pathlib import Path
import unittest

from test_build import TreeTest, write
from test_fontlicence import sfnt
from ryostore_tools.catalogue import CatalogueError, generate_category
from ryostore_tools.parts import Closure, glob_files, path_matches, singleton_problems


ROSTER = [
    {"id": "clock", "prefix": "kitClock", "label": "Kit Clock", "icon": "schedule", "kind": "face", "sizes": [], "face": "faces/Clock.qml"},
    {"id": "notes", "prefix": "kitNotes", "label": "Kit Notes", "kind": "face", "sizes": []},
]


class PartsTest(TreeTest):
    """An item `kit` with a bar, a dock, a widget set and a module, built through generate_category."""

    def setUp(self) -> None:
        super().setUp()
        self.item = self.tree.add("subshells", "kit")
        toml = self.item / "item.toml"
        toml.write_text(toml.read_text().replace("modules = []\n", 'modules = ["kit"]\nbarEntry = "qml/bar/Main.qml"\nstandaloneBar = true\n'))
        files = {
            # the bar: a folder import, a same-folder type, a .js import, a module import and literals
            "qml/bar/Main.qml": 'import QtQuick\nimport kit\nimport "../lib"\nimport "helpers.js" as Helpers\n'
                                'Item {\n    BarButton {}\n    Gauge { value: State.level }\n'
                                '    Image { source: Qt.resolvedUrl("../assets/bar.svg") }\n'
                                '    Loader { source: "../extra/Panel.qml" }\n'
                                '    // Gauge2 {} is a comment, "../assets/unused.svg" too\n}\n',
            "qml/bar/BarButton.qml": "import QtQuick\nItem {}\n",
            "qml/bar/Lonely.qml": "import QtQuick\nItem {}\n",
            "qml/bar/helpers.js": '.pragma library\n.import "../lib/math.js" as M\nfunction f() { return M.g() }\n',
            "qml/lib/qmldir": "Gauge 1.0 GaugeImpl.qml\n",
            "qml/lib/GaugeImpl.qml": "import QtQuick\nItem { property real value }\n",
            "qml/lib/Gauge2.qml": "import QtQuick\nItem {}\n",
            "qml/lib/math.js": ".pragma library\nfunction g() { return 1 }\n",
            "qml/kit/qmldir": "module kit\nsingleton State 1.0 State.qml\n",
            "qml/kit/State.qml": "pragma Singleton\nimport QtQuick\nQtObject { property real level: 1 }\n",
            "qml/kit/Other.qml": "import QtQuick\nItem {}\n",
            "qml/assets/bar.svg": "<svg/>\n",
            "qml/assets/unused.svg": "<svg/>\n",
            "qml/extra/Panel.qml": "import QtQuick\nItem {}\n",
            # the dock: a component folder found without a row
            "qml/components/dock/kit-dock/Main.qml": 'import QtQuick\nimport "../../../lib"\nItem { Gauge {} }\n',
            # the widget set: the roster names a face beside the widget
            "qml/components/desktopWidgets/kit-widgets/Widget.qml": "import QtQuick\nItem { property string faceId }\n",
            "qml/components/desktopWidgets/kit-widgets/faces/Clock.qml": "import QtQuick\nItem {}\n",
            "qml/components/desktopWidgets/kit-widgets/options/KitClockOptions.qml": "import QtQuick\nItem {}\n",
            "data/widgets/roster.json": json.dumps(ROSTER, indent=2) + "\n",
            "data/fonts/kit.ttf": sfnt({13: "OFL"}).decode(),
            "NOTICE": "Notice\n",
        }
        for relative, text in files.items():
            write(self.item / relative, text)
        self.append('''
[[provides.desktopWidgets]]
id = "kit-widgets"
name = "Kit Widgets"
roster = "data/widgets/roster.json"
widget = "qml/components/desktopWidgets/kit-widgets/Widget.qml"
options = "qml/components/desktopWidgets/kit-widgets/options"
''')

    def append(self, text: str) -> None:
        toml = self.item / "item.toml"
        toml.write_text(toml.read_text() + text)

    def shell(self, text: str) -> None:
        toml = self.item / "item.toml"
        toml.write_text(toml.read_text().replace("[shell]\n", f"[shell]\n{text}", 1))

    def built(self) -> tuple[dict, dict]:
        outputs = generate_category(self.root, "subshells")
        manifest = json.loads(outputs[self.item / "manifest.json"])
        registry = json.loads(outputs[self.root / "subshells/registry.json"])["subshells"][0]
        return manifest, registry

    def test_bar_closure_follows_imports_types_qmldir_js_and_literals(self) -> None:
        manifest, _ = self.built()
        self.assertEqual(manifest["parts"]["bar"]["files"], [
            "qml/assets/bar.svg",
            "qml/bar/BarButton.qml",
            "qml/bar/Main.qml",
            "qml/bar/helpers.js",
            "qml/extra/Panel.qml",
            "qml/kit/State.qml",
            "qml/lib/GaugeImpl.qml",
            "qml/lib/math.js",
            "qml/lib/qmldir",
        ])

    def test_core_holds_credit_module_qmldirs_and_shared(self) -> None:
        self.shell('shared = ["data/fonts"]\n')
        manifest, _ = self.built()
        self.assertEqual(manifest["parts"]["core"]["files"], [
            "LICENSE", "NOTICE", "README.md", "data/fonts/kit.ttf", "item.toml", "qml/kit/qmldir",
        ])
        for key, part in manifest["parts"].items():
            if key != "core":
                self.assertFalse(set(part["files"]) & set(manifest["parts"]["core"]["files"]), key)

    def test_widget_part_holds_roster_faces_and_options(self) -> None:
        manifest, _ = self.built()
        self.assertEqual(manifest["parts"]["desktopWidgets/kit-widgets"]["files"], [
            "data/widgets/roster.json",
            "qml/components/desktopWidgets/kit-widgets/Widget.qml",
            "qml/components/desktopWidgets/kit-widgets/faces/Clock.qml",
            "qml/components/desktopWidgets/kit-widgets/options/KitClockOptions.qml",
        ])
        self.assertEqual(manifest["parts"]["dock/kit-dock"]["files"], [
            "qml/components/dock/kit-dock/Main.qml", "qml/lib/GaugeImpl.qml", "qml/lib/qmldir",
        ])

    def test_desktop_is_every_file_and_bytes_include_core(self) -> None:
        manifest, registry = self.built()
        sizes = {row["destination"]: row["size"] for row in manifest["files"]}
        core = manifest["parts"]["core"]
        self.assertEqual(sorted(core["files"] + manifest["parts"]["desktop"]["files"]), sorted(sizes))
        self.assertEqual(core["bytes"], sum(sizes[path] for path in core["files"]))
        for key, part in manifest["parts"].items():
            if key != "core":
                self.assertEqual(part["bytes"], core["bytes"] + sum(sizes[path] for path in part["files"]), key)
                self.assertEqual(registry["parts"][key], {"bytes": part["bytes"], "files": len(part["files"]) + len(core["files"]), "name": registry["parts"][key]["name"]})
        self.assertEqual(sorted(registry["parts"]), ["bar", "desktop", "desktopWidgets/kit-widgets", "dock/kit-dock"])
        self.assertEqual(registry["parts"]["desktopWidgets/kit-widgets"]["name"], "Kit Widgets")
        self.assertEqual(registry["parts"]["bar"]["name"], "Test Item")
        self.assertEqual(registry["widgets"], {"kit-widgets": [
            {"id": "clock", "label": "Kit Clock", "icon": "schedule"},
            {"id": "notes", "label": "Kit Notes", "icon": ""},
        ]})

    def test_computed_path_needs_a_declared_glob(self) -> None:
        write(self.item / "qml/bar/Faces.qml", 'import QtQuick\nLoader { property string name; source: "../faces/" + name + ".qml" }\n')
        write(self.item / "qml/faces/A.qml", "import QtQuick\nItem {}\n")
        write(self.item / "qml/faces/B.qml", "import QtQuick\nItem {}\n")
        main = self.item / "qml/bar/Main.qml"
        main.write_text(main.read_text().replace("    BarButton {}", "    BarButton {}\n    Faces {}"))
        self.assertFails("subshells", r"subshells/kit/qml/bar/Faces.qml:2: .* may load each of qml/faces/A.qml, qml/faces/B.qml, which part 'bar' does not hold; .*barInclude")
        self.shell('barInclude = ["qml/faces"]\n')
        manifest, _ = self.built()
        self.assertIn("qml/faces/A.qml", manifest["parts"]["bar"]["files"])
        self.assertNotIn("qml/faces/A.qml", manifest["parts"]["dock/kit-dock"]["files"])

    def test_row_include_adds_files_and_leaves_the_manifest_row(self) -> None:
        write(self.item / "qml/components/dock/kit-dock/component.toml", 'include = ["qml/extra"]\n')
        manifest, _ = self.built()
        self.assertIn("qml/extra/Panel.qml", manifest["parts"]["dock/kit-dock"]["files"])
        self.assertNotIn("include", manifest["shell"]["provides"]["dock"][0])

    def test_unresolved_literal_needs_one_matching_file(self) -> None:
        main = self.item / "qml/components/desktopWidgets/kit-widgets/Widget.qml"
        main.write_text('import QtQuick\nItem { property string icon: Directories.assets + "/icons/clock.svg" }\n')
        write(self.item / "qml/assets/icons/clock.svg", "<svg/>\n")
        self.assertFails("subshells", r"Widget.qml:2: '/icons/clock.svg' may load one of qml/assets/icons/clock.svg, which part 'desktopWidgets/kit-widgets' does not hold")
        self.append('include = ["qml/assets/icons"]\n')
        manifest, _ = self.built()
        self.assertIn("qml/assets/icons/clock.svg", manifest["parts"]["desktopWidgets/kit-widgets"]["files"])

    def test_desktop_only_files_stay_out_of_parts(self) -> None:
        # a registry every part loads names settings pages only the full desktop opens
        write(self.item / "qml/bar/Registry.qml", 'import QtQuick\nQtObject {\n'
              '    property var pages: ["../settings/General.qml", "settings/Look.qml"]\n}\n')
        write(self.item / "qml/settings/General.qml", "import QtQuick\nItem {}\n")
        write(self.item / "qml/settings/Look.qml", "import QtQuick\nItem {}\n")
        main = self.item / "qml/bar/Main.qml"
        main.write_text(main.read_text().replace("    BarButton {}", "    BarButton {}\n    Registry {}"))
        self.assertFails("subshells", r"'settings/Look.qml' may load one of qml/settings/Look.qml, which part 'bar'")
        self.shell('desktopOnly = ["qml/settings"]\n')
        manifest, _ = self.built()
        self.assertFalse([path for path in manifest["parts"]["bar"]["files"] if path.startswith("qml/settings/")])
        self.assertIn("qml/settings/Look.qml", manifest["parts"]["desktop"]["files"])

    def test_settings_window_installs_with_the_bar_and_the_desktop(self) -> None:
        write(self.item / "qml/settingsWindow/Main.qml", 'import QtQuick\nimport "../lib"\nItem {\n'
              '    readonly property bool shown: false\n    Gauge {}\n    Loader { source: "Page.qml" }\n'
              '    function show(mon) {}\n    function hide() {}\n    function toggle(mon) {}\n}\n')
        write(self.item / "qml/settingsWindow/Page.qml", "import QtQuick\nItem {}\n")
        self.shell('settingsWindow = "qml/settingsWindow/Main.qml"\n')
        manifest, _ = self.built()
        self.assertEqual(manifest["shell"]["settingsWindow"], "qml/settingsWindow/Main.qml")
        for key in ("bar", "desktop"):
            self.assertIn("qml/settingsWindow/Main.qml", manifest["parts"][key]["files"], key)
            self.assertIn("qml/settingsWindow/Page.qml", manifest["parts"][key]["files"], key)
        for key in ("core", "dock/kit-dock", "desktopWidgets/kit-widgets"):
            self.assertNotIn("qml/settingsWindow/Main.qml", manifest["parts"][key]["files"], key)

    def test_fonts_install_with_the_bar_and_the_desktop(self) -> None:
        (self.item / "data/fonts/kit.ttf").write_bytes(b"\x00\x01\x00\x00" + b"\x00" * 60)
        write(self.item / "data/fonts/OFL.txt", "SIL Open Font License 1.1\n")
        write(self.item / "NOTICE", "Kit Sans, licensed data/fonts/OFL.txt\n")
        self.append('\n[[fonts]]\nfamily = "Kit Sans"\nfiles = ["data/fonts/kit.ttf"]\nlicense = "OFL-1.1"\nlicenseFile = "data/fonts/OFL.txt"\n')
        manifest, registry = self.built()
        for key in ("bar", "desktop"):
            for path in ("data/fonts/kit.ttf", "data/fonts/OFL.txt"):
                self.assertIn(path, manifest["parts"][key]["files"], key)
        for key in ("core", "dock/kit-dock", "desktopWidgets/kit-widgets"):
            self.assertNotIn("data/fonts/kit.ttf", manifest["parts"][key]["files"], key)
        self.assertEqual(registry["parts"]["bar"]["bytes"], manifest["parts"]["bar"]["bytes"])

    def test_settings_window_must_be_its_own_file_under_qml(self) -> None:
        self.shell('settingsWindow = "qml/settingsWindow/Missing.qml"\n')
        self.assertFails("subshells", r"shell.settingsWindow")
        toml = self.item / "item.toml"
        toml.write_text(toml.read_text().replace('settingsWindow = "qml/settingsWindow/Missing.qml"\n', 'settingsWindow = "qml/bar/Main.qml"\n'))
        self.assertFails("subshells", r"shell.settingsWindow: must be its own window root")
        toml.write_text(toml.read_text().replace('settingsWindow = "qml/bar/Main.qml"\n', 'settingsWindow = "data/fonts/kit.ttf"\n'))
        self.assertFails("subshells", r"shell.settingsWindow")

    def test_row_exclude_keeps_named_pages_out_of_that_part(self) -> None:
        # the dock names a page only the bar opens; the dock part declares it never loads it
        main = self.item / "qml/components/dock/kit-dock/Main.qml"
        main.write_text('import QtQuick\nimport "../../../lib"\nItem { Gauge {}\n    property string page: "../../../extra/Panel.qml"\n}\n')
        manifest, _ = self.built()
        self.assertIn("qml/extra/Panel.qml", manifest["parts"]["dock/kit-dock"]["files"])
        write(self.item / "qml/components/dock/kit-dock/component.toml", 'exclude = ["qml/extra"]\n')
        manifest, _ = self.built()
        self.assertNotIn("qml/extra/Panel.qml", manifest["parts"]["dock/kit-dock"]["files"])
        self.assertIn("qml/extra/Panel.qml", manifest["parts"]["bar"]["files"])
        self.assertNotIn("exclude", manifest["shell"]["provides"]["dock"][0])

    def test_glob_validation(self) -> None:
        self.shell('shared = ["qml/missing"]\n')
        self.assertFails("subshells", r"shell.shared: 'qml/missing' matches no file")
        toml = self.item / "item.toml"
        toml.write_text(toml.read_text().replace('shared = ["qml/missing"]\n', 'barInclude = ["screenshots/x.webp"]\n'))
        self.assertFails("subshells", r"shell.barInclude\[0\]: expected an item-relative glob under qml/, bin/ or data/")
        toml.write_text(toml.read_text().replace('barInclude = ["screenshots/x.webp"]\n', ""))
        self.append('include = ["data/none"]\n')
        self.assertFails("subshells", r"provides.desktopWidgets.kit-widgets.include: 'data/none' matches no file")

    def test_parts_are_deterministic(self) -> None:
        first = generate_category(self.root, "subshells")[self.item / "manifest.json"]
        self.assertEqual(first, generate_category(self.root, "subshells")[self.item / "manifest.json"])


class ClosureTest(unittest.TestCase):
    def closure(self, root: Path, files: dict[str, str], modules: list[str] | None = None) -> Closure:
        for relative, text in files.items():
            write(root / relative, text)
        return Closure(root, sorted(files), modules or [])

    def test_literal_and_glob_includes_match_reference_semantics(self) -> None:
        files = ["qml/a", "qml/a/child.qml", "qml/a/nested/page.qml",
                 "qml/a[b]/child.qml", "qml/c/child.qml", "data/a.qml"]
        for patterns in ([], ["qml/a"], ["qml/a/"], ["qml/a/*"], ["qml/**/child.qml"],
                         ["qml/a[b]"], ["qml/?/child.qml", "data/a.qml"]):
            expected = sorted({path for path in files for pattern in patterns if path_matches(pattern, path)})
            self.assertEqual(glob_files(iter(files), iter(patterns)), expected)

    def test_unresolved_loads_and_their_reach(self) -> None:
        import tempfile
        with tempfile.TemporaryDirectory() as temp:
            closure = self.closure(Path(temp), {
                "qml/a/Main.qml": 'import QtQuick\nItem {\n'
                                  '    Component.onCompleted: Qt.createComponent(path)\n'
                                  '    property url face: Qt.resolvedUrl(`../faces/${name}.qml`)\n'
                                  '    property string x: "assets/x.png"\n'
                                  '    property string q: "file:///etc/x.qml"\n}\n',
                "qml/faces/One.qml": "import QtQuick\nItem {}\n",
                "qml/faces/notes.txt": "x\n",
                "qml/assets/x.png": "png\n",
            })
            reached, dynamic = closure.reach(["qml/a/Main.qml"])
            self.assertEqual(reached, {"qml/a/Main.qml"})
            found = {(item.line, item.every, item.candidates) for item in dynamic}
            self.assertEqual(found, {
                (3, True, ()),
                (4, True, ("qml/faces/One.qml",)),
                (5, False, ("qml/assets/x.png",)),
            })

    def test_imports_under_a_hash_pragma_still_count(self) -> None:
        import tempfile
        with tempfile.TemporaryDirectory() as temp:
            closure = self.closure(Path(temp), {
                "qml/a/Main.qml": '#pragma ComponentBehavior: Bound\nimport "../lib"\nimport QtQuick\nPill {}\n',
                "qml/lib/Pill.qml": "import QtQuick\nItem {}\n",
            })
            self.assertEqual(closure.reach(["qml/a/Main.qml"])[0], {"qml/a/Main.qml", "qml/lib/Pill.qml"})

    def test_an_import_after_a_leading_semicolon_still_counts(self) -> None:
        import tempfile
        with tempfile.TemporaryDirectory() as temp:
            closure = self.closure(Path(temp), {
                "qml/a/Main.qml": 'import QtQuick\n;import "../lib"\nPill {}\n',
                "qml/lib/Pill.qml": "import QtQuick\nItem {}\n",
            })
            self.assertEqual(closure.reach(["qml/a/Main.qml"])[0], {"qml/a/Main.qml", "qml/lib/Pill.qml"})

    def test_a_singleton_used_without_its_folder_is_reported(self) -> None:
        import tempfile
        with tempfile.TemporaryDirectory() as temp:
            files = {
                "qml/services/qmldir": "singleton State 1.0 State.qml\n",
                "qml/services/State.qml": "pragma Singleton\nimport QtQuick\nQtObject {}\n",
                "qml/a/Broken.qml": 'import QtQuick\nItem {\n    property int x: State.level\n}\n',
                "qml/a/Imports.qml": 'import QtQuick\nimport "../services"\nItem { property int x: State.level }\n',
                "qml/a/Guarded.qml": 'import QtQuick\nItem { property int x: typeof State !== "undefined" ? State.level : 0 }\n',
                "qml/a/Text.qml": 'import QtQuick\nItem { property string x: "State.level" } // State.level\n',
                "adapters/qml/a/Broken.qml": 'import QtQuick\nItem { property int x: State.level }\n',
                "qml/a/Ryoku.qml": 'import QtQuick\nimport Ryoku.Ui.Singletons\nItem { property int x: State.level }\n',
            }
            root = Path(temp)
            self.closure(root, files)
            (problem,) = singleton_problems(root, "kit", sorted(files), [])
            self.assertIn("kit/qml/a/Broken.qml:3: State is a singleton", problem)
            self.assertIn("import '../services'", problem)

    def test_singletons_and_qualified_imports(self) -> None:
        import tempfile
        with tempfile.TemporaryDirectory() as temp:
            closure = self.closure(Path(temp), {
                # Qt compiles every singleton of an imported folder; a qualified import's
                # alias is not a type name, only `Bar.Pill` is
                "qml/a/Main.qml": 'import QtQuick\nimport "../single"\nimport "../bar" as Bar\nItem { Bar.Pill {} }\n',
                "qml/single/qmldir": "singleton Theme Theme.qml\nsingleton Clock Clock.qml\nWidget Widget.qml\n",
                "qml/single/Theme.qml": "pragma Singleton\nimport QtQuick\nQtObject {}\n",
                "qml/single/Clock.qml": "pragma Singleton\nimport QtQuick\nQtObject {}\n",
                "qml/single/Widget.qml": "import QtQuick\nItem {}\n",
                "qml/bar/Bar.qml": "import QtQuick\nItem {}\n",
                "qml/bar/Pill.qml": "import QtQuick\nItem {}\n",
            })
            reached, _ = closure.reach(["qml/a/Main.qml"])
            self.assertEqual(reached, {
                "qml/a/Main.qml", "qml/single/qmldir", "qml/single/Theme.qml", "qml/single/Clock.qml", "qml/bar/Pill.qml",
            })

    def test_regex_literal_opens_no_comment(self) -> None:
        import tempfile
        with tempfile.TemporaryDirectory() as temp:
            closure = self.closure(Path(temp), {
                # `/\/*$/` is a regex; read as `/*` it would hide every type after it
                "qml/a/Main.qml": 'import QtQuick\nItem {\n    function trim(p) { return p.replace(/\\/*$/, "") }\n'
                                  '    property bool slash: /["\'`]/.test("x")\n    History {}\n}\n',
                "qml/a/History.qml": "import QtQuick\nItem {}\n",
            })
            reached, _ = closure.reach(["qml/a/Main.qml"])
            self.assertEqual(reached, {"qml/a/Main.qml", "qml/a/History.qml"})

    def test_paths_built_in_code_name_files_by_their_tail(self) -> None:
        import tempfile
        with tempfile.TemporaryDirectory() as temp:
            closure = self.closure(Path(temp), {
                "qml/a/Main.qml": 'import QtQuick\nItem {\n'
                                  '    property url font: payloadPath("fonts/x.ttf")\n'
                                  '    property string script: scriptPath + "/stats.py"\n'
                                  '    property string other: `${root}/fonts/y.otf`\n'
                                  '    property string migrate: "../bin/migrate-settings"\n'
                                  '    property string wall: "bin/resolve-wallpaper.sh"\n'
                                  '    property string icon: "deep/missing/z.svg"\n'
                                  '    property string words: "fonts and icons"\n'
                                  '    property string folder: "bin/nothing"\n'
                                  '    property string plain: "fonts"\n}\n',
                "data/fonts/x.ttf": "font\n",
                "data/fonts/y.otf": "font\n",
                "qml/scripts/stats.py": "print(1)\n",
                "bin/migrate-settings": "#!/bin/sh\n",
                "bin/resolve-wallpaper.sh": "#!/bin/sh\n",
                "qml/img/z.svg": "<svg/>\n",
            })
            _, dynamic = closure.reach(["qml/a/Main.qml"])
            self.assertEqual({(item.line, item.candidates, item.every) for item in dynamic}, {
                (3, ("data/fonts/x.ttf",), False),
                (4, ("qml/scripts/stats.py",), False),
                (5, ("data/fonts/y.otf",), False),
                (6, ("bin/migrate-settings",), False),
                (7, ("bin/resolve-wallpaper.sh",), False),
                (8, ("qml/img/z.svg",), False),
            })

    def test_runtime_state_does_not_claim_bundled_assets(self) -> None:
        import tempfile
        with tempfile.TemporaryDirectory() as temp:
            closure = self.closure(Path(temp), {
                "qml/common/qmldir": "singleton Directories 1.0 Directories.qml\n",
                "qml/common/Directories.qml": (
                    'pragma Singleton\nimport QtQuick\nQtObject {\n'
                    '    readonly property string home: StandardPaths.standardLocations(StandardPaths.HomeLocation)[0] || ""\n'
                    '    readonly property string itemId: "example"\n'
                    '    readonly property string xdgState: Quickshell.env("XDG_STATE_HOME") || (FileUtils.trimFileProtocol(Directories.home) + "/.local/state")\n'
                    '    readonly property string state: `file://${Directories.xdgState}/items/${Directories.itemId}`\n'
                    '    readonly property string notesDir: FileUtils.trimFileProtocol(`${Directories.state}/notes`)\n'
                    '    property string notesIndex: `${Directories.notesDir}/index.json`\n'
                    '    readonly property string xdgConfig: Quickshell.env("XDG_CONFIG_HOME") || (FileUtils.trimFileProtocol(Directories.home) + "/.config")\n'
                    '    readonly property string shellConfig: `${Directories.xdgConfig}/items/${Directories.itemId}`\n'
                    '    property string profile: `${Directories.shellConfig}/profile.png`\n'
                    '    property string assets: "qml/assets"\n}\n'
                ),
                "qml/a/Main.qml": (
                    'import QtQuick\nimport "../common"\nItem {\n    id: root\n'
                    '    readonly property string storeDir: FileUtils.trimFileProtocol(`${Directories.state}/vitals`)\n'
                    '    property string file: `${root.storeDir}/index.json`\n'
                    '    function save(req) { req.write.push(["index.json", JSON.stringify({})]); }\n'
                    '    function saveAgain() { const req = { write: [["index.json", JSON.stringify({})]] }; }\n'
                    '    function records() { return [{ path: "index.json", contents: "{}" }]; }\n'
                    '    Image { source: `${Directories.assets}/index.json` }\n'
                    '    Image { source: `${Directories.assets}/profile.png` }\n}\n'
                ),
                "qml/assets/index.json": "{}",
                "qml/assets/profile.png": "image",
            })
            _, dynamic = closure.reach(["qml/a/Main.qml"])
            self.assertEqual({(item.file, item.line, item.candidates) for item in dynamic}, {
                ("qml/a/Main.qml", 7, ("qml/assets/index.json",)),
                ("qml/a/Main.qml", 8, ("qml/assets/index.json",)),
                ("qml/a/Main.qml", 9, ("qml/assets/index.json",)),
                ("qml/a/Main.qml", 10, ("qml/assets/index.json",)),
                ("qml/a/Main.qml", 11, ("qml/assets/profile.png",)),
            })

    def test_asset_backed_or_ambiguous_properties_are_not_runtime_paths(self) -> None:
        import tempfile
        with tempfile.TemporaryDirectory() as temp:
            closure = self.closure(Path(temp), {
                "qml/common/qmldir": "singleton Directories 1.0 Directories.qml\n",
                "qml/common/Directories.qml": (
                    'pragma Singleton\nimport QtQuick\nQtObject {\n'
                    '    readonly property string home: StandardPaths.standardLocations(StandardPaths.HomeLocation)[0] || ""\n'
                    '    property string state: "qml/assets"\n'
                    '    property string config: maybeExternal ? "/tmp" : "qml/assets"\n}\n'
                ),
                "qml/a/Main.qml": (
                    'import QtQuick\nimport "../common"\nItem {\n'
                    '    Image { source: `${Directories.state}/index.json` }\n'
                    '    Image { source: `${Directories.config}/profile.png` }\n'
                    '    property var loadRecords: [{ path: "index.json", contents: "{}" }]\n'
                    '    Loader { source: loadRecords[0].path }\n'
                    '    Image { source: `${Directories.home}/.config/quickshell/ii/services/missing.py` }\n}\n'
                ),
                "qml/assets/index.json": "{}",
                "qml/assets/profile.png": "image",
                "qml/services/missing.py": "# helper",
            })
            _, dynamic = closure.reach(["qml/a/Main.qml"])
            self.assertEqual({(item.line, item.candidates) for item in dynamic}, {
                (4, ("qml/assets/index.json",)),
                (5, ("qml/assets/profile.png",)),
                (6, ("qml/assets/index.json",)),
                (8, ("qml/services/missing.py",)),
            })

    def test_mutable_and_escaping_state_paths_stay_conservative(self) -> None:
        import tempfile
        with tempfile.TemporaryDirectory() as temp:
            closure = self.closure(Path(temp), {
                "qml/common/qmldir": "singleton Directories 1.0 Directories.qml\n",
                "qml/common/Directories.qml": (
                    'pragma Singleton\nimport QtQuick\nQtObject {\n'
                    '    readonly property string state: StandardPaths.standardLocations(StandardPaths.StateLocation)[0] || ""\n}\n'
                ),
                "qml/a/Main.qml": (
                    'import QtQuick\nimport "../common"\nItem {\n'
                    '    id: root\n'
                    '    property string mutableDir: `${Directories.state}/cache`\n'
                    '    readonly property string safeDir: `${Directories.state}/cache`\n'
                    '    Image { source: `${root.mutableDir}/index.json` }\n'
                    '    Image { source: `${root.safeDir}/../../index.json` }\n'
                    '    Image { source: `${root.safeDir}/%2e%2e/index.json` }\n}\n'
                ),
                "qml/assets/index.json": "{}",
            })
            _, dynamic = closure.reach(["qml/a/Main.qml"])
            self.assertEqual({item.line for item in dynamic}, {7, 8, 9})


if __name__ == "__main__":
    unittest.main()
