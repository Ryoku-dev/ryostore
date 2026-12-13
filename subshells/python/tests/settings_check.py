"""Require real settings tabs to load and paint in a fresh native window."""
import argparse
import json
from pathlib import Path
import sys

sys.path.insert(0,str(Path(__file__).resolve().parents[3]/"tools"))
from ryostore_tools.desktop import Desktop

parser=argparse.ArgumentParser(description=__doc__)
parser.add_argument("--ryoku-root",type=Path,required=True)
args=parser.parse_args()
item=Path(__file__).resolve().parents[1]
with Desktop(args.ryoku_root,item) as desktop:
    print("Artifacts:",desktop.root,flush=True)
    env=desktop.home("settings")
    case=Path(env["HOME"]).parent
    qml=case/"shell.qml"
    qml.write_text(Path(__file__).with_name("settings.qml").read_text().replace('import "../qml/guide"','import "file://'+str(item/'qml/guide')+'"'))
    log=case/"qs.log"
    qs=desktop.shell_process(["qs","-p",str(qml),"--no-color"],log,env=env)
    try:
        desktop.wait(lambda:"SETTINGS_READY" in log.read_text(),qs,"Settings window did not load")
        for index in (0,1,3,4,5):
            desktop.run(["qs","ipc","--pid",str(qs.pid),"call","settings-test","select",str(index)],env=env)
            state={}
            def ready():
                global state
                state=json.loads(desktop.run(["qs","ipc","--pid",str(qs.pid),"call","settings-test","state"],env=env).stdout)
                return state["ready"] and state["texts"]>0
            try:desktop.wait(ready,qs,"Settings tab did not load",seconds=8)
            except RuntimeError:
                (case/"failed.json").write_text(json.dumps(state,indent=2));raise
        desktop.screenshot(case/"settings.png")
    finally:desktop.stop(qs)
    errors=[line for line in log.read_text().splitlines() if any(word in line for word in ("ReferenceError:","TypeError:","Cannot assign to","Guide tab failed"))]
    if errors:raise RuntimeError("\n".join(errors))
    print("Five native settings tabs loaded with visible content PASS")
