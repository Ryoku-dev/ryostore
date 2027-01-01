#!/usr/bin/env python3
"""Build SparkFrost's sign-in screen: the lock screen's picture for SDDM.

What comes up when the computer starts is not the lock screen but SDDM's
sign-in screen, which runs before anyone's shell. This puts the lock screen's
own files (lock/, shaders/, assets/lock) and greeter/ into plain Qt themes,
one for each edition, where Ryoku keeps its own:

    <out>/ryoku/Main.qml, <out>/frost/Main.qml

    python3 greeter/pack.py          into ~/.local/share/qylock/themes/sparkfrost
    qs -c shell ipc call sparkfrost look | python3 greeter/pack.py --look -

With --look the colours, the language, the name and the picture are the ones
in use. Nothing outside <out> is touched: the sign-in screen itself is changed
by Ryoku, which asks for the password.
"""

import argparse
import json
import re
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MARK = ".sparkfrost-greeter"
COMMON = ["Txt.qml", "Star.qml", "Sigil.qml", "RyokuMark.qml", "Icon.qml", "Icons.qml", "FramedArt.qml"]
WORDS = ["lockAsk", "lockBusy", "lockWrong", "lockOther", "reboot", "shutdown"]
OWN = {
    "frost": {
        "files": ["lockspark.frag.qsb", "lockaurora.frag.qsb"],
        "art": "frost-",
        "colours": {"accent": "#9BE7EB", "raw": "#9BE7EB", "deepest": "#061114", "gold": "#D7C396", "select": "#FFF8CE", "khaki": "#C2C6B2", "text1": "#F8F4E7", "text2": "#B7C6D5", "text3": "#7E8C99"},
    },
    "ryoku": {
        "files": ["lockryoku.frag.qsb"],
        "art": "ryoku-",
        "colours": {"accent": "#e2342a", "raw": "#e2342a", "deepest": "#000000", "gold": "#BDB09D", "select": "#FFF6EA", "khaki": "#CDC4BA", "text1": "#E6DED4", "text2": "#CDC4BA", "text3": "#928A81"},
    },
}


def words(lang):
    text = (ROOT / "common/I18n.qml").read_text(encoding="utf-8")
    out = {}
    for key in WORDS:
        found = re.search(rf'"{key}": \{{[^}}]*?\b{lang}: ("(?:[^"\\]|\\.)*")', text)
        if not found:
            sys.exit(f"greeter: no {lang} text for {key}")
        out[key] = json.loads(found[1])
    return out


def art_used():
    return set(re.findall(r'"((?:frost|ryoku)-[a-z]+\.(?:jpg|png))"', (ROOT / "lock/LockSky.qml").read_text())) | {"ryoku-clouds.jpg", "ryoku-leaves.png"}


