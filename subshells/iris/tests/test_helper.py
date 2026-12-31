#!/usr/bin/env python3
"""Checks for Shima's own helper: the verb contract, the answers, the security points.

The helper stands in for two compiled programs the upstream shell ran: its Go CLI
(``inir``) and its Rust accelerator (``inir-accel``). Everything here runs with fake
programs on PATH and temporary homes: no network, no desktop, no session.
"""

import contextlib
import ctypes
import hashlib
import http.server
import importlib.util
import io
import json
import os
from pathlib import Path
import re
import shutil
import signal
import socket
import subprocess
import sys
import tempfile
import threading
import time
import unittest
from unittest import mock

ITEM = Path(__file__).resolve().parents[1]
SCRIPTS = ITEM / "qml" / "inir" / "scripts"
PACKAGE = SCRIPTS / "shima"
CONTRACT = ITEM / "data" / "helper-contract.json"
QML = ITEM / "qml"

HELPERS = {"inir": SCRIPTS / "inir", "accel": SCRIPTS / "inir-accel"}


# --------------------------------------------------------------------------- #
# the inventory: what the item's own QML asks of a helper
# --------------------------------------------------------------------------- #

# The names the QML gives a helper: a property, the shell's script path, or accel-run.
HELPER_REF = (r'(?:Directories\.(?P<prop>inir|accelPath)|ShellExec\.(?P<exec>inir)\(\s*\['
              r'|(?P<run>accel-run)"\)|(?P<daemon>lockStateDaemonPath)|scripts/(?P<path>inir)"\))')
DIRECT = re.compile(HELPER_REF + r'\s*,?\s*"(?P<verb>[^"$]+)"')
# Verbs named elsewhere, in a list built later or in a shell string.
HIDDEN = re.compile(r'(?<![\w.])(__[a-z][a-z0-9-]+)')


def scan_text(text):
    """(program or None, verb) for every verb this QML or JS asks of a helper."""
    text = "\n".join(line for line in text.splitlines() if not line.lstrip().startswith("//"))
    found = set()
    for match in DIRECT.finditer(text):
        accel = match["prop"] == "accelPath" or match["run"] or match["daemon"]
        found.add(("accel" if accel else "inir", match["verb"]))
    named = {verb for _, verb in found}
    found |= {(None, verb) for verb in HIDDEN.findall(text) if verb not in named}
    return found


def scan_verbs(root=QML):
    found = set()
    for path in sorted(root.rglob("*")):
        if path.suffix in (".qml", ".js") and path.is_file():
            found |= scan_text(path.read_text(encoding="utf-8", errors="replace"))
    return found


def ipc_handlers(root=QML):
    """target -> the functions this item's IpcHandlers answer."""
    found = {}
    for path in root.rglob("*.qml"):
        text = path.read_text(encoding="utf-8", errors="replace")
        for start in re.finditer(r"\bIpcHandler\s*\{", text):
            depth, at = 1, start.end()
            while depth and at < len(text):
                depth += {"{": 1, "}": -1}.get(text[at], 0)
                at += 1
            body = text[start.end():at]
            target = re.search(r'\btarget:\s*"(\w+)"\s*$', body, re.M)
            if target:
                found.setdefault(target[1], set()).update(re.findall(r"\bfunction\s+(\w+)\s*\(", body))
    return found


# Shell targets called as `inir <target> <function>`. panelFamily is upstream's shell.qml,
# which this item has not: the call fails with Ryoku's own line until it does.
IPC_TARGETS = ("background", "panelFamily")
# Item ids and markers in the QML that only look like verbs.
NOT_VERBS = {"__available", "__custom", "__inir", "__launcher", "__math", "__piece",
             "__playpause", "__reverse", "__run", "__web"}


class Inventory(unittest.TestCase):
    """The contract file is the only place a verb may be decided."""

    @classmethod
    def setUpClass(cls):
        cls.rows = json.loads(CONTRACT.read_text(encoding="utf-8"))

    def test_scanner_reads_the_shapes_it_claims(self):
        samples = {
            'command: [Directories.inir, "__cliphist", "copy"]': ("inir", "__cliphist"),
            '[\n  Directories.accelPath,\n  "thumbgen-one", file]': ("accel", "thumbgen-one"),
            'ShellExec.inir(["restart"])': ("inir", "restart"),
            '[Quickshell.shellPath("scripts/lib/accel-run"), "osk-layout-labels"]':
                ("accel", "osk-layout-labels"),
            'command: [root.lockStateDaemonPath, "keyboard-lock-daemon"]':
                ("accel", "keyboard-lock-daemon"),
            '["bash", "-c", `"$1" __ocr "$2"`]': (None, "__ocr"),
        }
        for text, want in samples.items():
            self.assertIn(want, scan_text(text), text)

    def test_contract_shape(self):
        self.assertEqual(self.rows.get("schema"), 1)
        rows = self.rows["verbs"]
        self.assertTrue(rows)
        self.assertEqual(rows, sorted(rows, key=lambda r: (r["program"], r["verb"])))
        keys = [(r["program"], r["verb"]) for r in rows]
        self.assertEqual(len(keys), len(set(keys)), "one row per verb")
        for row in rows:
            self.assertEqual(set(row) - {"ours"}, {"program", "verb", "answer", "reason", "users"})
            self.assertIn(row["program"], ("inir", "accel"))
            self.assertIn(row["answer"], ("own", "ryoku", "none"))
            self.assertGreaterEqual(len(row["reason"]), 20, f"{row['verb']} has no reason")
            self.assertTrue(row["users"], f"{row['verb']} has no caller")
            for user in row["users"]:
                self.assertNotIn(user, ("", "?"), f"{row['verb']} names no caller")

    def test_users_are_files_of_the_item_or_marked_upstream(self):
        for row in self.rows["verbs"]:
            for user in row["users"]:
                if not user.startswith("upstream:"):
                    self.assertTrue((QML / "inir" / user).is_file() or (QML / user).is_file(),
                                    f"{row['verb']}: {user}")

    def test_every_own_verb_has_a_check(self):
        source = Path(__file__).read_text(encoding="utf-8")
        missing = [r["verb"] for r in self.rows["verbs"]
                   if r["answer"] == "own" and f'"{r["verb"]}"' not in source]
        self.assertEqual(missing, [])

    def test_contract_covers_the_item(self):
        known = {(r["program"], r["verb"]) for r in self.rows["verbs"]}
        names = {verb for _, verb in known}
        # `inir <target> <function>` is the ipc row: any target of the running shell.
        missing = sorted(
            f"{program or '?'} {verb}" for program, verb in scan_verbs()
            if verb not in NOT_VERBS and ((program, verb) not in known if program else verb not in names)
            and not (program == "inir" and not verb.startswith("_") and ("inir", "ipc") in known
                     and verb in IPC_TARGETS))
        self.assertFalse(missing, "helper verbs with no contract row: " + ", ".join(missing))

    def test_every_row_is_answered(self):
        """Each verb has a handler, so `none` still gives its one clear line."""
        sys.path.insert(0, str(SCRIPTS))
        from shima import accel, cli  # noqa: E402
        tables = {"inir": cli.TABLE, "accel": accel.TABLE}
        for row in self.rows["verbs"]:
            self.assertIn(row["verb"], tables[row["program"]],
                          f"{row['program']} {row['verb']} is inventoried but not answered")
        for program, table in tables.items():
            listed = {r["verb"] for r in self.rows["verbs"] if r["program"] == program}
            for verb in sorted(set(table) - listed):
                self.fail(f"{program} answers {verb}, which the contract does not list")

    def test_none_rows_say_what_breaks(self):
        for row in self.rows["verbs"]:
            if row["answer"] != "none":
                continue
            lower = row["reason"].lower()
            self.assertTrue(any(word in lower for word in
                                ("ryoku", "store", "ryogami", "no ryoku", "settings")),
                            f"none row {row['verb']} does not name the owner")


# --------------------------------------------------------------------------- #
# the helper itself
# --------------------------------------------------------------------------- #


TOOLS = ("sh", "cat", "sleep", "true", "mkdir", "env", "python3", "printf", "touch", "cp", "bash", "dirname")


