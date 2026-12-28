#!/usr/bin/env python3
"""Starting programs: the launcher seam that upstream built into its Go binary.

Every verb here ends in one exec, so the caller sees the program's own exit code.
A launched application gets the session's environment, not the shell's.
"""
from __future__ import annotations

import os
from pathlib import Path
import shutil

from . import core

# Set by the shell for itself: a launched program must not inherit them.
SHELL_ONLY = ("QT_SCALE_FACTOR", "QT_SCALE_FACTOR_ROUNDING_POLICY", "QT_WAYLAND_FORCE_DPI",
              "QT_FONT_DPI", "QT_AUTO_SCREEN_SCALE_FACTOR", "QT_SCREEN_SCALE_FACTORS",
              "GDK_SCALE", "GDK_DPI_SCALE", "QSG_ATLAS_WIDTH", "QSG_ATLAS_HEIGHT",
              "QT_LOGGING_RULES", "QS_DISABLE_CRASH_HANDLER", "MALLOC_CONF", "mesa_glthread",
              "DRIRC_CONFIGDIR")
PRIVATE = ("INIR_SHELL_GPU_POLICY_VARS", "INIR_DISABLE_HOT_RELOAD", "INIR_CLI", "INIR_ACCEL",
           "INIR_BASH_LAUNCHER")
FOLDER_APPS = ("org.gnome.Nautilus", "org.kde.dolphin", "thunar", "nemo", "pcmanfm-qt")
TERMINALS = ("kitty-open", "foot", "alacritty", "konsole", "xterm", "wezterm", "terminal")


def app_env() -> dict:
    env_map = dict(os.environ)
    for key in (*SHELL_ONLY, *PRIVATE, *env_map.get("INIR_SHELL_GPU_POLICY_VARS", "").split()):
        env_map.pop(key, None)
    if env_map.get("DISPLAY"):
        env_map.setdefault("_JAVA_AWT_WM_NONREPARENTING", "1")
    return env_map


def has_command(args):
    """__has-command <program>: exit 0 when PATH has it, 1 when it does not."""
    if len(args) != 1 or not args[0]:
        return core.fail("usage: shima __has-command <program>", 2)
    return 0 if shutil.which(args[0]) else 1


def exec_at(args):
    """__exec-at <dir> <program> [args...]: run it there, inherit this exit code."""
    if len(args) < 2 or not args[1]:
        return core.fail("usage: shima __exec-at <dir> <program> [args...]", 2)
    here = args[0] if os.path.isdir(args[0]) else ""
    env_map = dict(os.environ)
    if here:
        env_map["PWD"] = os.path.abspath(here)
    return core.follow(args[1:], env_map=env_map, cwd=here)


def launch_app(args):
    """__launch-app <description> <dir> <program> [args...]: start it through Ryoku's app launcher."""
    if len(args) < 3 or not args[2]:
        return core.fail("usage: shima __launch-app <description> <dir> <program> [args...]", 2)
    description, directory, command = args[0], args[1], args[2:]
    env_map = app_env()
    # ryoku-host owns how this edition scopes an application.
    seam = ["ryoku-host", "app"] if shutil.which("ryoku-host") else []
    if os.path.isdir(directory):
        os.chdir(directory)
        env_map["PWD"] = os.getcwd()
        if seam:
            seam += ["--cwd", os.getcwd()]
    if seam:
        if description:
            seam += ["--label", description]
        command = [*seam, "--", *command]
    return core.follow(command, env_map=env_map)


def open_directory(args):
    """__open-directory <path>: the folder app the person chose, else the file opener."""
    if len(args) != 1 or not args[0]:
        return core.fail("usage: shima __open-directory <path>", 2)
    value = ""
    if shutil.which("xdg-mime"):
        code, out, _ = core.text(["xdg-mime", "query", "default", "inode/directory"])
        value = out.strip() if code == 0 else ""
    entry = _folder_desktop_id(value)
    if entry and shutil.which("gtk-launch"):
        return core.follow(["gtk-launch", entry, args[0]])
    return core.follow(["xdg-open", args[0]])


def _folder_desktop_id(value: str) -> str:
    """A terminal registered as the folder handler is not a folder app."""
    lower = value.lower()
    if value and not any(token in lower for token in TERMINALS):
        return value[:-8] if lower.endswith(".desktop") else value
    for candidate in FOLDER_APPS:
        for root in ("/usr/share/applications", f"{core.data_dir()}/applications"):
            if Path(root, f"{candidate}.desktop").is_file():
                return candidate
    return ""


def parent_bound(args):
    """__parent-bound <pid> <program> [args...]: die when that pid goes."""
    try:
        parent = int(args[0])
    except (IndexError, ValueError):
        parent = 0
    if parent <= 1 or len(args) < 2 or not args[1]:
        return core.fail("usage: shima __parent-bound <pid> <program> [args...]", 2)
    # Armed before the check, so the parent cannot slip away between the two.
    if not core.pdeathsig():
        return core.fail("shima parent bound: this kernel has no parent-death signal", 1)
    if os.getppid() != parent:
        return 1
    return core.follow(args[1:])
