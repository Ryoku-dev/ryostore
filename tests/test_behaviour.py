from __future__ import annotations

import json
from pathlib import Path
import shutil
import sys
import tempfile
import unittest


REPO_ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(REPO_ROOT / "tools"))

from ryostore_tools.behaviour import _mask_c_like, _strip_hash_comments, compositor_findings, path_matches, timer_process_findings
from ryostore_tools.catalogue import CatalogueError, build, generate_category
from measurement_fixture import write_measurement
from scaffold_fixture import scaffold


def qml(text: str) -> list[tuple[str, str, str, str]]:
    code, masked = _mask_c_like(text)
    return [("qml/Thing.qml", "qml", code, masked)]


def script(text: str, name: str = "bin/start") -> list[tuple[str, str, str, str]]:
    return [(name, "script", _strip_hash_comments(text), _strip_hash_comments(text))]


def keys(findings) -> list[tuple[str, str]]:
    return [(finding.check, finding.key) for finding in findings]


class LexerTests(unittest.TestCase):
    def test_comments_go_strings_stay_and_offsets_hold(self) -> None:
        text = 'a: "x // y" // hyprctl\n/* niri msg\n */ b: /"/.test(s)\n'
        code, masked = _mask_c_like(text)
        self.assertEqual(len(code), len(text))
        self.assertEqual(code.count("\n"), text.count("\n"))
        self.assertIn('"x // y"', code)
        self.assertNotIn("hyprctl", code)
        self.assertNotIn("niri", code)
        self.assertNotIn("x // y", masked)
        self.assertIn("b: /", masked)


class CompositorTests(unittest.TestCase):
    def test_direct_calls_by_family(self) -> None:
        self.assertEqual(keys(compositor_findings(qml('Process { command: ["hyprctl", "-j", "clients"] }'))), [("compositor", "hyprland")])
        self.assertEqual(keys(compositor_findings(qml("import QtQuick\nimport Quickshell.Hyprland\nItem {}\n"))), [("compositor", "hyprland")])
        self.assertEqual(keys(compositor_findings(qml('Process { command: ["niri", "msg", "-j", "outputs"] }'))), [("compositor", "niri")])
        self.assertEqual(keys(compositor_findings(script("#!/bin/sh\nwf-msg list\n"))), [("compositor", "wayfire")])
        self.assertEqual(keys(compositor_findings(script("#!/bin/sh\nswaymsg -t get_tree\n"))), [("compositor", "sway")])

    def test_one_finding_per_family_and_file(self) -> None:
        found = compositor_findings(qml('X { a: ["hyprctl"]; b: ["hyprctl"]; c: ["niri", "msg"] }'))
        self.assertEqual(sorted(keys(found)), [("compositor", "hyprland"), ("compositor", "niri")])

    def test_comments_and_words_are_not_calls(self) -> None:
        self.assertEqual(compositor_findings(qml("// hyprctl dispatch\n/* niri msg */\nText { text: \"niri\" }\n")), [])
        self.assertEqual(compositor_findings(script("#!/bin/sh\n# hyprctl reload\necho done\n")), [])
        self.assertEqual(compositor_findings(qml("Item { readonly property string hint: \"Hyprland or niri\" }\n")), [])

    def test_regex_literals_name_commands_without_calling_them(self) -> None:
        text = (
            "function stripWrappers(c) {\n"
            "    c = c.replace(/^\\s*(?:sh|bash|zsh|fish)\\s+-l?c\\s+(['\"])([\\s\\S]*)\\1\\s*$/, \"$2\");\n"
            "    c = c.replace(/^\\s*hyprctl\\s+dispatch\\s+exec\\s+/, \"\");\n"
            "    if (/[/'\"]hyprctl/.test(c)) return /niri\\s+msg/.exec(c);\n"
            "    return c;\n"
            "}\n"
        )
        self.assertEqual(compositor_findings(qml(text)), [])
        code, masked = _mask_c_like(text)
        self.assertEqual((len(code), code.count("\n")), (len(text), text.count("\n")))
        self.assertIn('"$2"', code)
        called = text + 'Process { command: ["hyprctl", "reload"] }\n'
        self.assertEqual(keys(compositor_findings(qml(called))), [("compositor", "hyprland")])