class Harness(unittest.TestCase):
    """One temp home and a PATH that holds only fakes and a few basics: no session, no network."""

    def setUp(self):
        self.root = Path(tempfile.mkdtemp(prefix="shima-test-"))
        self.addCleanup(shutil.rmtree, self.root, ignore_errors=True)
        self.home = self.root / "home"
        self.bin = self.root / "bin"
        self.base = self.root / "base"
        self.log = self.root / "calls.log"
        for folder in (self.bin, self.base, self.root / "run", self.home / ".config",
                       self.home / ".local/share", self.home / ".local/state",
                       self.home / ".cache"):
            folder.mkdir(parents=True, exist_ok=True)
        (self.root / "run").chmod(0o700)
        for tool in TOOLS:
            (self.base / tool).symlink_to(shutil.which(tool))
        self.env = {
            "HOME": str(self.home),
            "USER": "tester",
            "PATH": f"{self.bin}:{self.base}",
            "XDG_CONFIG_HOME": str(self.home / ".config"),
            "XDG_DATA_HOME": str(self.home / ".local/share"),
            "XDG_STATE_HOME": str(self.home / ".local/state"),
            "XDG_CACHE_HOME": str(self.home / ".cache"),
            "XDG_RUNTIME_DIR": str(self.root / "run"),
            "LOG": str(self.log),
        }

    def fake(self, name, body=""):
        """A PATH program that records how it was called and then runs `body`."""
        script = self.bin / name
        script.write_text(f'#!/bin/sh\necho "{name} $*" >> "$LOG"\n{body}\n', encoding="utf-8")
        script.chmod(0o755)
        return script

    def calls(self):
        return self.log.read_text(encoding="utf-8").splitlines() if self.log.exists() else []

    def argv(self, program, verb, args):
        return [sys.executable, str(HELPERS[program]), verb, *[str(a) for a in args]]

    def call(self, program, verb, *args, stdin=b"", env=None, timeout=20):
        done = subprocess.run(self.argv(program, verb, args), input=stdin, capture_output=True,
                              timeout=timeout, cwd=str(self.root), env={**self.env, **(env or {})})
        err = done.stderr.decode("utf-8", "replace")
        self.assertNotIn("Traceback", err, f"{program} {verb} {args}: {err}")
        return done.returncode, done.stdout.decode("utf-8", "replace"), err

    def inir(self, verb, *args, **kwargs):
        return self.call("inir", verb, *args, **kwargs)

    def accel(self, verb, *args, **kwargs):
        return self.call("accel", verb, *args, **kwargs)

    def start(self, program, verb, *args, env=None, stdin=subprocess.DEVNULL):
        child = subprocess.Popen(self.argv(program, verb, args), stdout=subprocess.PIPE,
                                 stderr=subprocess.PIPE, stdin=stdin, cwd=str(self.root),
                                 env={**self.env, **(env or {})})

        def end():
            if child.poll() is None:
                child.kill()
            child.communicate()

        self.addCleanup(end)
        return child

    def mode(self, path):
        return os.stat(path).st_mode & 0o777

    def gone(self, pid, seconds=5):
        deadline = time.monotonic() + seconds
        while time.monotonic() < deadline:
            try:
                state = Path(f"/proc/{pid}/stat").read_text().rsplit(")", 1)[1].split()[0]
            except OSError:
                return True
            if state == "Z":
                return True
            time.sleep(0.05)
        return False


class PackageFolder(Harness):
    def test_the_helpers_leave_nothing_in_the_package(self):
        # Ryoku takes a file it did not ship for damage and unpacks the item again under the running shell.
        scripts = self.root / "scripts"
        shutil.copytree(HELPERS["inir"].parent, scripts, ignore=shutil.ignore_patterns("__pycache__"))
        for program in ("inir", "inir-accel"):
            subprocess.run([sys.executable, str(scripts / program), "--help"], capture_output=True, timeout=20, env=self.env)
        self.assertEqual([str(p) for p in scripts.rglob("__pycache__")], [])


class Launching(Harness):
    def test_has_command_answers_with_the_exit_code(self):
        self.fake("fish")
        self.assertEqual(self.inir("__has-command", "fish")[0], 0)
        self.assertEqual(self.inir("__has-command", "no-such-program")[0], 1)

    def test_exec_at_runs_there_and_keeps_the_exit_code(self):
        where = self.root / "work dir"
        where.mkdir()
        self.fake("here", 'echo "$PWD"; exit 7')
        code, out, _ = self.inir("__exec-at", where, "here", "a b")
        self.assertEqual((code, out.strip()), (7, str(where)))
        self.assertEqual(self.calls(), ["here a b"])

    def test_launch_app_goes_through_ryokus_launcher_without_the_shells_variables(self):
        self.fake("ryoku-host", 'echo "${QT_SCALE_FACTOR-none}"')
        code, out, err = self.inir("__launch-app", "An app", self.root, "app", "--flag",
                                   env={"QT_SCALE_FACTOR": "2"})
        self.assertEqual((code, out.strip()), (0, "none"), err)
        self.assertEqual(self.calls(), [f"ryoku-host app --cwd {self.root} --label An app -- app --flag"])

    def test_launch_app_without_the_seam_runs_the_program(self):
        self.fake("app", 'echo "$PWD"')
        self.assertEqual(self.inir("__launch-app", "", self.root, "app")[1].strip(), str(self.root))

    def test_open_directory_skips_a_terminal_as_folder_app(self):
        self.fake("xdg-mime", "echo kitty-open.desktop")
        self.fake("xdg-open")
        self.assertEqual(self.inir("__open-directory", "/tmp")[0], 0)
        self.assertEqual(self.calls()[-1], "xdg-open /tmp")
        self.fake("xdg-mime", "echo org.gnome.Nautilus.desktop")
        self.fake("gtk-launch")
        self.inir("__open-directory", "/tmp")
        self.assertEqual(self.calls()[-1], "gtk-launch org.gnome.Nautilus /tmp")

    def test_parent_bound_dies_with_its_parent(self):
        pidfile = self.root / "pid"
        self.fake("monitor", f'echo $$ > "{pidfile}"; exec sleep 30')
        script = (f'"{sys.executable}" "{HELPERS["inir"]}" __parent-bound $$ monitor '
                  '>/dev/null 2>&1 & while [ ! -s "$1" ]; do sleep 0.05; done')
        subprocess.run(["sh", "-c", script, "sh", str(pidfile)], env=self.env, timeout=20)
        self.assertTrue(self.gone(int(pidfile.read_text())), "the program outlived its parent")

    def test_parent_bound_refuses_a_parent_that_is_already_gone(self):
        self.fake("monitor")
        self.assertEqual(self.inir("__parent-bound", "999999", "monitor")[0], 1)
        self.assertEqual(self.calls(), [])


class PrivateFiles(Harness):
    def test_write_is_private_and_refuses_a_symlink(self):
        target = self.root / "out/state"
        self.assertEqual(self.inir("__private-file", "write", target, stdin=b"secret")[0], 0)
        self.assertEqual((target.read_bytes(), self.mode(target)), (b"secret", 0o600))
        other = self.root / "other"
        other.write_text("keep")
        link = self.root / "link"
        link.symlink_to(other)
        code, _, err = self.inir("__private-file", "write", link, stdin=b"over")
        self.assertEqual((code, other.read_text()), (1, "keep"), err)

    def test_an_existing_folder_keeps_its_mode(self):
        folder = self.root / "Pictures"
        folder.mkdir(mode=0o755)
        folder.chmod(0o755)
        self.inir("__private-file", "write", folder / "a", stdin=b"x")
        self.assertEqual(self.mode(folder), 0o755)

    def test_copy_publishes_whole_trees_and_never_overwrites(self):
        source = self.root / "source"
        (source / "sub").mkdir(parents=True)
        (source / "sub/f").write_text("v")
        target = self.root / "shelf/item"
        self.assertEqual(self.inir("__private-file", "copy", source, target)[0], 0)
        self.assertEqual((target / "sub/f").read_text(), "v")
        self.assertEqual(os.listdir(target.parent), ["item"], "no staging left")
        self.assertEqual(self.inir("__private-file", "copy", source, target)[0], 1)

    def test_copy_across_filesystems(self):
        other = Path("/dev/shm")
        if not other.is_dir() or other.stat().st_dev == self.root.stat().st_dev:
            self.skipTest("no second filesystem")
        folder = Path(tempfile.mkdtemp(prefix="shima-test-", dir=other))
        self.addCleanup(shutil.rmtree, folder, ignore_errors=True)
        (self.root / "f").write_text("v")
        code, _, err = self.inir("__private-file", "copy", self.root / "f", folder / "f")
        self.assertEqual(code, 0, err)
        code, _, err = self.inir("__private-file", "hold", folder / "f", self.root / "held")
        self.assertEqual((code, (self.root / "held").read_text()), (0, "v"), err)

    def test_hold_leaves_a_folder_usable(self):
        source = self.root / "chats"
        source.mkdir()
        (source / "a").write_text("v")
        self.assertEqual(self.inir("__private-file", "hold", source, self.root / "undo/chats")[0], 0)
        self.assertEqual((self.root / "undo/chats/a").read_text(), "v")

    def test_prepare_shelf_and_gowall(self):
        shelf = self.root / "shelf"
        self.assertEqual(self.inir("__private-file", "prepare-shelf", shelf, self.root / "shots")[0], 0)
        self.assertEqual((self.mode(shelf), (shelf / "state.json").read_text()), (0o700, "{}"))
        (shelf / "state.json").write_text("[1]")
        self.inir("__private-file", "prepare-shelf", shelf, "")
        self.assertEqual((shelf / "state.json").read_text(), "[1]")
        shims = self.root / "shims"
        self.assertEqual(self.inir("__private-file", "prepare-gowall", shims)[0], 0)
        self.assertEqual(os.path.basename(os.readlink(shims / "xdg-open")), 
                         os.path.basename(os.path.realpath(shutil.which("true"))))

    def test_selection_returns_while_wl_copy_stays_alive(self):
        self.fake("wl-copy", f'cat > "{self.root}/clip"; sleep 8 &')
        (self.root / "shot.png").write_bytes(b"png")
        started = time.monotonic()
        code, _, err = self.inir("__private-file", "selection", "image", self.root / "shot.png")
        self.assertEqual(code, 0, err)
        self.assertLess(time.monotonic() - started, 6, "waited for the selection owner")
        self.assertEqual(self.calls(), ["wl-copy --type image/png"])


PNG = b"\x89PNG\r\n\x1a\nrest"


