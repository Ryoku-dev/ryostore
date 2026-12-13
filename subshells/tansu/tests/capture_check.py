"""Photograph real Tansu windows and direct crops on a private native desktop."""
import argparse
from datetime import datetime, timezone
import hashlib
import json
import os
from pathlib import Path
import re
import time
from PIL import Image

from desktop import TansuDesktop

STATES = {"subshell": ["desktop", "quick-panel", "settings", "wallpapers", "applications"],
          "bar": ["desktop", "calendar", "resources"], "launcher": ["applications", "search", "no-matches"]}


def sources(item, core):
    paths = [*sorted((item / "qml").rglob("*.qml")), *sorted((item / "qml").rglob("*.js")),
             item / "bin/migrate-settings", Path(__file__), Path(__file__).with_name("capture.qml"),
             Path(__file__).with_name("desktop.py"), item.parents[1] / "tools/ryostore_tools/desktop.py",
             item.parent / "imi/tests/desktop.py"]
    paths += [core / name for name in ("ryoku/shell/quickshell/shell/services/Theme.qml",
              "ryoku/shell/quickshell/shell/barkit/StyleRect.qml", "ryoku/ui/Singletons/StylePalette.qml",
              "ryoku/ui/Singletons/Tokens.qml", "docs/lithic/library/qml/Lithic/Lithic.qml")]
    return {str(path.resolve()): hashlib.sha256(path.read_bytes()).hexdigest() for path in paths}


