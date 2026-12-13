"""Exercise Python components on a private native desktop, including unload."""
import argparse
import json
from pathlib import Path
import sys
import tempfile

sys.path.insert(0, str(Path(__file__).resolve().parents[3] / "tools"))
from ryostore_tools.desktop import Desktop

MODES = {
    "bar": ["bar"], "bar-panels": ["bar"], "bar-settings": ["bar"],
    "dock": ["dock"], "dock-menu": ["dock"], "multi-dock": ["dock", "dock2"],
    "launcher": ["launcher"], "launcher-settings": ["launcher"], "launcher-panel": ["launcher"],
    "extras": ["full"], "full": ["full", "bar", "dock", "launcher"],
    "switch-bar": ["full", "bar", "dock"],
    "mixed": ["full", "dock", "launcher"],
}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--ryoku-root", type=Path, required=True)
    parser.add_argument("--item-root", type=Path, default=Path(__file__).resolve().parents[1])
    parser.add_argument("--quickshell", default="qs")
    parser.add_argument("modes", nargs="*", choices=list(MODES))
    args = parser.parse_args()
    item = args.item_root.resolve()
    results = Path(tempfile.mkdtemp(prefix="python-runtime-"))
    cases = {}
    print("Artifacts:", results, flush=True)
    for mode in args.modes or list(MODES):
        with Desktop(args.ryoku_root, item) as desktop:
            env = desktop.home(mode)
            case = Path(env["HOME"]).parent
            cases[mode] = str(case)
            env["PYTHON_TEST_MODE"] = mode
            config = Path(env["XDG_CONFIG_HOME"]) / "ryoku"
            config.mkdir(parents=True)
            (config / "shell.json").write_text(json.dumps({"subshell":"python" if "full" in MODES[mode] else "", "barStyle":"python" if "bar" in MODES[mode] else "orpheus", "dock":{"enabled":True,"design":"python","autohide":False,"pinned":["firefox","kitty"]}, "python":{"general":{"quickactions":True},"bar":{"left":["left","workspaces"],"center":["timedate"],"right":["wifi","vol","bat"]}}}))
            qml = Path(env["XDG_CONFIG_HOME"]) / "quickshell/shell/shell.qml"
            qml.parent.mkdir(parents=True)
            entries = {"full": "Scene.qml", "bar": "components/bar/python/Main.qml", "launcher": "components/launcher/python/Main.qml"}
            creates = "\n".join(f'create("{item}/qml/{"components/dock/python/Main.qml" if name.startswith("dock") else entries[name]}", "{name}");' for name in MODES[mode])
            source = Path(__file__).with_name("runtime.qml").read_text().replace('import "../qml" as Python', f'import "file://{item / "qml"}" as Python').replace("// CREATE_ENTRIES", creates)
            qml.write_text(source)
            log = case / "qs.log"
            qs = desktop.shell_process([args.quickshell, "-p", str(qml), "--no-color"], log, env=env)
            try:
                desktop.wait(lambda: "PYTHON_READY" in log.read_text() or "PYTHON_FAIL" in log.read_text(), qs, "Python entries did not load; see " + str(log), seconds=120)
                if "PYTHON_FAIL" in log.read_text():
                    raise RuntimeError("Native assertion failed; see " + str(log))
                if mode in ("launcher", "full", "mixed"):
                    def launcher_has_focus():
                        layers = desktop.layers()
                        (case / "before-input-layers.json").write_text(json.dumps(layers, indent=2))
                        return any(layer["namespace"] == "qs-applauncher" and layer["keyboard_interactivity"] == "Exclusive" for layer in layers)
                    desktop.wait(launcher_has_focus, qs, "The launcher did not acquire exclusive keyboard focus; see " + str(case))
                    typer = desktop.spawn(["wtype", "-s", "100", "-d", "30", "fire", "-s", "30000"], env=env)
                    try:
                        def input_received():
                            value = desktop.run([args.quickshell, "ipc", "--pid", str(qs.pid), "call", "python-test", "launcherQuery"], env=env).stdout.strip()
                            (case / "input-query.txt").write_text(value)
                            return value.strip('"') == "fire"
                        desktop.wait(input_received, typer, "Native search input was not accepted; see " + str(case))
                    finally:
                        desktop.stop(typer)
                layers = desktop.layers()
                (case / "layers.json").write_text(json.dumps(layers, indent=2))
                if mode in ("launcher", "full", "mixed") and not any(layer["namespace"] == "qs-applauncher" and layer["keyboard_interactivity"] == "Exclusive" for layer in layers):
                    raise RuntimeError("The launcher did not acquire exclusive keyboard focus")
                desktop.screenshot(case / "screenshot.png")
                if mode == "multi-dock":
                    menus = [layer for layer in layers if layer["namespace"] == "dockappmenu"]
                    if len(menus) != 1:
                        raise RuntimeError("Multiple dock hosts created duplicate app-menu surfaces")
                desktop.run([args.quickshell, "ipc", "--pid", str(qs.pid), "call", "python-test", "proceed"], env=env)
                qs.wait(timeout=30)
            finally:
                desktop.stop(qs)
            output = log.read_text()
            bad = [line for line in output.splitlines() if any(s in line for s in ("PYTHON_FAIL", "ReferenceError:", "TypeError:", "Binding loop detected", "Cannot assign to", "Cannot use same item"))]
            if qs.returncode or "PYTHON_DONE" not in output or bad:
                raise RuntimeError(f"{mode}: native check failed at {log}\n" + "\n".join(bad)[-5000:])
            print(mode, "PASS", flush=True)
    (results / "result.json").write_text(json.dumps({"passed":args.modes or list(MODES),"cases":cases,"itemRoot":str(item),"quickshell":args.quickshell,"windowManagerSnapshot":"fixture"}, indent=2) + "\n")


if __name__ == "__main__":
    main()