class Clipboard(Harness):
    def setUp(self):
        super().setUp()
        self.clip = self.root / "clip"
        self.fake("wl-copy", f'cat > "{self.clip}"; sleep 8 &')
        self.fake("cliphist", 'case "$1" in decode) printf "<!--StartFragment--><p>hi &amp; bye</p>";;'
                              f' store) cat > "{self.root}/stored";; esac')
        self.accel_path = str(HELPERS["accel"])

    def history(self, *args):
        return self.inir("__cliphist", *args)

    def test_copy_text_argument_and_stdin_image(self):
        started = time.monotonic()
        self.assertEqual(self.inir("__clipboard-copy", "--primary", "--", "two", "words")[0], 0)
        self.assertLess(time.monotonic() - started, 6)
        self.assertEqual(self.clip.read_bytes(), b"two words")
        self.assertEqual(self.inir("__clipboard-copy", stdin=PNG)[0], 0)
        self.assertEqual((self.clip.read_bytes(), self.calls()[-1]), (PNG, "wl-copy --type image/png"))

    def test_a_failed_screen_grab_keeps_the_selection(self):
        self.fake("grim", "echo broken >&2; exit 1")
        self.assertEqual(self.inir("__clipboard-copy", "--screen")[0], 1)
        self.assertFalse(self.clip.exists())

    def test_a_missing_wl_copy_is_named(self):
        (self.bin / "wl-copy").unlink()
        code, _, err = self.inir("__clipboard-copy", "x")
        self.assertEqual(code, 127)
        self.assertIn("wl-copy is not installed", err)

    def test_decode_filters_browser_markup_and_limits(self):
        code, out, err = self.history("decode", "cliphist", self.accel_path, "12\tpreview")
        self.assertEqual((code, out), (0, "hi & bye"), err)
        self.assertEqual(self.history("decode", "cliphist", self.accel_path, "12", "2")[1], "hi")
        self.assertIn("cliphist decode 12", self.calls())

    def test_save_cache_and_copy(self):
        target = self.root / "cache/entry"
        self.assertEqual(self.history("save", "cliphist", self.accel_path, "3", target)[0], 0)
        self.assertEqual((target.read_text(), self.mode(target)), ("hi & bye", 0o600))
        target.write_text("kept")
        self.history("cache", "cliphist", self.accel_path, "3", target)
        self.assertEqual(target.read_text(), "kept")
        self.assertEqual(self.history("copy", "cliphist", self.accel_path, "3")[0], 0)
        self.assertEqual(self.clip.read_text(), "hi & bye")

    def test_superpaste_types_each_entry(self):
        self.fake("ydotool")
        self.assertEqual(self.history("superpaste", "cliphist", self.accel_path, "0", "1", "2")[0], 0)
        self.assertEqual(len([c for c in self.calls() if c.startswith("ydotool key")]), 2)

    def test_keep_and_restore_only_inside_the_undo_folder(self):
        code, out, err = self.history("keep", "cliphist", "4")
        self.assertEqual(code, 0, err)
        kept = Path(out.strip())
        self.assertEqual((self.mode(kept), self.mode(kept.parent)), (0o600, 0o700))
        outside = self.root / "clip-outside"
        outside.write_text("x")
        self.assertEqual(self.history("restore", "cliphist", outside)[0], 1)
        link = kept.parent / "clip-link"
        link.symlink_to(outside)
        self.assertEqual(self.history("restore", "cliphist", link)[0], 1)
        self.assertEqual(self.history("restore", "cliphist", kept)[0], 0)
        self.assertFalse(kept.exists())
        self.assertIn(b"StartFragment", (self.root / "stored").read_bytes())

    def test_the_filter_passes_plain_bytes(self):
        self.assertEqual(self.accel("clipboard-store", "--filter", stdin=b"<b>code</b>")[1],
                         "<b>code</b>")


class KeyringAndNetwork(Harness):
    def test_lookup_uses_the_attribute_the_shell_stores_under(self):
        storage = (QML / "inir/services/deferred/KeyringStorage.qml").read_text()
        app = re.search(r'"application": "([^"]+)"', storage).group(1)
        self.fake("secret-tool", "echo '{\"apiKeys\":{}}'")
        self.assertEqual(self.inir("__keyring-lookup")[:2], (0, '{"apiKeys":{}}\n'))
        self.assertEqual(self.calls(), [f"secret-tool lookup application {app}"])

    def test_lookup_tells_not_found_from_locked(self):
        self.fake("secret-tool", "exit 1")
        self.fake("busctl", "echo 'b false'")
        self.assertEqual(self.inir("__keyring-lookup")[:2], (1, "not found\n"))
        self.fake("busctl", "echo 'b true'")
        self.assertEqual(self.inir("__keyring-lookup")[:2], (2, "locked\n"))

    def test_latency_probe_and_series(self):
        self.assertEqual(self.inir("__latency-monitor", "--probe")[1], "inir-latency-v1\n")
        self.assertEqual(self.inir("__latency-monitor", "example.org", "80")[0], 2)
        child = self.start("inir", "__latency-monitor", "127.0.0.1", "1")
        self.assertGreaterEqual(int(child.stdout.readline()), 0)
        child.terminate()
        child.wait(timeout=5)

    def test_network_details_lines(self):
        self.assertEqual(self.inir("__network-details", "--probe")[1], "inir-network-details-v1\n")
        lines = self.inir("__network-details")[1].splitlines()
        self.assertEqual([line.split("=")[0] for line in lines],
                         ["interface", "local", "gateway", "mac"])


    def test_the_hotspot_is_ryokus_profile(self):
        # no profile yet: writes wait for `start`, which makes Ryoku's, without an empty password (nmcli refuses one)
        self.fake("nmcli", 'case "$*" in *device*) exit 0 ;; *) echo "no such connection profile" >&2; exit 10 ;; esac')
        self.assertEqual(self.inir("hotspot", "show")[:2], (0, "{}\n"))
        self.assertEqual(self.inir("hotspot", "set", "ssid", "Cabin")[0], 0)
        self.assertEqual(self.inir("hotspot", "start", "Cabin", "bg", "")[0], 0)
        self.assertEqual(self.calls()[-1], "nmcli device wifi hotspot con-name RyokuHotspot ssid Cabin band bg")
        self.fake("nmcli", 'case "$*" in *-g*) printf "Cabin\\na\\nlong:enough\\n" ;; esac')
        self.assertEqual(json.loads(self.inir("hotspot", "show")[1]),
                         {"ssid": "Cabin", "band": "a", "password": "long:enough"})
        self.log.unlink()
        self.assertEqual(self.inir("hotspot", "start", "Else", "bg", "whatever1")[0], 0)
        self.assertEqual(self.calls(), ["nmcli -w 45 connection up id RyokuHotspot"])


class Avatar(Harness):
    def test_sets_the_picture_through_accounts_service(self):
        self.fake("busctl", "case \"$*\" in *FindUserByName*)"
                            " echo 'o \"/org/freedesktop/Accounts/User1000\"';; esac")
        image = self.root / "me.png"
        image.write_bytes(PNG)
        self.assertEqual(self.inir("__set-avatar", "--check", image)[1].strip(),
                         "/org/freedesktop/Accounts/User1000")
        self.assertEqual(self.inir("__set-avatar", image)[0], 0)
        self.assertTrue(self.calls()[-1].endswith(f"SetIconFile s {image}"))


class Session(Harness):
    def test_power_goes_to_ryoku_host(self):
        self.fake("ryoku-host")
        for action in ("poweroff", "reboot", "suspend", "hibernate"):
            self.assertEqual(self.inir("__power", action)[0], 0)
            self.assertEqual(self.calls()[-1], f"ryoku-host power {action}")
        self.assertEqual(self.inir("__power", "reboot", "--firmware-setup")[0], 1)
        self.assertEqual(self.inir("__power", "format")[0], 2)
        self.assertEqual(len(self.calls()), 4)

    def test_shell_calls_reach_ryoku(self):
        self.fake("ryoku-shell")
        self.fake("ryoku")
        self.fake("ryogami")
        self.fake("ryoku-terminal")
        self.fake("ryoku-cmd-color-picker")
        for args, want in (
                (("ipc", "bar", "toggle", "DP-1"), "ryoku-shell ipc call bar toggle DP-1"),
                (("background", "setEditMode", "true"), "ryoku-shell ipc call background setEditMode true"),
                (("background", "-c", "/root", "open"), "ryoku-shell ipc call background open"),
                (("restart", "-c", "/root"), "ryoku reload"),
                (("settings-window", "--toggle"), "ryoku-shell ipc call settings toggle"),
                (("settings",), "ryoku-shell ipc call settings open"),
                (("welcome",), "ryoku-shell ipc call welcome open"),
                # The command list and the launcher say the target and its function.
                (("settings", "open"), "ryoku-shell ipc call settings open"),
                (("settings", "openOverlayAt", "3"), "ryoku-shell ipc call settings openOverlayAt 3"),
                (("welcome", "open"), "ryoku-shell ipc call welcome open"),
                (("wallpaper", "set", "/a b.png"), "ryogami wallpaper set /a b.png"),
                (("terminal",), "ryoku-terminal "),
                (("colorpicker",), "ryoku-cmd-color-picker ")):
            self.assertEqual(self.inir(*args)[0], 0, args)
            self.assertEqual(self.calls()[-1], want)

    def test_the_command_list_names_only_what_the_shell_answers(self):
        """ShellCommands offers each row as `inir <target> <function>`."""
        text = (SCRIPTS / "lib" / "ipc.json").read_text(encoding="utf-8")
        self.assertIsNone(re.search(r"\bi(NiR|RiS)\b", text), "upstream's name is shown to people")
        have = ipc_handlers()
        targets = json.loads(text)["targets"]
        self.assertGreater(len(targets), 30)
        for target in targets:
            for function in target["functions"]:
                self.assertIn(function["name"], have.get(target["name"], ()),
                              f"{target['name']}.{function['name']}")

    def test_every_none_verb_fails_with_one_line(self):
        rows = json.loads(CONTRACT.read_text())["verbs"]
        usage = {"__gemini-translate": ("root", "de"),
                 "niri-config": ("set-blur",)}
        for row in rows:
            if row["answer"] != "none":
                continue
            code, out, err = self.call(row["program"], row["verb"], *usage.get(row["verb"], ()))
            self.assertNotEqual(code, 0, row["verb"])
            self.assertEqual((out, len(err.strip().splitlines())), ("", 1), f"{row['verb']}: {err}")
        self.assertEqual(self.calls(), [])


