"""What Ryoku owns ends at Ryoku: the changed upstream files run in a headless qs over stand-ins."""
import json
import re
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

INIR = Path(__file__).resolve().parents[1] / "qml/inir"
QS = shutil.which("qs")

GLOBALS = """
property bool regionSelectorOpen: false
property bool screenColorPickerOpen: false
property bool regionSelectorWholeScreen: false
property var regionSelectorWindow: null
property int regionSelectorAction: 0
property int regionSelectorMode: 0
property bool sessionOpen: false
"""
# Every program a changed line may start: each records how it was called.
PROGRAMS = ("ryoku-cmd-ryoshot", "ryoku-cmd-color-picker", "ryoku-shell", "inir")


def run(files, stubs, probe, scripts={}, types={}):
    """files: {name: payload path} copied beside the probe. stubs: "module/Name" -> singleton body.
    scripts: extra programs on PATH, name -> shell body. types: "module/Name" -> a whole plain QML file."""
    with tempfile.TemporaryDirectory(prefix="shima-seam-") as directory:
        root = Path(directory)
        for sub in ("home", "runtime", "bin"):
            (root / sub).mkdir(mode=0o700)
        for program in PROGRAMS:
            (root / "bin" / program).write_text(
                f'#!/bin/sh\necho "{program} $* $RYOSHOT_ACTION/$RYOSHOT_AUDIO/$RYOSHOT_MODE" >> {root}/calls\n')
            (root / "bin" / program).chmod(0o755)
        for program, body in scripts.items():
            (root / "bin" / program).write_text("#!/bin/sh\n" + body + "\n")
            (root / "bin" / program).chmod(0o755)
        modules = {}
        for key, body in stubs.items():
            module, name = key.rsplit("/", 1)
            (root / module).mkdir(parents=True, exist_ok=True)
            (root / module / f"{name}.qml").write_text(
                f"pragma Singleton\nimport QtQuick\nimport Quickshell\nSingleton {{\n{body}\n}}\n")
            modules.setdefault(module, []).append(f"singleton {name} 1.0 {name}.qml")
        for key, body in types.items():
            module, name = key.rsplit("/", 1)
            (root / module).mkdir(parents=True, exist_ok=True)
            (root / module / f"{name}.qml").write_text(body)
            modules.setdefault(module, []).append(f"{name} 1.0 {name}.qml")
        for name, source in files.items():
            module, _, leaf = name.rpartition("/")
            target = root / module / f"{leaf}.qml"
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(INIR / source, target)
            if module:
                single = "pragma Singleton" in target.read_text()
                modules.setdefault(module, []).append(f"{'singleton ' * single}{leaf} 1.0 {leaf}.qml")
        for module, rows in modules.items():
            (root / module / "qmldir").write_text(f"module {module.replace('/', '.')}\n" + "\n".join(rows) + "\n")
        (root / "RegionSelection.qml").write_text(
            "import QtQuick\nItem {\n enum SnipAction { Copy, Edit, Search, CharRecognition, Record, RecordWithSound, Pin }\n"
            " enum SelectionMode { RectCorners, Circle }\n}\n")
        imports = "".join(f"import {m.replace('/', '.')}\n" for m in modules if m != "shell/services")
        (root / "shell.qml").write_text(
            "import QtQuick\nimport Quickshell\n" + imports +
            "ShellRoot {\n id: probe\n" + probe + "\n"
            " Timer { interval: 900; running: true; onTriggered: Qt.quit() }\n}\n")
        result = subprocess.run([QS, "-p", str(root / "shell.qml")], capture_output=True, text=True, timeout=20, env={
            "PATH": f"{root}/bin:/usr/bin:/bin", "HOME": str(root / "home"), "XDG_RUNTIME_DIR": str(root / "runtime"),
            "QT_QPA_PLATFORM": "offscreen", "QT_QUICK_BACKEND": "software", "LANG": "C.UTF-8",
            "QML_IMPORT_PATH": str(root), "QML2_IMPORT_PATH": str(root), "INIR_STANDALONE_WINDOW": "1"})
        output = result.stdout + result.stderr
        log = root / "calls"
        calls = sorted(line.strip() for line in log.read_text().splitlines()) if log.exists() else []
        return calls, output


