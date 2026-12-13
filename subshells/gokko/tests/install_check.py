"""Exercise Gokko's real Store package in a private home and local catalogue."""
import argparse
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[3] / "tools"))
from ryostore_tools.catalogue import build
from ryostore_tools.behaviour import load_allowlist, scanned_files, compositor_findings, timer_process_findings
from ryostore_tools.security import payload_files

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--ryostore", type=Path, required=True)
parser.add_argument("--ryoku-root", type=Path, required=True)
args = parser.parse_args()
item = Path(__file__).resolve().parents[1]
store = item.parents[1]
base = Path(tempfile.mkdtemp(prefix="gokko-install-"))
catalogue = base / "catalogue"
(catalogue / "subshells").mkdir(parents=True)
shutil.copytree(item, catalogue / "subshells/gokko")
label = "subshells/gokko"
private_item = catalogue / label
sources = scanned_files(private_item, payload_files(private_item, label))
findings = compositor_findings(sources) + timer_process_findings(sources)
identities = {(finding.check, finding.file, finding.key) for finding in findings}
original = [entry for entry in load_allowlist(store) if entry["item"] == label]
retained = [entry for entry in original if (entry["check"], entry["file"], entry["key"]) in identities]
(base / "obsolete-allowlist.json").write_text(json.dumps([entry for entry in original if entry not in retained], indent=2) + "\n")
(catalogue / "tools").mkdir()
(catalogue / "tools/behaviour-allowlist.json").write_text(json.dumps({"schema":1,"entries":retained}))
build(catalogue, [label], check=False)
home = base / "home"
home.mkdir()
runtime = base / "run"
runtime.mkdir(mode=0o700)
env = os.environ.copy()
for key in list(env):
    if key.startswith(("RYOKU_", "RYOSTORE_", "QS_")):
        env.pop(key)
env.update(
    HOME=str(home), XDG_CONFIG_HOME=str(home / ".config"),
    XDG_STATE_HOME=str(home / ".local/state"), XDG_DATA_HOME=str(home / ".local/share"),
    XDG_CACHE_HOME=str(home / ".cache"), XDG_RUNTIME_DIR=str(runtime),
    RYOSTORE_REVAMPED_BASE=str(catalogue), RYOSTORE_BASE=str(catalogue),
    RYOSTORE_SHIPPED_ROOT=str(args.ryoku_root.resolve() / "ryoku/shell/quickshell/shell"),
)
step = 0


def run(*command, success=True):
    global step
    step += 1
    result = subprocess.run([str(args.ryostore.resolve()), *command], env=env,
                            text=True, capture_output=True, timeout=40)
    (base / f"{step:02d}.log").write_text(result.stdout + result.stderr)
    if success and result.returncode:
        raise RuntimeError(result.stdout + result.stderr)
    return result


print("Artifacts:", base, flush=True)
run("install", "subshells", "gokko")
config = home / ".config/ryoku"
config.mkdir(parents=True, exist_ok=True)
shell = config / "shell.json"
launcher = config / "launcher.json"
shell.write_text(json.dumps({"barStyle": "orpheus", "dock": {"design": "ryoku", "enabled": True}, "unrelated": 42}))
launcher.write_text(json.dumps({"variant": "", "hiddenApps": ["preserved.desktop"]}))
index_path = home / ".local/state/ryoku/store/shells.json"


def record():
    return next(row for row in json.loads(index_path.read_text())["items"] if row["id"] == "gokko")


run("internal", "shells-sync")
assert not record()["inUse"] and not record()["prepared"]
launcher.write_text(json.dumps({"variant": "gokko-spotlight", "hiddenApps": ["preserved.desktop"]}))
run("internal", "shells-sync")
entry = record()
assert entry["inUse"] and entry["prepared"]
assert entry["subshellEntry"] != entry["entry"]
assert Path(entry["subshellEntry"]).is_file() and Path(entry["entry"]).is_file()
unpacked = Path(entry["dir"])
assert (unpacked / "bin/gokko-icons.py").is_file()
payload = base / "payload"
shutil.copytree(unpacked, payload)
run("internal", "shells-apply", "gokko")
state, launch = json.loads(shell.read_text()), json.loads(launcher.read_text())
assert state["subshell"] == "gokko" and state["barStyle"] == "gokko"
assert state["dock"]["design"] == "gokko-dock" and state["unrelated"] == 42
assert launch["variant"] == "gokko-spotlight" and launch["hiddenApps"] == ["preserved.desktop"]
state["barStyle"] = "orpheus"
shell.write_text(json.dumps(state))
run("internal", "shells-sync")
assert record()["inUse"] and "dock" in json.loads(index_path.read_text())["activeOwns"]
run("remove", "subshells", "gokko")
state, launch = json.loads(shell.read_text()), json.loads(launcher.read_text())
assert state["subshell"] == "" and state["barStyle"] == "orpheus"
assert state["dock"]["design"] == "ryoku" and state["unrelated"] == 42
assert launch["variant"] == "" and launch["hiddenApps"] == ["preserved.desktop"]
assert not unpacked.exists()
assert not (home / ".local/state/ryoku/store/qml/gokko").exists()
result = {"packedWhileInactive": True,
          "launcherOnlyPrepared": True, "fullPresetApplied": True,
          "mixedBarKeepsParts": True, "removalPreservesOtherChoices": True,
          "payloadRoot": str(payload)}
(base / "result.json").write_text(json.dumps(result, indent=2) + "\n")
print("PASS: install, packing, preset, mixing and removal; payload:", payload)
