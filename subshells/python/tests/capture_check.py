"""Capture real Python components on a private fixed-size desktop."""
import argparse
import json
from pathlib import Path
import sys
import time

sys.path.insert(0, str(Path(__file__).resolve().parents[3] / "tools"))
from ryostore_tools.desktop import Desktop

STATES = {"subshell":["desktop","quick-actions","launcher","settings"], "bar":["desktop","calendar","volume"], "dock":["desktop","app-menu","compact"], "launcher":["applications","search","calculator"]}
SETTINGS_CAPTURE_RULE = '''window-rule {
    match app-id="^org[.]quickshell$" title="^Settings$"
    focus-ring { off; }
    border { off; }
}
'''


def frame_settings(desktop, qs, env):
    def settings_window():
        windows = json.loads(desktop.run(["niri", "msg", "-j", "windows"]).stdout)
        return next((window for window in windows if window["pid"] == qs.pid and window["title"] == "Settings"), None)
    window = desktop.wait(settings_window, qs, "Settings window did not open")
    window_id = str(window["id"])
    desktop.run(["niri", "msg", "action", "move-window-to-floating", "--id", window_id])
    desktop.run(["niri", "msg", "action", "set-window-width", "--id", window_id, "1400"])
    desktop.run(["niri", "msg", "action", "set-window-height", "--id", window_id, "880"])
    desktop.run(["niri", "msg", "action", "move-floating-window", "--id", window_id, "--x", "260", "--y", "50"])
    def fully_open():
        current = settings_window()
        return current and current["is_floating"] and current["layout"]["window_size"] == [1400, 880]
    desktop.wait(fully_open, qs, "Settings window remained tiled or clipped")
    desktop.run(["wtype", "-M", "ctrl", "-k", "Tab", "-s", "150", "-k", "Tab", "-s", "150", "-k", "Tab", "-s", "150", "-k", "Tab", "-m", "ctrl", "-s", "300"], env=env)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--ryoku-root", type=Path, required=True)
    parser.add_argument("--wallpaper", type=Path, default=Path(__file__).with_name("capture-wallpaper.png"))
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--quickshell", default="qs")
    parser.add_argument("modes", nargs="*", choices=list(STATES))
    args = parser.parse_args()
    item = Path(__file__).resolve().parents[1]
    output = args.output.resolve()
    output.mkdir(parents=True, exist_ok=True)
    artifacts=json.loads((output/"capture.json").read_text()).get("artifacts",{}) if (output/"capture.json").is_file() else {}
    for mode in args.modes or list(STATES):
        with Desktop(args.ryoku_root, item, geometry=(1920,1080), compositor_config=SETTINGS_CAPTURE_RULE) as desktop:
            print("Artifacts:", desktop.root, flush=True)
            artifacts[mode] = str(desktop.root)
            env = {k:v for k,v in desktop.home(mode).items() if not k.startswith("LITHIC_")}
            env.update(PYTHON_CAPTURE_WALLPAPER=str(args.wallpaper.resolve()), QS_DISABLE_DMABUF="1")
            case = Path(env["HOME"]).parent
            configs = Path(env["XDG_CONFIG_HOME"]) / "ryoku"
            configs.mkdir(parents=True)
            (configs / "shell.json").write_text(json.dumps({"theme":{"design":"lithic","colours":"ryoku","contrast":"standard","tint":"off"},"barStyle":"python" if mode in ("bar","subshell") else "orpheus", "subshell":"python" if mode == "subshell" else "", "dock":{"enabled":True,"design":"python","autohide":False,"size":52,"pinned":["firefox","kitty","org.kde.dolphin","steam"]}, "python":{"general":{"quickactions":True},"theme":{"preset":"Mocha"},"bar":{"left":["left","workspaces"],"center":["timedate"],"right":["wifi","vol","bat"]}}}))
            (configs / "matugen.json").write_text(json.dumps({"mode":"dark"}))
            desktop.run(["gsettings", "set", "org.gnome.desktop.interface", "icon-theme", "Papirus-Dark"], env=env)
            qml = case / "shell.qml"
            names = ["full","bar","dock","launcher"] if mode == "subshell" else [mode]
            entries = {"full": "Scene.qml", "bar": "components/bar/python/Main.qml", "dock": "components/dock/python/Main.qml", "launcher": "components/launcher/python/Main.qml"}
            creates = "\n".join(f'create("{item}/qml/{entries[name]}", "{name}");' for name in names)
            source = Path(__file__).with_name("capture.qml").read_text().replace('import "../qml" as Python', f'import "file://{item / "qml"}" as Python').replace("// CREATE_ENTRIES", creates)
            qml.write_text(source)
            log = case / "qs.log"
            qs = desktop.shell_process([args.quickshell, "-p", str(qml), "--no-color"], log, env=env)
            try:
                desktop.wait(lambda: "PYTHON_CAPTURE_READY" in log.read_text(), qs, "Capture failed; see " + str(log), seconds=120)
                group = output / mode
                group.mkdir(exist_ok=True)
                for state in STATES[mode]:
                    if mode == "subshell" and state == "launcher":
                        desktop.run(["wtype", "-k", "Escape", "-s", "200", "-k", "Escape"], env=env)
                        time.sleep(.5)
                    action = "launcher" if mode == "launcher" else state
                    desktop.run([args.quickshell, "ipc", "-p", str(qml), "call", "python-capture", "state", action], env=env)
                    if state == "quick-actions":
                        window = desktop.run(["xdotool", "search", "--name", "niri"]).stdout.splitlines()[0]
                        desktop.run(["xdotool", "mousemove", "--window", window, "100", "500"])
                    time.sleep(6 if state == "quick-actions" else 4 if state == "calendar" else 1.5)
                    if state == "settings":
                        frame_settings(desktop, qs, env)
                        time.sleep(.5)
                        (group / "settings-window.json").write_text(desktop.run(["niri", "msg", "-j", "windows"]).stdout)
                    if mode == "launcher" and state in ("search","calculator"):
                        desktop.run(["wtype", "fire" if state == "search" else "12*7"], env=env)
                        time.sleep(.5)
                    region = None
                    if mode == "bar": region = {"desktop":"0,0 1920x90", "calendar":"240,0 1440x620", "volume":"1420,0 500x720"}[state]
                    if mode == "dock": region = "740,620 440x460" if state == "app-menu" else "780,850 380x230"
                    if mode == "launcher": region = "540,0 840x460" if state == "applications" else "540,0 840x190"
                    desktop.screenshot(group / (state + ".png"), region)
                    print(mode, state, flush=True)
            finally:
                desktop.stop(qs)
            errors = [line for line in log.read_text().splitlines() if any(word in line for word in ("ReferenceError:", "TypeError:", "Binding loop detected", "Cannot assign to"))]
            if errors:
                raise RuntimeError("\n".join(errors))
    (output / "capture.json").write_text(json.dumps({"capture":"real output or direct grim region; no compositing", "resolution":[1920,1080], "wallpaper":str(args.wallpaper.resolve()), "quickshell":args.quickshell, "artifacts":artifacts}, indent=2) + "\n")


if __name__ == "__main__":
    main()
