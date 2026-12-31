from pathlib import Path
import sys
import subprocess
import tempfile
import shutil
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from ryostore_tools.keybinding_review import contribution_problems
from ryostore_tools.upstream.shortcuts import label
from ryostore_tools.keybindings import (KEYMAP_REASON, PLATFORM, RESERVED, classify, ledger_problems, binding_inventory, needs_decision,
                                        normalize_chord, reviewed_source)


class KeybindingTests(unittest.TestCase):
    def test_aliases_normalize_to_the_same_chord(self):
        for chord in ["Mod+W", "Meta+w", "SUPER + W", "Super+W"]:
            self.assertEqual(normalize_chord(chord), "SUPER+W")
        self.assertEqual(normalize_chord("Super+,"), "SUPER+COMMA")
        self.assertEqual(normalize_chord("Super+."), "SUPER+PERIOD")
        self.assertEqual(normalize_chord("Meta+Esc"), "SUPER+ESCAPE")

    def test_reserved_routes_cannot_be_replaced_by_upstream(self):
        ledger = {"schema": 1, "sources": [], "bindings": [{"id": "bad", "chord": "Meta+V", "command": ["cliphist", "list"], "status": "ported", "reason": "Custom clipboard"}]}
        self.assertIn("reserved", " ".join(ledger_problems(ledger)).lower())

    def test_every_reserved_binding_is_documented_and_platform_owned(self):
        ledger = {"schema": 1, "sources": [], "bindings": [dict(id=row["id"], chord=chord, command=row["command"], status="platform", reason="Ryoku owns this action") for chord, row in RESERVED.items()]}
        self.assertEqual(ledger_problems(ledger), [])

    def test_unported_shortcuts_are_explicit_acceptance_blockers(self):
        ledger = {"schema": 1, "sources": [], "bindings": [{"id": "screen", "chord": "Super+S", "command": [], "status": "unported", "reason": "No public action yet"}]}
        self.assertIn("upstream binding remains unported", " ".join(ledger_problems(ledger, acceptance=True)))

    def test_inventory_retains_dynamic_definitions_instead_of_guessing(self):
        text = 'hl.bind(mainMod .. " + W", hl.dsp.exec_cmd("wallpaper"))\n'
        rows = binding_inventory("keybinds.lua", text.encode())
        self.assertEqual(len(rows), 1)
        self.assertEqual(rows[0]["chord"], "SUPER+W")
        self.assertIn("wallpaper", rows[0]["definition"])

    def test_compact_main_modifier_keeps_the_key_separator(self):
        rows = binding_inventory("keybinds.lua", b'hl.bind(mainMod .. "W", "test")')
        self.assertEqual(rows[0]["chord"], "SUPER+W")

    def test_repeated_dynamic_definitions_have_distinct_stable_ids(self):
        rows = binding_inventory("Host.qml", b"GlobalShortcut {\nGlobalShortcut {\n")
        self.assertEqual(len({r["id"] for r in rows}), 2)

    def test_new_source_cannot_be_approved_by_forging_only_its_digest(self):
        import hashlib
        data = b'hl.bind("SUPER + U", "action")\n'
        bindings = [dict(id=v["id"], chord=k, command=v["command"], status="platform", reason="Ryoku action") for k, v in RESERVED.items()]
        ledger = {"schema": 1, "sources": [{"path": "binds.lua", "sha256": hashlib.sha256(data).hexdigest(), "inventory": []}], "bindings": bindings}
        self.assertFalse(reviewed_source(ledger, "binds.lua", data))

    def test_multiline_qml_sequence_array_keeps_every_reserved_chord(self):
        content = b'Shortcut {\n sequences: [\n "Ctrl+U",\n "Meta+W",\n "Mod4+V"\n ]\n}\n'
        rows = binding_inventory("Main.qml", content)
        chords = [key for row in rows for key in row.get("chords", [row["chord"]])]
        self.assertIn("SUPER+W", chords)
        self.assertIn("SUPER+V", chords)

    def test_sway_bindings_keep_flags_variables_and_dynamic_definitions(self):
        content = b'set $mod Mod4\nbindsym --release $mod+W exec wallpaper\nbindsym $unknown+V exec clipboard\nbindcode --locked 42 exec action\n'
        rows = binding_inventory("sway/keybinds", content)
        self.assertEqual(len(rows), 3)
        self.assertEqual(rows[0]["chord"], "SUPER+W")
        self.assertEqual(rows[1]["chord"], "")
        self.assertIn("$unknown+V", rows[1]["definition"])
        self.assertIn("42", rows[2]["definition"])

    def test_mango_bind_variants_include_reserved_and_unmodified_keys(self):
        content = b'bind=SUPER,W,spawn,wallpaper\nbindc=SUPER+CTRL,Up,viewtoleft\nbind=NONE,Print,spawn,screenshot\n'
        rows = binding_inventory("mango/keybinds.conf", content)
        self.assertEqual([r["chord"] for r in rows], ["SUPER+W", "SUPER+CTRL+UP", "PRINT"])

    def test_qml_loop_increment_is_not_a_global_keybinding(self):
        content = b'function update(entries) {\n for (let j = 0; j < entries.length; ++j) {\n }\n}\n'
        self.assertEqual(binding_inventory("Storage.qml", content), [])

    def test_kdl_chord_with_attributes_is_still_inventoried(self):
        rows = binding_inventory("binds.kdl", b'Mod+Shift+Print hotkey-overlay-title=null { screenshot; }\n')
        self.assertEqual(len(rows), 1)
        self.assertEqual(rows[0]["chord"], "SUPER+SHIFT+PRINT")

    def test_empty_inventory_cannot_approve_sway_or_mango_binding_sources(self):
        import hashlib
        defaults = [dict(id=v["id"], chord=k, command=v["command"], status="platform", reason="Ryoku action") for k, v in RESERVED.items()]
        for path, data in [("sway/keybinds", b'bindsym $mod+W exec upstream\n'), ("mango/keybinds.conf", b'bind=SUPER,W,spawn,upstream\n')]:
            with self.subTest(path=path):
                ledger = {"schema": 1, "sources": [{"path": path, "sha256": hashlib.sha256(data).hexdigest(), "inventory": []}], "bindings": defaults}
                self.assertFalse(reviewed_source(ledger, path, data))

    def ledger(self, path: str, data: bytes, status: str = "unported") -> dict:
        import hashlib
        inventory = binding_inventory(path, data)
        bindings = [dict(id=v["id"], chord=k, command=v["command"], status="platform", reason="Ryoku action") for k, v in RESERVED.items()]
        bindings += [{"id": "upstream-" + row["id"], "sourceId": row["id"], "chord": row["chord"], "command": [], "status": status, "reason": "Legacy definition"} for row in inventory]
        return {"schema": 1, "sources": [{"path": path, "sha256": hashlib.sha256(data).hexdigest(), "inventory": inventory}], "bindings": bindings}

    def test_compositor_keymaps_are_excluded_automatically(self):
        for path, data in [("compositors/niri/keybinds.kdl", b'Mod+T { spawn "term"; }\n'), ("hypr/binds.lua", b'hl.bind("SUPER + U", "action")\n'),
                           ("sway/keybinds", b"bindsym $mod+U exec files\nset $mod Mod4\n")]:
            with self.subTest(path=path):
                ledger = self.ledger(path, data)
                self.assertEqual(ledger_problems(ledger, acceptance=True), [])
                classed = [row for row in classify(ledger)["bindings"] if row.get("sourceId")]
                self.assertEqual({(row["status"], row["reason"]) for row in classed}, {("excluded", KEYMAP_REASON)})
                self.assertTrue(reviewed_source(ledger, path, data))

    def test_in_window_qml_shortcut_needs_no_decision_but_a_global_one_does(self):
        local = b'Item {\n Shortcut { sequence: "Ctrl+U" }\n}\n'
        self.assertEqual(ledger_problems(self.ledger("Panel.qml", local), acceptance=True), [])
        self.assertTrue(reviewed_source(self.ledger("Panel.qml", local), "Panel.qml", local))
        glob = b'Item {\n GlobalShortcut { name: "toggle" }\n}\n'
        self.assertIn("remains unported", " ".join(ledger_problems(self.ledger("Panel.qml", glob), acceptance=True)))
        self.assertFalse(reviewed_source(self.ledger("Panel.qml", glob), "Panel.qml", glob))
        self.assertEqual(ledger_problems(self.ledger("Panel.qml", glob, "excluded"), acceptance=True), [])

    def test_platform_chords_cannot_be_bound_by_items(self):
        self.assertEqual(RESERVED["SUPER+COMMA"]["command"], ["ryoku-shell", "hub", "open"])
        self.assertEqual(RESERVED["SUPER+PERIOD"], {"id": "shell.subshellSettings", "command": ["ryoku-shell", "subshell-settings"]})
        for chord in ("SUPER+SPACE", "SUPER+V", "SUPER+W", "SUPER+ESCAPE", "SUPER+K", "SUPER+TAB", "SUPER+L", "SUPER+COMMA", "SUPER+PERIOD"):
            self.assertIn(chord, PLATFORM)
        ledger = {"schema": 1, "sources": [], "bindings": [dict(id=v["id"], chord=k, command=v["command"], status="platform", reason="Ryoku action") for k, v in RESERVED.items()]}
        ledger["bindings"].append({"id": "launcher", "chord": "Mod+Space", "command": ["fuzzel"], "status": "ported", "reason": "Upstream launcher"})
        self.assertIn("platform chord", " ".join(ledger_problems(ledger)))
        ledger["bindings"][-1].update(status="excluded", command=[])
        self.assertEqual(ledger_problems(ledger), [])

    def test_ipc_targets_are_inventoried_in_every_declaration_form(self):
        content = b"""Item {
    property IpcHandler ipcHandler: IpcHandler { target: "pomodoro"; function toggle() {} }
    IpcHandler {
        id: settings
        // target: "commented"
        function open(page: string): void { console.log("{") }
        target: 'settings'
    }
    BusIpcHandler { target: root.busName }
    readonly property list<QtObject> handlers: [
        IpcHandler { target: "listed" }
    ]
}
"""
        rows = binding_inventory("Shell.qml", content)
        self.assertEqual([r.get("target") for r in rows], ["pomodoro", "settings", "root.busName", "listed"])
        self.assertEqual([r["line"] for r in rows], [2, 3, 9, 11])
        self.assertTrue(all(needs_decision("Shell.qml", r["definition"]) for r in rows))

    def test_global_shortcut_names_are_inventoried(self):
        content = b'Scope {\n GlobalShortcut {\n  name: "launcherToggle"\n  onPressed: root.toggle()\n }\n CustomShortcut { name: "session"; description: "Session" }\n Shortcut { sequence: "Ctrl+Q" }\n}\n'
        rows = binding_inventory("Shortcuts.qml", content)
        self.assertEqual([(r["line"], r.get("name")) for r in rows], [(2, "launcherToggle"), (6, "session"), (7, None)])

    def test_nested_object_name_is_not_its_parents(self):
        rows = binding_inventory("Panel.qml", b'IpcHandler {\n Timer { name: "inner"; target: "inner" }\n target: "outer"\n}\n')
        self.assertEqual(rows[0]["target"], "outer")

    def test_wrapper_and_qualified_types_are_inventoried(self):
        content = b"""Scope {
    CompositorGlobalShortcut {
        name: "workspaceNumber"
        onPressed: root.show()
    }
    Hyprland.GlobalShortcut { name: "overview" }
    ShellIpcHandler { target: "panels" }
    Shortcut { sequence: "Ctrl+Q" }
    KeyboardShortcutHint { text: "not a registration" }
}
"""
        rows = binding_inventory("Shortcuts.qml", content)
        self.assertEqual([(r["line"], r.get("name") or r.get("target")) for r in rows], [(2, "workspaceNumber"), (6, "overview"), (7, "panels"), (8, None)])
        self.assertEqual([needs_decision("Shortcuts.qml", r["definition"]) for r in rows], [True, True, True, False])

    def test_caelestias_internal_ipc_wrapper_is_an_ipc_target(self):
        """caelestia d4880a2b wraps IpcHandler in an inline component, which hid its targets from review."""
        rows = binding_inventory("Audio.qml", b'InternalIpc.Handler {\n function mute(): void {}\n target: "audio"\n}\n')
        self.assertEqual([(r["target"], needs_decision("Audio.qml", r["definition"])) for r in rows], [("audio", True)])
        self.assertEqual(label(rows[0]), ("IpcHandler", "audio"))

    def test_keymaps_do_not_gain_declaration_fields(self):
        rows = binding_inventory("binds.kdl", b'Mod+T { spawn "term"; }\n')
        self.assertNotIn("target", rows[0])
        self.assertNotIn("name", rows[0])