class Recording(Harness):
    def status(self, pid):
        folder = self.home / ".local/state/ryoku"
        folder.mkdir(exist_ok=True)
        (folder / "recorder-status.json").write_text(json.dumps({"recorderPid": pid}))

    def test_upstream_flags_become_ryokus(self):
        self.fake("ryoku-shell")
        for args, want in (
                (("--fullscreen", "--sound"), "start --fullscreen --with-desktop-audio"),
                (("--region", "10,20 300x200", "--output", "DP-1"),
                 "start --region --geometry 300x200+10+20"),
                (("--stop",), "stop"), (("--pause",), "pause")):
            self.assertEqual(self.inir("__record-gsr", *args)[0], 0, args)
            self.assertEqual(self.calls()[-1], f"ryoku-shell record {want}")
        self.assertEqual(self.inir("__record-gsr", "--save-replay")[0], 1)
        self.assertEqual(self.inir("__record-gsr", "--region", "; rm")[0], 2)
        self.assertIsInstance(json.loads(self.inir("__record-gsr", "--probe-capabilities")[1])
                              ["videoCodecs"], list)

    def test_a_second_press_stops_and_pids_come_from_ryokus_status(self):
        self.fake("ryoku-shell")
        self.assertEqual(self.inir("__recorder-gsr-pids")[:2], (1, ""))
        self.status(os.getpid())
        self.assertEqual(self.inir("__recorder-gsr-pids")[:2], (0, f"{os.getpid()}\n"))
        self.inir("__record-gsr", "--fullscreen")
        self.assertEqual(self.calls()[-1], "ryoku-shell record stop")


class Packages(Harness):
    def test_detect_three_lines(self):
        self.fake("ryoku-host", """echo '{"packageManager":"pacman"}'""")
        self.assertEqual(self.inir("__package-catalog", "detect")[1], "pacman\nnoflatpak\nnoaur\n")
        self.fake("paru")
        self.assertEqual(self.inir("__package-catalog", "detect")[1], "pacman\nnoflatpak\nparu\n")

    def test_installed_lists_native_then_flatpak(self):
        self.fake("pacman", "echo mpv; echo git")
        self.fake("flatpak", "echo org.app")
        self.assertEqual(self.inir("__package-catalog", "installed", "pacman", "flatpak")[1],
                         "mpv\ngit\n---FLATPAK---\norg.app\n")

    def test_search_puts_the_asked_name_first(self):
        self.fake("pacman", "printf 'extra/libmpv 1\\n    lib\\nextra/mpv 2\\n    player\\n'")
        out = self.inir("__package-catalog", "search", "mpv")[1]
        self.assertEqual(out, "extra/mpv 2\n    player\nextra/libmpv 1\n    lib\n")
        self.assertEqual(self.calls(), ["pacman -Ss -- mpv"])

    def test_changes_go_to_ryoku(self):
        for tool in ("ryoku-pkg-add", "ryoku-pkg-aur-add", "ryoku-pkg-remove", "ryoku"):
            self.fake(tool)
        for args, want in ((("install", "auto", "mpv"), "ryoku-pkg-add mpv"),
                           (("install", "auto-aur", "x"), "ryoku-pkg-aur-add x"),
                           (("remove", "auto", "mpv"), "ryoku-pkg-remove mpv"),
                           (("update", "auto", ""), "ryoku update")):
            code, out, _ = self.inir("__package-terminal", *args, stdin=b"\n")
            self.assertEqual((code, self.calls()[-1]), (0, want))
            self.assertIn("Press Enter", out)
        count = len(self.calls())
        self.assertEqual(self.inir("__package-terminal", "install", "auto", "--overwrite")[0], 1)
        self.assertEqual(self.inir("__package-terminal", "clean", "auto")[0], 1)
        self.assertEqual(len(self.calls()), count)

    def test_equalizer_state_is_the_shape_the_page_reads(self):
        gains = json.dumps({**{f"b{i}": i for i in range(1, 11)}, "preset": "Custom", "on": True})
        self.fake("ryoku-eq", f"[ \"$1\" = get ] && echo '{gains}'; true")
        state = json.loads(self.inir("__easyeffects-eq", "set-band", "0", "2.6")[1])
        self.assertIn("ryoku-eq set-band 1 3", self.calls())
        self.assertEqual((state["numBands"], state["bypassed"], state["bands"][9]["gain"],
                          state["serverAvailable"], state["error"]), (10, False, 10, True, ""))
        self.inir("__easyeffects-eq", "preset", "Rock")
        self.assertIn("ryoku-eq preset Rock", self.calls())


class Media(Harness):
    def test_probe_answers_in_the_exit_code(self):
        self.assertEqual(self.inir("__media-probe", "browser")[0], 11)
        self.fake("wtype")
        self.assertEqual(self.inir("__media-probe", "browser")[0], 1)
        (self.home / ".zen").mkdir()
        self.assertEqual(self.inir("__media-probe", "browsers")[1].strip(), str(self.home / ".zen"))
        code, _, err = self.inir("__media-probe", "ytmusic")
        self.assertEqual((code, err.strip()), (1, "yt-dlp>=2025.11.12 mpv deno"))
        self.fake("yt-dlp", "echo --js-runtimes")
        self.fake("mpv")
        self.fake("deno")
        self.assertEqual(self.inir("__media-probe", "ytmusic")[1].strip(), str(self.bin / "yt-dlp"))

    def test_yt_dlp_prefers_the_managed_copy_and_takes_arguments_as_they_are(self):
        self.fake("yt-dlp", "exit 4")
        self.assertEqual(self.inir("__yt-dlp", "a;b")[0], 4)
        self.assertEqual(self.calls(), ["yt-dlp a;b"])
        managed = self.home / ".local/share/inir/yt-dlp"
        managed.mkdir(parents=True)
        (managed / "yt-dlp").write_text("#!/bin/sh\necho managed\n")
        (managed / "yt-dlp").chmod(0o755)
        self.assertEqual(self.inir("__yt-dlp")[1], "managed\n")

    def test_cookies_are_copied_privately_for_mpv(self):
        self.fake("mpv")
        (self.root / "jar").write_text("cookie-secret")
        copy = self.root / "private/jar"
        self.assertEqual(self.inir("__media-with-cookies", self.root / "jar", copy, "mpv", "url")[0], 0)
        self.assertEqual((copy.read_text(), self.mode(copy)), ("cookie-secret", 0o600))
        self.assertEqual(self.calls(), ["mpv url"])

    def test_browser_key(self):
        self.fake("niri")
        self.fake("wtype")
        self.assertEqual(self.inir("__media-browser-key", "7", "n", "niri")[0], 0)
        self.assertEqual(self.calls(), ["niri msg action focus-window --id 7", "wtype -M shift -k n"])
        self.assertEqual(self.inir("__media-browser-key", "x", "n", "niri")[0], 2)

    def test_record_voice_ends_the_recorder_gently_and_prints_the_wav(self):
        self.fake("pw-record", 'for f; do :; done; trap \'echo header >> "$f"; exit 0\' TERM\n'
                               'echo data > "$f"; while :; do sleep 0.05; done')
        code, out, err = self.inir("__record-voice", "1")
        self.assertEqual(code, 0, err)
        wav = Path(out.strip())
        self.assertIn("header", wav.read_text())
        self.assertEqual(self.mode(wav.parent), 0o700)

    def test_record_voice_cancel_removes_the_recording(self):
        self.fake("pw-record", 'for f; do :; done; echo data > "$f"; exec sleep 30')
        child = self.start("inir", "__record-voice", "20")
        wav = self.root / "run/shima/voice/recording.wav"
        deadline = time.monotonic() + 5
        while not wav.exists() and time.monotonic() < deadline:
            time.sleep(0.05)
        child.terminate()
        self.assertEqual(child.wait(timeout=10), 1)
        self.assertFalse(wav.exists())

    def test_song_recognition_prints_the_match_and_cleans_up(self):
        match = json.dumps({"matches": [1], "track": {"title": "t" * 300}})
        self.fake("pactl", 'case "$1 $2" in "get-default-sink ") echo sink;;'
                           ' "list short") printf "1\\tsink.monitor\\tx\\n";; esac')
        self.fake("parec", "exec sleep 30")
        self.fake("ffmpeg")
        self.fake("songrec", f"echo '{match}'")
        code, out, err = self.inir("__recognize-music", "-i", "1", "-t", "9", "-s", "monitor")
        self.assertEqual(code, 0, err)
        self.assertEqual(json.loads(out)["matches"], [1])
        self.assertIn("parec --device=sink.monitor --format=s16le --rate=44100 --channels=2",
                      self.calls())
        self.assertEqual(os.listdir(self.root / "run/shima"), [])
        self.assertEqual(self.inir("__recognize-music", "-s", "input")[0], 1)

    def test_ocr_runs_the_shipped_reader(self):
        for tool in ("sed", "ln", "mv", "rm"):
            (self.base / tool).symlink_to(shutil.which(tool))
        data = self.root / "tessdata"
        data.mkdir()
        (data / "eng.traineddata").write_text("x")
        self.fake("tesseract", 'echo "read $*"')
        (self.root / "shot.png").write_bytes(PNG)
        code, out, err = self.inir("__ocr", self.root / "shot.png", "eng",
                                   env={"INIR_TESSDATA_DIR": str(data)})
        self.assertEqual(code, 0, err)
        self.assertIn("-l eng --psm 6", out)
        self.assertEqual(self.inir("__ocr", self.root / "none.png")[0], 2)

    def test_transcribe_probe_and_local(self):
        out = json.loads(self.accel("transcribe-audio", "--provider", "probe")[1])
        self.assertEqual(out["available"], False)
        model = self.home / ".local/share/whisper/ggml-base.bin"
        model.parent.mkdir(parents=True)
        model.write_text("m")
        self.fake("whisper-cli", 'echo " hello "')
        self.assertTrue(json.loads(self.accel("transcribe-audio", "--provider", "probe")[1])["available"])
        wav = self.root / "r.wav"
        wav.write_text("audio")
        self.assertEqual(self.accel("transcribe-audio", "--provider", "local", "--audio", wav)[:2],
                         (0, "hello\n"))
        self.assertFalse(wav.exists(), "the recording is removed after use")

    def test_transcribe_sends_the_key_in_a_header_and_never_prints_it(self):
        from http.server import BaseHTTPRequestHandler, HTTPServer
        import threading
        seen = []

        class Handler(BaseHTTPRequestHandler):
            def do_POST(self):
                seen.append((self.headers["Authorization"],
                             self.rfile.read(int(self.headers["Content-Length"]))))
                self.send_response(200 if self.path == "/ok" else 302)
                self.send_header("Location", "/ok")
                self.end_headers()
                self.wfile.write(b'{"text":" words "}')

            def log_message(self, *args):
                pass

        server = HTTPServer(("127.0.0.1", 0), Handler)
        self.addCleanup(server.server_close)
        self.addCleanup(server.shutdown)
        threading.Thread(target=server.serve_forever, daemon=True).start()
        for path, want in (("/ok", (0, "words\n")), ("/away", (1, ""))):
            wav = self.root / "r.wav"
            wav.write_text("audio")
            code, out, err = self.accel(
                "transcribe-audio", "--provider", "groq", "--audio", wav, "--model", "m",
                "--endpoint", f"http://127.0.0.1:{server.server_port}{path}",
                env={"INIR_VOICE_API_KEY": "sk-secret"})
            self.assertEqual((code, out), want, err)
            self.assertNotIn("sk-secret", out + err)
        self.assertEqual(seen[0][0], "Bearer sk-secret")
        self.assertIn(b"audio", seen[0][1])
        self.assertEqual(len(seen), 2, "a redirect was followed")


