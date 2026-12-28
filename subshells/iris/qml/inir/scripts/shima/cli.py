#!/usr/bin/env python3
"""Verb table for the ``inir`` program: the verbs upstream asked of its Go binary."""
from __future__ import annotations

import importlib
import os
import sys

from . import core

# verb -> (module inside this package, function). One import per call.
TABLE = {
    "__has-command": ("launch", "has_command"),
    "__exec-at": ("launch", "exec_at"),
    "__launch-app": ("launch", "launch_app"),
    "__parent-bound": ("launch", "parent_bound"),
    "__open-directory": ("launch", "open_directory"),
    "__launch-privileged-gui": ("desktop", "privileged_gui"),
    "__private-file": ("files", "private_file"),
    "__keyring-lookup": ("keys", "keyring_lookup"),
    "__keyring-unlock": ("desktop", "keyring_unlock"),
    "__clipboard-copy": ("clip", "clipboard_copy"),
    "__cliphist": ("clip", "cliphist"),
    "__media-probe": ("media", "probe"),
    "__media-with-cookies": ("media", "with_cookies"),
    "__media-browser-key": ("media", "browser_key"),
    "__yt-dlp": ("media", "yt_dlp"),
    "__record-voice": ("voice", "record_voice"),
    "__recognize-music": ("voice", "recognize_music"),
    "__ocr": ("media", "ocr"),
    "__window-capture": ("capture", "window_capture"),
    "__record-gsr": ("desktop", "record"),
    "__recorder-gsr-pids": ("desktop", "recorder_pids"),
    "__set-avatar": ("profile", "set_avatar"),
    "__ai-request": ("ai", "request"),
    "__gemini-translate": ("ai", "gemini_translate"),
    "__latency-monitor": ("net", "latency_monitor"),
    "__network-details": ("net", "network_details"),
    "hotspot": ("net", "hotspot"),
    "__ani-detect": ("anime", "detect"),
    "__ani-find": ("anime", "find"),
    "__ani-run": ("anime", "run"),
    "__anime-cover": ("anime", "cover"),
    "__plugin-entries": ("plugins", "entries"),
    "cli": ("widgets", "cli"),
    "__package-catalog": ("store", "catalog"),
    "__package-terminal": ("store", "terminal"),
    "__easyeffects-eq": ("store", "easyeffects_eq"),
    "__power": ("desktop", "power"),
    "__awww": ("desktop", "wallpaper_painter"),
    "__web-wallpaper-runner": ("desktop", "web_wallpaper"),
    "__web-wallpaper-stop": ("desktop", "web_wallpaper"),
    "__xembed-proxy": ("desktop", "xembed_proxy"),
    "__compositor-settings": ("desktop", "compositor_settings"),
    "ipc": ("desktop", "ipc"),
    "restart": ("desktop", "restart"),
    "settings": ("desktop", "settings"),
    "settings-window": ("desktop", "settings"),
    "wallpaper": ("desktop", "wallpaper"),
    "colorpicker": ("desktop", "colorpicker"),
    "terminal": ("desktop", "terminal"),
    "hub": ("desktop", "hub"),
    "update": ("desktop", "update"),
    "webengine": ("desktop", "webengine"),
    "welcome": ("desktop", "welcome"),
    "kill-dialog": ("desktop", "kill_dialog"),
    "service": ("desktop", "service"),
}


# The anime player names the launcher and the player through these, by symlink.
SHIMS = {"rofi": ("anime", "menu"), "inir-mpv": ("anime", "player")}


def main(argv=None):
    argv = list(sys.argv[1:] if argv is None else argv)
    name = os.path.basename(sys.argv[0])
    where = SHIMS.get(name)
    if where is not None:
        args = argv
    else:
        if not argv:
            sys.stderr.write("usage: shima <verb> [args...]\n")
            return 2
        verb, args = argv[0], argv[1:]
        where = TABLE.get(verb)
        # "inir settings open" names the shell's own target; bare or with flags it is the verb.
        if verb in ("settings", "welcome") and args and not args[0].startswith("-"):
            where = None
        # "inir <target> <function> ..." is a call into the running shell.
        if where is None and args and not verb.startswith(("-", "_")):
            where, args = TABLE["ipc"], argv
        if where is None:
            sys.stderr.write(f"shima: this build has no helper verb {verb!r}\n")
            return 2
    module, name = where
    handler = getattr(importlib.import_module(f".{module}", __package__), name)
    try:
        return int(handler(args) or 0)
    except core.MissingProgram as error:
        return core.missing(error.program)
    except BrokenPipeError:
        return 0
    except KeyboardInterrupt:
        return 1
    except OSError as error:
        sys.stderr.write(f"shima: {error.strerror or error}\n")
        return 1