@unittest.skipUnless(QS, "Quickshell is not installed")
class SeamTest(unittest.TestCase):
    def capture(self, steps):
        # One step per timer turn, so each capture is seen before the next is asked for.
        probe = (" RegionSelectorRouter { id: router }\n property var steps: [" +
                 ", ".join(f"() => {{ {step} }}" for step in steps) + "]\n"
                 " Timer { interval: 40; repeat: true; running: probe.steps.length > 0\n"
                 "  onTriggered: { probe.steps[0](); probe.steps = probe.steps.slice(1) } }\n")
        calls, output = run(
            {"RegionSelectorRouter": "modules/shared/regionSelector/RegionSelectorRouter.qml"},
            {"inir/GlobalStates": GLOBALS + """
function openRegionScreenshot() { regionSelectorAction = 0; regionSelectorOpen = true }
function openScreenScreenshot() { regionSelectorAction = 0; regionSelectorWholeScreen = true; regionSelectorOpen = true }""",
             "inir/modules/common/Config": "property var options: ({})",
             "inir/services/CompositorService": "property bool niriNative: false",
             "inir/services/NiriService": "property var windows: []",
             "inir/services/LivePins": "function frame() {}"}, probe)
        return calls, output

    def test_every_selector_is_ryoshot(self):
        for step, expected in (("router.screenshot()", "//"), ("router.ocr()", "ocr//"),
                               ("router.recordWithSound()", "record/1/"), ("router.search()", "search//"),
                               ("router.screen()", "//monitor")):
            with self.subTest(step):
                calls, output = self.capture([step])
                self.assertEqual(calls, [f"ryoku-cmd-ryoshot  {expected}"], output)

    def test_a_second_capture_and_the_colour_picker(self):
        calls, output = self.capture(["router.ocr()", "router.screenshot()",
                                      "GlobalStates.screenColorPickerOpen = true"])
        self.assertEqual(calls, ["ryoku-cmd-color-picker  //", "ryoku-cmd-ryoshot  //",
                                 "ryoku-cmd-ryoshot  ocr//"], output)

    def test_a_snip_still_happens_when_its_panel_closes_on_the_tap(self):
        # NiHiL's Snip tile closes its panel and then asks: a timer inside the model went away with the panel.
        calls, output = run(
            {"Toggle": "modules/common/models/quickToggles/ScreenSnipToggle.qml",
             "QuickToggleModel": "modules/common/models/quickToggles/QuickToggleModel.qml"},
            {"inir/GlobalStates": GLOBALS + "property bool sidebarRightOpen: false",
             "inir/services/Translation": "function tr(text) { return text }",
             "inir/modules/common/Config": "property var options: ({})",
             "inir/modules/common/functions/ShellExec": 'function ipc(target, fn) { Quickshell.execDetached(["ryoku-cmd-ryoshot"]) }',
             "inir/modules/common/widgets/Appearance": ""},
            " Component { id: model; Toggle {} }\n"
            " Component.onCompleted: { const tile = model.createObject(probe); tile.mainAction(); tile.destroy() }\n")
        self.assertEqual(calls, ["ryoku-cmd-ryoshot  //"], output)

    def test_lock_and_logout_are_ryokus(self):
        calls, output = run(
            {"inir/modules/common/functions/ShellExec": "modules/common/functions/ShellExec.qml",
             "inir/modules/common/functions/Session": "modules/common/functions/Session.qml"},
            {"inir/GlobalStates": GLOBALS,
             "inir/modules/common/Directories": 'property string inir: "inir"',
             "inir/modules/common/Config": "property var options: ({})",
             "inir/services/SystemInfo": "function runtimeHas(list) { return false }",
             "inir/services/Translation": "function tr(text) { return text }",
             "inir/services/NiriService": "function quit() { console.log('NIRI_QUIT') }\nfunction spawn(c) { return false }",
             "inir/services/CompositorService": "function powerOffMonitors() {}",
             "inir/services/AppLauncher": "function launch(name) {}",
             "shell/services/SessionActions": 'function run(action) { console.log("SESSION " + action) }'},
            " Component.onCompleted: { ShellExec.ipc('lock', 'activate'); Session.lock(); Session.logout()\n"
            "  ShellExec.ipc('lock', 'status') }")
        self.assertEqual([line for line in calls if not line.startswith("inir __has-command")],
                         ["inir ipc lock status //", "ryoku-shell lock //", "ryoku-shell lock //"], output)
        self.assertIn("SESSION logout", output)
        self.assertNotIn("NIRI_QUIT", output)