class WindowShots(Harness):
    def test_niri_shots_keep_the_clipboard_and_its_history(self):
        png = self.root / "shot"
        png.write_bytes(PNG + b"\x00\x00\x00\x00IEND\xaeB\x60\x82")
        clip = self.root / "clip"
        clip.write_text("mine")
        mime = self.root / "mime"
        mime.write_text("text/plain")
        # Ryoku's history: the watcher records the shot while niri takes it, and the daemon drops it.
        history = self.home / ".local/state/ryoku/clipboard"
        (history / "data").mkdir(parents=True)
        (history / "data/0000000000000002.bin").write_bytes(png.read_bytes())
        taken = self.root / "taken.json"
        taken.write_text(json.dumps({"entries": [{"id": 2, "kind": "image", "hash": 2, "mime": "image/png"}]}))
        dropped, server = [], socket.socket(socket.AF_UNIX)
        self.addCleanup(server.close)
        server.bind(str(self.root / "run/ryoku-shell.sock"))
        server.listen()

        def serve():
            with server.accept()[0] as connection:
                dropped.append(connection.makefile().readline())
                connection.sendall(b'{"ok":true}\n')

        daemon = threading.Thread(target=serve, daemon=True)
        daemon.start()
        self.fake("niri", f'case "$2" in -j) echo \'[{{"id":5}},{{"id":9}}]\';;'
                          f' action) cp "{png}" "$7"; cp "{png}" "{clip}"; echo image/png > "{mime}"; cp "{taken}" "{history}/index.json";; esac')
        self.fake("wl-paste", f'if [ "$1" = -l ]; then cat "{mime}"; else cat "{clip}"; fi')
        self.fake("wl-copy", f'cat > "{clip}"; echo "$2" > "{mime}"')
        shots = self.root / "shots"
        code, out, err = self.inir("__window-capture", "niri", shots, "5")
        self.assertEqual((code, out), (0, "captured 5\n"), err)
        self.assertEqual(sorted(os.listdir(shots)), ["window-5.png"])
        self.assertEqual(clip.read_text(), "mine")
        daemon.join(5)
        self.assertEqual(dropped, ['call clipboard.delete {"entry": 2}\n'], "the shot stayed in the history")
        self.assertEqual(sorted(os.listdir(self.root / "run")),
                         [f"inir-window-preview-capture-{os.getuid()}.lock", "ryoku-shell.sock"])

    def test_foreign_shots(self):
        png = self.root / "shot"
        png.write_bytes(PNG + b"\x00\x00\x00\x00IEND\xaeB\x60\x82")
        self.fake("grim", f'cp "{png}" "$5"')
        code, out, err = self.inir("__window-capture", "foreign", self.root / "s", "3=abc", "4=../x", "bad")
        self.assertEqual((code, out), (0, "captured 3\n"), err)
        self.assertTrue((self.root / "s/window-3.png").is_file())


class Wallpapers(Harness):
    def setUp(self):
        super().setUp()
        # A decoder that writes a minimal PNG to its last argument, png32: prefix or not.
        png = self.root / "one.png"
        png.write_bytes(b"\x89PNG\r\n\x1a\n" + b"\0\0\0\rIHDR" + b"\0" * 17 + b"\0\0\0\0IEND\xaeB\x60\x82")
        body = f'for f; do :; done; cp "{png}" "${{f#png32:}}"'
        self.fake("magick", body)
        self.fake("ffmpeg", body)
        self.folder = self.root / "walls"
        self.folder.mkdir()
        self.picture = self.folder / "a b.jpg"
        self.picture.write_text("pixels")

    def thumb(self):
        uri = "file://" + str(self.picture).replace(" ", "%20")
        return self.home / ".cache/thumbnails/large" / (hashlib.md5(uri.encode()).hexdigest() + ".png")

    def test_thumbnails_live_where_the_shell_looks(self):
        self.assertEqual(self.accel("thumbgen-one", self.picture, "large")[:2], (10, "THUMB_ONE\n"))
        self.assertTrue(self.thumb().is_file())
        self.assertEqual(self.accel("thumbgen-one", self.picture, "large")[0], 0)
        self.assertEqual(self.accel("thumbgen-one", self.picture, "large", "--replace")[0], 10)
        self.assertEqual(self.accel("thumbgen-one", self.folder / "gone.jpg", "large")[0], 20)

    def test_batch_protocol_and_check(self):
        out = self.accel("thumbgen", "--size", "large", "--workers", "4", "--machine_progress",
                         "-d", self.folder)[1].splitlines()
        self.assertEqual(out, ["THUMB_PROTOCOL 1", f"PROGRESS 1/1 FILE {self.picture}",
                               f"THUMB_UPDATED {json.dumps(str(self.picture))}",
                               "Thumbnail Generation Completed!"])
        ask = lambda: json.loads(self.accel("thumbgen-check", self.picture, self.thumb())[1])
        first = ask()
        self.assertEqual(first["mediaCache"], 1)
        self.assertIsInstance(first["found"][str(self.thumb())], str)
        self.picture.write_text("other pixels")
        self.assertIs(ask()["found"][str(self.thumb())], False)

    def test_still_is_reused_until_the_source_changes(self):
        out = self.root / "stills/x.jpg"
        for _ in range(2):
            self.assertEqual(self.accel("video-still-native", self.picture, out)[0], 0)
        self.assertEqual(len(self.calls()), 1)
        self.assertIsInstance(json.loads(self.accel("thumbgen-check", self.picture, out)[1])
                              ["found"][str(out)], str)
        self.picture.write_text("changed")
        self.accel("video-still-native", self.picture, out)
        self.assertEqual(len(self.calls()), 2)

    def test_playback_copy(self):
        video = self.folder / "v.mp4"
        video.write_text("video")
        self.fake("ffprobe", "echo 3840,2160,60/1")
        self.fake("ffmpeg", 'for f; do :; done; echo small > "$f"')
        out = self.root / "cache/v.mp4"
        self.assertEqual(self.accel("video-playback-native", "--check", video, out, "1080", "30")[0], 1)
        self.assertEqual(self.accel("video-playback-native", video, out, "1080", "30")[0], 0)
        self.assertEqual(out.read_text(), "small\n")
        self.assertIn("fps=30,scale=1920:1080", self.calls()[-1])
        self.assertNotIn("-stream_loop", self.calls()[-1], "an endless encode")
        self.assertEqual(self.accel("video-playback-native", "--check", video, out, "1080", "30")[0], 0)
        same = self.root / "cache/same.mp4"
        self.assertEqual(self.accel("video-playback-native", video, same, "2160", "0")[0], 0)
        self.assertEqual(os.readlink(same), str(video))

    def test_playback_can_be_cancelled(self):
        video = self.folder / "v.mp4"
        video.write_text("video")
        self.fake("ffprobe", "echo 3840,2160,60/1")
        self.fake("ffmpeg", "exec sleep 30")
        out = self.root / "cache/v.mp4"
        child = self.start("accel", "video-playback-native", video, out, "1080", "30",
                           env={"INIR_VIDEO_CANCEL_STDIN": "1"}, stdin=subprocess.PIPE)
        child.stdin.write(b"cancel\n")
        child.stdin.flush()
        self.assertEqual(child.wait(timeout=10), 6)
        self.assertFalse(out.exists())

    def test_paths_and_folder_scan(self):
        empty = self.folder / "empty.png"
        empty.touch()
        self.assertEqual(json.loads(self.accel("wallpaper-paths", "missing", self.picture, empty, "/nope")[1]),
                         [str(empty), "/nope"])
        self.assertEqual(json.loads(self.accel("wallpaper-paths", "first", "/nope", self.folder)[1]),
                         str(self.picture))
        self.assertEqual(self.accel("wallpaper-paths", "first", "/nope")[0], 1)
        self.assertEqual([self.accel("wallpaper-paths", "type", p)[0]
                          for p in (self.folder, self.picture, "/nope")], [0, 1, 2])
        self.assertEqual(json.loads(self.accel("wallpaper-paths", "directories", self.folder, "/nope")[1]),
                         [str(self.folder)])
        out = json.loads(self.accel("scan-wallpaper-folders", self.root, "jpg", "png")[1])
        self.assertEqual(out["folders"][str(self.folder)], {"count": 2, "cover": str(self.picture)})


