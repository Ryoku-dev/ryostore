"""Every settings page of the five families, opened one by one in a hidden session.

python3 settings_walk.py --ryoku-root <desktop> --output <folder> [--family ii ...] [--page key ...]

Takes a picture of every page. Fails on a page that does not open, a QML warning or error naming the item's files, a
visible row over an option Ryoku owns or ignores, and visible text that names the upstream project as the product.
"""
import argparse
import json
import os
from pathlib import Path
import re
import shutil
import sys
import time

TESTS = Path(__file__).resolve().parent
sys.path.insert(0, str(TESTS))
from session_check import FAMILIES, ITEM, Desktop, Nested, findings  # noqa: E402


def keys(family):
    """The page keys a family's Settings answers `settingsNav open` with."""
    modules = ITEM / "qml/inir/modules"
    if family == "ii":
        source = (modules / "ii/settings/SettingsPageRegistry.qml").read_text()
        return re.findall(r'^\s{12}key: "([\w-]+)"', source[:source.index("function ")], re.M)
    if family == "iris":
        source = (modules / "iris/settings/IrisOptions.qml").read_text()
        return re.findall(r'^\s{8}\{ id: "(\w+)", cluster: -?\d, (?:tilesOnly: true, )?title: "[^"]*", subtitle', source, re.M) + ["about", "shortcuts", "hub"]
    if family == "waffle":
        # Waffle's Settings takes page numbers only.
        source = (modules / "waffle/settings/WaffleSettingsApp.qml").read_text()
        return [str(n) for n in range(len(re.findall(r'component: Qt\.resolvedUrl\("pages/', source)))]
    source = (modules / {"ansi": "ansi/settings/Options.js", "nihil": "nihil/settings/NihilOptions.js"}[family]).read_text()
    if family == "ansi":
        source += (modules / "ansi/settings/SystemOptions.js").read_text()
    return re.findall(r'^ {4}\{(?:\n {8})? ?id: "([\w-]+)"', source, re.M)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--ryoku-root", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--family", nargs="*", default=list(FAMILIES))
    parser.add_argument("--page", nargs="*")
    parser.add_argument("--size", default="1440x1600")
    parser.add_argument("--at-x", type=float, default=0.6, help="where across the screen the wheel turns")
    args = parser.parse_args()
    output = args.output.resolve()
    output.mkdir(parents=True, exist_ok=True)
    size = tuple(int(part) for part in args.size.split("x"))
    rows = json.loads((ITEM / "data/settings-map.json").read_text())["rows"]
    exact = {row["path"] for row in rows if row["kind"] in ("ryoku", "none")}
    under = tuple(path[:-2] for path in exact if path.endswith(".**"))
    failures, read = [], {}
    with Desktop(args.ryoku_root, ITEM, geometry=size) as desktop:
        Nested(desktop, "niri", output)
        env = desktop.env
        # The nested compositor's window lives on the test's own Xvfb.
        xenv = env
        env["CATALOGUE_ITEM_ROOT"] = str(ITEM)
        env["CATALOGUE_WM_SNAPSHOT"] = json.dumps({
            "ready": True, "provider": "niri", "caps": {"focusGrab": True}, "focusedOutput": "winit",
            "outputs": [{"name": "winit", "width": size[0], "height": size[1], "scale": 1, "activeWorkspace": "1"}],
            "windows": [], "workspaces": [{"id": "1", "index": 1, "name": "1", "output": "winit", "active": True, "windows": 0}]})
        config = Path(env["XDG_CONFIG_HOME"]) / "ryoku"
        config.mkdir(parents=True)
        (config / "shell.json").write_text(json.dumps({"subshell": "iris", "barStyle": "iris",
                                                       "inir": {"panelFamily": args.family[0]}}))
        host = desktop.root / "host"
        host.mkdir()
        shutil.copy(TESTS / "settings_walk.qml", host / "shell.qml")
        log = output / "walk-qs.log"
        shell = desktop.shell_process(["qs", "-p", str(host)], log)

        def call(*words):
            done = desktop.run(["qs", "ipc", "--pid", str(shell.pid), "call", *words], check=False, timeout=30)
            return (done.stdout + done.stderr).strip()

        def pixels():
            return desktop.run(["grim", "-t", "png", "-l", "1", str(output / ".now.png")]) and (output / ".now.png").read_bytes()

        # A picture of the page, and one more for every screenful the wheel finds under it; the wheel goes back after.
        def shoot(name):
            desktop.run(["grim", str(output / f"{name}.png")])
            last = pixels()
            window = desktop.run(["xdotool", "search", "--name", "niri"], env=xenv).stdout.split()[0]
            desktop.run(["xdotool", "mousemove", "--window", window, str(int(size[0] * args.at_x)), str(size[1] // 2)], env=xenv)
            for step in range(2, 9):
                desktop.run(["xdotool", "click", "--repeat", "6", "--delay", "40", "5"], env=xenv)
                time.sleep(1.5)
                now = pixels()
                if now == last:
                    break
                last = now
                desktop.run(["grim", str(output / f"{name}-{step}.png")])
            desktop.run(["xdotool", "click", "--repeat", "60", "--delay", "10", "4"], env=xenv)

        try:
            time.sleep(25)
            call("welcome", "close")
            for family in args.family:
                call("panelFamily", "set", family)
                time.sleep(12)
                call("settings", "open")
                time.sleep(8)
                for key in args.page or keys(family):
                    answer = call("settingsNav", *(("page",) if family == "waffle" else ("open",)), key)
                    if answer != ("" if family == "waffle" else key):
                        failures.append(f"{family}/{key}: {answer[:160]}")
                        continue
                    time.sleep(5)
                    try:
                        tasks = json.loads(call("walk", "tasks"))
                    except ValueError:
                        tasks = []
                    found = []
                    for task in tasks or [""]:
                        if task:
                            call("walk", "task", task)
                            time.sleep(3)
                        name = f"{family}-{key}" + (f"-{task}" if task else "")
                        shoot(name)
                        try:
                            found += json.loads(call("walk", "read"))
                        except ValueError:
                            pass
                    if found:
                        read[f"{family}/{key}"] = found
                    for setting, text in found:
                        for path in setting.split():
                            if path in exact or path.startswith(under):
                                failures.append(f"{family}/{key}: shows {path}")
                        # Crediting upstream is required (NOTICE section 7).
                        if re.search(r"\biNiR\b|\biRiS\b", text) and not re.search(r"Based on iNiR|iNiR contributors", text):
                            failures.append(f"{family}/{key}: says {text!r}")
                    if shell.poll() is not None:
                        failures.append(f"{family}/{key}: the shell died")
                        break
                    print(family, key, flush=True)
                call("settings", "toggle")
                time.sleep(4)
        finally:
            desktop.stop(shell)
    unexpected, pending = findings(log.read_text())
    failures += sorted(set(unexpected))
    (output / "walk.json").write_text(json.dumps({"failures": failures, "pending": sorted(set(pending)), "rows": read}, indent=1) + "\n")
    print(json.dumps({"failures": len(failures), "pending": len(set(pending))}))
    for line in failures[:80]:
        print("FAIL", line[:400])
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