class LockTest(unittest.TestCase):
    def test_no_family_runs_a_session_lock_of_its_own(self):
        # Ryoku's lock process is the only one: no panel set loads upstream's Lock, no surface locks by hand.
        for path in (INIR / "modules").rglob("*.qml"):
            source = path.read_text(errors="replace")
            self.assertNotRegex(source, r"component:\s*Lock\s*\{", str(path))
            if path.name != "Lock.qml":
                self.assertNotIn("GlobalStates.screenLocked = true", source, str(path))
        # The launchers' "Lock screen" action must not go to the helper: nothing here answers `lock`.
        commands = (INIR / "services/deferred/ShellCommands.qml").read_text()
        self.assertIn('words[1] === "activate") ShellExec.ipc("lock", "activate")', commands)


LEGEND = {"categories": [{"name": "Windows", "binds": [
    {"id": "window.close", "label": "Close window", "chord": "SUPER + Q"},
    {"id": "column.mergeLeft", "label": "Merge left", "chord": "SUPER + SHIFT + bracketleft"},
    {"id": "window.pin", "label": "Pin window", "chord": "SUPER + P", "unhonored": "Niri can't."}]},
    {"name": "Workspaces", "binds": [{"id": "workspace.focus", "label": "Workspace 1 to 10", "chord": "SUPER + {n}"}]}]}


@unittest.skipUnless(QS, "Quickshell is not installed")
class KeysTest(unittest.TestCase):
    def test_the_lists_are_ryokus_keys_and_nothing_writes_them(self):
        calls, output = run(
            {"inir/services/NiriKeybinds": "services/deferred/NiriKeybinds.qml"},
            {"inir/GlobalStates": "property bool cheatsheetOpen: false\nproperty bool settingsOverlayOpen: false\n"
             "property bool settingsWindowOpen: false",
             "inir/services/CompositorService": "property bool isUmbriel: false",
             "inir/services/Translation": "function tr(text) { return text }"},
            " property var done: NiriKeybinds.loaded\n onDoneChanged: {\n"
            "  const tree = NiriKeybinds.keybinds.children\n"
            "  console.log('TREE ' + JSON.stringify(tree.map(c => [c.name, c.children[0].keybinds.map(b => [b.mods.join('+'), b.key, b.comment])])))\n"
            "  console.log('BINDS ' + JSON.stringify(NiriKeybinds.allBinds.map(b => b.key_combo)))\n"
            "  console.log('WRITE ' + NiriKeybinds.setBind('Mod+Q', 'quit', ''))\n }",
            scripts={"ryoku-hub": f"[ \"$1\" = keybinds ] && printf '%s' '{json.dumps(LEGEND).replace(chr(39), chr(92) + 'u0027')}'"})
        self.assertIn('TREE [["Windows",[["Super","Q","Close window"],["Super+Shift","BracketLeft","Merge left"]]],'
                      '["Workspaces",[["Super","1…0","Workspace 1 to 10"]]]]', output)
        self.assertIn('BINDS ["Mod+Q","Mod+Shift+BracketLeft","Mod+1…0"]', output)
        self.assertIn("WRITE false", output)


