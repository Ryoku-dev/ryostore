"""Load independent, complete and mixed Tansu entries on private native outputs."""
import argparse
import json
import os
from pathlib import Path
import sys
import tempfile

from desktop import TansuDesktop

MODES = {"bar": ["bar"], "launcher": ["launcher"], "extras": ["extras"],
         "full": ["extras", "bar", "launcher"], "mixed": ["extras", "bar", "launcher"],
         "switch": ["extras", "bar", "launcher"], "settings": ["extras"],
         "bar-routing": ["bar", "launcher"], "bar-popups": ["bar"], "multi-bar": ["bar", "bar2"],
         "file-picker": ["extras"], "wallpaper-routing": ["extras"],
         "launcher-handoff": ["extras", "bar", "launcher"], "power": ["power"]}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--ryoku-root", type=Path, required=True)
    parser.add_argument("--quickshell", default="qs")
    parser.add_argument("--subshell-design", choices=("system", "original"), default="system")
    parser.add_argument("--design", choices=["lithic", "material", "adwaita", "fluent"], default="lithic")
    parser.add_argument("modes", nargs="*", choices=list(MODES))
    args = parser.parse_args()
    item = Path(__file__).resolve().parents[1]
    result = Path(tempfile.mkdtemp(prefix="tansu-runtime-"))
    print("Artifacts:", result, flush=True)
    cases = {}
    for mode in args.modes or MODES:
        with TansuDesktop(args.ryoku_root, item, geometry=(1920, 1080)) as desktop:
            print(mode, "desktop", desktop.artifacts, flush=True)
            env = desktop.home(mode)
            for key in list(env):
                if key.startswith("LITHIC_"): env.pop(key)
            if mode == "multi-bar":
                desktop.run(["hyprctl", "output", "create", "headless", "tansu-secondary"], env=env)
            case = Path(env["HOME"]).parent.resolve()
            if mode == "wallpaper-routing":
                commands = case / "commands.jsonl"
                tools = case / "bin"
                tools.mkdir()
                for command in ("ryoku-shell", "ryogami"):
                    wrapper = tools / command
                    wrapper.write_text('#!/usr/bin/python3\nimport json, os, sys\nwith open(os.environ["TANSU_COMMAND_LOG"], "a") as log:\n log.write(json.dumps([os.path.basename(sys.argv[0]), *sys.argv[1:]]) + "\\n")\n')
                    wrapper.chmod(0o700)
                env.update(PATH=str(tools) + ":" + env["PATH"], TANSU_COMMAND_LOG=str(commands))
            config = Path(env["XDG_CONFIG_HOME"]) / "ryoku"
            config.mkdir(parents=True)
            (config / "barstyle-tansu.json").write_text('{"panel.peek":80,"future":{"preserved":true}}\n')
            (config / "shell.json").write_text(json.dumps({"barStyle":"tansu" if "bar" in MODES[mode] else "orpheus", "subshell":"tansu" if "extras" in MODES[mode] else "", "theme":{"design":args.design,"colours":"ryoku","subshellDesign":args.subshell_design}}))
            env.update(TANSU_TEST_MODE=mode, TANSU_ITEM_ROOT=str(item),
                       TANSU_DESIGN=args.design, TANSU_SUBSHELL_DESIGN=args.subshell_design,
                       TANSU_FOREIGN_BAR=str(item.parent / "python/qml/components/bar/python/Main.qml"))
            apps = Path(env["XDG_DATA_HOME"]) / "applications"
            apps.mkdir(parents=True)
            for filename in ("firefox.desktop", "kitty.desktop", "org.kde.dolphin.desktop"):
                installed = Path("/usr/share/applications") / filename
                if installed.exists(): (apps / filename).symlink_to(installed)
            if mode == "launcher":
                (apps / "tansu-probe.desktop").write_text(
                    "[Desktop Entry]\nType=Application\nName=Tansu Motion Probe\n"
                    f"Exec=/usr/bin/touch {case / 'application-launched'}\n")
                tools = case / "tools"
                tools.mkdir(exist_ok=True)
                host = tools / "ryoku-host"
                host.write_text('#!/bin/sh\nwhile [ "$#" -gt 0 ] && [ "$1" != "--" ]; do shift; done\nshift\nexec "$@"\n')
                host.chmod(0o755)
                env["PATH"] = str(tools) + ":" + env["PATH"]
            source = Path(__file__).with_name("runtime.qml").read_text()
            source = source.replace('import "../qml/services" as Services', 'import "file://' + str(item / "qml/services") + '" as Services')
            source = source.replace('import "../qml/modules/common" as Common', 'import "file://' + str(item / "qml/modules/common") + '" as Common')
            entries = []
            for name in MODES[mode]:
                path = item / "qml" / ("Scene.qml" if name == "extras" else "components/bar/tansu/Main.qml" if name.startswith("bar") else "components/launcher/tansu-phone/Main.qml" if name == "launcher" else "components/powerMenu/tansu-power/Main.qml" if name == "power" else name + "/Main.qml")
                if mode in ("mixed", "bar-routing") and name == "launcher":
                    path = item.parent / "python/qml/components/launcher/python/Main.qml"
                entries.append(f'create({json.dumps(str(path))}, {json.dumps(name)});')
            qml = case / "shell.qml"
            qml.write_text(source.replace("// CREATE_ENTRIES", "\n".join(entries)))
            log = case / "qs.log"
            qs = desktop.shell_process([args.quickshell, "-p", str(qml), "--no-color"], log, env=env)
            try:
                desktop.wait(lambda: "TANSU_READY" in log.read_text() or "TANSU_FAIL" in log.read_text(), qs,
                             "Native entry failed; see " + str(log), seconds=60)
                if "TANSU_FAIL" in log.read_text(): raise RuntimeError(log.read_text()[-8000:])
                if "launcher" in MODES[mode]:
                    namespace = "qs-applauncher" if mode in ("mixed", "bar-routing") else "ryoku:tansu-launcher"
                    desktop.wait(lambda: any(row["namespace"] == namespace for row in desktop.layers()), qs,
                                 "Native launcher did not map; see " + str(log), seconds=30)
                layers = desktop.layers()
                (case / "layers.json").write_text(json.dumps(layers, indent=2))
                desktop.screenshot(case / "screenshot.png")
                if mode == "launcher":
                    assert len(layers) == 1 and layers[0]["namespace"] == "ryoku:tansu-launcher", layers
                if mode == "bar":
                    assert all("tansu-launcher" not in row["namespace"] and "phone" not in row["namespace"] for row in layers), layers
                if mode == "launcher-handoff":
                    assert not any(row["namespace"] == "tansu-quickpanel" for row in layers), layers
                desktop.run([args.quickshell, "ipc", "--pid", str(qs.pid), "call", "tansu-test", "proceed"], env=env)
                desktop.wait(lambda: "TANSU_UNLOADED" in log.read_text() or "TANSU_FAIL" in log.read_text(), qs,
                             "Unload failed; see " + str(log), seconds=30)
                if "TANSU_FAIL" in log.read_text(): raise RuntimeError(log.read_text()[-8000:])
                if mode == "launcher":
                    assert (case / "application-launched").exists(), "Selected application did not launch"
                unloaded = desktop.layers()
                (case / "unloaded-layers.json").write_text(json.dumps(unloaded, indent=2))
                assert not unloaded, unloaded
                clients = json.loads(desktop.run(["hyprctl", "-j", "clients"], env=env).stdout)
                assert not any(row["pid"] == qs.pid for row in clients), clients
                qs.wait(timeout=10)
            finally:
                desktop.stop(qs)
            errors = [line for line in log.read_text().splitlines() if any(word in line for word in
                      ("TANSU_FAIL", "ReferenceError:", "TypeError:", "Binding loop detected", "Cannot assign to", "is not a type"))]
            if errors or qs.returncode: raise RuntimeError(str(log) + "\n" + "\n".join(errors)[-6000:])
            saved = json.loads((config / "subshells/tansu/settings.json").read_text())
            assert saved["future"] == {"preserved": True} and saved["time"]["use24h"] is True
            if mode == "wallpaper-routing":
                calls = [json.loads(line) for line in commands.read_text().splitlines()]
                assert ["ryoku-shell", "hub", "open", "lock-screen"] in calls, calls
                assert not any(call[0] == "ryogami" for call in calls), calls
            cases[mode] = str(case)
            print(mode, "PASS", flush=True)
    (result / "result.json").write_text(json.dumps({"passed": list(cases), "cases": cases,
        "nativeCompositor": "isolated Hyprland inside private niri", "windowManagerData": "fixture",
        "quickshell": args.quickshell, "design":args.design, "resourceMeasurements": "not performed"}, indent=2) + "\n")


if __name__ == "__main__": main()
