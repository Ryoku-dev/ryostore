#!/usr/bin/env python3
"""Music verbs: the ones the item already carries a script for, and the player waits.

The shipped scripts (innertube.py, lyrics/lyrics.py, japanese-dictionary.py,
study-decks.py, ytmusic_rate.py) answer the same argv the Rust program did, so the
verb runs them instead of keeping a second copy of the logic. They are still called
directly by the item's own services today, so the files stay where they are.
"""
from __future__ import annotations

import contextlib
import os
from pathlib import Path
import socket
import sys
import time

from . import core

PYTHON = sys.executable or "python3"


def _script(relative: str) -> str:
    return str(core.SCRIPTS / relative)


def _carry(relative: str, args, missing_hint: str) -> int:
    script = _script(relative)
    if not os.path.isfile(script):
        return core.fail(f"shima: {missing_hint}", 1)
    if not os.access(script, os.R_OK):
        return core.fail(f"shima: {script} is not readable", 1)
    return core.follow([PYTHON, script, *args])


def lyrics(args):
    """lyrics <title> <artist> <album> <seconds> [requestId] -> one JSON line."""
    return _carry("lyrics/lyrics.py", args, "the lyrics script is not installed with the item")


def innertube(args):
    """innertube <command> [args] -> one JSON line, as the shipped client answers."""
    return _carry("innertube.py", args, "the YouTube Music client script is not installed")


def dictionary(args):
    """japanese-dictionary <command> [args]."""
    return _carry("japanese-dictionary.py", args,
                  "the Japanese dictionary script is not installed")


def study_decks(args):
    """study-decks <list|download> [id]."""
    return _carry("study-decks.py", args, "the study deck script is not installed")


def rate(args):
    """ytmusic-rate <like|unlike|check|setup-request|setup-poll|fetch-liked> [args]."""
    return _carry("ytmusic_rate.py", args, "the rating script is not installed")


def mpv_wait(args):
    """mpv-wait <socket> <reject-file> [seconds=180]: 0 ready, 2 refused, 1 too slow."""
    if len(args) not in (2, 3):
        return core.fail("usage: shima-accel mpv-wait <socket> <reject-file> [seconds]", 2)
    socket_path, reject = args[0], args[1]
    seconds = 180
    if len(args) == 3:
        try:
            seconds = int(args[2])
        except ValueError:
            return core.fail("usage: shima-accel mpv-wait <socket> <reject-file> [seconds]", 2)
    with contextlib.suppress(OSError):
        os.unlink(reject)
    deadline = time.monotonic() + seconds
    while time.monotonic() < deadline:
        try:
            with open(reject, "rb") as handle:
                sys.stdout.buffer.write(handle.read())
                sys.stdout.flush()
            os.unlink(reject)
            return 2
        except FileNotFoundError:
            pass
        except OSError:
            return 1
        probe = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
        try:
            probe.settimeout(0.5)
            probe.connect(socket_path)
            return 0
        except OSError:
            pass
        finally:
            probe.close()
        time.sleep(0.2)
    return 1
