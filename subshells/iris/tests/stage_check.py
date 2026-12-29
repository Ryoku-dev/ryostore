"""Every roster widget on Ryoku's stage, in a hidden niri.

python3 stage_check.py --ryoku-root <desktop> --output <folder>

Takes one picture per size in the "ryoku" style and one in the original, and fails when an entry does not build, does
not show, or a QML warning names the item's files.
"""
import argparse
import json
import os
from pathlib import Path
import shutil
import sys
import time

sys.path.insert(0, str(Path(__file__).resolve().parent))
from session_check import ITEM, Desktop, findings  # noqa: E402


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--ryoku-root", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--only", default="", help="comma separated roster ids")
    parser.add_argument("--sizes", default="default,small,medium,large,original",
                        help="steps in order, each a size, \"original\" or \"set:key=json\"; joined by \";\" or \",\"")
    args = parser.parse_args()
    output = args.output.resolve()
    output.mkdir(parents=True, exist_ok=True)
    roster = json.loads((ITEM / "qml/components/desktopWidgets/inir/roster.json").read_text())
    ids = [r["id"] for r in roster if not args.only or r["id"] in args.only.split(",")]
    failures = []
    with Desktop(args.ryoku_root, ITEM, geometry=(2320, 1940)) as desktop:
        env = desktop.env
        env["CATALOGUE_ITEM_ROOT"] = str(ITEM)
        env["CATALOGUE_IDS"] = args.only
        env.setdefault("CATALOGUE_OPTIONS", "")
        env.setdefault("CATALOGUE_INK", "")
        env["CATALOGUE_WM_SNAPSHOT"] = json.dumps({
            "ready": True, "provider": "niri", "caps": {"focusGrab": True}, "focusedOutput": "winit",
            "outputs": [{"name": "winit", "width": 2320, "height": 1940, "scale": 1, "activeWorkspace": "1"}],
            "windows": [], "workspaces": [{"id": "1", "index": 1, "name": "1", "output": "winit", "active": True, "windows": 0}]})
        config = Path(env["XDG_CONFIG_HOME"]) / "ryoku"
        config.mkdir(parents=True)
        (config / "shell.json").write_text(json.dumps({"subshell": "", "inir": {}}))
        host = desktop.root / "host"
        host.mkdir()
        (host / "shell.qml").write_text((ITEM / "tests/stage.qml").read_text()
            .replace("@RYOKU@", "file://" + str(args.ryoku_root.resolve())))
        log = output / "stage-qs.log"
        shell = desktop.shell_process(["qs", "-p", str(host)], log)

        def call(*words):
            return desktop.run(["qs", "ipc", "--pid", str(shell.pid), "call", "stage", *words], check=False,
                               timeout=20).stdout.strip()

        try:
            time.sleep(15)
            for step in args.sizes.split(";" if ";" in args.sizes else ","):
                if step.startswith("set:"):
                    # "set:key=json" writes through the options page named by CATALOGUE_OPTIONS.
                    key, _, value = step[4:].partition("=")
                    answer = call("put", key, value)
                    if answer != "set":
                        failures.append(f"{step}: {answer}")
                    step = f"set-{key}"
                call("style", "original" if step == "original" else "ryoku")
                call("size", step if step in ("small", "medium", "large") else "")
                time.sleep(6)
                report = call("report")
                (output / f"stage-{step}.txt").write_text(report + "\n")
                lines = dict(line.split(" ", 1) for line in report.splitlines())
                for name in ids:
                    if not lines.get(name, "none").endswith("shown"):
                        failures.append(f"{step}: {name}: {lines.get(name, 'no answer')}")
                desktop.run(["grim", str(output / f"stage-{step}.png")])
        finally:
            desktop.stop(shell)
    unexpected, pending = findings(log.read_text())
    failures += sorted(set(unexpected))
    print(json.dumps({"failures": len(failures), "pending": len(set(pending))}))
    for line in failures[:60]:
        print("FAIL", line[:400])
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
