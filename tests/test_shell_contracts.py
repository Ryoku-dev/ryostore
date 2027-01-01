from __future__ import annotations

import importlib.util
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile
import unittest
from unittest import mock


REPO_ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(REPO_ROOT / "tools"))

from ryostore_tools.behaviour import _mask_c_like
from ryostore_tools.platform import KIND_FAMILIES


# sidebar-left is Super+Esc, which Ryoku answers with the selected quick
# settings part. A subshell that answers it too opens a second panel on the
# same press (Imi 2.4.0 did). Asking for the route is fine; handling it is not.
HANDLER = re.compile(r"\bfunction\s+onSurfaceRequested\s*\(|\bonSurfaceRequested\s*:")
REQUEST = re.compile(r"""\brequestSurfaceActive\s*\(\s*["']sidebar-left["']""")
# Ryoku applies a preset by writing one setting per kind. Widget sets are
# switched on per widget and data kinds are never chosen, so a preset naming
# one fails to apply at all (Chroma 1.4.0 named desktopWidgets).
UNSELECTABLE = {"widgets", "data"}


def handler_bodies(text: str) -> list[tuple[int, str]]:
    code, masked = _mask_c_like(text)
    bodies = []
    for match in HANDLER.finditer(masked):
        start = masked.find("{", match.end())
        if start < 0:
            continue
        depth = 0
        for end in range(start, len(masked)):
            depth += {"{": 1, "}": -1}.get(masked[end], 0)
            if depth == 0:
                break
        bodies.append((code.count("\n", 0, match.start()) + 1, code[start:end + 1]))
    return bodies


def sidebar_left_handlers(text: str) -> list[int]:
    if "onSurfaceRequested" not in text:
        return []
    return [line for line, body in handler_bodies(text) if "sidebar-left" in REQUEST.sub("", body)]


def unselectable_components(preset: dict) -> list[str]:
    return sorted(kind for kind in preset.get("components", {}) if KIND_FAMILIES.get(kind) in UNSELECTABLE)


class SurfaceRouteTests(unittest.TestCase):
    def test_no_subshell_handles_sidebar_left(self) -> None:
        offenders = [
            f"{path.relative_to(REPO_ROOT)}:{line}"
            for path in sorted((REPO_ROOT / "subshells").rglob("*.qml"))
            for line in sidebar_left_handlers(path.read_text(encoding="utf-8", errors="replace"))
        ]
        self.assertEqual(offenders, [], "these onSurfaceRequested handlers answer sidebar-left (Super+Esc)")

    def test_detects_a_handler_and_allows_a_request(self) -> None:
        handled = 'Connections {\n function onSurfaceRequested(id, mon, ctx) {\n  if (id.split("#")[0] === "sidebar-left") open();\n }\n}\n'
        bound = 'Connections {\n onSurfaceRequested: (id) => { if (id === \'sidebar-left\') { open(); } }\n}\n'
        requested = 'Connections {\n function onSurfaceRequested(id) {\n  if (id === "x") ShellState.requestSurfaceActive("sidebar-left", "");\n }\n}\n'
        commented = 'Connections {\n function onSurfaceRequested(id) {\n  // not "sidebar-left": Ryoku owns it\n }\n}\n'
        outside = 'Item {\n function onSurfaceRequested(id) { if (id === "x") {} }\n function go() { route("sidebar-left") }\n}\n'
        self.assertEqual(sidebar_left_handlers(handled), [2])
        self.assertEqual(sidebar_left_handlers(bound), [2])
        self.assertEqual(sidebar_left_handlers(requested), [])
        self.assertEqual(sidebar_left_handlers(commented), [])
        self.assertEqual(sidebar_left_handlers(outside), [])


class PresetKindTests(unittest.TestCase):
    def test_no_preset_names_a_kind_ryoku_cannot_select(self) -> None:
        offenders = {
            str(path.relative_to(REPO_ROOT)): kinds
            for path in sorted((REPO_ROOT / "subshells").glob("*/data/presets/*.json"))
            if (kinds := unselectable_components(json.loads(path.read_text(encoding="utf-8"))))
        }
        self.assertEqual(offenders, {}, "Ryoku rejects the whole preset when it names these kinds")

    def test_flags_widget_sets_and_keeps_selectable_kinds(self) -> None:
        self.assertEqual(unselectable_components({"components": {"bar": "x", "desktopWidgets": "x-widgets"}}), ["desktopWidgets"])
        self.assertEqual(unselectable_components({"components": {"bar": "x", "launcher": "x", "sidebar": "x"}}), [])