@unittest.skipUnless(QS, "Quickshell is not installed")
class OverviewTest(unittest.TestCase):
    def press(self, family, compositor="niri"):
        # The part without its own sheet (no layer surfaces offscreen). The probe stands where Ryoku's host does: a
        # part that stops showing gets its flag lowered and a hide().
        source = (INIR.parent / "components/overview/iris-orbit/Main.qml").read_text()
        with tempfile.NamedTemporaryFile("w", suffix=".qml") as part:
            part.write(source[:source.index("    LazyLoader {")] + "}\n")
            part.flush()
            return self._press(family, part.name, compositor)

    def _press(self, family, part, compositor):
        return run(
            {"parts/Orbit": part},
            {"inir/GlobalStates": "property int toggles: 0\nproperty var focusedScreen: null\n"
             "property bool deferredPanelsReady: false\nproperty bool overviewOpen: false\n"
             "property string overviewPresentationOutput: 'A'\nfunction closeOverview() { overviewOpen = false }\n"
             "function familyVerb(target, name) { return target === 'taskview' && name === 'toggle'"
             " ? () => { toggles++; overviewOpen = !overviewOpen } : null }",
             "inir/services/CompositorService": f"property bool niriNative: {str(compositor == 'niri').lower()}\n"
             f"property bool isUmbriel: {str(compositor == 'umbriel').lower()}",
             "inir/RyokuRuntime": "property bool fullActive: true\nproperty bool barActive: false\n"
             "function acquire(part) {}\nfunction release(part) {}",
             "inir/services/Plugins": f'property string active: "{family}"',
             "inir/modules/common/Config": "property bool ready: false\nproperty var options: ({})",
             "inir/modules/common/Directories": "property bool ready: false",
             "inir/modules/iris/state/IrisState": "property bool orbitOpen: false\nproperty string orbitOutput: ''\n"
             "property string orbitQuery: ''\nfunction openOrbit(name) { orbitOpen = true }",
             "inir/modules/iris/frame/IrisFrame": "property int band: 0",
             "shell/services/Screens": "function uniqueByName(list) { return [] }"},
            " property int lowered: 0\n Orbit { id: part; onShownChanged: if (!shown) probe.lowered++ }\n"
            " function report(at) { console.log(at + ' toggles=' + GlobalStates.toggles + ' orbit=' + IrisState.orbitOpen"
            " + ' lowered=' + probe.lowered) }\n"
            " Timer { interval: 50; running: true; onTriggered: { part.hide(); part.show('A'); probe.report('FIRST') } }\n"
            " Timer { interval: 200; running: true; onTriggered: { probe.report('SETTLED'); part.show('A') } }\n"
            " Timer { interval: 400; running: true; onTriggered: probe.report('SECOND') }\n"
            " Timer { interval: 600; running: true; onTriggered: { part.show('A'); probe.report('THIRD'); part.hide(); probe.report('HIDDEN') } }",
            types={"inir/modules/iris/orbit/IrisOrbit": "import QtQuick\nItem { property var screen; property bool present }"})[1]

    def test_every_press_reaches_the_family(self):
        output = self.press("waffle")
        for line in ("FIRST toggles=1 orbit=false lowered=0", "SETTLED toggles=1 orbit=false lowered=1",
                     "SECOND toggles=2 orbit=false lowered=2"):
            self.assertIn(line, output)

    def test_orbit_stands_in_where_the_compositor_has_no_overview(self):
        for family in ("nihil", "ansi"):
            output = self.press(family, "hyprland")
            self.assertIn("SETTLED toggles=1 orbit=true lowered=0", output)
            self.assertIn("SECOND toggles=2 orbit=false", output)
            self.assertIn("THIRD toggles=3 orbit=true", output)
            self.assertIn("HIDDEN toggles=3 orbit=false", output)
            self.assertIn("SETTLED toggles=1 orbit=false lowered=1", self.press(family, "umbriel"))
        self.assertIn("SETTLED toggles=1 orbit=false lowered=1", self.press("waffle", "hyprland"))

    def test_iris_keeps_its_orbit(self):
        output = self.press("iris")
        self.assertIn("SECOND toggles=0 orbit=true lowered=0", output)


class SheetTest(unittest.TestCase):
    def test_a_chosen_sheet_is_not_toggled_twice(self):
        # Ryoku's cheatsheet host already answers Super+K for the chosen sheet.
        source = (INIR / "FullPanels.qml").read_text()
        self.assertIn('id === "cheatsheet" && Ryoku.Shells.selected("cheatsheet") === null', source)


class HandlerTest(unittest.TestCase):
    def test_the_stand_in_iris_handler_waits_for_boot(self):
        # The bar part's stand-in bar leaves a tick after FullPanels loads: a second "iris" target then is a WARN.
        source = (INIR / "FullPanels.qml").read_text()
        self.assertIn('active: GlobalStates.deferredPanelsReady && Config.ready && Plugins.ready && Plugins.active !== "iris"', source)


class ListingTest(unittest.TestCase):
    def test_every_type_of_a_listed_folder_is_in_its_listing(self):
        # A file its folder's qmldir leaves out is "not a type": NiHiL's search and calculator found nothing.
        missing = [f"{listing.parent.relative_to(INIR)}/{path.name}"
                   for listing in INIR.rglob("qmldir") if listing.parent != INIR
                   for path in listing.parent.glob("[A-Z]*.qml")
                   if path.name not in listing.read_text().split()]
        self.assertEqual(sorted(missing), [])


