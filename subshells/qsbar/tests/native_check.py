"""Native bar/launcher switch, unload, preference and capture checks."""
import argparse
from datetime import datetime, timezone
import hashlib
import json
import os
from pathlib import Path
import shutil
import sys
import tempfile
import time

sys.path.insert(0, str(Path(__file__).resolve().parents[3] / "tools"))
from ryostore_tools.desktop import Desktop
from PIL import Image


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--ryoku-root", type=Path, required=True)
    parser.add_argument("--quickshell", default="qs")
    parser.add_argument("--item-root", type=Path, default=Path(__file__).resolve().parents[1])
    parser.add_argument("--wallpaper", type=Path, required=True)
    parser.add_argument("--palette", type=Path, required=True, help="matugen --dry-run -j hex image output")
    parser.add_argument("--capture", action="store_true")
    parser.add_argument("--launcher-only", action="store_true")
    parser.add_argument("--subshell-design", choices=("system", "original"), default="system")
    args = parser.parse_args()
    item = args.item_root.resolve()
    spec = json.loads((item / "tests/native.json").read_text())
    d = Desktop(args.ryoku_root, item, geometry=(1920, 1080))
    evidence = {"item": item.name, "capture": "native niri output and direct grim regions; lossless WebP encoding", "wallpaper": str(args.wallpaper.resolve()), "wallpaperSha256": hashlib.sha256(args.wallpaper.read_bytes()).hexdigest(), "paletteCommand": "matugen --dry-run -j hex --source-color-index 0 image " + str(args.wallpaper.resolve()), "source": str(item), "launcherOnly": args.launcher_only, "subshellDesign": args.subshell_design, "states": {}}
    evidence["capturedAt"] = datetime.now(timezone.utc).isoformat()
    evidence["sourceModuleStaging"] = {
        name: {"path": str(path), "source": str(path.resolve())}
        for name, path in {
            "Ryoku.Ui": d.root / "imports/qml/Ryoku/Ui",
            "Lithic": d.root / "imports/qml/Lithic",
            "Lithic.fonts": d.root / "imports/go/fonts",
        }.items()
    }
    harnesses = [Path(__file__).resolve(), Path(sys.modules[Desktop.__module__].__file__)]
    evidence["harnessSha256"] = {str(path): hashlib.sha256(path.read_bytes()).hexdigest() for path in harnesses}
    out = item / "screenshots"
    if args.capture:
        out.mkdir(exist_ok=True)
    palette = json.loads(args.palette.read_text())["colors"]
    with d:
        env = d.home("launcher" if args.launcher_only else "bar")
        for key in ("LITHIC_DESIGN", "LITHIC_MODE", "LITHIC_PALETTE_JSON"):
            env.pop(key, None)
        env["QML_DISABLE_DISK_CACHE"] = "1"
        env["QML_XHR_ALLOW_FILE_READ"] = "1"
        env["BAR_NATIVE_ITEM"] = str(item)
        env["BAR_NATIVE_WALLPAPER"] = str(args.wallpaper.resolve())
        env["BAR_NATIVE_ONLY"] = "launcher" if args.launcher_only else "bar"
        case = Path(env["HOME"]).parent
        evidence["artifacts"] = str(case)
        config = Path(env["XDG_CONFIG_HOME"]) / "ryoku"
        config.mkdir(parents=True)
        cache = Path(env["XDG_CACHE_HOME"]) / "ryoku"
        cache.mkdir(parents=True)
        data = {"barStyle": item.name, "subshell": "", "dock": {"enabled": False, "design": "ii"}, "theme": {"design": "material", "colours": "wallpaper", "contrast": "standard", "tint": "off", "subshellDesign": args.subshell_design}}
        (config / "theme.json").write_text('{"followWallpaper":true}')
        def preferences(design="material", mode="dark", colours="wallpaper"):
            data["theme"].update(design=design, colours=colours)
            (config / "shell.json").write_text(json.dumps(data))
            (config / "matugen.json").write_text(json.dumps({"mode": mode}))
            (cache / "colors.json").write_text(json.dumps({key: value[mode]["color"] for key, value in palette.items()}))
        preferences()
        # Real private-compositor state, translated into the public Wm frame.
        outputs = json.loads(d.run(["niri", "msg", "-j", "outputs"]).stdout)
        workspaces = json.loads(d.run(["niri", "msg", "-j", "workspaces"]).stdout)
        rows = [{"id": str(ws["id"]), "name": ws.get("name") or str(ws["idx"]), "output": ws["output"], "focused": ws["is_focused"], "occupied": False, "windows": 0} for ws in workspaces]
        active = next(row for row in rows if row["focused"])
        frame = {"ready": True, "provider": "niri", "workspaceModel": "dynamic", "outputs": [{"name": name, "width": 1920, "height": 1080, "scale": 1, "activeWorkspace": active["name"]} for name in outputs], "focusedOutput": active["output"], "windows": [], "workspaces": rows}
        env["BAR_NATIVE_WM"] = json.dumps(frame)
        (case / "wm.json").write_text(json.dumps({"outputs": outputs, "workspaces": workspaces, "frame": frame}, indent=2))
        source = (item / "tests/native.qml").read_text().replace('import "../qml" as Design', 'import "file://' + str(item / "qml") + '" as Design')
        qml = case / "shell.qml"
        qml.write_text(source)
        log = case / "qs.log"
        process = d.shell_process([args.quickshell, "-p", str(qml), "--no-color"], log, env=env)
        print(item.name, "artifacts:", case, flush=True)
        def ipc(call, *values):
            return d.run([args.quickshell, "ipc", "--pid", str(process.pid), "call", "bar-native", call, *values], env=env).stdout.strip()
        def report():
            value = ipc("report")
            return json.loads(value)
        def children():
            records = {}
            for stat in Path("/proc").glob("[0-9]*/stat"):
                try:
                    raw = stat.read_text()
                    fields = raw[raw.rfind(")") + 2:].split()
                    records[int(stat.parent.name)] = {"pid": int(stat.parent.name), "ppid": int(fields[1]), "started": fields[19], "name": raw[raw.find("(") + 1:raw.rfind(")")]}
                except (OSError, ValueError, IndexError):
                    continue
            owners = {process.pid}
            found = {}
            while True:
                next_rows = {pid: row for pid, row in records.items() if row["ppid"] in owners and pid not in owners}
                if not next_rows:
                    return found
                found.update(next_rows)
                owners.update(next_rows)
        def capture(state, region):
            raw = case / (state + ".png")
            d.screenshot(raw, region)
            Image.open(raw).save(out / (state + ".webp"), "WEBP", lossless=True)
        try:
            d.wait(lambda: "BAR_NATIVE_READY" in log.read_text(), process, "Load failed: " + str(log), seconds=45)
            ready = report()
            evidence["initial"] = ready
            if args.launcher_only:
                if not ready["launcher"] or not ready["launcher"]["shown"] or ready["bar"]:
                    raise RuntimeError("Independent launcher did not load alone")
                if not any(layer["namespace"].endswith("-launcher") and layer["keyboard_interactivity"] == "Exclusive" for layer in d.layers()):
                    raise RuntimeError("Independent launcher did not acquire keyboard focus")
            else:
                if ready["launcher"]:
                    raise RuntimeError("Bar implicitly loaded its launcher")
                evidence["filePreferences"] = []
                for design in ("lithic", "material", "adwaita", "fluent"):
                    preferences(design)
                    d.wait(lambda: report()["theme"]["design"] == design, process, "File-driven style did not apply: " + design)
                    evidence["filePreferences"].append(report()["theme"])
                    d.screenshot(case / ("style-" + design + ".png"))
                preferences("adwaita", "light", "ryoku")
                d.wait(lambda: report()["theme"]["design"] == "adwaita" and not report()["theme"]["dark"] and report()["theme"]["colours"] == "ryoku", process, "Live light Ryoku colours did not apply")
                evidence["filePreferences"].append(report()["theme"])
                d.screenshot(case / "style-adwaita-light-ryoku.png")
                preferences("material")
                d.wait(lambda: report()["theme"]["design"] == "material", process, "Material did not restore")
                if args.capture:
                    ipc("state", spec["initial"])
                    time.sleep(1)
                    capture("desktop", None)
                    shutil.copyfile(out / "desktop.webp", item / "preview.webp")
            states = spec["states"]
            for state, region in states.items():
                if args.launcher_only != state.startswith("launcher"):
                    continue
                if state == "light":
                    preferences("fluent", "light")
                    d.wait(lambda: report()["theme"]["design"] == "fluent" and not report()["theme"]["dark"], process, "Live light style did not apply")
                ipc("state", state)
                if item.name == "qsbar" and state in ("settings", "layout"):
                    d.run([args.quickshell, "ipc", "--pid", str(process.pid), "call", "qsbar", "settings", "layout" if state == "layout" else "bars"], env=env)
                if state == "launcher-search":
                    typer = d.spawn(["wtype", "-s", "250", "-d", "50", "term"], env=env)
                    typer.wait(timeout=10)
                    d.wait(lambda: report()["launcher"]["query"] == "term", process, "Native launcher input was lost")
                time.sleep(1.5)
                current = report()
                layers = d.layers()
                evidence["states"][state] = {"region": region, "report": current, "layers": layers}
                if args.capture:
                    capture(state, region)
            if not args.launcher_only:
                preferences()
                helpers = children()
                evidence["helpersBeforeUnload"] = list(helpers.values())
                ipc("unloadBar")
                time.sleep(1.5)
                remaining = children()
                for pid, row in helpers.items():
                    try:
                        raw = Path("/proc", str(pid), "stat").read_text()
                        fields = raw[raw.rfind(")") + 2:].split()
                        if fields[19] == row["started"]:
                            remaining[pid] = row
                    except (OSError, IndexError):
                        pass
                evidence["helpersAfterUnload"] = list(remaining.values())
                if remaining:
                    raise RuntimeError("Unloading bar left helper processes: " + json.dumps(remaining))
                layers = d.layers()
                allowed = {"bar-native-wallpaper", "bar-native-sentinel"}
                if any(row["namespace"] not in allowed for row in layers):
                    raise RuntimeError("Unloading bar left surfaces: " + json.dumps(layers))
                after = report()
                if any(after["resources"].values()):
                    raise RuntimeError("Unloading bar retained resource claims: " + json.dumps(after))
                if "bar-native-sentinel" not in {row["namespace"] for row in layers}:
                    raise RuntimeError("Unloading bar removed the unrelated selection")
                evidence["unloadedBar"] = {"report": after, "layers": layers}
                ipc("reloadBar")
                time.sleep(1.5)
                if not report()["bar"]:
                    raise RuntimeError("Switching back did not recreate the bar")
            ipc("unloadAll")
            time.sleep(1)
            layers = d.layers()
            if any(row["namespace"] != "bar-native-wallpaper" for row in layers):
                raise RuntimeError("Final unload retained surfaces: " + json.dumps(layers))
            if any(report()["resources"].values()):
                raise RuntimeError("Final unload retained resource claims")
            evidence["unloadedAll"] = {"report": report(), "layers": layers}
            ipc("quit")
            process.wait(timeout=20)
        finally:
            d.stop(process)
        bad = [line for line in log.read_text().splitlines() if any(value in line for value in ("ReferenceError:", "TypeError:", "Binding loop detected", "Cannot assign to", "Unable to assign", "Failed to load configuration", "no signal of the target matches", "Cannot use same item"))]
        if bad:
            raise RuntimeError("Native QML errors:\n" + "\n".join(bad))
        platform_sources = (
            "ryoku/shell/quickshell/shell/services/Theme.qml",
            "ryoku/shell/quickshell/shell/barkit/StyleRect.qml",
            "ryoku/ui/Singletons/StylePalette.qml",
            "ryoku/ui/Singletons/Tokens.qml",
        )
        evidence["platformSha256"] = {name: hashlib.sha256((args.ryoku_root / name).read_bytes()).hexdigest() for name in platform_sources}
        evidence["sourceSha256"] = {str(path.relative_to(item)): hashlib.sha256(path.read_bytes()).hexdigest() for path in sorted((item / "qml").rglob("*")) if path.is_file()}
        evidence["passed"] = True
        (case / "result.json").write_text(json.dumps(evidence, indent=2) + "\n")
        if args.capture:
            target = item / "screenshots" / ("launcher-capture.json" if args.launcher_only else "capture.json")
            target.write_text(json.dumps(evidence, indent=2) + "\n")
        shutil.rmtree(Path(env["XDG_CACHE_HOME"]), ignore_errors=True)
        print(item.name, "PASS", flush=True)


if __name__ == "__main__":
    main()
