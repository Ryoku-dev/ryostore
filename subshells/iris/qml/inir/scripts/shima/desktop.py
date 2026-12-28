#!/usr/bin/env python3
"""Session and desktop verbs: the ones Ryoku owns, and the ones Shima must not do.

A ``ryoku`` answer runs the real desktop command with the caller's arguments and
carries its exit code back. A ``none`` answer says one clear line and fails, or
returns the empty result the caller already handles.
"""
from __future__ import annotations

import json
import os
import re
import shutil

from . import core

WHO = "Ryoku owns this"


def _line(what: str) -> int:
    return core.fail(f"shima: {what} ({WHO})", 1)


def _carry(argv, reason: str) -> int:
    if not shutil.which(argv[0]):
        return core.fail(f"shima: {argv[0]} is not available ({reason})", 127)
    return core.follow(argv)


# --------------------------------------------------------------------- session


def power(args):
    """__power <action> [--firmware-setup]: the session belongs to Ryoku."""
    if not args or args[0] not in ("poweroff", "reboot", "suspend", "hibernate") or \
            args[1:] not in ([], ["--firmware-setup"]):
        return core.fail("usage: shima __power <poweroff|reboot|suspend|hibernate>", 2)
    if args[1:]:
        return _line("restarting into the firmware setup is not a Ryoku action")
    return _carry(["ryoku-host", "power", args[0]], "ryoku-host is the desktop's session seam")


def restart(args):
    """restart [-c <root>]: reload the shell the Ryoku way."""
    for name in ("ryoku", "ryoku-shell"):
        if shutil.which(name):
            return core.follow([name, "reload"])
    return core.fail("shima: ryoku reload is not available (Ryoku owns the shell process)", 127)


def ipc(args):
    """ipc <target> [-c root] <function> [args...]: ask the running shell through Ryoku."""
    if args[1:2] and args[1] in ("-c", "--config"):
        args = [args[0], *args[3:]]
    if len(args) < 2:
        return core.fail("usage: shima ipc <target> <function> [args...]", 2)
    return _carry(["ryoku-shell", "ipc", "call", *args], "Ryoku owns the shell IPC socket")


def settings(args):
    """settings / settings-window [--toggle]: Shima's Settings, a window or overlay of the running shell."""
    if args and args[0] not in ("--toggle", "-c"):
        return core.fail(f"shima: settings does not take {args[0]!r}", 2)
    verb = "toggle" if "--toggle" in args else "open"
    return _carry(["ryoku-shell", "ipc", "call", "settings", verb], "ryoku-shell reaches the shell Shima runs in")


def colorpicker(args):
    return _carry(["ryoku-cmd-color-picker", *args], "Ryoku ships the colour picker")


def terminal(args):
    return _carry(["ryoku-terminal", *args], "Ryoku ships the terminal seam")


def record(args):
    """__record-gsr: the flags of upstream's recorder, on Ryoku's (ryoku-cmd-record)."""
    flags, region = set(), ""
    rest = list(args)
    while rest:
        head = rest.pop(0)
        if head in ("--region", "--output") and rest:
            value = rest.pop(0)
            region = value if head == "--region" else region
        elif head in ("--sound", "--fullscreen", "--stop", "--pause", "--resume", "--replay",
                      "--save-replay", "--probe-capabilities"):
            flags.add(head)
        else:
            return core.fail(f"unknown recorder option {head!r}", 2)
    if "--probe-capabilities" in flags:
        core.dump({"videoCodecs": [], "recorder": "ryoku-shell record"})
        return 0
    if flags & {"--replay", "--save-replay"}:
        return _line("Ryoku's recorder has no replay buffer")
    start = ["start"]
    if region:
        geometry = _geometry(region)
        if not geometry:
            return core.fail(f"shima: not a screen region: {region}", 2)
        start += ["--region", "--geometry", geometry]
    else:
        start += ["--fullscreen"]
    if "--sound" in flags:
        start.append("--with-desktop-audio")
    for flag in ("--stop", "--pause", "--resume"):
        if flag in flags:
            return _carry(["ryoku-shell", "record", flag[2:]], WHO)
    # As upstream's: the same key that started a recording stops it.
    if _recorder_pid():
        return _carry(["ryoku-shell", "record", "stop"], WHO)
    return _carry(["ryoku-shell", "record", *start], WHO)


