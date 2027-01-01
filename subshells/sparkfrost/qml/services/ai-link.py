#!/usr/bin/env python3
"""Ties Claude Code and Codex to SparkFrost, or unties them.

    ai-link.py state
    ai-link.py on|off claude|codex

Adds our lines to the program's own hooks (~/.claude/settings.json or
~/.codex/hooks.json) and takes only those out again. The file as it was stays
beside it once, as <name>.before-sparkfrost. One that is not JSON we can read
is left alone. Prints {"claude": "on" | "off" | "none" | "broken", ...}.
"""

import json
import os
import shutil
import sys
import tempfile
from pathlib import Path

HOME = Path.home()
HERE = Path(__file__).resolve().parent / "ai-hook.py"
KEPT = Path(os.environ.get("XDG_DATA_HOME") or HOME / ".local/share") / "sparkfrost/ai-hook.py"
FILES = {
    "claude": Path(os.environ.get("CLAUDE_CONFIG_DIR") or HOME / ".claude") / "settings.json",
    "codex": Path(os.environ.get("CODEX_HOME") or HOME / ".codex") / "hooks.json",
}
EVENTS = ("PermissionRequest", "UserPromptSubmit", "Stop", "SessionEnd")
MARK = "sparkfrost/ai-hook.py"


def read(path):
    if not path.exists():
        return {}
    data = json.loads(path.read_text(encoding="utf-8") or "{}")
    if not isinstance(data, dict) or not isinstance(data.get("hooks", {}), dict):
        raise ValueError("not a settings file")
    if not all(isinstance(v, list) for v in data.get("hooks", {}).values()):
        raise ValueError("hooks that are no lists")
    return data


def seen(path):
    return path.read_bytes() if path.exists() else None


def ours(hook):
    return isinstance(hook, dict) and MARK in str(hook.get("command", ""))


def tied(data):
    return any(ours(h) for groups in data.get("hooks", {}).values() if isinstance(groups, list) for g in groups if isinstance(g, dict) for h in (g.get("hooks") or []))


def untie(data):
    hooks = data.get("hooks", {})
    for event in list(hooks):
        if not isinstance(hooks[event], list):
            continue
        left = []
        for group in hooks[event]:
            if isinstance(group, dict) and any(ours(h) for h in group.get("hooks") or []):
                group = dict(group, hooks=[h for h in group["hooks"] if not ours(h)])
                if not group["hooks"]:
                    continue
            left.append(group)
        if left:
            hooks[event] = left
        else:
            del hooks[event]
    if "hooks" in data and not hooks:
        del data["hooks"]


# Claude Code may wait a day for you; Codex is left at its usual ten minutes.
def waits(who):
    return 86400 if who == "claude" else 600


def old(data, who):
    """Tied by an earlier SparkFrost, which gave up sooner."""
    return any(ours(h) and h.get("timeout") != waits(who) for g in data.get("hooks", {}).get("PermissionRequest", []) if isinstance(g, dict) for h in (g.get("hooks") or []))


def tie(data, who):
    untie(data)
    # Gone with the shell one day: then the line does nothing.
    command = f"[ -f '{KEPT}' ] || exit 0; exec python3 '{KEPT}' {who}"
    for event in EVENTS:
        hook = {"type": "command", "command": command, "timeout": waits(who) if event == "PermissionRequest" else 3}
        data.setdefault("hooks", {}).setdefault(event, []).append({"hooks": [hook]})


def write(path, data, was):
    # Through a link to where it leads; whole or not at all.
    path = Path(os.path.realpath(path))
    path.parent.mkdir(parents=True, exist_ok=True)
    before = path.with_name(path.name + ".before-sparkfrost")
    if path.exists() and not before.exists():
        shutil.copy2(path, before)
    handle, name = tempfile.mkstemp(dir=path.parent, prefix=".sparkfrost-")
    try:
        with os.fdopen(handle, "w", encoding="utf-8") as out:
            json.dump(data, out, indent=2, ensure_ascii=False)
            out.write("\n")
        os.chmod(name, path.stat().st_mode & 0o777 if path.exists() else 0o600)
        if seen(path) != was:
            raise ValueError("it was changed meanwhile; try again")
        os.replace(name, path)
    except BaseException:
        os.unlink(name)
        raise


def keep():
    if not KEPT.exists() or KEPT.read_bytes() != HERE.read_bytes():
        KEPT.parent.mkdir(parents=True, exist_ok=True)
        part = KEPT.with_name(".ai-hook.part")
        shutil.copyfile(HERE, part)
        os.chmod(part, 0o644)
        os.replace(part, KEPT)


def main():
    do, who = (sys.argv + ["", ""])[1:3]
    if do in ("on", "off") and who in FILES:
        try:
            was = seen(FILES[who])
            data = read(FILES[who])
            if do == "on":
                keep()
                tie(data, who)
                write(FILES[who], data, was)
            elif tied(data):
                untie(data)
                write(FILES[who], data, was)
        except (ValueError, OSError) as why:
            print(why, file=sys.stderr)
    state = {}
    for name, path in FILES.items():
        try:
            was = seen(path)
            data = read(path)
            if old(data, name):
                keep()
                tie(data, name)
                write(path, data, was)
            state[name] = "on" if tied(data) else "off" if path.parent.exists() else "none"
        except (ValueError, OSError):
            state[name] = "broken"
    if "on" in state.values():
        keep()
    print(json.dumps(state))


if __name__ == "__main__":
    main()