class WelcomeTest(unittest.TestCase):
    def test_what_the_shell_wrote_first_does_not_stop_the_welcome(self):
        # Keys such as inir.knownPanels are written before it opens; only finishing or skipping ends it.
        source = (INIR / "services/FirstRunExperience.qml").read_text()
        launch = source[source.index("function _launch"):source.index("function disableNextTime")]
        self.assertIn("GlobalStates.welcomeOpen = true", launch)
        self.assertNotRegex(launch, r"Config\.inir|disableNextTime\(\)")

    def test_the_welcome_names_no_key_of_its_own(self):
        source = (INIR / "ShimaWelcome.qml").read_text()
        rows = source[source.index("readonly property var readyActions"):source.index("readonly property var readyLinks")]
        self.assertEqual(rows.count('keys: NiriKeybinds.keysOf("shell.'), 6)
        self.assertNotIn("Super+/", source)


@unittest.skipUnless(QS, "Quickshell is not installed")
class FrameMusicTest(unittest.TestCase):
    def test_the_frame_follows_the_sound_and_listens_only_then(self):
        # A player that says nothing on MPRIS, or hangs, still sounds; one that says "playing" may be silent.
        _, output = run(
            {"parts/Pulse": "modules/iris/frame/IrisFramePulse.qml"},
            {"inir/services/RyokuSound": "property bool playing: false",
             "inir/services/MprisController": "property var activePlayer: ({ isPlaying: !RyokuSound.playing })",
             "inir/modules/common/Config": "property var options: ({})",
             "inir/modules/iris/style/IrisStyle": "property real density: 1",
             "inir/modules/iris/frame/IrisFrame": ""},
            " Pulse { id: pulse; active: true }\n"
            " function report(at) { console.log(at + ' listens=' + pulse.children[0].held + ' moves=' + (pulse.visibleLevel > 0.1)) }\n"
            " Timer { interval: 100; running: true; onTriggered: { probe.report('SILENT'); RyokuSound.playing = true } }\n"
            " Timer { interval: 500; running: true; onTriggered: { probe.report('SOUND'); RyokuSound.playing = false; probe.report('STOPPED') } }",
            types={"inir/modules/common/widgets/CavaProcess":
                   "import QtQuick\nItem { property bool active; property int sampleCount; readonly property bool held: active\n"
                   " property var points: active ? [80, 80, 80, 80] : []; property real normalizationCeiling: 100; property bool mirrored: false }"})
        for line in ("SILENT listens=false moves=false", "SOUND listens=true moves=true", "STOPPED listens=false"):
            self.assertIn(line, output)


class MascotTest(unittest.TestCase):
    def test_the_unshipped_pack_is_neither_read_nor_warned_about(self):
        source = (INIR / "modules/common/MascotCatalog.qml").read_text()
        self.assertIn('path: root.packAvailable ? Host.shellPath("assets/images/mascot/manifest.json") : ""', source)
        self.assertIn("if (root.packAvailable && !root.manifestAvailable)", source)


class BarWordTest(unittest.TestCase):
    def test_the_release_part_is_named_for_ryoku_which_updates_it(self):
        source = (INIR / "modules/ansi/bar/PartLoader.qml").read_text()
        self.assertNotIn('name: "inir"', source)

    def test_an_update_and_its_version_are_ryokus(self):
        for path in INIR.rglob("*.qml"):
            text = path.read_text(encoding="utf-8")
            self.assertNotRegex(text, r'"v" \+ ShellUpdates\.|Shima (Shell )?Update"|tr\("[^"\n]*Shima (updates|versions)|Shima %1"\)\.arg\(ShellUpdates', path.name)


class CommandWordTest(unittest.TestCase):
    def test_no_message_sends_a_person_to_a_command_ryoku_does_not_have(self):
        for path in INIR.rglob("*.qml"):
            for text in re.findall(r'Translation\.tr\("((?:[^"\\]|\\.)*)"', path.read_text(encoding="utf-8")):
                self.assertNotRegex(text, r"(run|Run:?) inir |`inir ", path.name)


class LonePartTest(unittest.TestCase):
    def test_a_body_with_no_chassis_paints_itself(self):
        # Alone, the control centre, Orbit and Spotlight were drawn with no background at all.
        source = (INIR / "modules/iris/components/IrisMorphSurface.qml").read_text()
        self.assertIn('color: root.material === "field" && (!root.fieldBacked || RyokuRuntime.irisFrame) ? IrisStyle.bodyClip', source)
        runtime = (INIR / "RyokuRuntime.qml").read_text()
        self.assertIn('irisFrame: barActive || fullActive && Plugins.active === "iris"', runtime)

    def test_the_lone_dock_paints_its_body(self):
        self.assertIn("quiet: !root.ownBody", (INIR / "modules/iris/dock/IrisDock.qml").read_text())
        self.assertIn("ownBody: true", (INIR.parent / "components/dock/shima/Surface.qml").read_text())