def build(out, edition, look):
    own = OWN[edition]
    worn = look if look.get("edition") == ("ryoku" if edition == "ryoku" else "sparkfrost") else {}
    lang = look.get("lang", "en")
    for folder in ("common", "lock", "shaders", "assets/lock", "assets/fonts"):
        (out / folder).mkdir(parents=True)
    for name in ("Main.qml", "Door.qml", "Plain.qml"):
        # They stand one folder deeper here than in the theme.
        text = (ROOT / "greeter" / name).read_text(encoding="utf-8")
        (out / name).write_text(text.replace('import "../', 'import "'), encoding="utf-8")
    for path in (ROOT / "greeter/common").glob("*.qml"):
        shutil.copy(path, out / "common" / path.name)
    for name in COMMON:
        text = (ROOT / "common" / name).read_text(encoding="utf-8")
        text = text.replace("import Quickshell\n", "").replace("\nSingleton {", "\nQtObject {")
        (out / "common" / name).write_text(text, encoding="utf-8")
    for name in ("LockFace.qml", "LockSky.qml", "LockDress.qml"):
        text = (ROOT / "lock" / name).read_text(encoding="utf-8")
        text = text.replace("import Quickshell\n", "").replace('Quickshell.env("HOME") ?? ""', '""')
        (out / "lock" / name).write_text(text, encoding="utf-8")
    for name in own["files"] + ["sigil.frag.qsb"]:
        shutil.copy(ROOT / "shaders" / name, out / "shaders" / name)
    for name in art_used():
        if name.startswith(own["art"]):
            shutil.copy(ROOT / "assets/lock" / name, out / "assets/lock" / name)
    shutil.copy(ROOT / "assets/fonts/Cinzel.ttf", out / "assets/fonts/Cinzel.ttf")
    # In the Store's package it lies one folder up.
    shutil.copy(next(p for p in (ROOT / "LICENSE", ROOT.parent / "LICENSE") if p.is_file()), out / "LICENSE")

    picture = ""
    source = Path(look.get("avatar") or "/nonexistent").expanduser()
    if source.is_file() and source.stat().st_size < 20_000_000:
        picture = "avatar" + source.suffix.lower()
        shutil.copy(source, out / picture)
        (out / picture).chmod(0o644)
    values = {
        "edition": "ryoku" if edition == "ryoku" else "sparkfrost",
        "colours": {**own["colours"], **worn.get("colours", {})},
        "shift": worn.get("shift", [1, 0, 0, 0]),
        "zoom": look.get("zoom", 1),
        "font": look.get("font", ""),
        "lang": lang,
        "words": words(lang),
        "name": look.get("name", ""),
        "avatar": picture,
        "frame": look.get("frame") or {},
    }
    kinds = {str: "string", dict: "var", list: "var", int: "real", float: "real"}
    lines = "".join(f"    readonly property {kinds[type(v)]} {k}: {'(' if isinstance(v, dict) else ''}{json.dumps(v, ensure_ascii=False)}{')' if isinstance(v, dict) else ''}\n" for k, v in values.items())
    (out / "common/Look.qml").write_text(f"pragma Singleton\n\nimport QtQuick\n\n// Written by greeter/pack.py.\nQtObject {{\n{lines}}}\n", encoding="utf-8")
    names = sorted(p.name for p in (out / "common").glob("*.qml"))
    (out / "common/qmldir").write_text("".join(("singleton " if "pragma Singleton" in (out / "common" / n).read_text(encoding="utf-8") else "") + f"{n[:-4]} 1.0 {n}\n" for n in names))
    title = "SparkFrost Ryoku" if edition == "ryoku" else "SparkFrost"
    (out / "metadata.desktop").write_text(f"[SddmGreeterTheme]\nName={title}\nDescription=The SparkFrost lock screen at sign-in\nAuthor=BRSDaniel\nVersion=1.0\nType=sddm-theme\nMainScript=Main.qml\nConfigFile=theme.conf\nQtVersion=6\n")
    (out / "theme.conf").write_text("[General]\ntype=color\ncolor=#050505\n")


def main():
    ask = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ask.add_argument("--out", type=Path, default=Path.home() / ".local/share/qylock/themes/sparkfrost")
    ask.add_argument("--look", help="what `ipc call sparkfrost look` says: a file, or - for the input")
    args = ask.parse_args()
    look = json.loads(sys.stdin.read() if args.look == "-" else Path(args.look).read_text(encoding="utf-8")) if args.look else {}
    if args.out.exists():
        if not (args.out / MARK).is_file():
            sys.exit(f"greeter: {args.out} was not made by this; leaving it alone")
    # Whole first, beside the one in use, and only then in its place.
    new = args.out.with_name(args.out.name + ".new")
    if new.exists():
        if not (new / MARK).is_file():
            sys.exit(f"greeter: {new} was not made by this; leaving it alone")
        shutil.rmtree(new)
    new.mkdir(parents=True)
    (new / MARK).write_text("made by greeter/pack.py\n")
    for edition in OWN:
        build(new / edition, edition, look)
    if args.out.exists():
        shutil.rmtree(args.out)
    new.rename(args.out)
    print(args.out)


if __name__ == "__main__":
    main()
