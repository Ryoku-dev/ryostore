"""Build and exercise Tansu's real package with private catalogue/home data."""
import argparse
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

STORE = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(STORE / "tools"))
from ryostore_tools.catalogue import build


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--ryostore", type=Path, required=True)
    parser.add_argument("--ryoku-root", type=Path, required=True)
    args = parser.parse_args()
    item = Path(__file__).resolve().parents[1]
    base = Path(tempfile.mkdtemp(prefix="tansu-install-"))
    print("Artifacts:", base, flush=True)
    catalogue = base / "catalogue"
    (catalogue / "subshells").mkdir(parents=True)
    shutil.copytree(item, catalogue / "subshells/tansu")
    shutil.copytree(STORE / "schema", catalogue / "schema")
    (catalogue / "tools").mkdir()
    shutil.copy2(STORE / "tools/platform.json", catalogue / "tools/platform.json")
    (catalogue / "tools/behaviour-allowlist.json").write_text('{"schema":1,"entries":[]}')
    notes = []
    build(catalogue, ["subshells/tansu"], check=False, notes=notes)
    (base / "build-notes.json").write_text(json.dumps(notes, indent=2))
    home = base / "home"
    home.mkdir()
    runtime = base / "run"
    runtime.mkdir(mode=0o700)
    env = {key:value for key,value in os.environ.items() if not key.startswith(("RYOKU_", "RYOSTORE_", "QS_", "__QUICKSHELL_", "NIRI_", "HYPRLAND_"))}
    env.update(HOME=str(home), XDG_CONFIG_HOME=str(home / ".config"), XDG_DATA_HOME=str(home / ".local/share"),
        XDG_STATE_HOME=str(home / ".local/state"), XDG_CACHE_HOME=str(home / ".cache"), XDG_RUNTIME_DIR=str(runtime),
        DBUS_SESSION_BUS_ADDRESS="unix:path=" + str(runtime / "no-session-bus"),
        RYOKU_WM="hyprland",
        RYOSTORE_REVAMPED_BASE=str(catalogue), RYOSTORE_BASE=str(catalogue),
        RYOSTORE_SHIPPED_ROOT=str(args.ryoku_root.resolve() / "ryoku/shell/quickshell/shell"))
    step = 0
    def run(*command, success=True):
        nonlocal step
        step += 1
        result = subprocess.run([str(args.ryostore.resolve()), *command], env=env, text=True, capture_output=True, timeout=60)
        (base / f"{step:02d}.log").write_text(result.stdout + result.stderr)
        if success and result.returncode: raise RuntimeError(result.stdout + result.stderr)
        return result

    run("install", "subshells", "tansu")
    config = home / ".config/ryoku"
    config.mkdir(parents=True, exist_ok=True)
    shell = config / "shell.json"
    launcher = config / "launcher.json"
    shell.write_text(json.dumps({"barStyle":"orpheus", "subshell":"", "dock":{"design":"ryoku","enabled":True}, "unrelated":42}))
    launcher.write_text(json.dumps({"variant":"", "hiddenApps":["preserved.desktop"]}))
    index = home / ".local/state/ryoku/store/shells.json"
    def record(): return next(row for row in json.loads(index.read_text())["items"] if row["id"] == "tansu")
    run("internal", "shells-sync")
    assert not record()["inUse"] and not record()["prepared"]
    launcher.write_text(json.dumps({"variant":"tansu-phone", "hiddenApps":["preserved.desktop"]}))
    run("internal", "shells-sync")
    assert record()["inUse"] and record()["prepared"]
    assert record()["subshellEntry"] != record()["entry"]
    unpacked = Path(record()["dir"])
    assert Path(record()["entry"]).is_file() and Path(record()["subshellEntry"]).is_file()
    payload = base / "payload"
    shutil.copytree(unpacked, payload)
    state = json.loads(shell.read_text())
    state["barStyle"] = "tansu"
    shell.write_text(json.dumps(state))
    run("internal", "shells-sync")
    assert "notifications" not in json.loads(index.read_text())["activeOwns"]
    run("internal", "shells-apply", "tansu")
    state, launch = json.loads(shell.read_text()), json.loads(launcher.read_text())
    assert state["subshell"] == "tansu" and state["barStyle"] == "tansu"
    assert state["dock"]["design"] == "ryoku" and launch["variant"] == "tansu-phone"
    assert state["unrelated"] == 42 and launch["hiddenApps"] == ["preserved.desktop"]
    state["barStyle"] = "orpheus"
    shell.write_text(json.dumps(state))
    run("internal", "shells-sync")
    assert record()["inUse"] and "notifications" in json.loads(index.read_text())["activeOwns"]
    run("remove", "subshells", "tansu")
    state, launch = json.loads(shell.read_text()), json.loads(launcher.read_text())
    assert state["subshell"] == "" and state["barStyle"] == "orpheus"
    assert state["dock"]["design"] == "ryoku" and launch["variant"] == ""
    assert state["unrelated"] == 42 and launch["hiddenApps"] == ["preserved.desktop"]
    assert not unpacked.exists()
    (base / "result.json").write_text(json.dumps({"inactiveStaysPacked":True,
        "launcherOnlyPrepared":True,"barKeepsPlatformNotifications":True,"fullPresetApplied":True,
        "dockPreserved":True,"mixedBarKeepsPhoneOwnership":True,"removalPreservesUnrelatedSettings":True,
        "providerDetection":"RYOKU_WM=hyprland in private environment; no live WM calls",
        "payloadRoot":str(payload)}, indent=2) + "\n")
    print("PASS: private package install, independent parts, preset, mixing and removal", flush=True)


if __name__ == "__main__": main()
