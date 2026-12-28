#!/usr/bin/env python3
"""Media verbs: probing, playback, recording, capture and text from a screenshot."""
from __future__ import annotations

import os
import time
from pathlib import Path
import shutil

from . import core

BROWSER_PROFILES = (
    ".mozilla/firefox", ".config/google-chrome", ".config/chromium", ".config/BraveSoftware",
    ".config/vivaldi", ".config/opera", ".config/microsoft-edge", ".zen", ".librewolf",
    ".floorp", ".waterfox",
)


def yt_dlp_path() -> str:
    """The account's yt-dlp, preferring the managed copy the item keeps."""
    managed = f"{core.data_dir()}/inir/yt-dlp/yt-dlp"
    if os.access(managed, os.X_OK):
        return managed
    return shutil.which("yt-dlp")


def yt_dlp(args):
    """__yt-dlp <args...>: one argv list, no shell, the caller's own arguments."""
    program = yt_dlp_path()
    if not program:
        return core.fail("YT Music runtime: yt-dlp is unavailable", 127)
    return core.follow([program, *args])


def probe(args):
    """__media-probe <browser|browsers|mpv-mpris|ytmusic>: the answer is in the exit code."""
    if len(args) != 1:
        return 2
    which = args[0]
    if which == "browser":
        code = 0
        if not shutil.which("plasma-browser-integration-host"):
            code += 1
        if not shutil.which("wtype"):
            code += 10
        return code
    if which == "browsers":
        root = Path(core.home())
        for name in BROWSER_PROFILES:
            profile = root / name
            if profile.is_dir() and not profile.is_symlink():
                core.say(str(profile))
        return 0
    if which == "mpv-mpris":
        if not (Path("/usr/lib/mpv-mpris/mpris.so")).is_file():
            return 1
        for installed in ("/etc/mpv/scripts/mpris.so",
                          f"{core.config_dir()}/mpv/scripts/mpris.so"):
            if os.path.lexists(installed):
                return 1
        return 0
    if which == "ytmusic":
        absent = []
        program = yt_dlp_path()
        if not program:
            absent.append("yt-dlp>=2025.11.12")
        else:
            code, out, _ = core.text([program, "--help"], timeout=15)
            if code or "--js-runtimes" not in out:
                absent.append("yt-dlp>=2025.11.12")
        for program in ("mpv", "deno"):
            if not shutil.which(program):
                absent.append(program)
        if absent:
            return core.fail(" ".join(absent), 1)
        core.say(yt_dlp_path())
        return 0
    return 2


def with_cookies(args):
    """__media-with-cookies <jar> <copy> mpv [args...]: copy the jar privately, then play."""
    if len(args) < 3 or args[2] != "mpv":
        return core.fail("usage: shima __media-with-cookies <cookies> <copy> mpv [args...]", 2)
    source, target = Path(args[0]), Path(args[1])
    try:
        with open(source, "rb") as handle:
            jar = handle.read()
    except OSError as error:
        return core.fail(f"shima media cookies: {error.strerror or error}", 1)
    try:
        core.write_private(target, jar, 0o600)
    except OSError as error:
        return core.fail(f"shima media cookies: {error.strerror or error}", 1)
    player = shutil.which(args[2])
    if not player:
        return core.missing(args[2])
    # The copy, never the cookie file's own path, reaches the player's argument list.
    return core.follow([player, *args[3:]])


def browser_key(args):
    """__media-browser-key <windowId> <p|n> <niri|socket>: typed keys, no compositor call."""
    if len(args) != 3 or args[1] not in ("p", "n") or args[2] not in ("niri", "socket"):
        return core.fail("usage: shima __media-browser-key <windowId> <p|n> <niri|socket>", 2)
    if not args[0].isdigit():
        return core.fail("usage: shima __media-browser-key <windowId> <p|n> <niri|socket>", 2)
    if not shutil.which("wtype"):
        return core.missing("wtype")
    if args[2] == "niri":
        code, _, _ = core.run(["niri", "msg", "action", "focus-window", "--id", args[0]],
                              timeout=5)
        if code:
            return 1
    time.sleep(0.08)
    code, _, _ = core.run(["wtype", "-M", "shift", "-k", args[1]], timeout=5)
    time.sleep(0.05)
    return 1 if code else 0


def ocr(args):
    """__ocr <png> [language]: the shipped reader, which fetches a missing language model."""
    script = core.SCRIPTS / "ocr-runner.sh"
    if not args or len(args) > 2:
        return core.fail("OCR input image is missing", 2)
    os.umask(0o077)
    # Its upscaled copy of the screenshot goes to a private folder, not to /tmp.
    env_map = {**os.environ, "TMPDIR": str(core.own_private_dir(Path(core.runtime_dir()) / "shima"))}
    return core.follow(["bash", str(script), *args], env_map=env_map)