class TimerTests(unittest.TestCase):
    def timers(self, body: str) -> list[str]:
        return [finding.detail for finding in timer_process_findings(qml(f"Item {{\n{body}\n}}\n")) if finding.check == "timer"]

    def test_running_true_repeat_is_flagged(self) -> None:
        self.assertEqual(len(self.timers("Timer { interval: 60000; repeat: true; running: true }")), 1)

    def test_one_shot_and_stopped_timers_pass(self) -> None:
        self.assertEqual(self.timers("Timer { interval: 50; running: true }"), [])
        self.assertEqual(self.timers("Timer { id: t; interval: 50; repeat: true }"), [])
        self.assertEqual(self.timers("Timer { interval: 50; repeat: true; running: false }"), [])

    def test_short_interval_needs_an_activity_gate(self) -> None:
        self.assertEqual(len(self.timers("Timer { interval: 250; repeat: true; running: root.ready }")), 1)
        self.assertEqual(self.timers("Timer { interval: 250; repeat: true; running: root.visible && root.ready }"), [])
        self.assertEqual(self.timers("Timer { interval: 250; repeat: true; running: popup.opened }"), [])
        self.assertEqual(self.timers("Timer { interval: 5 * 60 * 1000; repeat: true; running: root.ready }"), [])
        self.assertEqual(self.timers("Timer { interval: Config.minutes * 60000; repeat: true; running: root.ready }"), [])

    def test_default_and_ternary_intervals(self) -> None:
        self.assertEqual(len(self.timers("Timer { repeat: true; running: root.ready }")), 1)
        self.assertEqual(len(self.timers("Timer { interval: fast ? (hot ? 16 : 200) : 5000; repeat: true; running: root.ready }")), 1)

    def test_running_continued_on_next_line(self) -> None:
        body = "Timer {\n    interval: 100\n    repeat: true\n    running: root.ready\n        && root.panelVisible\n}"
        self.assertEqual(self.timers(body), [])

    def test_nested_object_properties_are_not_the_timers(self) -> None:
        body = "Timer {\n    interval: 100\n    repeat: true\n    running: root.visible\n    property Item probe: Item { running: true }\n}"
        self.assertEqual(self.timers(body), [])

    def test_keys_use_the_id_or_ordinal(self) -> None:
        found = timer_process_findings(qml("Item {\nTimer { repeat: true; running: true }\nTimer { id: tick; repeat: true; running: true }\n}\n"))
        self.assertEqual([(f.key, f.line) for f in found], [("Timer@1", 2), ("tick", 3)])


class ProcessTests(unittest.TestCase):
    def processes(self, body: str) -> list[str]:
        return [finding.key for finding in timer_process_findings(qml(f"Item {{\n{body}\n}}\n")) if finding.check == "process"]

    def test_exit_handler_restart_is_flagged(self) -> None:
        self.assertEqual(self.processes("Process { id: watch; running: true; onExited: running = true }"), ["watch"])
        self.assertEqual(self.processes("Process { id: watch; onExited: (code) => { if (code !== 0) watch.running = true } }"), ["watch"])

    def test_restart_through_a_timer_is_flagged(self) -> None:
        body = "Process { id: watch; onExited: again.restart() }\nTimer { id: again; interval: 2000; onTriggered: watch.running = true }"
        self.assertEqual(self.processes(body), ["watch"])

    def test_queued_work_and_wanted_guards_pass(self) -> None:
        self.assertEqual(self.processes("Process { id: saver; onExited: { if (saver.pending !== null) saver.exec([\"true\"]) } }"), [])
        body = "Process { id: cava; onExited: if (root.wanted) again.restart() }\nTimer { id: again; interval: 1500; onTriggered: cava.running = true }"
        self.assertEqual(self.processes(body), [])
        body = "Process { id: watch; onExited: { if (++root.exits <= 5) again.restart() } }\nTimer { id: again; interval: 2000; onTriggered: watch.running = true }"
        self.assertEqual(self.processes(body), [])


