"""The complete subshell in a hidden session: every family, the switch between them, every IPC surface.

python3 session_check.py --ryoku-root <desktop> --output <folder> [--compositor niri|hyprland|umbriel]

niri runs on Xvfb; Umbriel runs nested in that niri, and Hyprland nested in that Umbriel. Fails on a panel that does not come up, a command
that fails, a dead shell, or a QML warning or error naming the item's files.
"""
import argparse
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
import time

sys.path.insert(0, str(Path(__file__).resolve().parents[3] / "tools"))
from ryostore_tools.desktop import Desktop  # noqa: E402

ITEM = Path(__file__).resolve().parents[1]
# The layer that shows a family's bar is up.
FAMILIES = {"iris": "quickshell:iris-chassis", "ii": "quickshell:bar", "waffle": "quickshell:wBackground",
            "nihil": "quickshell:nihil-sheet", "ansi": "quickshell:ansi-bar"}
# (target, opening call, closing call): the surfaces upstream's IPC opens and closes.
SURFACES = [(t, "open", "close") for t in (
    "settings.toggle", "controlPanel", "sidebarLeft", "sidebarRight", "mediaControls", "dashboard", "search",
    "overview", "taskview", "orbit", "session", "cheatsheet", "clipboard", "osk", "welcome")]
SURFACES[0] = ("settings", "toggle", "toggle")
SURFACES += [("overlay", "toggle", "toggle"), ("wallpaperSelector", "toggle", "toggle"), ("bar", "toggle", "toggle")]
# Ryoku's routes to the part entries its preset selects: each opens something of the family that is on, and closes it.
PARTS = ("launcher", "overview", "wallpaperPicker", "powerMenu", "cheatsheet", "clipboard", "sidebar", "settings")

# Upstream's own warnings that also show on iNiR: pattern -> why it is harmless.
HARMLESS = {
    r"Read of .*(config\.json|colors\.json|manifest\.json) failed: File does not exist": "a fresh profile has no file yet",
    r"Detected function \"on\w+\" in Connections element": "upstream connects to targets that lack the signal",
    r"Created graphical object was not placed in the graphics scene": "the host object here is not an Item",
    r"Binding loop detected for property \"source\"": "upstream's own binding on the welcome screen's loader",
}
# Answers that other parts of the port still have to give. Reported, and fatal with --strict.
PENDING = {
    r"Process failed to start.*scripts/(inir|lib/accel-run)|Process failed to start.*inir-accel": "helper job",
    r"(Property '\w+' of object \w+ is not a function|does not exist on \w+Service)": "service bridges job",
    r"Read of .*/niri/config.*failed": "service bridges job (upstream reads niri files Ryoku keeps elsewhere)",
    r"preview\.webp": "store job: the families' pictures are not in the payload",
    r"Cannot call method '\w+' of undefined": "service bridges job (undefined answers)",
    r"(Unable to assign \[undefined\]|Cannot read property).*": "service bridges job (undefined answers)",
}
ANSI = re.compile(r"\x1b\[[0-9;]*m")


def findings(log: str):
    unexpected, pending = [], []
    for line in ANSI.sub("", log).splitlines():
        if not re.search(r"\b(WARN|ERROR)\b", line):
            continue
        if str(ITEM) not in line and "[Plugins]" not in line:
            continue
        if any(re.search(p, line) for p in HARMLESS):
            continue
        (pending if any(re.search(p, line) for p in PENDING) else unexpected).append(line.strip())
    return unexpected, pending