class CompositorAndAudio(Harness):
    KDL = """include "extra.kdl"
binds {
    // Mod+Z { quit; }
    Mod+Q { close-window; }
    Print { screenshot; }
    Mod+T hotkey-overlay-title="My terminal" { spawn "kitty"; }
    Mod+Comma { spawn "/x/inir" "ipc" "call" "settings" "open"; }
}
recent-windows {
    binds {
        Alt+Tab { next-window; }
    }
}
"""

    def test_cheat_sheet_tree(self):
        niri = self.home / ".config/niri"
        niri.mkdir(parents=True, exist_ok=True)
        (niri / "config.kdl").write_text(self.KDL)
        (niri / "extra.kdl").write_text('binds {\n    XF86AudioMute {\n        spawn "wpctl" "set-mute";\n    }\n}\n')
        tree = json.loads(self.accel("niri-keybinds")[1])
        rows = {(b["key"], c["name"]): b["comment"] for c in tree["children"] for b in c["children"][0]["keybinds"]}
        self.assertEqual(rows, {("Q", "Window Management"): "Close window", ("Print", "Screenshots"): "Screenshot",
                                ("T", "Applications"): "My terminal", ("Comma", "Shell"): "Settings",
                                ("Tab", "Window Switcher"): "Next window", ("Mute", "Media"): "Mute audio"})

    def pactl(self, second_app):
        sinks = "Sink #7\n\tName: speakers\n"
        stream = ('Sink Input #{0}\n\tSink: 7\n\tCorked: no\n\tProperties:\n\t\tapplication.name = "{1}"\n'
                  '\t\tapplication.process.binary = "{1}"\n\t\tobject.serial = "{2}"\n')
        inputs = stream.format(1, "mpv", 901) + stream.format(2, second_app, 902)
        (self.root / "sinks").write_text(sinks)
        (self.root / "inputs").write_text(inputs)
        self.fake("pactl", f'case "$*" in info) echo PipeWire;; "list sinks") cat "{self.root}/sinks";;'
                           f' "list sink-inputs") cat "{self.root}/inputs";; *) echo speakers;; esac')

    def source(self, blocked="[]"):
        out = self.accel("cava-config", self.root / "cava.ini", "60", "100", "32", "true", "", blocked)
        return out[0], re.search(r"source = (.*)", out[1]).group(1) if out[0] == 0 else None

    def test_cava_listens_to_the_players_sink(self):
        self.pactl("other")
        self.assertEqual(self.source(), (0, "speakers.monitor"))

    def test_cava_never_hears_a_blocked_app(self):
        self.pactl("secret")
        self.assertEqual(self.source('["secret"]'), (0, "901"))

    def test_accel_run_reaches_the_helper(self):
        lib = ITEM / "qml/inir/scripts/lib/accel-run"
        done = subprocess.run([str(lib), "wallpaper-paths", "directories", str(self.root)],
                              capture_output=True, text=True, env={**os.environ, "HOME": str(self.home)})
        self.assertEqual(json.loads(done.stdout), [str(self.root)])


class Palette(Harness):
    """shima/washi.py against answers upstream's own solver gave (tests/washi_pairs.json)."""

    PAIRS = json.loads((ITEM / "tests/washi_pairs.json").read_text(encoding="utf-8"))

    def test_the_answers_are_upstreams(self):
        for row in self.PAIRS:
            with self.subTest(row["name"]):
                args = ["--default"] if row["request"] is None else ["--request", row["request"]]
                env = {"INIR_ACCEL_WARM_NEUTRALS": "1"} if row["warmNeutrals"] else None
                code, out, err = self.accel("washi", *args, env=env)
                self.assertEqual((code, err), (0, ""))
                self.assertEqual(hashlib.sha256(out.rstrip("\n").encode()).hexdigest(), row["sha256"])

    def test_the_answer_is_also_written_for_the_next_start(self):
        out_file = self.root / "generated" / "iris-washi.json"
        code, out, _ = self.accel("washi", "--request", "{}", "--out", out_file)
        self.assertEqual((code, out_file.read_text()), (0, out.rstrip("\n")))
        data = json.loads(out)
        self.assertEqual((data["request"], sorted(data["schemes"])), ("{}", ["dark", "ink", "light"]))

    def test_the_version_is_the_one_the_shell_asks_for(self):
        shell = (QML / "inir/modules/iris/style/IrisWashi.qml").read_text(encoding="utf-8")
        wanted = int(re.search(r"readonly property int version: (\d+)", shell)[1])
        self.assertEqual(json.loads(self.accel("washi", "--default")[1])["version"], wanted)

    def test_the_seeds_are_ryokus_colours(self):
        # The apps never wear this palette, so no generator writes iris-seeds.json: reading it left the seeds empty.
        shell = (QML / "inir/modules/iris/style/IrisWashi.qml").read_text(encoding="utf-8")
        self.assertIn("readonly property bool appsWearPalette: false\n", shell)

    def test_a_bad_request_says_one_line(self):
        for args in ([], ["--request", "nope"], ["--request", '{"vibrance":"much"}'], ["--what"]):
            code, out, err = self.accel("washi", *args)
            self.assertEqual((code, out, len(err.splitlines())), (2, "", 1), args)


class Devices(Harness):
    def module(self, name):
        sys.path.insert(0, str(SCRIPTS))
        self.addCleanup(sys.path.remove, str(SCRIPTS))
        return importlib.import_module(f"shima.{name}")

    def answer(self, call, args):
        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            code = call(args)
        return code, out.getvalue()

    def tree(self, files):
        for name, body in files.items():
            path = self.root / name
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(body)

    def test_camera_users_without_opening_it(self):
        devices = self.module("devices")
        self.tree({"dev/video0": "", "proc/1/comm": "cam-app", "proc/2/comm": "pipewire"})
        for pid in "12":
            (self.root / f"proc/{pid}/fd").mkdir()
            (self.root / f"proc/{pid}/fd/3").symlink_to(self.root / "dev/video0")
        with mock.patch.object(devices, "DEV", self.root / "dev"), mock.patch.object(devices, "PROC", self.root / "proc"):
            self.assertEqual(json.loads(self.answer(devices.camera, [])[1]), {"hasCamera": True, "apps": ["cam-app"]})

    def test_the_verbs_answer_as_json_here(self):
        for verb, key in (("usb-snapshot", "devices"), ("camera-snapshot", "apps")):
            self.assertIn(key, json.loads(self.accel(verb)[1]), verb)

    def test_usb_names_and_kinds(self):
        devices = self.module("devices")
        base = "usb/1-1/"
        self.tree({base + "idVendor": "046d", base + "idProduct": "c52b", base + "product": "USB Receiver",
                   base + "manufacturer": "Logitech Inc.", base + "1-1:1.0/bInterfaceClass": "03",
                   base + "1-1:1.0/bInterfaceSubClass": "01", base + "1-1:1.0/bInterfaceProtocol": "02",
                   "usb/1-2/idVendor": "0781", "usb/1-2/1-2:1.0/bInterfaceClass": "08",
                   "usb/1-2/1-2:1.0/bInterfaceSubClass": "06", "usb/1-2/1-2:1.0/bInterfaceProtocol": "50"})
        with mock.patch.object(devices, "USB_ROOT", self.root / "usb"):
            self.assertEqual(json.loads(self.answer(devices.usb, [])[1]), {"devices": [
                {"id": "1-1/046d:c52b", "name": "Logitech USB Receiver", "kind": "mouse"}]})

    def test_sensor_paths(self):
        self.tree({"sys/class/hwmon/hwmon0/name": "k10temp", "sys/class/hwmon/hwmon0/temp1_input": "40000",
                   "sys/class/hwmon/hwmon0/temp1_label": "Tctl", "sys/class/drm/card1/device/vendor": "0x1002"})
        out = dict(line.split(":", 1) for line in self.accel("detect-sensors", self.root / "sys")[1].split())
        self.assertEqual(out["cpu"], str(self.root / "sys/class/hwmon/hwmon0/temp1_input"))
        self.assertEqual((out["cpuLabel"], out["gpuVendor"]), ("Tctl", "0x1002"))

    def test_screen_time_merges_days(self):
        hours = [0] * 24
        hours[1] = 5
        day = {"totalSeconds": 5, "hourly": hours, "apps": {"a": {"seconds": 5, "hourly": hours}}}
        self.tree({"d1": json.dumps(day), "d2": json.dumps(day), "d3": "broken"})
        out = json.loads(self.accel("screen-time-history", *(self.root / n for n in ("d1", "d2", "d3", "no")))[1])
        self.assertEqual((out["totalSeconds"], out["hourly"][1]), (10, 10))
        self.assertEqual((out["apps"]["a"]["name"], out["apps"]["a"]["seconds"]), ("a", 10))

    def test_game_sample_from_a_mangohud_log(self):
        log = self.root / "game.csv"
        log.write_text("os,cpu\nLinux,Zen\nfps,frametime,gpu_load\n60,16.6,90\n")
        out = json.loads(self.accel("game-performance-monitor", "--pid", "1", "--target-key", "k",
                                    "--log-file", log)[1])
        self.assertEqual((out["available"], out["fps"], out["gpu_load"], out["cpuName"], out["targetKey"]),
                         (True, 60.0, 90.0, "Zen", "k"))
        self.assertIsNone(out["gpu_temp"])
        self.assertEqual(self.accel("game-performance-monitor")[0], 2)

    def test_keyboard_reader_without_evdev_says_so(self):
        if importlib.util.find_spec("evdev"):
            self.skipTest("evdev is installed here")
        code, _, err = self.accel("keyboard-lock-daemon", "--once")
        self.assertEqual((code, len(err.splitlines())), (1, 1))


