"""Each family's desktop in a hidden session, above a stand-in wallpaper: at rest, edit mode, right-click menu, and
with "Shima's own desktop" off.

python3 desktop_check.py --ryoku-root <desktop> --output <folder> [--families iris,ii] [--two]

--two runs in Hyprland with a second, headless monitor, and pictures both at rest and with the switch off.

Fails when the wallpaper is covered at rest, when a desktop window stays with the switch off, or on a QML warning.
"""
import argparse
import json
import os
from pathlib import Path
import sys
import time

sys.path.insert(0, str(Path(__file__).resolve().parent))
from session_check import ITEM, Desktop, Nested, findings  # noqa: E402

WALL = (46, 107, 58)
DESKTOPS = ("quickshell:background", "quickshell:wBackground", "quickshell:iris-background")
WIDGETS = {"clock": {"enable": True, "placementStrategy": "free", "x": 120, "y": 120},
           "monthCalendar": {"enable": True, "placementStrategy": "free", "x": 560, "y": 120},
           "systemMonitor": {"enable": True, "placementStrategy": "free", "x": 120, "y": 400}}


def wallpaper_share(ppm: bytes) -> float:
    body = ppm.split(b"\n", 3)[3]
    seen = [body[i:i + 3] for i in range(0, len(body) - 2, 3 * 41)]
    return sum(all(abs(a - b) < 4 for a, b in zip(px, WALL)) for px in seen) / max(1, len(seen))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--ryoku-root", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--families", default="iris,ii,waffle,nihil,ansi")
    parser.add_argument("--two", action="store_true")
    args = parser.parse_args()
    output = args.output.resolve()
    output.mkdir(parents=True, exist_ok=True)
    failures, facts = [], {}
    with Desktop(args.ryoku_root, ITEM, geometry=(1280, 800)) as desktop:
        nested = Nested(desktop, "hyprland" if args.two else "niri", output)
        env = desktop.env
        env["CATALOGUE_ITEM_ROOT"] = str(ITEM)
        env["CATALOGUE_WALLPAPER"] = "#%02x%02x%02x" % WALL
        env["CATALOGUE_WM_SNAPSHOT"] = json.dumps({
            "ready": True, "provider": "niri", "caps": {"focusGrab": True}, "focusedOutput": "winit",
            "outputs": [{"name": "winit", "width": 1280, "height": 800, "scale": 1, "activeWorkspace": "1"}],
            "windows": [], "workspaces": [{"id": "1", "index": 1, "name": "1", "output": "winit", "active": True, "windows": 0}]})
        store = Path(env["XDG_CONFIG_HOME"]) / "ryoku/shell.json"
        store.parent.mkdir(parents=True)
        store.write_text(json.dumps({"subshell": "iris", "barStyle": "iris",
                                     "inir": {"background": {"widgets": WIDGETS}}}))
        if args.two:
            desktop.run(["hyprctl", "output", "create", "headless", "SECOND"])
            time.sleep(2)
        host = desktop.root / "host"
        host.mkdir()
        # Ryoku's own way into its stage, and what the two edit modes then say.
        (host / "shell.qml").write_text((ITEM / "tests/session.qml").read_text()
            .replace("import Quickshell\n", "import Quickshell\nimport Quickshell.Io\nimport inir\n"
                     "import shell.modules.stage.Singletons as Stage\n", 1)
            .replace("    // desktop_check.py's stand-in", '''    IpcHandler {
        target: "check"
        function stage(): void { Stage.StageSession.enterWidgets(Quickshell.screens[0].name, "widgets") }
        function state(): string { return "stage=" + Stage.StageSession.mode + " family=" + GlobalStates.widgetEditMode }
    }
    // desktop_check.py's stand-in'''))
        log = output / "desktop-qs.log"
        shell = desktop.shell_process(["qs", "-p", str(host)], log)

        def call(*words):
            done = desktop.run(["qs", "ipc", "--pid", str(shell.pid), "call", *words], check=False, timeout=20)
            return (done.stdout + done.stderr).strip()

        def own(value: bool):
            data = json.loads(store.read_text())
            data.setdefault("inir", {})["ownDesktop"] = value
            store.write_text(json.dumps(data))

        def look(name):
            time.sleep(3)
            nested.screenshot(output / f"{name}.png")
            layers = nested.layers()
            facts[name] = {"wallpaper": round(wallpaper_share(nested.pixels()), 2),
                           "desktop": [n for n in DESKTOPS if f'"{n}"' in layers],
                           "layers": sorted(f'{x["namespace"]} {x["layer"]}' for x in json.loads(layers or "[]")),
                           "children": sorted(desktop.run(["ps", "--ppid", str(shell.pid), "-o", "comm="],
                                                          check=False).stdout.split())}
            return facts[name]

        def both(name):
            time.sleep(4)
            monitors = json.loads(desktop.run(["hyprctl", "-j", "layers"]).stdout)
            for monitor, data in monitors.items():
                desktop.run(["grim", "-o", monitor, str(output / f"{name}-{monitor}.png")])
                facts[f"{name}-{monitor}"] = sorted(x["namespace"] for level in data["levels"].values() for x in level)
            return [facts[f"{name}-{monitor}"] for monitor in monitors]

        try:
            time.sleep(20)
            call("welcome", "close")
            for family in args.families.split(",") if args.two else []:
                call("panelFamily", "set", family)
                time.sleep(9)
                for name, value in (("rest", True), ("off", False), ("again", True)):
                    own(value)
                    screens = both(f"{family}-two-{name}")
                    have = [any(n in DESKTOPS for n in layers) for layers in screens]
                    if len(screens) != 2 or any(h != value for h in have):
                        failures.append(f"{family}: {name}: desktop windows per monitor {have}")
            if not args.two:
                call("check", "stage")
                look("stage-redirect")
                facts["stage-redirect-state"] = call("check", "state")
                if facts["stage-redirect-state"] != "stage= family=true":
                    failures.append(f"Edit Desktop did not open the family's: {facts['stage-redirect-state']}")
                desktop.run(["niri", "msg", "action", "open-overview"])
                time.sleep(3)
                facts["overview-state"] = call("check", "state")
                if not facts["overview-state"].endswith("family=false"):
                    failures.append(f"edit mode stayed open in niri's overview: {facts['overview-state']}")
                desktop.run(["niri", "msg", "action", "close-overview"])
                time.sleep(2)
                own(False)
                time.sleep(3)
                call("check", "stage")
                time.sleep(2)
                facts["stage-off-state"] = call("check", "state")
                if facts["stage-off-state"] != "stage=widgets family=false":
                    failures.append(f"with the switch off Ryoku's stage was taken over: {facts['stage-off-state']}")
                own(True)
                time.sleep(3)
            for family in [] if args.two else args.families.split(","):
                call("panelFamily", "set", family)
                time.sleep(9)
                rest = look(f"{family}-desktop")
                if not rest["desktop"]:
                    failures.append(f"{family}: no desktop window")
                if rest["wallpaper"] < 0.4:
                    failures.append(f"{family}: the wallpaper is covered ({rest['wallpaper']})")
                facts[f"{family}-edit-answer"] = call("background", "toggleEditMode")
                look(f"{family}-edit")
                call("background", "toggleEditMode")
                time.sleep(2)
                desktop.run(["xdotool", "mousemove", "900", "560", "click", "3"])
                look(f"{family}-menu")
                desktop.run(["xdotool", "key", "Escape"])
                desktop.run(["xdotool", "mousemove", "1270", "400", "click", "1"])
                time.sleep(2)
                own(False)
                off = look(f"{family}-off")
                if off["desktop"]:
                    failures.append(f"{family}: with the switch off {off['desktop']} stays")
                call("background", "toggleEditMode")
                look(f"{family}-off-edit")
                own(True)
                if not look(f"{family}-on-again")["desktop"]:
                    failures.append(f"{family}: switching back on brought no desktop")
                if shell.poll() is not None:
                    failures.append(f"{family}: the shell died")
                    break
                print(family, "done", len(failures), flush=True)
        finally:
            desktop.stop(shell)
    unexpected, _ = findings(log.read_text())
    failures += sorted(set(unexpected))
    (output / "desktop-result.json").write_text(json.dumps({"failures": failures, "facts": facts}, indent=2) + "\n")
    print(json.dumps({"failures": len(failures)}))
    for line in failures[:60]:
        print("FAIL", line[:400])
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