def _geometry(region: str) -> str:
    """slurp's "X,Y WxH" or "WxH+X+Y" as the latter, which the recorder takes."""
    match = re.fullmatch(r"\s*(-?\d+),(-?\d+)\s+(\d+)x(\d+)\s*", region)
    if match:
        x, y, width, height = match.groups()
        return f"{width}x{height}+{x}+{y}"
    return region if re.fullmatch(r"\d+x\d+\+-?\d+\+-?\d+", region) else ""


def _recorder_pid() -> int:
    try:
        with open(f"{core.state_dir()}/ryoku/recorder-status.json", encoding="utf-8") as handle:
            pid = int(json.load(handle)["recorderPid"])
        os.kill(pid, 0)
    except (OSError, ValueError, KeyError, TypeError):
        return 0
    return pid if pid > 0 else 0


def recorder_pids(args):
    """__recorder-gsr-pids: the live recorder's pid, or exit 1 and nothing."""
    pid = _recorder_pid()
    if not pid:
        return 1
    core.say(str(pid))
    return 0


# ------------------------------------------------------------- wallpaper surface


def wallpaper(args):
    """wallpaper <set|import|assign|...>: Ryogami draws the wallpaper."""
    if not args:
        return core.fail("usage: shima wallpaper <set|import|assign|unassign|ui> [path]", 2)
    verb = args[0]
    if verb == "random":
        return core.fail("shima: a random picture from a web board is not a Ryogami action; "
                         "pick it in Ryoku's wallpaper picker", 1)
    return _carry(["ryogami", "wallpaper", verb, *args[1:]], "Ryogami owns the wallpaper surface")


def switchwall(args):
    """switchwall-native: the same, with the caller's own switches explained."""
    if "--noswitch" in args:
        return core.fail("shima: repainting the desktop from a wallpaper is Ryogami's job "
                         f"({WHO})", 1)
    rest = [a for a in args if not a.startswith("--")]
    if not rest:
        return core.fail("usage: shima-accel switchwall-native [--noswitch ...] <picture>", 2)
    return _carry(["ryogami", "wallpaper", "set", rest[-1]], "Ryogami owns the wallpaper surface")


def wallpaper_painter(args):
    """__awww: a second painter would fight Ryogami for the same surface."""
    return core.fail("shima: awww wallpapers are not drawn here; Ryogami paints the desktop "
                     "and plays live pictures itself", 1)


def web_wallpaper(args):
    return core.fail("shima: a web page as the wallpaper needs the wallpaper surface, which "
                     "Ryogami owns", 1)


# ------------------------------------------------------------------ the rest


def hub(args):
    return core.fail("shima: families, themes and widgets come from the Ryostore "
                     "(ryostore, ryoku-shell hub open), not from an upstream checkout", 1)


def update(args):
    return core.fail("shima: this item updates through the Store (ryostore) and the desktop "
                     "through ryoku update", 1)


def webengine(args):
    return core.fail("shima: Qt WebEngine is a package (ryoku-host pkg install qt6-webengine); "
                     "install it in Ryoku Settings", 1)


def welcome(args):
    return _carry(["ryoku-shell", "ipc", "call", "welcome", "open"], "ryoku-shell reaches the shell Shima runs in")


def kill_dialog(args):
    return core.fail("shima: the close confirmation is drawn by the shell itself "
                     "(its closeConfirm surface)", 1)


def service(args):
    return core.fail("shima: the shell runs as ryoku-shell.service; restart it with ryoku reload", 1)


def compositor_settings(args):
    """__compositor-settings: the whole surface, reads included, is Ryoku's."""
    return core.fail("shima: compositor settings come from ryoku wm and Ryoku Settings, so"
                     " this item reads and writes none of them", 1)


def jay_config(args):
    return core.fail("shima: Jay is not a Ryoku compositor (see ryoku wm list)", 1)


def dev_reload(args):
    return core.fail("shima: hot reload watches an iNiR checkout; a Store item is unpacked "
                     "read-only, so there is nothing to watch", 1)


def xembed_proxy(args):
    return core.fail("shima: the tray is Ryoku's (ryoku-shell tray, the tray.* calls); "
                     "xembedsniproxy is not started here", 1)


def privileged_gui(args):
    return core.fail("shima: an item may not escalate to root; Ryoku asks polkit for that", 1)


def keyring_unlock(args):
    return core.fail("shima: the sign-in keyring is Ryoku's policy (ryoku keyring, "
                     "Settings > Accounts); nothing needs unlocking under its default", 1)


def switch_family(args):
    """This item is one family; Ryoku switches subshells itself."""
    return core.fail("shima switch-family: Ryoku switches desktops (Settings > Subshells)", 1)