def encode(native, target):
    original = Image.open(native)
    original.save(target, lossless=True, exact=True)
    assert original.convert("RGBA").tobytes() == Image.open(target).convert("RGBA").tobytes(), target


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--ryoku-root", type=Path, required=True)
    parser.add_argument("--wallpaper", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--quickshell", default="qs")
    parser.add_argument("--design", choices=["lithic", "material", "adwaita", "fluent"], default="material")
    parser.add_argument("modes", nargs="*", choices=list(STATES))
    args = parser.parse_args()
    item = Path(__file__).resolve().parents[1]
    source_hashes = sources(item, args.ryoku_root.resolve())
    wallpaper = args.wallpaper.resolve()
    output = args.output.resolve()
    output.mkdir(parents=True, exist_ok=True)
    artifacts, captures = {}, []
    previous = json.loads((output / "capture.json").read_text()) if (output / "capture.json").is_file() else {}
    for mode in args.modes or STATES:
        with TansuDesktop(args.ryoku_root, item, geometry=(1920, 1080)) as desktop:
            print(mode, "artifacts", desktop.artifacts, flush=True)
            artifacts[mode] = str(desktop.artifacts)
            env = desktop.home(mode)
            for key in list(env):
                if key.startswith("LITHIC_"): env.pop(key)
            env["TANSU_CAPTURE_WALLPAPER"] = str(wallpaper)
            case = Path(env["HOME"]).parent.resolve()
            config = Path(env["XDG_CONFIG_HOME"]) / "ryoku"
            (config / "subshells/tansu").mkdir(parents=True)
            (config / "subshells/tansu/settings.json").write_text(json.dumps({"bar.scale": 0.9, "panel.peek": 100,
                "bar.compactWindow": True, "panel.hotEdge": False, "settings.page": "bar"}))
            theme = {"design": args.design, "colours": "wallpaper", "contrast": "standard", "tint": "off"}
            (config / "shell.json").write_text(json.dumps({"barStyle": "tansu" if mode != "launcher" else "orpheus",
                "subshell": "tansu" if mode == "subshell" else "", "theme": theme}))
            (config / "theme.json").write_text('{"followWallpaper":true}')
            (config / "matugen.json").write_text('{"mode":"dark"}')
            generated = desktop.run(["matugen", "--dry-run", "-q", "--source-color-index", "0", "-m", "dark", "-j", "hex", "image", str(wallpaper)], env=env)
            (case / "matugen.json").write_text(generated.stdout)
            raw = json.loads(generated.stdout)["colors"]
            palette = {re.sub(r"_([a-z])", lambda match: match[1].upper(), key): value["dark"]["color"] for key, value in raw.items()}
            cache = Path(env["XDG_CACHE_HOME"])
            (cache / "ryoku").mkdir(parents=True)
            (cache / "ryoku/colors.json").write_text(json.dumps(palette))
            (cache / "ryogami/wallpaper").mkdir(parents=True)
            wallpapers = [wallpaper, *list(wallpaper.parent.glob("*.jpg"))[:9]]
            (cache / "ryogami/wallpaper/index.json").write_text(json.dumps({str(i): {"path":str(path), "name":path.stem, "type":"static", "thumb":str(path), "thumb_sm":str(path)} for i, path in enumerate(dict.fromkeys(wallpapers))}))
            source = Path(__file__).with_name("capture.qml").read_text().replace('import "../qml/services" as Services', 'import "file://' + str(item / "qml/services") + '" as Services')
            entries = ["extras", "bar", "launcher"] if mode == "subshell" else [mode]
            paths = {"extras": "Scene.qml", "bar": "components/bar/tansu/Main.qml", "launcher": "components/launcher/tansu-phone/Main.qml"}
            source = source.replace("// CREATE_ENTRIES", "\n".join('create(' + json.dumps(str(item / "qml" / paths[name])) + ', ' + json.dumps(name) + ');' for name in entries))
            qml = case / "shell.qml"
            qml.write_text(source)
            log = case / "qs.log"
            process = desktop.shell_process([args.quickshell, "-p", str(qml), "--no-color"], log, env=env)
            group = output / mode
            group.mkdir(exist_ok=True)
            try:
                desktop.wait(lambda: "TANSU_CAPTURE_READY" in log.read_text(), process, "Capture did not load; see " + str(log), seconds=60)
                for state in STATES[mode]:
                    desktop.run([args.quickshell, "ipc", "--pid", str(process.pid), "call", "tansu-capture", "state", state], env=env)
                    time.sleep(3)
                    layers = desktop.layers()
                    (case / (state + "-layers.json")).write_text(json.dumps(layers, indent=2))
                    native = case / (state + ".png")
                    desktop.screenshot(native)
                    target = group / (state + ".webp")
                    encode(native, target)
                    captures.append({"file": str(target.relative_to(output)), "region": None, "native": str(native),
                                     "capturedAt": datetime.now(timezone.utc).isoformat(),
                                     "sha256": hashlib.sha256(target.read_bytes()).hexdigest()})
                    region = "600,0 720x1080" if mode == "launcher" else {
                        ("bar", "desktop"): "0,0 1920x110", ("bar", "calendar"): "960,45 360x490",
                        ("bar", "resources"): "1560,45 360x430", ("subshell", "quick-panel"): "900,70 690x990",
                        ("subshell", "settings"): "350,210 1240x700", ("subshell", "wallpapers"): "350,210 1240x700"
                    }.get((mode, state))
                    if region:
                        crop = case / (state + "-detail.png")
                        desktop.screenshot(crop, region)
                        detail = group / (state + "-detail.webp")
                        encode(crop, detail)
                        captures.append({"file": str(detail.relative_to(output)), "region": region, "native": str(crop),
                                         "capturedAt": datetime.now(timezone.utc).isoformat(),
                                         "sha256": hashlib.sha256(detail.read_bytes()).hexdigest()})
                    print(mode, state, flush=True)
            finally:
                desktop.stop(process)
            errors = [line for line in log.read_text().splitlines() if any(word in line for word in
                      ("ReferenceError:", "TypeError:", "Binding loop detected", "Cannot assign to", "Error: Missing"))]
            if errors: raise RuntimeError(str(log) + "\n" + "\n".join(errors))
    done_modes = set(args.modes or STATES)
    for entry in previous.get("images", []):
        if entry["file"].split("/")[0] not in done_modes:
            entry.setdefault("capturedAt", previous.get("capturedAt"))
            captures.append(entry)
    artifacts = {**previous.get("artifacts", {}), **artifacts}
    if sources(item, args.ryoku_root.resolve()) != source_hashes:
        raise RuntimeError("Capture sources changed during the run; retain originals and capture again")
    (output / "capture.json").write_text(json.dumps({"capturedAt": datetime.now(timezone.utc).isoformat(),
        "capture": "Native Quickshell on isolated Hyprland output inside private niri; grim full output or direct region, lossless WebP encoding; no pixel editing",
        "wallpaper": str(wallpaper), "wallpaperSha256": hashlib.sha256(wallpaper.read_bytes()).hexdigest(),
        "theme": theme, "palette": "matugen --dry-run --source-color-index 0 -m dark -j hex image WALLPAPER",
        "resolution": [1920, 1080], "windowManagerData": "fixture; no live desktop settings were changed",
        "sourceSha256": source_hashes,
        "sourceModules": "Shared Desktop stages checkout Ryoku/Ui, Lithic and its go/fonts before installed imports",
        "artifacts": artifacts, "images": captures, "quickshell": args.quickshell}, indent=2) + "\n")


if __name__ == "__main__": main()
