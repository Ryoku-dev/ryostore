"""Capture Imi's real native surfaces in a private desktop."""
import argparse
import json
from pathlib import Path
import sys
import time

sys.path.insert(0, str(Path(__file__).resolve().parents[3] / "tools"))
from desktop import ImiDesktop

STATES = {"subshell":["desktop","dashboard","session","settings"],
    "bar":["vertical","horizontal","notification"], "dock":["desktop","app-menu","islands"]}


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--ryoku-root",type=Path,required=True)
    parser.add_argument("--item-root",type=Path,default=Path(__file__).resolve().parents[1])
    parser.add_argument("--wallpaper",type=Path,required=True)
    parser.add_argument("--output",type=Path,required=True)
    parser.add_argument("--quickshell",default="qs")
    parser.add_argument("modes",nargs="*",choices=list(STATES))
    args=parser.parse_args()
    item=args.item_root.resolve()
    output=args.output.resolve();output.mkdir(parents=True,exist_ok=True)
    artifacts=json.loads((output/"capture.json").read_text()).get("artifacts",{}) if (output/"capture.json").is_file() else {}
    for mode in args.modes or list(STATES):
        with ImiDesktop(args.ryoku_root,item,geometry=(1920,1080)) as desktop:
            print("Artifacts:",desktop.root,flush=True)
            artifacts[mode]=str(desktop.root)
            env={k:v for k,v in desktop.home(mode).items() if not k.startswith("LITHIC_")}
            env["IMI_CAPTURE_WALLPAPER"]=str(args.wallpaper.resolve())
            case=Path(env["HOME"]).parent
            config=Path(env["XDG_CONFIG_HOME"])/"ryoku"
            (config/"subshells/imi").mkdir(parents=True)
            (config/"subshells/imi/config.json").write_text('{}')
            (config/"shell.json").write_text(json.dumps({"theme":{"design":"lithic","colours":"ryoku","contrast":"standard","tint":"off"},"barStyle":"imi" if mode!="dock" else "orpheus","subshell":"imi" if mode=="subshell" else "","dock":{"enabled":True,"design":"ii","autohide":False,"pinned":["firefox","kitty","org.kde.dolphin","steam"],"ii":{"showOverviewButton":True,"showPinButton":True}}}))
            (config/"matugen.json").write_text(json.dumps({"mode":"dark"}))
            desktop.run(["gsettings","set","org.gnome.desktop.interface","icon-theme","Papirus-Dark"],env=env)
            qml=case/"shell.qml"
            source=Path(__file__).with_name("capture.qml").read_text()
            for path,alias in (("qml","Imi"),("qml/shared/common","Options"),("qml/dock","Design"),("qml/shared/services","Services")):
                source=source.replace('import "../'+path+'" as '+alias,'import "file://'+str(item/path)+'" as '+alias)
            # The full subshell is the imi-default preset: the extras Scene, the bar,
            # the dock and the session screen part.
            entries={"full":"Scene.qml","bar":"components/bar/imi/Main.qml","dock":"components/dock/ii/Main.qml","session":"components/powerMenu/imi-session/Main.qml"}
            names=["full","bar","dock","session"] if mode=="subshell" else [mode]
            creates="\n".join('create("'+str(item/"qml"/entries.get(name,name+"/Main.qml"))+'", "'+name+'");' for name in names)
            qml.write_text(source.replace('// CREATE_ENTRIES',creates))
            log=case/"qs.log"
            qs=desktop.shell_process([args.quickshell,"-p",str(qml),"--no-color"],log,env=env)
            try:
                desktop.wait(lambda:"IMI_CAPTURE_READY" in log.read_text(),qs,"Capture failed; see "+str(log),seconds=120)
                errors=desktop.run(["hyprctl","configerrors"],env=env).stdout.strip()
                if errors:raise RuntimeError(errors)
                group=output/mode;group.mkdir(exist_ok=True)
                for state in STATES[mode]:
                    desktop.run([args.quickshell,"ipc","--pid",str(qs.pid),"call","imi-capture","state",state],env=env)
                    if state == "notification":
                        desktop.run(["notify-send","Config updated","Some settings were migrated to a newer format.","-a","Shell","-i","dialog-warning","-t","10000"],env=env)
                    time.sleep(2)
                    if state=="settings":
                        def settings():
                            rows=json.loads(desktop.run(["hyprctl","-j","clients"],env=env).stdout)
                            return next((row for row in rows if row["pid"]==qs.pid and "Settings" in row["title"]),None)
                        window=desktop.wait(settings,qs,"Settings did not open",seconds=90)
                        address="address:"+window["address"]
                        selector=json.dumps(address)
                        commands=[f'hl.dsp.window.float({{action="on",window={selector}}})',f'hl.dsp.window.resize({{x=1400,y=900,exact=true,window={selector}}})',f'hl.dsp.window.move({{x=260,y=70,window={selector}}})']
                        for command in commands:
                            result=desktop.run(["hyprctl","eval","hl.dispatch("+command+")"],env=env,check=False)
                            if result.returncode:raise RuntimeError(result.stdout+result.stderr)
                        time.sleep(1)
                        (group/"settings-window.json").write_text(desktop.run(["hyprctl","-j","clients"],env=env).stdout)
                    region=None
                    if mode=="bar":region={"vertical":"0,0 140x1080","horizontal":"0,0 1920x120","notification":"1400,0 520x150"}[state]
                    if mode=="dock":region="500,550 920x530" if state=="app-menu" else "500,880 920x200"
                    desktop.screenshot(group/(state+".png"),region)
                    print(mode,state,flush=True)
            finally:desktop.stop(qs)
            errors=[line for line in log.read_text().splitlines() if any(word in line for word in ("ReferenceError:","TypeError:","Binding loop detected","Cannot assign to"))]
            if errors:raise RuntimeError("\n".join(errors))
    (output/"capture.json").write_text(json.dumps({"capture":"real native output or direct grim region; no compositing","resolution":[1920,1080],"wallpaper":str(args.wallpaper.resolve()),"quickshell":args.quickshell,"artifacts":artifacts},indent=2)+"\n")

if __name__=="__main__":main()
