"""Check Imi's entries and their unload on a private native desktop."""
import argparse
import json
from pathlib import Path
import sys
import tempfile

sys.path.insert(0, str(Path(__file__).resolve().parents[3] / "tools"))
from desktop import ImiDesktop as Desktop

MODES = {"bar":["bar"], "bar-routing":["bar"], "bar-settings":["bar"], "notification-icons":["bar"], "extras":["full"], "extras-panels":["full"], "full":["full","bar","dock"],
    "switch-bar":["full","bar","dock"], "dock":["dock"], "dock-menu":["dock"], "multi-dock":["dock","dock2"], "dock-settings":["dock"], "dock-clock":["dock"], "platform-dock":["dock"], "timer-alert":["full"], "timer-draft":["full"], "core-settings":[]}

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--ryoku-root",type=Path,required=True)
    parser.add_argument("--item-root",type=Path,default=Path(__file__).resolve().parents[1])
    parser.add_argument("--quickshell",default="qs")
    parser.add_argument("modes",nargs="*",choices=list(MODES))
    args=parser.parse_args()
    item=args.item_root.resolve()
    result=Path(tempfile.mkdtemp(prefix="imi-runtime-"))
    print("Artifacts:",result,flush=True)
    cases={}
    for mode in args.modes or list(MODES):
        with Desktop(args.ryoku_root,item) as desktop:
            if mode == "multi-dock":
                desktop.run(["hyprctl","output","create","headless","imi-secondary"])
                desktop.wait(lambda: "imi-secondary" in desktop.run(["hyprctl","-j","monitors"]).stdout, desktop.inner, "Second native output did not appear")
            env=desktop.home(mode)
            case=Path(env["HOME"]).parent
            cases[mode]=str(case)
            config=Path(env["XDG_CONFIG_HOME"])/"ryoku"
            (config/"subshells/imi").mkdir(parents=True)
            (config/"subshells/imi/config.json").write_text('{}')
            (config/"subshells/imi/states.json").write_text('{}')
            platform_state=Path(env["XDG_STATE_HOME"])/"quickshell"
            platform_state.mkdir(parents=True,exist_ok=True)
            (platform_state/"states.json").write_text('{}')
            (config/"shell.json").write_text(json.dumps({"barStyle":"imi" if "bar" in MODES[mode] else "orpheus", "subshell":"imi" if "full" in MODES[mode] else "", "dock":{"enabled":True,"design":"ii","autohide":False,"pinned":["firefox","kitty"],"ii":{"showOverviewButton":True,"showPinButton":True}}}))
            env["IMI_TEST_MODE"]=mode
            env["IMI_ITEM_ROOT"]=str(item)
            env["IMI_CORE_ROOT"]=str(args.ryoku_root.resolve())
            qml=case/"shell.qml"
            creates="\n".join('create("'+str(item/"qml"/("Scene.qml" if name=="full" else "components/dock/ii/Main.qml" if name.startswith("dock") else "components/bar/imi/Main.qml"))+'", "'+name+'");' for name in MODES[mode])
            source=Path(__file__).with_name("runtime.qml").read_text().replace('// CREATE_ENTRIES',creates).replace('import "../qml/shared" as Lifecycle','import "file://'+str(item/'qml/shared')+'" as Lifecycle').replace('import "../qml" as Imi','import "file://'+str(item/'qml')+'" as Imi').replace('import "../qml/dock" as Design','import "file://'+str(item/'qml/dock')+'" as Design').replace('import "../qml/shared/services" as Services','import "file://'+str(item/'qml/shared/services')+'" as Services')
            if mode == "core-settings":
                source=Path(__file__).with_name("platform-settings.qml").read_text()
                state=json.loads((config/"shell.json").read_text())
                state["dock"]["design"]="ryoku"
                (config/"shell.json").write_text(json.dumps(state))
            qml.write_text(source)
            log=case/"qs.log"
            qs=desktop.shell_process([args.quickshell,"-p",str(qml),"--no-color"],log,env=env)
            try:
                desktop.wait(lambda:"IMI_READY" in log.read_text() or "IMI_FAIL" in log.read_text(),qs,"Imi did not become ready; see "+str(log),seconds=120)
                if "IMI_FAIL" in log.read_text():raise RuntimeError(log.read_text()[-6500:])
                if mode == "dock-clock":
                    import json as clock_json
                    desktop.wait(lambda:any("Clock" in window["title"] for window in clock_json.loads(desktop.run(["hyprctl","-j","clients"],env=env).stdout)),qs,"The standalone dock's Clock window did not open")
                layers=desktop.layers()
                (case/"layers.json").write_text(json.dumps(layers,indent=2))
                if mode in ("bar","full","switch-bar"):
                    assert sum(layer["namespace"] in ("quickshell:bar", "quickshell:verticalBar") for layer in layers)==1, layers
                if mode=="bar":
                    assert not any("sidebar" in layer["namespace"].lower() for layer in layers), layers
                if mode=="multi-dock":
                    assert sum(layer["namespace"]=="quickshell:dock" for layer in layers)==2,layers
                desktop.screenshot(case/"screenshot.png")
                desktop.run([args.quickshell,"ipc","--pid",str(qs.pid),"call","imi-test","proceed"],env=env)
                desktop.wait(lambda:"IMI_DONE" in log.read_text() or "IMI_FAIL" in log.read_text(),qs,"Unload did not finish; see "+str(log),seconds=60)
                qs.wait(timeout=15)
            finally:desktop.stop(qs)
            output=log.read_text()
            errors=[line for line in output.splitlines() if any(word in line for word in ("IMI_FAIL","ReferenceError:","TypeError:","Binding loop detected","Cannot assign to","Cannot use same item"))]
            if qs.returncode or "IMI_DONE" not in output or errors:raise RuntimeError(str(log)+"\n"+"\n".join(errors)[-6000:])
            print(mode,"PASS",flush=True)
    (result/"result.json").write_text(json.dumps({"passed":args.modes or list(MODES),"cases":cases,"itemRoot":str(item),"windowManagerSnapshot":"fixture", "nativeCompositor":"Hyprland 0.57.2","quickshell":args.quickshell},indent=2)+"\n")

if __name__=="__main__":main()
