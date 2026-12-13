"""Verify Imi's actual Store bundle using an isolated home and catalogue."""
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


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--ryostore", type=Path, required=True)
    parser.add_argument("--ryoku-root", type=Path, required=True)
    args = parser.parse_args()
    item = Path(__file__).resolve().parents[1]
    store = item.parents[1]
    base = Path(tempfile.mkdtemp(prefix="imi-install-"))
    print("Artifacts:", base, flush=True)
    catalogue = base / "catalogue"
    (catalogue / "subshells").mkdir(parents=True)
    shutil.copytree(item, catalogue / "subshells/imi")
    label = "subshells/imi"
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
    env = {k:v for k,v in os.environ.items() if not k.startswith(("RYOKU_", "RYOSTORE_", "QS_", "__QUICKSHELL_"))}
    fixture_bin = base / "bin"
    fixture_bin.mkdir()
    provider = fixture_bin / "ryoku"
    provider.write_text('#!/bin/sh\n[ "$*" = "wm status" ] || exit 64\nprintf "Provider: hyprland\\n"\n')
    provider.chmod(0o755)
    env["PATH"] = str(fixture_bin) + ":" + env["PATH"]
    env.update(HOME=str(home), XDG_CONFIG_HOME=str(home / ".config"), XDG_DATA_HOME=str(home / ".local/share"),
        XDG_STATE_HOME=str(home / ".local/state"), XDG_CACHE_HOME=str(home / ".cache"), XDG_RUNTIME_DIR=str(runtime),
        RYOSTORE_REVAMPED_BASE=str(catalogue), RYOSTORE_BASE=str(catalogue),
        RYOSTORE_SHIPPED_ROOT=str(args.ryoku_root.resolve() / "ryoku/shell/quickshell/shell"))
    step = 0

    def run(*command, success=True):
        nonlocal step
        step += 1
        result = subprocess.run([str(args.ryostore.resolve()), *command], env=env, text=True, capture_output=True, timeout=60)
        (base / f"{step:02d}.log").write_text(result.stdout + result.stderr)
        if success and result.returncode:
            raise RuntimeError(result.stdout + result.stderr)
        return result

    run("install", "subshells", "imi")
    configs = home / ".config/ryoku"
    configs.mkdir(parents=True, exist_ok=True)
    shell = configs / "shell.json"
    launcher = configs / "launcher.json"
    shell.write_text(json.dumps({"barStyle":"orpheus", "subshell":"", "dock":{"design":"ryoku","enabled":True,"ii":{"dockRadius":27}}, "unrelated":42}))
    launcher.write_text(json.dumps({"variant":"kairos", "hiddenApps":["preserved.desktop"]}))
    index = home / ".local/state/ryoku/store/shells.json"

    def record():
        return next(row for row in json.loads(index.read_text())["items"] if row["id"] == "imi")

    run("internal", "shells-sync")
    assert not record()["inUse"] and not record()["prepared"]
    state = json.loads(shell.read_text())
    state["dock"]["design"] = "ii"
    shell.write_text(json.dumps(state))
    run("internal", "shells-sync")
    assert record()["inUse"] and record()["prepared"]
    assert record()["subshellEntry"] != record()["entry"]
    unpacked = Path(record()["dir"])
    assert Path(record()["entry"]).is_file() and Path(record()["subshellEntry"]).is_file()
    assert (unpacked / "qml/components/dock/ii/Main.qml").is_file()
    options = record()["provides"]["dock"][0]["options"]
    assert Path(options).is_absolute() and Path(options).is_file()
    payload = base / "payload"
    shutil.copytree(unpacked, payload)
    state = json.loads(shell.read_text())
    state["barStyle"] = "imi"
    shell.write_text(json.dumps(state))
    run("internal", "shells-sync")
    assert "polkit" not in json.loads(index.read_text())["activeOwns"]
    run("internal", "shells-apply", "imi")
    state, launch = json.loads(shell.read_text()), json.loads(launcher.read_text())
    assert state["subshell"] == "imi" and state["barStyle"] == "imi"
    assert state["dock"]["design"] == "ii" and launch["variant"] == "kairos"
    assert state["dock"]["ii"]["dockRadius"] == 27
    assert state["unrelated"] == 42 and launch["hiddenApps"] == ["preserved.desktop"]
    state["barStyle"] = "orpheus"
    shell.write_text(json.dumps(state))
    run("internal", "shells-sync")
    assert record()["inUse"] and "polkit" in json.loads(index.read_text())["activeOwns"]
    run("remove", "subshells", "imi")
    state, launch = json.loads(shell.read_text()), json.loads(launcher.read_text())
    assert state["subshell"] == "" and state["barStyle"] == "orpheus"
    assert state["dock"]["design"] == "ryoku" and launch["variant"] == "kairos"
    assert state["dock"]["ii"]["dockRadius"] == 27
    assert state["unrelated"] == 42 and launch["hiddenApps"] == ["preserved.desktop"]
    assert not unpacked.exists()
    (base / "result.json").write_text(json.dumps({"inactiveStaysPacked":True,"dockOnlyPrepared":True,"barDoesNotOwnFullPolicy":True,"fullPresetApplied":True,"mixedBarKeepsFullPolicy":True,"removalPreservesUnrelatedSettings":True,"payloadRoot":str(payload)}, indent=2) + "\n")
    print("PASS: packing, components, full preset, mixing and removal; payload:", payload)


if __name__ == "__main__":
    main()
