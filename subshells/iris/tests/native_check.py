"""Native independent/composed load, routing, switch, unload and screenshot evidence."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import time
import tomllib
from private_desktop import PrivateDesktop, CaptureDesktop

ITEM = Path(__file__).resolve().parents[1]
MODES = {'styles':['bar','launcher'],'bar': ['bar'], 'bar-settings': ['bar'], 'launcher': ['launcher'], 'extras': ['full'], 'full': ['full', 'bar', 'dock', 'launcher'], 'switch': ['full', 'bar', 'dock', 'launcher'], 'dock': ['dock'], 'widgets': [], 'routing': ['bar', 'platform'], 'mixed': ['full', 'bar', 'dock', 'platform']}
CAPTURE_STATES = {'bar-settings':['settings','settings-bar'],'full': ['desktop', 'launcher', 'settings', 'widgets'], 'bar': ['desktop', 'today', 'island'], 'launcher': ['launcher','search','calculator'], 'extras': ['notification', 'cheatsheet'], 'dock': ['desktop', 'dock-menu', 'dock-compact'], 'widgets':['widgets','widget-tools','widget-type']}

def case_processes(home):
    result = {}
    owner = ("HOME="+home).encode()
    for entry in Path("/proc").iterdir():
        if not entry.name.isdigit(): continue
        try:
            if owner in (entry/"environ").read_bytes().split(b"\0"):
                result[entry.name] = (entry/"cmdline").read_bytes().replace(b"\0", b" ").decode(errors="replace")
        except OSError:
            pass
    return result

def part_entry(product, kind, name="Main.qml"):
    # Each part lives at qml/components/<kind>/<rowId>/, and the products here differ in row ids.
    meta = tomllib.loads((product/"item.toml").read_text())
    row = meta["id"] if kind == "bar" else meta["provides"][kind][0]["id"]
    return product/"qml/components"/kind/row/name

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--ryoku-root", type=Path, required=True)
    parser.add_argument("--item-root", type=Path, default=ITEM)
    parser.add_argument("--quickshell", default="qs")
    parser.add_argument("--subshell-design", choices=("system", "original"), default="system")
    parser.add_argument("--capture", action="store_true")
    parser.add_argument("--wallpaper", type=Path)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("modes", nargs="*", choices=list(MODES))
    args = parser.parse_args()
    output = args.output.resolve(); output.mkdir(parents=True, exist_ok=True)
    item = args.item_root.resolve(); core = args.ryoku_root.resolve()
    item_id = tomllib.loads((item/"item.toml").read_text())["id"]
    other = ITEM.parents[0] / ("nomarchy" if item_id == "iris" else "iris")
    evidence = {}
    for mode in args.modes or list(MODES):
        desktop_class = CaptureDesktop if args.capture else PrivateDesktop
        with desktop_class(core, item, geometry=(1920,1080) if args.capture else (1280,800)) as desktop:
            print(mode, "artifacts", desktop.artifacts, flush=True)
            env = desktop.home(mode)
            env["QML_IMPORT_PATH"] = str(other / "qml") + ":" + env["QML_IMPORT_PATH"]
            env["QML2_IMPORT_PATH"] = env["QML_IMPORT_PATH"]
            env["CATALOGUE_ITEM_ROOT"] = str(item)
            env["CATALOGUE_WIDGET_ROSTER"] = (item/"qml/components/desktopWidgets/inir/roster.json").read_text()
            env["CATALOGUE_WALLPAPER"] = str(args.wallpaper.resolve()) if args.wallpaper else ""
            env["PATH"] = str(item / "bin") + ":" + env["PATH"]
            env["XDG_BIN_HOME"] = str(Path(env["HOME"])/".local/bin")
            env["OMARCHY_PATH"] = str(Path(env["XDG_DATA_HOME"]) / "ryoku/nomarchy")
            screen = desktop.output_name if args.capture else "winit"
            env["CATALOGUE_WM_SNAPSHOT"] = json.dumps({"ready":True,"provider":"hyprland" if args.capture else "niri","caps":{"focusGrab":True},"focusedOutput":screen,
                "outputs":[{"name":screen,"width":1920 if args.capture else 1280,"height":1080 if args.capture else 800,"scale":1,"activeWorkspace":"1"}],
                "windows":[],"workspaces":[{"id":"1","index":1,"name":"1","output":screen,"active":True,"windows":0}]})
            config = Path(env["XDG_CONFIG_HOME"]) / "ryoku"; config.mkdir(parents=True)
            legacy_state = Path(env["XDG_STATE_HOME"])/"quickshell/ryoku/inir"
            legacy_state.mkdir(parents=True)
            (legacy_state/"catalogue-migration.txt").write_text("native legacy state")
            state = {"barStyle":item_id if "bar" in MODES[mode] else "orpheus", "subshell":item_id if "full" in MODES[mode] else "", "theme":{"design":"lithic","colours":"ryoku","dark":True,"subshellDesign":args.subshell_design},
                "dock":{"enabled":True,"autohide":False,"design":"shima","pinned":["firefox","kitty","org.kde.dolphin"]},"inir":{"iris":{"appearance":{"frontend":"ryoku"},"dock":{"autoHide":False,"pinnedApps":["firefox","kitty","org.kde.dolphin"]}}}}
            (config / "shell.json").write_text(json.dumps(state))
            launcher_item = other if mode == "mixed" else item
            variant = tomllib.loads((launcher_item/"item.toml").read_text())["provides"]["launcher"][0]["id"]
            (config / "launcher.json").write_text(json.dumps({"variant":variant}))
            store = Path(env["XDG_STATE_HOME"]) / "ryoku/store"; store.mkdir(parents=True)
            records=[]
            for product in [item,other]:
                product_id = tomllib.loads((product/"item.toml").read_text())["id"]
                records.append({"id":product_id,"category":"subshells","source":"store","prepared":True,"inUse":True,
                    "entry":str(part_entry(product,"bar")),"subshellEntry":str(product/"qml/Scene.qml"),
                    "provides":{"launcher":[{"id":"spotlight" if product_id=="iris" else "nomarchy","entry":str(part_entry(product,"launcher")),"preview":str(part_entry(product,"launcher","Preview.qml"))} ]}})
            (store/"shells.json").write_text(json.dumps({"schema":1,"active":state["barStyle"],"subshell":state["subshell"],"items":records}))
            case = Path(env["HOME"]).parent
            source = Path(__file__).with_name("native.qml").read_text()
            creates = "\n".join('create("'+(str(core/"ryoku/shell/quickshell/shell/modules/launcher/Launcher.qml") if name=="platform" else str(item/"qml/Scene.qml" if name=="full" else part_entry(item,name)))+'", "'+name+'");' for name in MODES[mode])
            if mode == "widgets": creates += '\nshowWidgets(["clock"]);'
            if mode == "styles": creates += '\nshowWidgets(["clock","worldClock"]);'
            qml = case / "shell.qml"; qml.write_text(source.replace("// CREATE_ENTRIES", creates))
            source_hashes = {}
            for folder in ["qml", "bin"]:
                for path in sorted((item / folder).rglob("*")):
                    if path.is_file(): source_hashes[str(path.relative_to(item))] = hashlib.sha256(path.read_bytes()).hexdigest()
            platform_hashes = {}
            for relative in ["ryoku/shell/quickshell/shell/services/Theme.qml", "ryoku/ui/Singletons/StylePalette.qml", "ryoku/ui/Singletons/Tokens.qml", "ryoku/shell/quickshell/shell/barkit/StyleRect.qml", "docs/lithic/library/qml/Lithic/CutRect.qml", "docs/lithic/library/qml/Lithic/Lithic.qml"]:
                platform_hashes[relative] = hashlib.sha256((core / relative).read_bytes()).hexdigest()
            harness_hashes = {str(path.relative_to(ITEM.parents[1])): hashlib.sha256(path.read_bytes()).hexdigest()
                for path in [ITEM.parents[1]/"tools/ryostore_tools/desktop.py", ITEM.parent/"imi/tests/desktop.py",
                    Path(__file__).with_name("private_desktop.py"), Path(__file__), Path(__file__).with_name("native.qml")]}
            log = case / "qs.log"
            qs = desktop.shell_process([args.quickshell,"-p",str(qml),"--no-color"],log,env=env)
            def call(method, *values):
                result = desktop.run([args.quickshell,"ipc","--pid",str(qs.pid),"call","catalogue-test",method,*values],env=env)
                return result.stdout.strip()
            def snapshot(name):
                layers = desktop.layers()
                (output / (mode+"-"+name+"-layers.json")).write_text(json.dumps(layers,indent=2))
                return layers
            def settings_paint(name):
                # Check the first submitted settled buffer. Pixel retries would hide regressions.
                path = output / ("settings-"+name+".ppm")
                desktop.run(["grim", "-t", "ppm", "-o", desktop.output_name if args.capture else "winit", str(path)], env=env)
                raw = path.read_bytes()
                header = re.match(rb"P6\s+(\d+)\s+(\d+)\s+255\s", raw)
                assert header, "Unexpected native PPM format"
                width, height = map(int, header.groups()); pixels = memoryview(raw)[header.end():]
                assert len(pixels) == width*height*3, (width,height,len(pixels))
                left, top = (width-1180)//2, (height-min(height-66,820))//2
                ink = bytes.fromhex(json.loads(call("inspect"))["style"]["itemInk"].removeprefix("#"))
                regions = {"title":(374,24,180,38), "navigation":(46,170,140,24),
                    "date":(368,420,150,30), "apps":(368,466,150,30),
                    "window":(368,512,180,30), "power":(368,558,150,30)}
                counts = {}
                for key,(x,y,w,h) in regions.items():
                    count = 0
                    for row in range(top+y,top+y+h):
                        for col in range(left+x,left+x+w):
                            at = (row*width+col)*3
                            count += max(abs(pixels[at+i]-ink[i]) for i in range(3)) < 55
                    counts[key] = count
                frame = {"sha256":hashlib.sha256(raw).hexdigest(), "dimensions":[width,height], "ink":ink.hex(), "inkPixels":counts}
                if not all(count > 30 for count in counts.values()):
                    desktop.screenshot(output/("settings-"+name+"-failed.png"))
                    raise AssertionError((name,"Settings glyphs did not paint",frame))
                path.unlink()
                return {"attempts":1,"frames":[frame]}
            try:
                desktop.wait(lambda:"CATALOGUE_READY" in log.read_text(),qs,"Native entries failed: "+str(log),seconds=60)
                initial = json.loads(call("inspect")); print(mode, initial, flush=True)
                assert initial["bar"] == ("bar" in MODES[mode])
                assert initial["full"] == ("full" in MODES[mode])
                assert initial["ready"], initial
                private_state=Path(env["XDG_STATE_HOME"])/"ryoku/subshells/iris"
                assert initial["privatePaths"]["config"] == str(config/"subshells/iris"),initial["privatePaths"]
                assert initial["privatePaths"]["state"] == str(private_state),initial["privatePaths"]
                assert (private_state/"catalogue-migration.txt").read_text() == "native legacy state"
                assert initial["style"]["cut"] > 0 and initial["style"]["controlCut"] > 0, initial
                before = snapshot("loaded")
                namespaces = [row["namespace"] for row in before]
                assert namespaces.count('quickshell:iris-chassis') == int("bar" in MODES[mode]), before
                assert namespaces.count("omarchy-menu") == int(("launcher" in MODES[mode] and item_id == "nomarchy") or ("platform" in MODES[mode] and variant == "nomarchy")), before
                if "launcher" in MODES[mode] or "platform" in MODES[mode]:
                    call("open", "launcher"); time.sleep(2)
                    assert json.loads(call("inspect"))["launcher"]["open"], "Launcher did not open"
                    desktop.run(["wtype", "fire"],env=env); time.sleep(1)
                    if "platform" not in MODES[mode]:
                        assert "fire" in json.loads(call("inspect"))["launcher"]["query"], "Native input did not reach search"
                    else:
                        namespace="launcher" if variant=="spotlight" else "omarchy-menu"
                        assert any(row["namespace"]==namespace and row["keyboard_interactivity"]=="Exclusive" for row in snapshot("launcher-open")), "Selected launcher did not take native focus"
                    call("open", "hide-launcher"); time.sleep(1)
                    if "bar" in MODES[mode]:
                        desktop.run([args.quickshell,"ipc","--pid",str(qs.pid),"call",*( ["iris","spotlight",""] if item_id=="iris" else ["nomarchy","summon","omarchy.menu","{}"] )],env=env)
                    else: call("open", "route")
                    time.sleep(1)
                    assert json.loads(call("inspect"))["requests"] == 1
                    assert json.loads(call("inspect"))["launcher"]["open"]
                    call("open", "hide-launcher"); time.sleep(1)
                if mode in ["routing","mixed"]:
                    routed=json.loads(call("inspect"))
                    assert routed["platform"]["id"] == variant and routed["platform"]["ready"], routed
                    assert str(part_entry(launcher_item,"launcher")) in routed["platform"]["source"], routed
                if mode == "bar-settings":
                    paints = {}
                    for design in ["lithic","material","adwaita","fluent"]:
                        state["theme"]["design"] = design
                        (config/"shell.json").write_text(json.dumps(state))
                        desktop.wait(lambda: json.loads(call("inspect"))["style"]["design"] == design,
                            qs,"Settings did not receive live style")
                        for attempt in ["first","reopened"]:
                            call("open", "desktop"); time.sleep(1)
                            call("open", "settings")
                            desktop.wait(lambda: call("watchSettings") == "ready", qs, "Settings overlay did not load")
                            presented = desktop.wait(lambda: (lambda value: value if value["settled"] and value["presentedFrames"] > 0 else False)(json.loads(call("inspect"))["settings"]),
                                qs, "Settings did not present a settled frame")
                            paints[design+"-"+attempt] = settings_paint(design+"-"+attempt)
                            paints[design+"-"+attempt]["presentation"] = presented
                    (output/"settings-native-paint.json").write_text(json.dumps(paints,indent=2)+"\n")
                    state["theme"]["design"] = "lithic"
                    (config/"shell.json").write_text(json.dumps(state))
                    desktop.wait(lambda: json.loads(call("inspect"))["style"]["design"] == "lithic",
                        qs,"Settings did not restore the capture style")
                if mode == "switch":
                    call("open","launcher"); time.sleep(1)
                    call("remove", "bar"); time.sleep(2)
                    switched = json.loads(call("inspect"))
                    assert not switched["bar"] and switched["full"] and switched["launcher"]["open"], switched
                    state["barStyle"]=other.name
                    (config/"shell.json").write_text(json.dumps(state))
                    call("create",str(part_entry(other,"bar")),"replacement");time.sleep(3)
                    assert not any(row["namespace"] == 'quickshell:iris-chassis' for row in snapshot("switch"))
                if mode == "widgets" and not args.capture:
                    for row in json.loads(env["CATALOGUE_WIDGET_ROSTER"]):
                        call("open","widget:"+row["id"]);time.sleep(.4)
                        assert json.loads(call("inspect"))["widgets"] == [row["id"]]
                        if row["id"] == "worldClock":
                            desktop.wait(lambda: len(set(json.loads(call("inspect"))["worldClock"]["offsets"])) > 1, qs, "Hosted World Clock did not obtain timezone offsets")
                if mode == "dock":
                    call("open","dock-windows"); time.sleep(1)
                if mode == "styles":
                    assert call("legacyPalette") == "#123456", "Legacy data swatches did not load"
                    style_states=[]
                    for design in ["lithic","material","adwaita","fluent"]:
                        for scheme in ["dark","light"]:
                            state["theme"].update(design=design,colours="ryoku",contrast="high",tint="low")
                            (config/"matugen.json").write_text(json.dumps({"mode":scheme}))
                            (config/"shell.json").write_text(json.dumps(state))
                            def applied():
                                current=json.loads(call("inspect"))["style"]
                                return current if current["design"]==design and current["dark"]==(scheme=="dark") else False
                            current=desktop.wait(applied,qs,"File-driven style change did not reach the item")
                            assert current["ink"]==current["itemInk"] and current["paper"]==current["itemPaper"],current
                            assert current["legacyAccent"]==current["accent"] and current["legacyDark"]==current["dark"],current
                            widget_style=json.loads(call("inspect"))["widgetStyle"]
                            assert widget_style and all(row["accent"]==current["accent"] for row in widget_style),widget_style
                            current["widgets"]=widget_style
                            style_states.append(current)
                    (output/"styles-live.json").write_text(json.dumps(style_states,indent=2))
                if args.capture:
                    group=output/mode;group.mkdir(exist_ok=True)
                    for name in CAPTURE_STATES.get(mode,["desktop"]):
                        if name == "search":
                            call("open","launcher");time.sleep(1);desktop.run(["wtype","fire"],env=env)
                        elif name == "notification":
                            desktop.run(["notify-send","--expire-time=15000","--icon=dialog-information", "Shima" if item_id=="iris" else "Nomarchy", "Independent notification service on the native desktop."],env=env)
                        elif name == "island":
                            desktop.run([args.quickshell,"ipc","--pid",str(qs.pid),"call","iris","page","tools"],env=env)
                        else: call("open",name)
                        time.sleep(2)
                        if name == "widgets":
                            desktop.wait(lambda: len(set(json.loads(call("inspect"))["worldClock"]["offsets"])) > 1, qs, "Hosted World Clock did not obtain timezone offsets")
                        desktop.screenshot(group/(name+".png"))
                        region = None
                        if mode == "bar": region = "0,0 1920x140" if name=="desktop" else ("1200,180 720x720" if name=="today" else "500,0 1420x900")
                        elif mode == "launcher": region = "600,180 720x620"
                        elif mode == "dock": region = "600,650 720x430"
                        if region: desktop.screenshot(group/(name+"-crop.png"),region)
                        snapshot(name)

                call("clear"); time.sleep(2)
                final = json.loads(call("inspect"))
                after = snapshot("unloaded")
                assert not [row for row in after if row["namespace"] != "catalogue-background"], after
                assert not final["bar"] and not final["full"], final
                assert final["worldClock"]["users"] == 0, final
                unload_helpers = {pid:command for pid,command in case_processes(env["HOME"]).items() if int(pid) != qs.pid}
                assert not [command for command in unload_helpers.values() if str(item/"bin") in command], unload_helpers
                helpers = case_processes(env["HOME"])
                call("quit"); qs.wait(timeout=10)
                deadline = time.monotonic()+5
                while case_processes(env["HOME"]) and time.monotonic()<deadline: time.sleep(.1)
                assert not case_processes(env["HOME"]), case_processes(env["HOME"])
                evidence[mode] = {"sourceSha256":source_hashes,"platformSha256":platform_hashes,"harnessSha256":harness_hashes,"artifacts":str(desktop.artifacts),"initial":initial,"final":final,"loadedLayers":before,"unloadedLayers":after,"helpersAfterUnload":unload_helpers,"helpersBeforeQuit":helpers,"helperProcessesExited":True}
            finally:
                desktop.stop(qs)
                text = log.read_text()
                (output / (mode+"-qs.log")).write_text(text)
            errors = [line for line in text.splitlines() if any(word in line for word in ("ReferenceError:","TypeError:","Binding loop detected","Cannot assign to","Cannot use same item","failed to load:"))]
            if errors: raise RuntimeError("\n".join(errors))
            # Keep the native logs; discard only the private caches created by this case.
            import shutil
            for cache in desktop.artifacts.glob("*/home/.cache"): shutil.rmtree(cache,ignore_errors=True)
            (output / (mode+"-provenance.json")).write_text(json.dumps(evidence[mode],indent=2)+"\n")
            print(mode,"PASS",flush=True)
        (output / "result.json").write_text(json.dumps({"passed":list(evidence),"cases":evidence,"native":True,"wmState":"isolated snapshot, not full daemon/hardware certification","capture":args.capture,"wallpaper":str(args.wallpaper) if args.wallpaper else None},indent=2)+"\n")

if __name__ == "__main__": main()