class ValentinesPopoutTests(unittest.TestCase):
    def test_clock_and_tray_draw_the_full_card_outside_the_bar(self):
        bar = REPO_ROOT / "subshells/valentines/qml/modules/bar"
        for name, window in (("StagePopout", "stageWin"), ("TrayMenuPopout", "trayWin")):
            with self.subTest(popout=name):
                source = (bar / (name + ".qml")).read_text()
                surface = source.split("id: glassCard", 1)[1].split("MouseArea {", 1)[0]
                self.assertNotIn("necked: true", surface)
                self.assertIn("y: " + window + ".bodyAbsY", surface)
                self.assertIn("height: " + window + ".bodyH", surface)
                self.assertIn("radius: " + window + ".cardR", surface)
                self.assertIn("ValenPalette.glassVeil.a", surface)


class HostServiceTests(unittest.TestCase):
    subshells = REPO_ROOT / "subshells"

    def test_valentines_reads_the_recorder_and_night_light_ryoku_has(self):
        qml = self.subshells / "valentines/qml"
        self.assertIn("hostRecorder.elapsedSec ", (qml / "services/RecorderService.qml").read_text())
        self.assertIn("PowerService.hostNightLight = Ryoku.Nightlight", (qml / "ryoku/RyokuAdapter.qml").read_text())
        self.assertNotIn("ryoku-shell nightlight", (qml / "services/PowerService.qml").read_text())

    def test_python_can_stop_a_recording_from_its_bar(self):
        face = (self.subshells / "python/qml/bar/faces/info/InfoFace.qml").read_text()
        self.assertIn("Ryoku.Recorder.stop()", face)

    def test_the_python_volume_shadow_reads_its_own_shape(self):
        # StyleRect clips through its own layer; a second effect on it pads the shared texture.
        source = (self.subshells / "python/qml/volume/VolumePopup.qml").read_text()
        self.assertNotIn("source: centralCore", source)

    def test_a_caelestia_toast_card_lets_go_when_it_is_destroyed(self):
        self.assertIn("Component.onDestruction: modelData?.unlock(toast)",
                      (self.subshells / "caelestia/qml/modules/utilities/toasts/Toasts.qml").read_text())


class QSBarTranslationTests(unittest.TestCase):
    qml = REPO_ROOT / "subshells/qsbar/qml"

    def test_boost_label_leaves_the_state_visible(self):
        volume = (self.qml / "panels/VolumePanel.qml").read_text()
        label = volume.split("id: boostTile", 1)[1].split("UiText {", 2)[1]
        self.assertIn("anchors.right: boostState.left", label)
        self.assertIn("elide: Text.ElideRight", label)

    def test_equalizer_toggle_grows_for_translated_states(self):
        media = (self.qml / "panels/MprisPanel.qml").read_text()
        toggle = media.split("id: eqToggle\n", 1)[1].split("UiText {", 1)[0]
        self.assertIn("eqToggleLabel.implicitWidth", toggle)

    def test_dns_label_fits_its_button(self):
        dns = (self.qml / "components/DnsProviderSection.qml").read_text()
        label = dns.split("id: providerButton", 1)[1].split("UiText {", 1)[1].split("}", 1)[0]
        self.assertIn("width: parent.width", label)
        self.assertIn("fontSizeMode: Text.HorizontalFit", label)
        self.assertIn("elide: Text.ElideRight", label)

    def test_network_names_leave_room_for_status_and_controls(self):
        network = (self.qml / "panels/NetworkPanel.qml").read_text()
        self.assertIn("anchors.right: rightInfo.left", network)
        self.assertIn("connTag.implicitWidth", network)
        for label in ("speedTestLabel", "wifiToggleLabel"):
            self.assertIn(label + ".implicitWidth", network)



