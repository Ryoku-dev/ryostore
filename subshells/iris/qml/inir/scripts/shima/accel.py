#!/usr/bin/env python3
"""Verb table for the ``inir-accel`` program: the verbs upstream asked of its Rust binary."""
from __future__ import annotations

import importlib
import sys

from . import core

TABLE = {
    "thumbgen": ("wallpaper", "thumbgen"),
    "thumbgen-one": ("wallpaper", "thumbgen_one"),
    "thumbgen-check": ("wallpaper", "thumbgen_check"),
    "video-still-native": ("wallpaper", "video_still"),
    "video-playback-native": ("wallpaper", "video_playback"),
    "wallpaper-paths": ("wallpaper", "paths"),
    "scan-wallpaper-folders": ("wallpaper", "scan_folders"),
    "switchwall-native": ("desktop", "switchwall"),
    "niri-config": ("theme", "niri_config"),
    "niri-keybinds": ("theme", "niri_keybinds"),
    "jay-config": ("desktop", "jay_config"),
    "preset-publish": ("theme", "preset_publish"),
    "cava-config": ("theme", "cava_config"),
    "washi": ("washi", "main"),
    "applycolor-native": ("theme", "app_colouring"),
    "app-target-native": ("theme", "app_colouring"),
    "system24-themegen": ("theme", "app_colouring"),
    "sync-system-fonts-native": ("theme", "system_fonts"),
    "icon-theme": ("theme", "icon_theme"),
    "ini-set": ("theme", "ini_set"),
    "lyrics": ("music", "lyrics"),
    "innertube": ("music", "innertube"),
    "ytmusic-rate": ("music", "rate"),
    "japanese-dictionary": ("music", "dictionary"),
    "study-decks": ("music", "study_decks"),
    "mpv-wait": ("music", "mpv_wait"),
    "transcribe-audio": ("voice", "transcribe"),
    "camera-snapshot": ("devices", "camera"),
    "usb-snapshot": ("devices", "usb"),
    "detect-sensors": ("devices", "sensors"),
    "screen-time-history": ("devices", "screen_time"),
    "keyboard-lock-daemon": ("devices", "keyboard_locks"),
    "game-performance-monitor": ("gameperf", "game_monitor"),
    "find-regions": ("regions", "find_regions"),
    "region": ("regions", "least_busy"),
    "osk-layout-labels": ("osk", "layout_labels"),
    "osk-type": ("osk", "type_keys"),
    "switch-family": ("desktop", "switch_family"),
    "scan-plugins": ("plugins", "scan"),
    "add-plugin": ("plugins", "add"),
    "discover-provider-models": ("ai", "provider_models"),
    "dev-hot-reload": ("desktop", "dev_reload"),
    "clipboard-store": ("clip", "clipboard_store"),
}


def main(argv=None):
    argv = list(sys.argv[1:] if argv is None else argv)
    if not argv:
        sys.stderr.write("usage: shima-accel <verb> [args...]\n")
        return 2
    verb, args = argv[0], argv[1:]
    where = TABLE.get(verb)
    if where is None:
        sys.stderr.write(f"shima: this build has no accel verb {verb!r}\n")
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
        sys.stderr.write(f"shima {verb}: {error.strerror or error}\n")
        return 1