class InkTest(unittest.TestCase):
    def test_a_plate_at_no_opacity_is_no_plate(self):
        """Waffle's clock has a plate of 0 by default: with the light theme's ink it vanished on a dark wallpaper."""
        face = (INIR / "modules/waffle/widgets/fluent/WaffleWidgetFace.qml").read_text(encoding="utf-8")
        self.assertRegex(face, r"property bool clear: .*strength <= 0")


class DroppedPartTest(unittest.TestCase):
    def test_a_dropped_part_closes_only_what_it_draws(self):
        """Ryoku drops a part 15 s after its route closes. The launcher's then closed the clipboard or Start menu opened since."""
        parts = {"launcher/spotlight": "if (!root.family && !RyokuRuntime.barActive) GlobalStates.searchOpen = false",
                 "overview/iris-orbit": "if (!root.barHosts) IrisState.orbitOpen = false",
                 "wallpaperPicker/iris-wallpapers": "if (!root.barHosts) root.hide()",
                 "clipboard/iris-clipboard": "if (!root.family) root.hide()",
                 "sidebar/iris-control-center": "if (!root.barHosts && GlobalStates.controlPanelOpen)",
                 "powerMenu/iris-session": "if (!root.panelSetShows) root.hide()",
                 "cheatsheet/iris-cheatsheet": "if (!root.panelSetShows) root.hide()"}
        for name, line in parts.items():
            source = (INIR.parent / f"components/{name}/Main.qml").read_text(encoding="utf-8")
            self.assertIn(line, source.split("Component.onDestruction", 1)[1], name)


class UpstreamFaultTest(unittest.TestCase):
    """One-line repairs of faults upstream still has; a merge that brings its own repair may drop the line here."""
    LINES = {
        # Built at size 0 (the window has none yet), a glyph's strokes never draw: NiHiL's power menu had blank circles.
        "modules/nihil/style/NIcon.qml": "root.text.length > 0 && root.size >= 1",
        # An open sidebar holds the keyboard: the first Escape closed it and not the power menu.
        "modules/shared/sessionScreen/SessionScreen.qml": "GlobalStates.sidebarLeftOpen = GlobalStates.sidebarRightOpen = false",
        # The sum arrives above "Run command", which stayed chosen: Enter ran 249*18% in a terminal.
        "modules/shared/overview/SearchWidget.qml": "root.updateSearchResults();\n                appResults.currentIndex = 0;",
        # The height left out the margins: the last row was cut.
        "modules/shared/clipboard/ClipboardPanel.qml": "contentColumn.implicitHeight + 2 * contentColumn.anchors.margins",
    }

    def test_the_repairs_stand(self):
        for name, line in self.LINES.items():
            self.assertIn(line, (INIR / name).read_text(encoding="utf-8"), name)


class ControlRouteTest(unittest.TestCase):
    def test_the_route_is_closed_after_the_change_that_opened_it(self):
        source = (INIR.parent / "components/sidebar/iris-control-center/Main.qml").read_text()
        self.assertIn("Qt.callLater(root.closeRequested)", source)
        # Where the bar draws the panel, Ryoku's click-away surface would lie over it.
        self.assertIn("const toggle = family ?? (root.barHosts ? ", source)
        self.assertIn("onActiveChanged: Qt.callLater(root.sync)", source)
        # A part loaded for the press is asked twice: the second ask must not toggle the panel shut.
        self.assertIn("if (!root.toggled) toggle()", source)
        self.assertIn("root.toggled = root.active", source)

    @unittest.skipUnless(QS, "Quickshell is not installed")
    def test_dropping_the_part_leaves_the_panel_someone_else_draws(self):
        # Ryoku destroys the part 15 s after its route closes. Only a panel in the part's own window goes with it.
        self.assertIn("panel=true", self.drop(bar=True))
        self.assertIn("panel=false", self.drop(bar=False))

    def drop(self, bar):
        source = (INIR.parent / "components/sidebar/iris-control-center/Main.qml").read_text()
        with tempfile.NamedTemporaryFile("w", suffix=".qml") as part:
            part.write(source[:source.index("    LazyLoader {")] + "}\n")
            part.flush()
            return run(
                {"parts/Control": part.name},
                {"inir/GlobalStates": "property bool controlPanelOpen: false\nfunction familyVerb(target, name) { return null }",
                 "inir/RyokuRuntime": f"property bool fullActive: false\nproperty bool barActive: {str(bar).lower()}\n"
                 "function acquire(part) {}\nfunction release(part) {}",
                 "inir/modules/common/Config": "property bool ready: true",
                 "inir/modules/iris/state/IrisState": "property string morphOwner: ''"},
                " Loader { id: part; sourceComponent: Control { id: control; onCloseRequested: control.active = false } }\n"
                " Timer { interval: 50; running: true; onTriggered: part.item.active = true }\n"
                " Timer { interval: 250; running: true; onTriggered: part.active = false }\n"
                " Timer { interval: 450; running: true; onTriggered: console.log('panel=' + GlobalStates.controlPanelOpen) }",
                types={"inir/modules/iris/control/IrisControlCenter": "import QtQuick\nItem {}"})[1]