class Nested:
    """The compositor under test: niri itself, or one nested in it."""

    def __init__(self, desktop: Desktop, name: str, output: Path):
        self.desktop, self.name = desktop, name
        env = desktop.env
        if name == "niri":
            return

        def start(command, label):
            before = set(desktop.runtime.glob("wayland-*"))
            process = desktop.shell_process(command, output / (label + "-compositor.log"))
            socket = desktop.wait(lambda: [p for p in set(desktop.runtime.glob("wayland-*")) - before
                                           if not p.name.endswith(".lock")], process, label + " did not start")[0]
            return process, socket.name

        umbriel = desktop.root / "umbriel.toml"
        umbriel.write_text("")
        process, socket = start(["umbriel", "-c", str(umbriel)], "umbriel")
        if name == "hyprland":
            # Hyprland cannot start as a window of niri (it asks for a newer dmabuf protocol), so it runs in Umbriel.
            env["WAYLAND_DISPLAY"] = socket
            # hyprctl's socket path must fit 108 bytes: reach the runtime folder through a short link.
            short = Path(tempfile.mkdtemp(prefix="ryo", dir="/tmp"))
            short.rmdir()
            short.symlink_to(desktop.runtime.resolve(), target_is_directory=True)
            desktop._runtime_alias, desktop.runtime, env["XDG_RUNTIME_DIR"] = short, short, str(short)
            config = desktop.root / "hyprland.lua"
            config.write_text('hl.monitor({ output = "", mode = "1280x800", position = "0x0", scale = 1 })\n'
                              'hl.config({ animations = { enabled = false }, misc = { disable_hyprland_logo = true } })\n'
                              'hl.bind("SUPER + M", hl.dsp.exit())\n')
            process, socket = start(["Hyprland", "--config", str(config)], "hyprland")
        env["WAYLAND_DISPLAY"] = socket
        env.pop("NIRI_SOCKET", None)
        env["XDG_CURRENT_DESKTOP"] = {"umbriel": "umbriel", "hyprland": "Hyprland"}[name]
        if name == "umbriel":
            env["UMBRIEL_SOCKET"] = str(desktop.runtime / f"umbriel-{socket}.sock")
        if name == "hyprland":
            instances = desktop.wait(lambda: list((desktop.runtime / "hypr").glob("*")), process, "no Hyprland socket")
            env["HYPRLAND_INSTANCE_SIGNATURE"] = instances[0].name
            desktop.wait(lambda: desktop.run(["hyprctl", "monitors"], check=False).returncode == 0, process,
                         "hyprctl does not answer")
        time.sleep(3)

    def layers(self) -> str:
        command = {"niri": ["niri", "msg", "-j", "layers"], "hyprland": ["hyprctl", "layers"],
                   "umbriel": ["umbriel", "layers"]}[self.name]
        done = self.desktop.run(command, check=False)
        return done.stdout if done.returncode == 0 else ""

    def overview(self) -> bool:
        """Umbriel's own overview is open: over an empty desktop no picture shows it."""
        done = self.desktop.run(["timeout", "1", "umbriel", "subscribe", "overview"], check=False)
        return '"open":true' in done.stdout.replace(" ", "")

    def screenshot(self, path: Path):
        self.desktop.run(["grim", str(path)])

    def pixels(self) -> bytes:
        return subprocess.run(["grim", "-t", "ppm", "-"], env=self.desktop.env, capture_output=True, check=True,
                              timeout=30).stdout


