"""Build and exercise this item's packed Store payload in private XDG roots."""
import argparse
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import tomllib

ITEM = Path(__file__).resolve().parents[1]
STORE = ITEM.parents[1]
sys.path.insert(0, str(STORE / "tools"))
from ryostore_tools.catalogue import build


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--ryostore", type=Path, required=True)
    parser.add_argument("--ryoku-root", type=Path, required=True)
    args = parser.parse_args()
    metadata = tomllib.loads((ITEM / "item.toml").read_text())
    item_id = metadata["id"]
    variant = metadata["provides"]["launcher"][0]["id"]
    base = Path(tempfile.mkdtemp(prefix=item_id + "-install-"))
    print("Artifacts:", base, flush=True)
    catalogue = base / "catalogue"
    (catalogue / "subshells").mkdir(parents=True)
    shutil.copytree(ITEM, catalogue / "subshells" / item_id, ignore=shutil.ignore_patterns("__pycache__", "*.pyc"))
    (catalogue / "tools").mkdir()
    for filename in ["platform.json", "behaviour-allowlist.json"]:
        shutil.copy2(STORE / "tools" / filename, catalogue / "tools" / filename)
    allowlist = catalogue / "tools/behaviour-allowlist.json"
    value = json.loads(allowlist.read_text())
    value["entries"] = [row for row in value["entries"] if row["item"] == "subshells/" + item_id]
    allowlist.write_text(json.dumps(value))
    measurement = STORE / "measurements" / (item_id + ".json")
    if measurement.is_file():
        (catalogue / "measurements").mkdir()
        shutil.copy2(measurement, catalogue / "measurements" / measurement.name)
    notes = []
    build(catalogue, ["subshells/" + item_id], check=False, notes=notes)
    (base / "build-notes.json").write_text(json.dumps(notes, indent=2))
    home = base / "home"
    home.mkdir()
    runtime = base / "run"
    runtime.mkdir(mode=0o700)
    env = {key: val for key, val in os.environ.items() if not key.startswith(("RYOKU_", "RYOSTORE_", "QS_", "__QUICKSHELL_"))}
    env.update(HOME=str(home), XDG_CONFIG_HOME=str(home / ".config"), XDG_DATA_HOME=str(home / ".local/share"),
        XDG_STATE_HOME=str(home / ".local/state"), XDG_CACHE_HOME=str(home / ".cache"), XDG_BIN_HOME=str(home / ".local/bin"), XDG_RUNTIME_DIR=str(runtime),
        RYOSTORE_REVAMPED_BASE=str(catalogue), RYOSTORE_BASE=str(catalogue),
        RYOSTORE_SHIPPED_ROOT=str(args.ryoku_root.resolve() / "ryoku/shell/quickshell/shell"))
    step = 0

    def run(*command, success=True):
        nonlocal step
        step += 1
        result = subprocess.run([str(args.ryostore.resolve()), *command], env=env, text=True, capture_output=True, timeout=120)
        (base / f"{step:02d}.log").write_text(result.stdout + result.stderr)
        if success and result.returncode:
            raise RuntimeError(result.stdout + result.stderr)
        return result

    run("install", "subshells", item_id)
    config = home / ".config/ryoku"
    config.mkdir(parents=True, exist_ok=True)
    shell = config / "shell.json"
    launcher = config / "launcher.json"
    state = {"barStyle": "orpheus", "subshell": "", "dock": {"design": "ryoku", "enabled": True}, "unrelated": 42}
    shell.write_text(json.dumps(state))
    launcher.write_text(json.dumps({"variant": "", "hiddenApps": ["preserved.desktop"]}))
    index = home / ".local/state/ryoku/store/shells.json"

    def record():
        return next(row for row in json.loads(index.read_text())["items"] if row["id"] == item_id)

    run("internal", "shells-sync")
    assert not record()["inUse"] and not record()["prepared"]
    launcher.write_text(json.dumps({"variant": variant, "hiddenApps": ["preserved.desktop"]}))
    run("internal", "shells-sync")
    current = record()
    assert current["inUse"] and current["prepared"]
    assert current["entry"] != current["subshellEntry"]
    unpacked = Path(current["dir"])
    assert Path(current["entry"]).is_file() and Path(current["subshellEntry"]).is_file()
    payload = base / "payload"
    shutil.copytree(unpacked, payload)
    state["barStyle"] = item_id
    shell.write_text(json.dumps(state))
    run("internal", "shells-sync")
    active_owns = json.loads(index.read_text())["activeOwns"]
    assert "polkit" not in active_owns and (item_id != "nomarchy" or not active_owns), active_owns
    run("internal", "shells-apply", item_id)
    state, launch = json.loads(shell.read_text()), json.loads(launcher.read_text())
    assert state["subshell"] == item_id and state["barStyle"] == item_id
    assert launch["variant"] == variant and launch["hiddenApps"] == ["preserved.desktop"]
    assert state["dock"]["design"] == metadata["shell"]["preset"].get("dock", "ryoku")
    assert state["unrelated"] == 42
    state["barStyle"] = "orpheus"
    shell.write_text(json.dumps(state))
    run("internal", "shells-sync")
    assert record()["inUse"] and set(metadata["shell"]["subshellOwns"]).issubset(json.loads(index.read_text())["activeOwns"])
    run("remove", "subshells", item_id)
    state, launch = json.loads(shell.read_text()), json.loads(launcher.read_text())
    assert state["subshell"] == "" and state["barStyle"] == "orpheus"
    assert state["dock"]["design"] == "ryoku" and launch["variant"] == ""
    assert state["unrelated"] == 42 and launch["hiddenApps"] == ["preserved.desktop"]
    assert not unpacked.exists()
    result = dict(inactiveStaysPacked=True, independentLauncherPrepared=True,
        separateBarEntry=True, barDoesNotOwnFullPolicy=True, fullPresetApplied=True,
        mixedBarKeepsFullPolicy=True, removalPreservesUnrelatedSettings=True, payloadRoot=str(payload))
    (base / "result.json").write_text(json.dumps(result, indent=2) + "\n")
    shutil.rmtree(catalogue)
    shutil.rmtree(home)
    print("PASS: packing, components, preset, mixing, removal; payload:", payload, flush=True)


if __name__ == "__main__":
    main()