class CreditTest(unittest.TestCase):
    def test_every_about_page_and_the_welcome_credit_inir(self):
        # NOTICE, additional term 1.
        pages = [*INIR.glob("modules/*/settings/**/*About*.qml"), INIR / "modules/common/welcome/WelcomeIntroPage.qml"]
        self.assertGreaterEqual(len(pages), 6)
        for page in pages:
            self.assertIn("Based on iNiR by snowarch (https://github.com/snowarch/inir)", page.read_text(), page.name)


class EqualizerTest(unittest.TestCase):
    """Ryoku has one equalizer, and every family's switch, panel and mixer has to mean that one."""

    @unittest.skipUnless(QS, "Quickshell is not installed")
    def test_upstreams_switch_and_sliders_drive_ryokus_equalizer(self):
        _, output = run(
            {"inir/services/deferred/EasyEffects": "services/deferred/EasyEffects.qml",
             "Toggle": "modules/common/models/quickToggles/EasyEffectsToggle.qml",
             "QuickToggleModel": "modules/common/models/quickToggles/QuickToggleModel.qml"},
            {"inir/GlobalStates": GLOBALS + "property bool sidebarRightOpen: true\n"
                                  "function openEqualizer(name) { console.log('PANEL') }",
             "inir/services/Translation": "function tr(text) { return text }",
             "inir/modules/common/Config": "property var options: ({})",
             "inir/modules/common/functions/ShellExec": "",
             "inir/modules/common/widgets/Appearance": "",
             "shell/services/Equalizer": "property bool on: false\nproperty string preset: 'Rock'\n"
                 "function gainAt(i) { return i }\nfunction setOn(v) { on = v; console.log('ON ' + v) }\n"
                 "function setBand(i, db) { console.log('BAND ' + i + ' ' + db) }\n"
                 "function applyPreset(name) { console.log('PRESET ' + name) }"},
            " Toggle { id: tile }\n"
            " Component.onCompleted: { console.log('TILE ' + tile.available + ' ' + tile.toggled); tile.mainAction()\n"
            "  console.log('TILE ' + tile.toggled); tile.altAction()\n"
            "  const eq = EasyEffects; console.log('READY ' + eq.equalizerReady + ' ' + eq.equalizerPreset + ' '\n"
            "   + eq.equalizerBands[9].frequency + ' ' + eq.equalizerBands[9].gain)\n"
            "  eq.setEqualizerBand(0, 3); eq.applyEqualizerPreset('Bass') }")
        for line in ("TILE true false", "ON true", "TILE true", "PANEL", "READY true Rock 16000 9", "BAND 0 3", "PRESET Bass"):
            self.assertIn(line, output)

    def test_every_family_opens_the_panel_once(self):
        # Material loads it from its own list; FullPanels stands in for the others, and only for them.
        self.assertIn("iiEqualizer", json.loads((INIR / "modules/ii/plugin.json").read_text())["enabledPanels"])
        source = (INIR / "FullPanels.qml").read_text()
        self.assertIn('Plugins.active !== "ii" && (GlobalStates.equalizerOpen', source)
        # Without a reader Ryoku's service never starts, and the curve left on stayed silent after a sign-in.
        self.assertIn("equalizerOn: Ryoku.Equalizer.on", source)
        self.assertIn('equalizerEnabled: Plugins.active !== "ii" ||', (INIR / "GlobalStates.qml").read_text())
        # A way in without a command: Shima and ANSi in their launcher, NiHiL on its sound page. Material and Waffle
        # have upstream's own buttons.
        self.assertIn('id === "toggle-easyeffects" ? GlobalStates.openEqualizer("")', (INIR / "modules/iris/settings/IrisSearch.qml").read_text())
        self.assertIn('"toggle-easyeffects": ["equalizer", "open"]', (INIR / "services/deferred/ShellCommands.qml").read_text())
        self.assertIn("NihilState.dismiss(); EasyEffects.openWindow()", (INIR / "modules/nihil/control/ControlList.qml").read_text())

    def test_the_filter_is_no_device_and_no_app(self):
        # ryoku-eq puts a sink and a stream into the graph; the desktop's own mixer hides both by this name.
        self.assertIn('node.audio && !String(node.name).startsWith("ryoku_equalizer")', (INIR / "services/Audio.qml").read_text())

    def test_no_text_names_the_program_ryoku_does_not_ship(self):
        words = set(re.findall(r'^    "(.+?)": "', (INIR / "services/ryoku/RyokuWords.js").read_text(), re.M))
        said = set()
        for path in INIR.rglob("*.qml"):
            source = path.read_text()
            # Its setup texts wait for a state Ryoku's equalizer never has.
            if path.name != "EqualizerContent.qml":
                said |= {text for text in re.findall(r'Translation\.tr\("([^"]*EasyEffects[^"]*)"', source)}
            self.assertNotIn('execDetachedArgs(["easyeffects"]', source, path)
        said |= {"EasyEffects output • %1", "Enable EasyEffects", "Disable EasyEffects", "Enable or disable audio effects"}
        self.assertEqual(said, words)