class GateTests(unittest.TestCase):
    """The checks inside `tools/build.py`: declaring the compositor or a reviewed allowlist entry."""

    def setUp(self) -> None:
        self.temp = tempfile.TemporaryDirectory()
        self.root = Path(self.temp.name)
        shutil.copytree(REPO_ROOT / "schema", self.root / "schema")
        for category in ("subshells",):
            (self.root / category).mkdir()
        self.item = scaffold(self.root, "hypr-bar")
        self.toml = self.item / "item.toml"
        self.toml.write_text(self.toml.read_text().replace('listed = false\n', ''))
        self.scene = self.item / "qml/components/bar/hypr-bar/Main.qml"
        self.scene.write_text(self.scene.read_text().replace(
            'color: "transparent"', 'color: "transparent"\n    Process { id: probe; command: ["hyprctl", "-j", "monitors"] }', 1))
        write_measurement(self.root, "hypr-bar", "0.1.0")

    def tearDown(self) -> None:
        self.temp.cleanup()

    def allow(self, *entries: dict) -> None:
        path = self.root / "tools/behaviour-allowlist.json"
        path.parent.mkdir(exist_ok=True)
        path.write_text(json.dumps({"schema": 1, "entries": list(entries)}), encoding="utf-8")

    def entry(self, **fields: str) -> dict:
        return {"item": "subshells/hypr-bar", "check": "compositor", "file": "qml/components/bar/hypr-bar/Main.qml", "key": "hyprland", "reason": "Gated on the provider."} | fields

    def test_undeclared_compositor_call_fails_with_the_fix(self) -> None:
        with self.assertRaisesRegex(CatalogueError, r"subshells/hypr-bar/qml/components/bar/hypr-bar/Main.qml:\d+: calls hyprland directly \(hyprctl\); declare requires.windowManager = \"hyprland\""):
            generate_category(self.root, "subshells")

    def test_declared_window_manager_passes_and_reaches_the_registry(self) -> None:
        self.toml.write_text(self.toml.read_text().replace("\n[shell]", '\n[requires]\nwindowManager = "hyprland"\n\n[shell]', 1))
        row = json.loads(generate_category(self.root, "subshells")[self.root / "subshells/registry.json"])["subshells"][0]
        self.assertEqual(row["windowManager"], "hyprland")

    def test_declaring_another_window_manager_still_fails(self) -> None:
        self.toml.write_text(self.toml.read_text().replace("\n[shell]", '\n[requires]\nwindowManager = "niri"\n\n[shell]', 1))
        with self.assertRaisesRegex(CatalogueError, "calls hyprland directly"):
            generate_category(self.root, "subshells")

    def test_allowlist_entry_passes_and_stale_entries_fail(self) -> None:
        self.allow(self.entry())
        build(self.root, [], check=False)
        self.assertEqual(build(self.root, [], check=True), [])
        self.allow(self.entry(), self.entry(check="timer", key="Timer@1", reason="Clock."))
        with self.assertRaisesRegex(CatalogueError, "entry subshells/hypr-bar timer qml/components/bar/hypr-bar/Main.qml Timer@1 matches nothing; remove it"):
            generate_category(self.root, "subshells")
        self.allow(self.entry(), self.entry(item="subshells/gone"))
        with self.assertRaisesRegex(CatalogueError, "names 'subshells/gone', which is not a subshell"):
            build(self.root, [], check=False)

    def test_allowlist_entries_need_a_reason(self) -> None:
        self.allow(self.entry(reason=" "))
        with self.assertRaisesRegex(CatalogueError, r"entries\[0\]: every field is a non-empty string"):
            generate_category(self.root, "subshells")

    def test_ungated_timer_fails_until_gated(self) -> None:
        self.allow(self.entry())
        self.scene.write_text(self.scene.read_text().replace(
            'color: "transparent"', 'color: "transparent"\n    Timer { interval: 100; repeat: true; running: true }', 1))
        with self.assertRaisesRegex(CatalogueError, r"repeating Timer with running: true; gate it on visibility or activity"):
            generate_category(self.root, "subshells")
        self.scene.write_text(self.scene.read_text().replace("running: true }", "running: parent.visible }", 1))
        generate_category(self.root, "subshells")