class PluginsAndMusic(Harness):
    def test_defaults_then_the_installed_list(self):
        source = self.root / "defaults/yt"
        source.mkdir(parents=True)
        (source / "manifest.json").write_text(json.dumps(
            {"id": "yt", "url": "https://example.org", "userscripts": ["a.js", "../../secret"]}))
        (source / "a.js").write_text("go()")
        (self.root / "secret").write_text("key")
        out = json.loads(self.accel("scan-plugins", "--defaults", source.parent)[1])
        folder = self.home / ".config/illogical-impulse/plugins/yt"
        self.assertEqual(out[0]["userscriptSources"], ["go()"])
        self.assertEqual((out[0]["name"], out[0]["display"], out[0]["userscriptPaths"]),
                         ("yt", "tab", [str(folder / "a.js")]))

    def test_add_a_web_app(self):
        sys.path.insert(0, str(SCRIPTS))
        self.addCleanup(sys.path.remove, str(SCRIPTS))
        plugins = importlib.import_module("shima.plugins")
        pages = {"https://www.site.org": b"<title> My Site </title><link rel='icon' href='/i.png'>",
                 "https://www.site.org/i.png": b"P" * 40}
        fetch = lambda url: (url, pages[url]) if url in pages else None
        with mock.patch.object(plugins, "_fetch", fetch), \
                mock.patch.object(plugins, "plugins_dir", lambda: self.root / "p"), \
                contextlib.redirect_stdout(io.StringIO()):
            self.assertEqual(plugins.add(["--url", "www.site.org"]), 0)
            self.assertEqual(self.accel("add-plugin", "--nope")[0], 2)
        manifest = json.loads((self.root / "p/site/manifest.json").read_text())
        self.assertEqual((manifest["id"], manifest["name"], manifest["iconPath"]), ("site", "My Site", "icon.png"))
        self.assertEqual((self.root / "p/site/icon.png").read_bytes(), b"P" * 40)

    def test_plugin_entries_leave_the_folder_as_it_was(self):
        apps = self.home / ".local/share/applications"
        apps.mkdir(parents=True, exist_ok=True)
        apps.chmod(0o700)
        (apps / "shima-plugin-old.desktop").write_text("x")
        self.assertEqual(self.inir("__plugin-entries", "site", "Site", "A site", self.root)[0], 0)
        self.assertEqual(sorted(p.name for p in apps.iterdir()), ["shima-plugin-site.desktop"])
        self.assertEqual(apps.stat().st_mode & 0o777, 0o700)

    def test_the_carried_scripts_get_the_arguments(self):
        for verb, word in (("innertube", "nonsense"), ("ytmusic-rate", "nonsense")):
            code, out, err = self.accel(verb, word)
            self.assertIn("Unknown command", out + err, verb)
        for verb in ("japanese-dictionary", "study-decks", "lyrics"):
            code, out, err = self.accel(verb, "--help" if verb != "lyrics" else "")
            self.assertNotIn("Traceback", err, verb)
            self.assertNotIn("not installed", err, verb)

    def test_player_wait(self):
        reject = self.root / "reject"
        address = str(self.root / "s")
        self.assertEqual(self.accel("mpv-wait", address, reject, "0")[0], 1)
        with socket.socket(socket.AF_UNIX) as server:
            server.bind(address)
            server.listen()
            self.assertEqual(self.accel("mpv-wait", address, reject, "5")[0], 0)
        child = self.start("accel", "mpv-wait", str(self.root / "none"), reject, "20")
        time.sleep(0.5)
        reject.write_text("wrong show")
        self.assertEqual((child.wait(timeout=10), child.stdout.read()), (2, b"wrong show"))

    def test_the_wallpaper_is_read_without_a_python_environment(self):
        if not shutil.which("magick"):
            self.skipTest("ImageMagick is not on this machine")
        (self.base / "magick").symlink_to(shutil.which("magick"))
        # Left half black, right half white.
        picture = self.root / "wall.png"
        subprocess.run(["magick", "-size", "480x270", "xc:black", "-size", "480x270", "xc:white", "+append", picture], check=True)
        screen = ("--screen-width", "1920", "--screen-height", "1080")
        code, out, err = self.accel("region", "--luma-grid", "120", *screen, picture)
        self.assertEqual(code, 0, err)
        grid = json.loads(out)
        self.assertEqual((grid["cols"], grid["rows"], grid["cell"]), (16, 9, 120))
        for key in ("mean", "sq", "r", "g", "b"):
            self.assertEqual(len(grid[key]), 144, key)
        self.assertEqual((grid["mean"][:7], grid["mean"][9:16]), ([0] * 7, [255] * 7))
        self.assertEqual((grid["sq"][0], grid["sq"][15]), (0, 65025))
        busy = json.loads(self.accel("region", "--width", "480", "--height", "240", "--busiest", *screen, picture)[1])
        self.assertAlmostEqual(busy["center_x"], 960, delta=240)
        self.assertGreater(busy["variance"], 10000)
        calm = json.loads(self.accel("region", "--width", "480", "--height", "240", *screen, picture)[1])
        self.assertEqual(calm["variance"], 0)
        self.assertEqual(self.accel("region", "--luma-grid", "24", self.root / "gone.png")[:2], (1, ""))

    def test_key_labels_come_from_the_systems_keymap(self):
        try:
            ctypes.CDLL("libxkbcommon.so.0")
        except OSError:
            self.skipTest("libxkbcommon is not on this machine")
        code, out, err = self.accel("osk-layout-labels", "English (US)")
        self.assertEqual(code, 0, err)
        us = json.loads(out)
        self.assertEqual(set(us), {"layout", "variant", "iso", "keys", "letters", "combine"})
        self.assertEqual((us["layout"], us["keys"]["16"], us["keys"]["2"]), ("us", ["q", "Q"], ["1", "!"]))
        self.assertIn(16, us["letters"])
        self.assertNotIn(2, us["letters"])
        german = json.loads(self.accel("osk-layout-labels", "German")[1])
        self.assertEqual((german["keys"]["21"][0], german["iso"]), ("z", True))
        self.assertEqual(german["combine"]["13"], ["\u0301", "\u0300"])
        code, out, _ = self.accel("osk-layout-labels", "No such layout")
        self.assertEqual((code, json.loads(out)), (1, {"error": "unknown layout: No such layout"}))

    def test_the_on_screen_keyboard_types_without_ydotool(self):
        try:
            ctypes.CDLL("libxkbcommon.so.0")
        except OSError:
            self.skipTest("libxkbcommon is not on this machine")
        self.fake("wtype")
        # h, then Shift held over two calls with h again, then Ctrl+V as the clipboard sends it.
        for keys in (["35:1", "35:0"], ["42:1"], ["35:1", "35:0"], ["42:0"], ["29:1", "47:1", "47:0", "29:0"]):
            code, _, err = self.accel("osk-type", "English (US)", *keys)
            self.assertEqual(code, 0, err)
        self.assertEqual(self.calls(), ["wtype -- h", "wtype -- H", "wtype -M ctrl -k v"])
        self.log.unlink()
        self.accel("osk-type", "German", "21:1", "21:0")
        self.assertEqual(self.calls(), ["wtype -- z"])
        self.log.unlink()
        self.fake("ydotool")
        self.accel("osk-type", "German", "21:1", "21:0")
        self.assertEqual(self.calls(), ["ydotool key --key-delay 0 21:1 21:0"])

    def test_refusals_say_one_line(self):
        for args in (["switch-family", "x", "[]"], ["find-regions"]):
            code, out, err = self.accel(*args)
            self.assertNotEqual(code, 0, args)
            self.assertEqual((out, len(err.splitlines())), ("", 1), args)