class DockGapTest(unittest.TestCase):
    def test_the_dock_keeps_ryokus_edge_gap(self):
        # Ryoku's desktop editor shows "Edge gap" for this dock; the room windows leave has to follow it too.
        self.assertIn('Ryoku.Dock.cfg("edgeGap", 0)', (INIR / "modules/iris/frame/IrisFrame.qml").read_text())
        self.assertIn("bodyAir: IrisFrame.dockMargin", (INIR / "modules/iris/dock/IrisDock.qml").read_text())
        self.assertIn('Ryoku.Dock.cfg("edgeGap", 0)', (INIR.parent / "components/dock/shima/Surface.qml").read_text())


class WelcomeEffectsTest(unittest.TestCase):
    @unittest.skipUnless(QS, "Quickshell is not installed")
    def test_continuing_never_switches_effects_back_on(self):
        # An update from 3 opens the welcome once: its recommended effects switched low power off and glass on.
        source = (INIR / "ShimaWelcome.qml").read_text()
        step = re.search(r"    function _enterStep\(.*?\n    }\n", source, re.S).group(0)
        for performance, applied in (("{ compositorBlur: true }", True),
                                     ("{ compositorBlur: true, lowPower: true }", False),
                                     ("{ compositorBlur: true, reduceAnimations: true }", False),
                                     ("{ compositorBlur: false }", False)):
            with self.subTest(performance):
                config = {"inir/modules/common/Config": f"property var options: ({{ performance: {performance} }})"}
                _, output = run({}, config, f"""
 QtObject {{
    id: root
    property bool customSteps: true
    property bool welcomeProfiles: false
    property bool initialProfileApplied: false
    property bool initialPerformanceApplied: false
    property string selectedPerformancePreset: "balanced"
    property string family: "iris"
    property var familyWelcome: null
    function applyPerformancePreset(id: string): void {{ console.log("applied " + id) }}
{step}
 }}
 Component.onCompleted: {{ root._enterStep(1); console.log("entered") }}
""")
                self.assertIn("entered", output)
                self.assertEqual("applied balanced" in output, applied, output)


class PathTest(unittest.TestCase):
    def test_no_about_page_names_a_folder_upstream_would_have_had(self):
        for page in sorted(INIR.glob("modules/*/settings/**/*About*.qml")):
            text = page.read_text(encoding="utf-8")
            self.assertNotRegex(text, r"trimFileProtocol\([^)]*(illogical-impulse|quickshell/inir)", page.name)

    def test_no_compiled_program_is_expected(self):
        source = (INIR / "modules/common/Directories.qml").read_text()
        self.assertIn('Quickshell.env("INIR_ACCEL") || Host.shellPath("scripts/inir-accel")', source)
        for path in (INIR / "modules").rglob("*.qml"):
            self.assertNotRegex(path.read_text(errors="replace"), r'(execDetached\w*\(|command:)\s*\[\s*"inir"', str(path))


if __name__ == "__main__":
    unittest.main()
