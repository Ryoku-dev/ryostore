#!/usr/bin/env python3
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile


def run(shell: Path, helper: Path):
    content = Path(__file__).resolve().parents[3]
    assert not (shell / "modules/gokkoEnhanced").exists()
    assert not (shell / "subshells/desktop-experience").exists()
    assert "gokkoEnhancement" not in (shell / "services/Shells.qml").read_text()
    ryostore = shutil.which("ryostore")
    assert ryostore, "ryostore must be available on PATH"
    entry = next(item for item in json.loads((content / "subshells/registry.json").read_text())["subshells"]
                 if item["id"] == "gokko")

    with tempfile.TemporaryDirectory(prefix="macshell-test-") as directory:
        root = Path(directory)
        env = os.environ.copy()
        for name in ("WAYLAND_DISPLAY", "DISPLAY", "SWAYSOCK", "NIRI_SOCKET",
                     "UMBRIEL_SOCKET", "HYPRLAND_INSTANCE_SIGNATURE"):
            env.pop(name, None)
        env.update(HOME=str(root), RYOSTORE_SHIPPED_ROOT=str(shell),
                   DBUS_SESSION_BUS_ADDRESS=f"unix:path={root / 'no-bus'}")
        for name in ("CONFIG", "DATA", "RUNTIME", "STATE", "CACHE"):
            path = root / name.lower()
            path.mkdir(mode=0o700)
            env[f"XDG_{name}_HOME" if name != "RUNTIME" else "XDG_RUNTIME_DIR"] = str(path)
        config = root / "config" / "ryoku"
        config.mkdir(mode=0o700)

        def command(*args, check=True):
            return subprocess.run(args, env=env, check=check, text=True, capture_output=True)

        def sync(item):
            status = json.loads(command(ryostore, "internal", "shells-sync", "--json").stdout)
            assert status["active"] == item and not status["problems"], status
            return status

        sync("orpheus")
        assert command(ryostore, "internal", "shells-apply", "desktop-experience", check=False).returncode
        command(str(helper), "install", str(content), "gokko", entry["version"], entry["manifestSha256"], "desktop")
        dock = {"enabled": False, "design": "ryoku", "pinned": ["test"]}
        preferences = {"version": 1, "screens": {}, "style": {"size": 56}}
        (config / "shell.json").write_text(json.dumps({"dock": dock}))
        profile = config / "desktop-experience.json"
        profile.write_text(json.dumps(preferences))
        before = profile.read_bytes()

        for cycle in range(1, 3):
            command(ryostore, "internal", "shells-apply", "gokko")
            sync("gokko")
            assert json.loads((config / "launcher.json").read_text())["variant"] == "gokko-spotlight"
            assert json.loads((config / "shell.json").read_text())["dock"]["design"] == "gokko-dock"
            runtime = root / "state/ryoku/store/qml/gokko"
            for file in ("widgets/WidgetMaterial.qml", "enhanced/Enhanced.qml", "enhanced/beats.frag.qsb"):
                assert (runtime / file).stat().st_size > 0
            source = (runtime / "runtime/Runtime.qml").read_text()
            assert "../enhanced/Enhanced.qml" in source and "widgetMaterialUrl" in source
            command(ryostore, "internal", "shells-apply", "orpheus")
            assert sync("orpheus")["inUse"] == ["subshells/orpheus"]
            assert json.loads((config / "shell.json").read_text())["dock"] == dock
            assert profile.read_bytes() == before
            print(f"Switch and recovery {cycle} passed")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit("Usage: enhanced-install.py <unmodified shell source> <ryostore-content>")
    run(Path(sys.argv[1]).resolve(strict=True), Path(sys.argv[2]).resolve(strict=True))