class CategoryMoveShortcutTests(unittest.TestCase):
    def test_unchanged_shortcuts_keep_their_review_identity_when_moved(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            def git(*args):
                return subprocess.run(["git", "-C", str(root), *args], check=True, capture_output=True, text=True).stdout.strip()
            git("init")
            git("config", "user.name", "Test")
            git("config", "user.email", "test@example.com")
            old = root / "barstyles/sample"
            (old / "qml").mkdir(parents=True)
            (old / "item.toml").write_text('id = "sample"\n')
            (old / "qml/Main.qml").write_text('Shortcut { sequence: "Ctrl+U" }\n')
            git("add", ".")
            git("commit", "-m", "Original")
            base = git("rev-parse", "HEAD")
            (root / "subshells").mkdir()
            shutil.move(old, root / "subshells/sample")
            git("add", "-A")
            git("commit", "-m", "Move")
            self.assertEqual(contribution_problems(root, base), [])
            path = root / "subshells/sample/qml/Main.qml"
            path.write_text('Shortcut { sequence: "Ctrl+Y" }\n')
            git("add", "-A")
            git("commit", "-m", "Change shortcut")
            self.assertIn("add data/keybindings.json", "\n".join(contribution_problems(root, base)))


class CatalogueLedgerTests(unittest.TestCase):
    def test_shipped_qml_ledger_entries_match_their_files(self):
        # The CI check reads committed history only, so a QML edit committed
        # without its ledger update passes locally and fails in CI. Compare
        # every shipped QML source in every ledger against the working tree.
        import hashlib
        import json
        root = Path(__file__).resolve().parents[1]
        stale = []
        for ledger_path in sorted((root / "subshells").glob("*/data/keybindings.json")):
            item = ledger_path.parent.parent
            for source in json.loads(ledger_path.read_text())["sources"]:
                file = item / source["path"]
                if not source["path"].endswith(".qml") or not file.is_file():
                    continue
                data = file.read_bytes()
                if source["sha256"] != hashlib.sha256(data).hexdigest() or source["inventory"] != binding_inventory(source["path"], data):
                    stale.append(f"{item.name}: {source['path']}")
        self.assertEqual(stale, [], "stale ledger entries; update data/keybindings.json, announce and rebuild")


if __name__ == "__main__":
    unittest.main()