class Widgets(Harness):
    def widgets(self, *args):
        return self.inir("cli", "widgets", *args)

    def test_create_scan_remove_and_restore(self):
        self.assertEqual(self.widgets("--probe")[1], "widgets-v1\n")
        self.assertEqual(self.widgets("create", "clock", '{"main":"Clock.qml"}', "Item {}")[0], 0)
        self.assertEqual(self.widgets("create", "clock", '{"main":"Clock.qml"}', "Item {}")[0], 3)
        self.assertEqual(self.widgets("create", "../x", '{"main":"X.qml"}', "Item {}")[0], 2)
        scan = lambda: json.loads(self.widgets("scan", str(os.getpid()), "1", "refresh")[1])
        first = scan()["entries"][0]
        self.assertEqual((first["id"], first["manifest"], first["managed"]), ("clock", {"main": "Clock.qml"}, False))
        self.assertEqual(os.readlink(first["load"]), first["dir"])
        self.assertEqual(scan()["entries"][0]["load"], first["load"], "an unchanged widget was reloaded")
        undo = json.loads(self.widgets("remove", "clock")[1])["undo"]
        self.assertEqual(scan()["entries"], [])
        # mkdtemp draws "_" too, and such a token has to restore.
        held = Path(first["dir"]).parent / undo
        undo = ".local-undo-a_b"
        held.rename(held.with_name(undo))
        self.assertEqual(self.widgets("restore", "clock", undo)[0], 0)
        self.assertEqual(len(scan()["entries"]), 1)

    def test_updates_are_not_this_helpers(self):
        code, out, err = self.inir("cli", "update-check")
        self.assertEqual((code, out, len(err.splitlines())), (2, "", 1))


class Assistant(Harness):
    def serve(self):
        seen, gate = [], threading.Event()

        class Handler(http.server.BaseHTTPRequestHandler):
            def log_message(self, *args):
                pass

            def do_GET(self):
                seen.append((self.path, self.headers.get("Authorization")))
                if self.path == "/moved":
                    self.send_response(302)
                    self.send_header("Location", "/models")
                    self.end_headers()
                    return
                self.send_response(200)
                self.end_headers()
                self.wfile.write(b'{"data":[{"id":"m1"}]}')

            def do_POST(self):
                seen.append((self.path, self.headers.get("Authorization")))
                self.send_response(200)
                self.end_headers()
                self.wfile.write(b"data: one\n")
                self.wfile.flush()
                gate.wait(10)
                self.wfile.write(b"data: two\n")

        server = http.server.ThreadingHTTPServer(("127.0.0.1", 0), Handler)
        threading.Thread(target=server.serve_forever, daemon=True).start()
        self.addCleanup(server.server_close)
        self.addCleanup(server.shutdown)
        self.addCleanup(gate.set)
        return f"http://127.0.0.1:{server.server_port}", seen, gate

    def test_reply_streams_and_the_key_stays_in_the_header(self):
        base, seen, gate = self.serve()
        child = self.start("inir", "__ai-request", env={"API_KEY": "s3cret"}, stdin=subprocess.PIPE)
        child.stdin.write(json.dumps({"endpoint": base + "/chat", "auth": "bearer", "payload": {}}).encode())
        child.stdin.close()
        child.stdin = None
        self.assertEqual(child.stdout.readline(), b"data: one\n", "the reply was held back")
        gate.set()
        out, err = child.communicate(timeout=10)
        self.assertEqual(out, b"data: two\n\n__INIR_HTTP_STATUS__:200\n")
        self.assertEqual(seen, [("/chat", "Bearer s3cret")])

    def test_a_dead_endpoint_never_names_the_key(self):
        code, out, err = self.inir("__ai-request", env={"API_KEY": "s3cret"}, stdin=json.dumps(
            {"endpoint": "http://127.0.0.1:1/x", "auth": "gemini-query", "payload": {}}).encode())
        self.assertEqual(code, 1)
        self.assertNotIn("s3cret", out + err)

    def test_model_list_does_not_follow_a_redirect_with_the_key(self):
        base, seen, _ = self.serve()
        ask = lambda path: json.loads(self.accel(
            "discover-provider-models", "--provider-id", "p", "--kind", "openai", "--models-url", base + path,
            "--chat-endpoint", base + "/chat", env={"INIR_AI_PROVIDER_KEY": "s3cret"})[1])
        self.assertEqual(ask("/models")["models"][0]["remoteId"], "m1")
        self.assertEqual(ask("/moved")["error"], "http-302")
        self.assertEqual([path for path, _ in seen], ["/models", "/moved"])

    def test_translation_says_what_is_missing(self):
        code, out, err = self.inir("__gemini-translate", "/x", "es_ES")
        self.assertEqual((code, out, len(err.splitlines())), (127, "", 1))


class Daemons(Harness):
    def test_watchers_end_on_sigterm(self):
        child = self.start("accel", "game-performance-monitor", "--pid", "1", "--watch")
        self.assertTrue(child.stdout.readline().startswith(b"{"))
        child.send_signal(signal.SIGTERM)
        self.assertEqual(child.wait(timeout=10), -signal.SIGTERM)


class Presets(Harness):
    def test_published_only_while_still_chosen(self):
        config, out = self.root / "config.json", self.root / "generated"
        request = json.dumps({"meta": json.dumps({"preset": "nord", "source": "preset", "mode": "dark"}),
                              "palette": "{}", "colors": "{}"})
        config.write_text(json.dumps({"appearance": {"theme": "nord"}}))
        self.assertEqual(self.accel("preset-publish", config, out, request)[1], "published\n")
        self.assertEqual((out / "palette.json").read_text(), "{}")
        config.write_text(json.dumps({"appearance": {"theme": "other"}}))
        (out / "palette.json").unlink()
        self.assertEqual(self.accel("preset-publish", config, out, request)[1], "superseded\n")
        self.assertFalse((out / "palette.json").exists())


class Anime(Harness):
    def test_detect_and_find(self):
        self.fake("ani-cli")
        self.fake("ani-skip")
        self.assertEqual(self.inir("__ani-detect")[1], "skip ani-cli\n")
        runs = self.root / "runs"
        (runs / "7").mkdir(parents=True)
        (runs / "7/pid").write_text(str(os.getpid()))
        self.assertEqual(self.inir("__ani-find", runs)[1].strip(), f"{runs / '7'}\t0")

    def test_a_resumed_show_is_picked_and_played_from_where_it_stopped(self):
        saved = self.root / "progress.json"
        saved.write_text(json.dumps({"one piece": {"3": {"seconds": 61, "duration": 1400}}}))
        # ani-cli's two calls out: the picker, then the player.
        self.fake("ani-cli", 'printf "42 Other\\n43 One Piece\\n" | "$ANI_CLI_MENU" -p "Select anime: " >> "$LOG"\n'
                             '"$ANI_CLI_PLAYER" "--force-media-title=One Piece Episode 3" URL')
        self.fake("mpv")
        run = self.root / "runs/1"
        code, _, err = self.inir("__ani-run", run, env={
            "INIR_ANI_EXPECT": "One Piece", "INIR_ANI_PROGRESS": str(saved)})
        self.assertEqual(code, 0, err)
        self.assertIn("43", self.calls())
        self.assertIn(f"mpv --input-ipc-server={run}/mpv.sock --start=61 "
                      "--force-media-title=One Piece Episode 3 URL",
                      [re.sub(r"--script=\S+ ", "", c) for c in self.calls()])
        self.assertEqual((run / "exit").read_text().split("\n")[0], "0")

    def test_the_picker_waits_for_the_shells_answer(self):
        run = self.root / "runs/2"
        run.mkdir(parents=True)
        shim = run / "rofi"
        shim.symlink_to(SCRIPTS / "inir")
        child = subprocess.Popen([sys.executable, str(shim), "-p", "Select episode: "], stdin=subprocess.PIPE,
                                 stdout=subprocess.PIPE, env={**self.env, "INIR_ANI_RUN": str(run)})
        child.stdin.write(b"1\n2\n")
        child.stdin.close()
        for _ in range(100):
            if (run / "request.json").exists():
                break
            time.sleep(0.05)
        self.assertEqual(json.loads((run / "request.json").read_text())["items"], ["1", "2"])
        (run / "response").write_text("2\n")
        self.assertEqual((child.stdout.read(), child.wait(timeout=10)), (b"2\n", 0))
        child.stdout.close()

    def test_cover_is_fetched_once_over_https_only(self):
        self.fake("prlimit", 'while [ "$1" != -o ]; do shift; done; printf "\\377\\330\\377x" > "$2"')
        self.fake("curl")
        self.fake("magick", 'for f; do :; done; case "$f" in info:) echo 10 10;; PNG:*) echo png > "${f#PNG:}";; esac')
        cache = self.root / "covers"
        code, out, err = self.inir("__anime-cover", "https://example.org/a.jpg", cache)
        self.assertEqual(code, 0, err)
        self.assertEqual(Path(out.strip()).read_text(), "png\n")
        self.assertEqual(os.listdir(cache), [Path(out.strip()).name])
        before = len(self.calls())
        self.assertEqual(self.inir("__anime-cover", "https://example.org/a.jpg", cache)[1], out)
        self.assertEqual(len(self.calls()), before)
        self.assertEqual(self.inir("__anime-cover", "http://example.org/a.jpg", cache)[0], 1)


if __name__ == "__main__":
    unittest.main(verbosity=2)