def changed(before: bytes, after: bytes) -> float:
    """The share of the screen that differs, sampled every 41st byte."""
    pairs = list(zip(before[::41], after[::41]))
    return sum(abs(a - b) > 12 for a, b in pairs) / max(1, len(pairs))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--ryoku-root", type=Path, required=True)
    parser.add_argument("--compositor", choices=("niri", "hyprland", "umbriel"), default="niri")
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--strict", action="store_true", help="fail on PENDING findings too")
    parser.add_argument("--only", choices=("surfaces", "parts", "alone"),
                        help="one half of the run, or the parts without the complete subshell")
    args = parser.parse_args()
    output = args.output.resolve()
    output.mkdir(parents=True, exist_ok=True)
    failures = []
    seen = {}
    with Desktop(args.ryoku_root, ITEM, geometry=(1280, 800)) as desktop:
        nested = Nested(desktop, args.compositor, output)
        env = desktop.env
        screen = "winit"
        env["CATALOGUE_ITEM_ROOT"] = str(ITEM)
        env["CATALOGUE_WM_SNAPSHOT"] = json.dumps({
            "ready": True, "provider": args.compositor, "caps": {"focusGrab": True}, "focusedOutput": screen,
            "outputs": [{"name": screen, "width": 1280, "height": 800, "scale": 1, "activeWorkspace": "1"}],
            "windows": [], "workspaces": [{"id": "1", "index": 1, "name": "1", "output": screen, "active": True, "windows": 0}]})
        config = Path(env["XDG_CONFIG_HOME"]) / "ryoku"
        config.mkdir(parents=True)
        if args.compositor == "umbriel":  # a real account on Umbriel has the config Ryoku materializes
            (config.parent / "umbriel").mkdir()
            shutil.copy(args.ryoku_root / "ryoku/umbriel/config.toml", config.parent / "umbriel/config.toml")
        alone = args.only == "alone"
        env["CATALOGUE_ALONE"] = "1" if alone else ""
        # The preset's selections as `shells apply` leaves them in a real account; the launcher's lives elsewhere.
        chosen = json.loads((ITEM / "data/presets/iris-default.json").read_text())["components"]
        dock, _ = chosen.pop("dock"), chosen.pop("launcher")
        (config / "shell.json").write_text(json.dumps({} if alone else {
            "subshell": "iris", "barStyle": "iris", "designs": chosen, "dock": {"design": dock}}))
        host = desktop.root / "host"
        host.mkdir()
        shutil.copy(ITEM / "tests/session.qml", host / "shell.qml")
        log = output / (args.compositor + "-qs.log")
        os.chdir(desktop.root)  # a picker without a wallpaper folder lists this one, where no picture is half written
        shell = desktop.shell_process(["qs", "-p", str(host)], log)

        def call(*words):
            done = desktop.run(["qs", "ipc", "--pid", str(shell.pid), "call", *words], check=False, timeout=20)
            return done.returncode, (done.stdout + done.stderr).strip()

        def up(family):
            try:
                desktop.wait(lambda: FAMILIES[family] in nested.layers(), shell, family, seconds=60)
            except RuntimeError:
                failures.append(f"{family}: its bar layer {FAMILIES[family]} did not come up")
            time.sleep(4)

        def part(label, kind):
            before = nested.pixels()
            code, answer = call("host", "toggle", kind)
            time.sleep(5)
            share = changed(before, nested.pixels())
            seen.setdefault(label, {})["part:" + kind] = round(share, 3)
            nested.screenshot(output / f"{args.compositor}-{label}-part-{kind}.png")
            drew = share >= 0.004 or kind == "overview" and args.compositor == "umbriel" and nested.overview()
            if code or "not found" in answer or not drew:
                failures.append(f"{label}: the {kind} part drew nothing ({answer[:100]})")
            # Ryoku's launcher key flips what `shown` last said: one that is up and says it is not opens every second time.
            shown = [call("host", "shown", kind)[1]]
            call("host", "toggle", kind)
            time.sleep(2)
            shown.append(call("host", "shown", kind)[1])
            if kind in ("launcher", "clipboard") and shown != ["true", "false"]:
                failures.append(f"{label}: the {kind} part says shown {shown} while open and once closed")
            if share >= 0.004 and changed(before, nested.pixels()) > share / 2:
                failures.append(f"{label}: the {kind} part did not close")

        try:
            if alone:
                time.sleep(5)
                call("host", "awake")
                call("host", "load")
                time.sleep(8)
                if "ryoku-dock-shima" not in nested.layers():
                    failures.append("alone: the dock entry has no window")
                for kind in PARTS:
                    if kind != "settings":
                        part("alone", kind)
                families = []
            else:
                families = [*FAMILIES, "iris"]
                up("iris")
                # A profile with no Shima settings is welcomed once, by itself.
                try:
                    desktop.wait(lambda: "quickshell:welcome" in nested.layers(), shell, "welcome", seconds=60)
                except RuntimeError:
                    failures.append("iris: the welcome did not open by itself on a fresh profile")
                time.sleep(3)
                call("welcome", "close")
                time.sleep(3)
                call("host", "awake")
                call("host", "load")
                time.sleep(5)
                targets = desktop.run(["qs", "ipc", "--pid", str(shell.pid), "show"]).stdout
                for family in families:
                    if call("panelFamily", "set", family)[0]:
                        failures.append(f"{family}: switch command failed")
                    up(family)
                    nested.screenshot(output / f"{args.compositor}-{family}.png")
                    if "ryoku-dock-shima" in nested.layers():
                        failures.append(f"{family}: the dock entry draws a second dock beside the family's")
                    for kind in PARTS if args.only != "surfaces" else ():
                        part(family, kind)
                    for target, opening, closing in SURFACES if args.only != "parts" else ():
                        for step, verb in enumerate((opening, closing)):
                            before = nested.pixels() if step == 0 else b""
                            code, answer = call(target, verb)
                            if code or "not found" in answer.lower():
                                failures.append(f"{family}: {target} {verb}: {answer[:200]}")
                            time.sleep(4 if step == 0 and target in ("settings", "welcome") else 1.5)
                            if step:
                                continue
                            share = changed(before, nested.pixels())
                            seen.setdefault(family, {})[target] = round(share, 3)
                            nested.screenshot(output / f"{args.compositor}-{family}-{target}.png")
                            if target in ("settings", "welcome") and share < 0.03:
                                failures.append(f"{family}: {target} {verb} drew nothing")
                        if shell.poll() is not None:
                            failures.append(f"{family}: the shell died at {target}")
                            break
                    print(family, "done", "failures so far", len(failures), flush=True)
                    if shell.poll() is not None:
                        break
                if shell.poll() is None:
                    # The last family is iRiS: a panel its bar draws stays when Ryoku drops the part that opened it.
                    before = nested.pixels()
                    call("host", "toggle", "sidebar")
                    time.sleep(5)
                    opened = changed(before, nested.pixels())
                    call("host", "drop", "sidebar")
                    time.sleep(3)
                    left = changed(before, nested.pixels())
                    nested.screenshot(output / f"{args.compositor}-iris-sidebar-dropped.png")
                    seen.setdefault("iris", {})["part:sidebar dropped"] = [round(opened, 3), round(left, 3)]
                    if opened < 0.004 or left < opened / 2:
                        failures.append(f"iris: the control panel closed when its part was dropped ({opened:.3f} -> {left:.3f})")
                (output / (args.compositor + "-targets.txt")).write_text(targets)
        finally:
            desktop.stop(shell)
    unexpected, pending = findings(log.read_text())
    failures += sorted(set(unexpected))
    if args.strict:
        failures += sorted(set(pending))
    (output / (args.compositor + "-result.json")).write_text(json.dumps(
        {"failures": failures, "pending": sorted(set(pending)), "screenChanged": seen}, indent=2) + "\n")
    print(json.dumps({"failures": len(failures), "pending": len(set(pending))}))
    for line in failures[:60]:
        print("FAIL", line[:400])
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