class MinflairPackageWindowTest(unittest.TestCase):
    def test_the_search_script_is_found_beside_the_window(self) -> None:
        # shellDir is Ryoku's shell, not the item: every list came back empty.
        folder = Path(__file__).resolve().parent.parent / "subshells/minflair/qml/Modules/PackageManager"
        qml = (folder / "Components/PackageSearchController.qml").read_text()
        self.assertIn('Qt.resolvedUrl("../scripts/search_packages.py")', qml)
        self.assertNotIn("Quickshell.shellDir", qml)
        self.assertTrue((folder / "scripts/search_packages.py").is_file())

    def test_a_notice_from_the_helper_does_not_lose_the_results(self) -> None:
        # yay prints this to stdout when the AUR is unreachable; read in pairs, every result was lost.
        found = (" -> Showing repo packages only\n"
                 "extra/figlet 2.2.5-6 (100.0 KiB 200.0 KiB) \n"
                 "    A program for making large letters\n")
        path = Path(__file__).resolve().parent.parent / (
            "subshells/minflair/qml/Modules/PackageManager/scripts/search_packages.py")
        spec = importlib.util.spec_from_file_location("search_packages", path)
        script = importlib.util.module_from_spec(spec)
        # No bytecode beside the item's file, and the script sets LC_ALL when it loads.
        with mock.patch.object(sys, "dont_write_bytecode", True), mock.patch.dict(os.environ):
            spec.loader.exec_module(script)

        def run(args, **_):
            out = found if args[1] == "-Ss" else "figlet\n"
            return subprocess.CompletedProcess(args, 0, out, "")

        with mock.patch.object(script.subprocess, "run", run):
            results = script.search_packages("figlet")
        self.assertEqual([(r["name"], r["description"]) for r in results],
                         [("figlet", "A program for making large letters")])

        # The same name in two repositories is one card: the one pacman would install, whatever the order.
        rows = [{"name": "figlet", "repo": "extra"}, {"name": "toilet", "repo": "aur"},
                {"name": "figlet", "repo": "cachyos"}]
        repos = subprocess.CompletedProcess([], 0, "cachyos\nextra\n", "")
        with mock.patch.object(script.subprocess, "run", lambda *a, **k: repos):
            self.assertEqual(script.one_per_name(rows), [rows[1], rows[2]])


    def test_the_search_script_gives_its_helper_no_input(self) -> None:
        # The shell leaves stdin open; yay waited on it until the timeout emptied the list.
        script = Path(__file__).resolve().parent.parent / (
            "subshells/minflair/qml/Modules/PackageManager/scripts/search_packages.py")
        tools = {"paru": "cat >/dev/null\nprintf 'extra/figlet 2.2.5-6\\n    Large letters\\n'", "pacman": "exit 0",
                 "pacman-conf": "exit 0"}
        with tempfile.TemporaryDirectory() as tmp:
            for name, body in tools.items():
                Path(tmp, name).write_text(f"#!/bin/sh\n{body}\n")
                Path(tmp, name).chmod(0o755)
            run = subprocess.Popen([sys.executable, "-B", str(script), "figlet"], env={"PATH": f"{tmp}:/usr/bin:/bin"},
                                   stdin=subprocess.PIPE, stdout=subprocess.PIPE)
            try:
                run.wait(timeout=10)
                self.assertIn(b"figlet", run.stdout.read())
            finally:
                run.kill()
                run.stdin.close()
                run.stdout.close()
                run.wait()


    def test_the_window_gets_out_of_the_terminals_way(self) -> None:
        # Floating, it covered the terminal that asks for the password.
        host = (REPO_ROOT / "subshells/minflair/qml/Modules/PackageManager/PackageWindow.qml").read_text()
        session = host[host.index("PackageInstallSession {"):host.index("sourceComponent:")]
        self.assertIn("onRunningChanged", session)
        self.assertIn("packageManagerLoader.item.isOpen = false", session)
        self.assertIn('AppState.openWidget("packagemanager")', session)

    def test_the_bar_alone_has_the_package_window_and_the_launcher_alone_has_somewhere_to_go(self):
        # Without the subshell, "Update" and "Package Manager" opened nothing.
        qml = REPO_ROOT / "subshells/minflair/qml"
        for entry in ("components/bar/minflair/Main.qml", "extras/Main.qml"):
            self.assertRegex((qml / entry).read_text(), r"\bPackageWindow \{", entry)
        parts = json.loads((REPO_ROOT / "subshells/minflair/manifest.json").read_text())["parts"]
        for part in ("bar", "desktop"):
            for name in ("PackageWindow.qml", "scripts/search_packages.py", "scripts/featured_packages.json"):
                self.assertIn(f"qml/Modules/PackageManager/{name}", parts[part]["files"] + parts["core"]["files"], part)
        # Ryoku destroys a launcher 15 s after it closes, so it must not hold the window or an install.
        self.assertNotIn("PackageWindow {", (qml / "components/launcher/minflair-launcher/Main.qml").read_text())
        launcher = (qml / "Modules/Launcher/LauncherContent.qml").read_text()
        self.assertIn('item.widgetId === "packagemanager" && !AppState.packageHosts.length', launcher)

    def test_details_describe_the_copy_pacman_installs(self):
        parts = REPO_ROOT / "subshells/minflair/qml/Modules/PackageManager/Components"
        self.assertIn('line.startsWith("Repository") && result["Repository"] !== undefined', (parts / "PackageDetailsOverlay.qml").read_text())
        self.assertIn('if (line.trim() === "" && i > 0)', (parts / "PackageDelegate.qml").read_text())

    def test_a_long_repository_name_shortens_before_the_size_or_the_button(self) -> None:
        card = (REPO_ROOT / "subshells/minflair/qml/Modules/PackageManager/Components/PackageDelegate.qml").read_text()
        self.assertIn("Layout.maximumWidth: implicitWidth", card)
        self.assertEqual(card.count("Layout.minimumWidth: implicitWidth"), 2)

    def test_only_web_pages_open_from_a_package(self) -> None:
        # The URL is written by whoever packaged it; file: or a custom scheme must not be opened.
        card = (Path(__file__).resolve().parent.parent / (
            "subshells/minflair/qml/Modules/PackageManager/Components/PackageResourcesCard.qml")).read_text()
        self.assertEqual(card.count("Qt.openUrlExternally("), 1)
        self.assertIn("if (/^https?:\\/\\//i.test(url))\n            Qt.openUrlExternally(url);", card)


if __name__ == "__main__":
    unittest.main()
