"""Check a migrated bar's real packed bundle in a private catalogue and home."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--ryostore", type=Path, required=True)
    parser.add_argument("--ryoku-root", type=Path, required=True)
    parser.add_argument("--item-root", type=Path, required=True)
    args = parser.parse_args()
    store = Path(__file__).resolve().parents[3]
    sys.path.insert(0, str(store / "tools"))
    from ryostore_tools.catalogue import load_item
    item = args.item_root.resolve()
    built = load_item(store, "subshells", item)
    base = Path(tempfile.mkdtemp(prefix=item.name + "-install-"))
    print("Artifacts:", base, flush=True)
    catalogue = base / "catalogue"
    copy = catalogue / "subshells" / item.name
    shutil.copytree(item, copy)
    (copy / "manifest.json").write_bytes(built.manifest_bytes)
    (base / "manifest.json").write_bytes(built.manifest_bytes)
    registry = {"schema": 1, "subshells": [built.registry_entry]}
    registry_path = catalogue / "subshells/registry.json"
    registry_path.write_text(json.dumps(registry))
    (base / "registry.json").write_text(json.dumps(registry, indent=2) + "\n")
    home = base / "home"
    config = home / ".config/ryoku"
    config.mkdir(parents=True)
    runtime = base / "run"
    runtime.mkdir(mode=0o700)
    env = {key: value for key, value in os.environ.items() if not key.startswith(("RYOKU_", "RYOSTORE_", "QS_", "__QUICKSHELL_"))}
    env.update(HOME=str(home), XDG_CONFIG_HOME=str(home / ".config"), XDG_DATA_HOME=str(home / ".local/share"),
        XDG_STATE_HOME=str(home / ".local/state"), XDG_CACHE_HOME=str(home / ".cache"), XDG_RUNTIME_DIR=str(runtime),
        RYOSTORE_REVAMPED_BASE=str(catalogue), RYOSTORE_BASE=str(catalogue),
        RYOSTORE_SHIPPED_ROOT=str(args.ryoku_root.resolve() / "ryoku/shell/quickshell/shell"),
        DBUS_SESSION_BUS_ADDRESS="unix:path=" + str(runtime / "no-session-bus"), DBUS_SYSTEM_BUS_ADDRESS="unix:path=" + str(runtime / "no-system-bus"))
    shell = config / "shell.json"
    launcher = config / "launcher.json"
    original = {"barStyle": "orpheus", "subshell": "", "dock": {"design": "ryoku", "enabled": True}, "unrelated": 42}
    launch = {"variant": "", "hiddenApps": ["preserved.desktop"]}
    shell.write_text(json.dumps(original))
    launcher.write_text(json.dumps(launch))
    step = 0

    def run(*command, success=True):
        nonlocal step
        step += 1
        result = subprocess.run([str(args.ryostore.resolve()), *command], env=env, text=True, capture_output=True, timeout=60)
        (base / f"{step:02d}.log").write_text(" ".join(command) + "\n" + result.stdout + result.stderr)
        if success and result.returncode:
            raise RuntimeError(result.stdout + result.stderr)
        return result

    def record():
        index = json.loads((home / ".local/state/ryoku/store/shells.json").read_text())
        return next(row for row in index["items"] if row["id"] == item.name)

    run("install", "subshells", item.name)
    assert json.loads(shell.read_text()) == original and json.loads(launcher.read_text()) == launch
    run("internal", "shells-sync")
    assert not record()["inUse"] and not record()["prepared"]
    manifest = json.loads(built.manifest_bytes)
    contributions = manifest["shell"]["provides"].get("launcher", [])
    if contributions:
        launch["variant"] = contributions[0]["id"]
        launcher.write_text(json.dumps(launch))
        run("internal", "shells-sync")
        assert record()["inUse"] and record()["prepared"]
        assert json.loads(shell.read_text()) == original
        assert (Path(record()["dir"]) / contributions[0]["entry"]).is_file()
    selected = {**original, "barStyle": item.name}
    shell.write_text(json.dumps(selected))
    run("internal", "shells-sync")
    row = record()
    assert row["inUse"] and row["prepared"] and row["standaloneBar"]
    unpacked = Path(row["dir"])
    assert Path(row["entry"]) == unpacked / "qml/components/bar/qsbar/Main.qml"
    assert not row.get("subshellEntry") and not row.get("preset") and not row.get("owns")
    assert json.loads(shell.read_text()) == selected and json.loads(launcher.read_text()) == launch
    for file in manifest["files"]:
        installed = unpacked / file["destination"]
        assert hashlib.sha256(installed.read_bytes()).hexdigest() == file["sha256"], file["destination"]
    rejected = run("internal", "shells-apply", item.name, success=False)
    assert rejected.returncode, "A bar was incorrectly offered as a full-desktop preset"
    assert json.loads(shell.read_text()) == selected and json.loads(launcher.read_text()) == launch
    run("remove", "subshells", item.name)
    removed, removed_launch = json.loads(shell.read_text()), json.loads(launcher.read_text())
    assert removed["barStyle"] != item.name and removed["subshell"] == ""
    assert removed["dock"] == original["dock"] and removed["unrelated"] == 42
    assert removed_launch["variant"] == "" and removed_launch["hiddenApps"] == ["preserved.desktop"]
    assert not unpacked.exists()
    result = {"item": item.name, "version": built.registry_entry["version"], "passed": True,
        "inactiveStaysPacked": True, "launcherOnlyPrepared": bool(contributions),
        "barSelectionPreservesOtherComponents": True, "payloadHashesMatch": True, "fullPresetRejected": True,
        "removalPreservesUnrelatedSettings": True, "backendSha256": hashlib.sha256(args.ryostore.read_bytes()).hexdigest(),
        "manifestSha256": hashlib.sha256(built.manifest_bytes).hexdigest(), "verifiedPayloadFiles": len(manifest["files"])}
    (base / "result.json").write_text(json.dumps(result, indent=2) + "\n")
    shutil.rmtree(catalogue)
    shutil.rmtree(home / ".cache", ignore_errors=True)
    print(item.name, "PASS: pack, selection, independent components and removal", flush=True)


if __name__ == "__main__":
    main()