class PathGlobTests(unittest.TestCase):
    def test_globs_match_files_and_folders(self) -> None:
        self.assertTrue(path_matches("qml/hypr/**", "qml/hypr/a/b.qml"))
        self.assertTrue(path_matches("qml/hypr", "qml/hypr/a/b.qml"))
        self.assertTrue(path_matches("qml/**/Clients.qml", "qml/Clients.qml"))
        self.assertTrue(path_matches("qml/**/Clients.qml", "qml/a/b/Clients.qml"))
        self.assertTrue(path_matches("qml/a?c.qml", "qml/abc.qml"))
        self.assertTrue(path_matches("qml/*/Main.qml", "qml/dock/Main.qml"))
        self.assertFalse(path_matches("qml/*.qml", "qml/a/b.qml"))
        self.assertFalse(path_matches("qml/hyp", "qml/hypr/a.qml"))
        self.assertFalse(path_matches("qml/a.qml", "qml/aXqml"))


class PartGateTests(unittest.TestCase):
    """A part gated on a compositor: the lint allows that compositor's calls in the files its paths name."""

    DOCK = "qml/components/dock/parts-dock"

    def setUp(self) -> None:
        self.temp = tempfile.TemporaryDirectory()
        self.root = Path(self.temp.name)
        shutil.copytree(REPO_ROOT / "schema", self.root / "schema")
        (self.root / "subshells").mkdir()
        self.item = scaffold(self.root, "parts")
        self.toml = self.item / "item.toml"
        self.toml.write_text(self.toml.read_text().replace('listed = false\n', ''))
        write_measurement(self.root, "parts", "0.1.0")
        self.call_hyprland(self.item / self.DOCK / "Main.qml")
        helper = self.item / "qml/hypr/Clients.qml"
        helper.parent.mkdir()
        helper.write_text('import QtQuick\nQtObject { readonly property string tool: "hyprctl" }\n')

    def tearDown(self) -> None:
        self.temp.cleanup()

    @staticmethod
    def call_hyprland(path: Path) -> None:
        text = path.read_text()
        brace = text.index("{\n")
        path.write_text(text[:brace + 2] + '    readonly property string hyprTool: "hyprctl"\n' + text[brace + 2:])

    def gate_dock(self, text: str) -> None:
        component = self.item / self.DOCK / "component.toml"
        component.write_text(component.read_text() + text)

    def shell(self, text: str) -> None:
        self.toml.write_text(self.toml.read_text().replace("barScreenshots = []\n", f"barScreenshots = []\n{text}", 1))

    def built(self) -> tuple[dict, dict]:
        outputs = generate_category(self.root, "subshells")
        manifest = json.loads(outputs[self.item / "manifest.json"])
        registry = json.loads(outputs[self.root / "subshells/registry.json"])["subshells"][0]
        return manifest, registry

    def test_gated_part_passes_and_reaches_the_manifest_only(self) -> None:
        with self.assertRaisesRegex(CatalogueError, f"{self.DOCK}/Main.qml:\\d+: calls hyprland directly"):
            generate_category(self.root, "subshells")
        self.gate_dock('windowManager = "hyprland"\n')
        with self.assertRaisesRegex(CatalogueError, "list the file in its paths"):
            generate_category(self.root, "subshells")
        self.gate_dock(f'paths = ["{self.DOCK}", "qml/hypr/**"]\n')
        self.toml.write_text(self.toml.read_text().replace(
            'file = "data/settings/parts-settings.json"\n', 'file = "data/settings/parts-settings.json"\nwindowManager = "hyprland"\n', 1))
        manifest, registry = self.built()
        dock = manifest["shell"]["provides"]["dock"][0]
        self.assertEqual((dock["windowManager"], dock["paths"]), ("hyprland", [self.DOCK, "qml/hypr/**"]))
        self.assertEqual(manifest["shell"]["provides"]["settings"][0]["windowManager"], "hyprland")
        self.assertNotIn("windowManager", manifest["shell"]["provides"]["launcher"][0])
        # the item stays installable everywhere; the registry keeps ids only
        self.assertNotIn("windowManager", registry)
        self.assertEqual(registry["provides"]["dock"], ["parts-dock"])

    def test_a_gate_on_another_compositor_still_fails(self) -> None:
        self.gate_dock(f'windowManager = "niri"\npaths = ["{self.DOCK}", "qml/hypr"]\n')
        with self.assertRaisesRegex(CatalogueError, "calls hyprland directly"):
            generate_category(self.root, "subshells")

    def test_paths_need_a_window_manager_and_safe_globs(self) -> None:
        self.gate_dock(f'paths = ["{self.DOCK}"]\n')
        with self.assertRaisesRegex(CatalogueError, r"component.toml:paths: needs windowManager"):
            generate_category(self.root, "subshells")
        component = self.item / self.DOCK / "component.toml"
        component.write_text(component.read_text().replace("paths =", 'windowManager = "hyprland"\npaths =').replace(self.DOCK, "data/x"))
        with self.assertRaisesRegex(CatalogueError, r"paths\[0\]: expected an item-relative glob under qml/ or bin/"):
            generate_category(self.root, "subshells")

    def test_globs_match_a_file_and_never_an_ungated_part(self) -> None:
        self.gate_dock('windowManager = "hyprland"\npaths = ["qml/nothing/*.qml"]\n')
        with self.assertRaisesRegex(CatalogueError, r"provides.dock.parts-dock.paths: 'qml/nothing/\*.qml' matches no file"):
            generate_category(self.root, "subshells")
        component = self.item / self.DOCK / "component.toml"
        component.write_text(component.read_text().replace("qml/nothing/*.qml", "qml/components"))
        with self.assertRaisesRegex(CatalogueError, r"'qml/components' matches qml/components/\w+/parts(-\w+)?/\w+.qml, which a part without this gate loads"):
            generate_category(self.root, "subshells")

    def test_item_level_window_manager_excludes_part_gates(self) -> None:
        self.toml.write_text(self.toml.read_text().replace("\n[shell]", '\n[requires]\nwindowManager = "hyprland"\n\n[shell]', 1))
        self.gate_dock('windowManager = "hyprland"\n')
        with self.assertRaisesRegex(CatalogueError, r"requires.windowManager: already limits the whole item; drop it or the gate on provides.dock.parts-dock"):
            generate_category(self.root, "subshells")

    def test_bar_gate_covers_the_bar_and_full_desktop(self) -> None:
        self.gate_dock(f'windowManager = "hyprland"\npaths = ["{self.DOCK}", "qml/hypr"]\n')
        self.call_hyprland(self.item / "qml/components/bar/parts/Main.qml")
        with self.assertRaisesRegex(CatalogueError, "qml/components/bar/parts/Main.qml:\\d+: calls hyprland directly"):
            generate_category(self.root, "subshells")
        self.shell('barPaths = ["qml/components/bar/parts"]\n')
        with self.assertRaisesRegex(CatalogueError, "shell.barPaths: needs barWindowManager"):
            generate_category(self.root, "subshells")
        self.shell('barWindowManager = "hyprland"\n')
        manifest, registry = self.built()
        self.assertEqual((manifest["shell"]["barWindowManager"], manifest["shell"]["barPaths"]), ("hyprland", ["qml/components/bar/parts"]))
        self.assertNotIn("windowManager", registry)

    def test_shared_compositor_paths_need_a_gated_part(self) -> None:
        self.call_hyprland(self.item / "qml/shared/LauncherBody.qml")
        self.gate_dock(f'windowManager = "hyprland"\npaths = ["{self.DOCK}", "qml/hypr"]\n')
        with self.assertRaisesRegex(CatalogueError, "qml/shared/LauncherBody.qml:\\d+: calls hyprland directly"):
            generate_category(self.root, "subshells")
        self.shell('sharedCompositorPaths = ["qml/shared/*.qml"]\n')
        manifest, _registry = self.built()
        self.assertNotIn("sharedCompositorPaths", manifest["shell"])
        component = self.item / self.DOCK / "component.toml"
        component.write_text(component.read_text().replace('windowManager = "hyprland"\n', "").replace(
            f'paths = ["{self.DOCK}", "qml/hypr"]\n', ""))
        with self.assertRaisesRegex(CatalogueError, "shell.sharedCompositorPaths: needs a part gated on a compositor"):
            generate_category(self.root, "subshells")


if __name__ == "__main__":
    unittest.main()
