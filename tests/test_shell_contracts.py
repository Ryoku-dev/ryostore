from __future__ import annotations

import json
from pathlib import Path
import re
import sys
import unittest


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


if __name__ == "__main__":
    unittest.main()
