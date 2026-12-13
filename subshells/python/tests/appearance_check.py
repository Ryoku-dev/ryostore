"""Verify native item surfaces follow 96 file-driven desktop appearances."""
import argparse
import itertools
import json
import os
from pathlib import Path
import sys
import time

sys.path.insert(0, str(Path(__file__).resolve().parents[3] / "tools"))
from ryostore_tools.desktop import Desktop


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--ryoku-root", type=Path, required=True)
    parser.add_argument("--item-root", type=Path, default=Path(__file__).resolve().parents[1])
    parser.add_argument("--quickshell", default="qs")
    parser.add_argument("--design-source", choices=("system", "original", "both"), default="both")
    args = parser.parse_args()
    item = args.item_root.resolve()
    with Desktop(args.ryoku_root, item) as desktop:
        print("Artifacts:", desktop.root, flush=True)
        env = {k:v for k,v in desktop.home("appearance").items() if not k.startswith("LITHIC_")}
        env["ITEM_ROOT"] = str(item)
        case = Path(env["HOME"]).parent
        config = Path(env["XDG_CONFIG_HOME"]) / "ryoku"
        cache = Path(env["XDG_CACHE_HOME"]) / "ryoku"
        config.mkdir(parents=True)
        cache.mkdir(parents=True)
        state = {"subshell":"python","barStyle":"python","dock":{"enabled":True,"design":"python","autohide":False,"pinned":["firefox","kitty"]},"python":{"theme":{"matugen":False,"colors":{"base":"#123456","text":"#654321"},"borderRadius":0,"dockLauncherColorMode":"custom","dockLauncherCustomColor":"#ff00ff"}}}
        for folder in ("macbar","macdock"):
            legacy = Path(env["XDG_CONFIG_HOME"]) / folder
            legacy.mkdir()
            (legacy / "settings.json").write_text(json.dumps({"darkMode":False,"appearanceMode":"light","accent":"#ff00ff"}))
        private = config / "subshells/imi"
        private.mkdir(parents=True)
        (private / "config.json").write_text(json.dumps({"appearance":{"roundingValue":28}}))
        (config / "shell.json").write_text(json.dumps(state))
        qml = case / "shell.qml"
        source = Path(__file__).with_name("appearance.qml").read_text()
        for path in ("qml/shared/services", "qml/shared/common", "qml/shared", "qml/dock", "qml"):
            source = source.replace('import "../' + path + '"', 'import "file://' + str(item / path) + '"')
        qml.write_text(source)
        log = case / "qs.log"
        qs = desktop.shell_process([args.quickshell,"-p",str(qml),"--no-color"],log,env=env)
        results = []
        def ipc(method):
            result = desktop.run([args.quickshell,"ipc","--pid",str(qs.pid),"call","appearance-test",method],env=env,check=False)
            if result.returncode: raise RuntimeError(result.stdout + result.stderr)
            return json.loads(result.stdout) if method in ("state","services") else None
        try:
            desktop.wait(lambda:"APPEARANCE_READY" in log.read_text(),qs,"Entries did not load; see " + str(log),seconds=120)
            assert ipc("services"), "Item started private telemetry/spectrum instead of claiming shared demand"
            sources = ("system", "original") if args.design_source == "both" else (args.design_source,)
            for source,design,colours,contrast,tint,mode in itertools.product(sources,("lithic","material","adwaita","fluent"),("ryoku","wallpaper"),("standard","high"),("off","low","medium"),("dark","light")):
                look = dict(design=design,colours=colours,contrast=contrast,tint=tint,subshellDesign=source)
                (config / "matugen.json").write_text(json.dumps({"mode":mode}))
                (cache / "colors.json").write_text(json.dumps({"surface":"#f5f0ff" if mode=="light" else "#10131d","onSurface":"#201c30" if mode=="light" else "#ecebff","primary":"#7050a0","onPrimary":"#ffffff"}))
                state["theme"] = look
                temporary = config / "shell.next"
                temporary.write_text(json.dumps(state))
                temporary.replace(config / "shell.json")
                current = {}
                def matches():
                    nonlocal current
                    current = ipc("state")
                    return all(current.get(k)==v for k,v in look.items()) and current.get("dark")== (mode=="dark") and current.get("roles") and current.get("shapes",0)>0
                try:
                    desktop.wait(matches,qs,"Appearance did not follow " + str(look),seconds=10)
                except RuntimeError as error:
                    (case / "failed.json").write_text(json.dumps(current,indent=2))
                    raise RuntimeError(str(error) + " " + str(current) + "; see " + str(log)) from error
                results.append(current)
            ipc("unload")
            desktop.wait(lambda:ipc("state").get("clean"),qs,"Runtime models/demand survived unload")
            desktop.wait(lambda:not desktop.layers(),qs,"Layers survived unload")
            (case / "result.json").write_text(json.dumps({"passed":len(results),"states":results,"cleanUnload":True},indent=2)+"\n")
        finally:
            desktop.stop(qs)
        errors = [line for line in log.read_text().splitlines() if any(s in line for s in ("ReferenceError:","TypeError:","Binding loop detected","Cannot assign to","Error: Could not create"))]
        if errors: raise RuntimeError("\n".join(errors))
        print(f"{len(results)} live file-driven appearances and native unload PASS",flush=True)

if __name__ == "__main__":
    main()
