#!/usr/bin/env python3
"""Window images for the switcher: niri's screenshot-window, or grim on foreign ids.

Niri also puts every window shot on the clipboard, so the selection is saved first,
put back after each shot and the shots are dropped from the clipboard history.
"""
from __future__ import annotations

import fcntl
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import sys
import signal
import tempfile
import time

from . import core

FOREIGN = re.compile(r"^[A-Za-z0-9_-]+$")
END = b"\x00\x00\x00\x00IEND\xaeB\x60\x82"


class _Stopped(Exception):
    pass


# Ryoku keeps the clipboard history; the shell's own cliphist commands read it.
CLIPHIST = [sys.executable, str(Path(__file__).parents[2] / "services/deferred/ryoku-cliphist")]

def window_capture(args):
    """__window-capture <niri|foreign> <dir> [ids...|--all]: window-<id>.png and `captured <id>`."""
    if len(args) < 2 or not args[1] or args[0] not in ("niri", "foreign"):
        return core.fail("usage: shima __window-capture <niri|foreign> <dir> [ids...|--all]", 2)
    directory = Path(args[1])
    directory.mkdir(mode=0o755, parents=True, exist_ok=True)

    def stop(signum, frame):
        raise _Stopped

    signal.signal(signal.SIGTERM, stop)
    try:
        return (_niri if args[0] == "niri" else _foreign)(directory, args[2:])
    except _Stopped:
        return 1


def _whole_png(path: Path) -> bool:
    """The header shows before the compositor has written the rest."""
    try:
        data = path.read_bytes()
    except OSError:
        return False
    return data.startswith(b"\x89PNG") and data.endswith(END)


def _staging(directory: Path, ident: str) -> Path:
    handle, name = tempfile.mkstemp(prefix=f".window-{ident}-", suffix=".part.png", dir=directory)
    os.close(handle)
    os.unlink(name)
    return Path(name)


def _foreign(directory: Path, pairs) -> int:
    if not shutil.which("grim"):
        return core.missing("grim")
    for pair in pairs:
        number, _, ident = pair.partition("=")
        if not number.isdigit() or not FOREIGN.match(ident):
            continue
        staged = _staging(directory, number)
        try:
            if core.run(["grim", "-l", "1", "-T", ident, str(staged)], timeout=5)[0] == 0 \
                    and _whole_png(staged):
                os.replace(staged, directory / f"window-{number}.png")
                core.say(f"captured {number}")
        finally:
            staged.unlink(missing_ok=True)
    return 0


def _paste(*args) -> bytes | None:
    code, out, _ = core.run(["wl-paste", *args], timeout=5)
    return out if code == 0 else None


def _mime() -> str:
    offered = (_paste("-l") or b"").decode("utf-8", "replace").split()
    for wanted in ("text/plain;charset=utf-8", "text/plain", "UTF8_STRING", "image/png"):
        if wanted in offered:
            return wanted
    return offered[0] if offered else ""


def _restore(mime: str, saved: bytes, shots: set) -> None:
    """Only while the selection still holds one of our shots: a newer copy wins."""
    current = _paste("--no-newline", "--type", "image/png")
    if current is None or hashlib.sha256(current).digest() not in shots:
        return
    if mime:
        core.feed(["wl-copy", "--type", mime], saved)
    else:
        core.run(["wl-copy", "--clear"], timeout=5)


def _newest(listing: bytes) -> int:
    head = listing.split(b"\t", 1)[0]
    return int(head) if head.isdigit() else 0


def _forget(before: int, shots: set) -> None:
    listing = core.run([*CLIPHIST, "list"], timeout=5)[1]
    for entry in listing.splitlines()[:100]:
        if _newest(entry) <= before:
            break
        data = core.run([*CLIPHIST, "decode"], stdin=entry + b"\n", timeout=5)[1]
        if hashlib.sha256(data).digest() in shots:
            core.run([*CLIPHIST, "delete"], stdin=entry + b"\n", timeout=5)


def _niri(directory: Path, wanted) -> int:
    for program in ("niri", "wl-paste", "wl-copy"):
        if not shutil.which(program):
            return core.missing(program)
    code, out, _ = core.run(["niri", "msg", "-j", "windows"], timeout=5)
    try:
        ids = [str(int(window["id"])) for window in json.loads(out)] if code == 0 else None
    except (ValueError, KeyError, TypeError):
        ids = None
    if ids is None:
        return core.fail("shima window previews: the window list did not parse", 1)
    if wanted and "--all" not in wanted:
        ids = [ident for ident in ids if ident in wanted]
    if not ids:
        return 0
    # The clipboard watcher reads this marker and keeps the shots out of the history.
    marker = Path(core.runtime_dir()) / f"inir-window-preview-capture-{os.getuid()}"
    core.private_dir(marker.parent)
    lock = os.open(f"{marker}.lock", os.O_CREAT | os.O_RDWR | os.O_NOFOLLOW, 0o600)
    try:
        fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
    except OSError:
        os.close(lock)
        return core.fail("shima window previews: window preview capture already active", 1)
    mime = _mime()
    saved = _paste("--no-newline", "--type", mime) if mime else b""
    if saved is None:
        os.close(lock)
        # Never replace a selection whose bytes we could not keep.
        return core.fail("shima window previews: the clipboard could not be saved", 1)
    before = _newest(core.run([*CLIPHIST, "list"], timeout=5)[1])
    shots, captured = set(), []
    try:
        core.write_private(marker, f"{os.getpid()}\n".encode())
        for ident in ids:
            staged = _staging(directory, ident)
            try:
                if core.run(["niri", "msg", "action", "screenshot-window", "--id", ident,
                             "--path", str(staged)], timeout=5)[0]:
                    continue
                for _ in range(40):
                    if _whole_png(staged):
                        break
                    time.sleep(0.05)
                if _whole_png(staged):
                    shots.add(hashlib.sha256(staged.read_bytes()).digest())
                    _restore(mime, saved, shots)
                    os.replace(staged, directory / f"window-{ident}.png")
                    captured.append(ident)
            finally:
                staged.unlink(missing_ok=True)
    finally:
        if shots:
            for pause in (0.5, 0.3):
                time.sleep(pause)
                _forget(before, shots)
            _restore(mime, saved, shots)
        marker.unlink(missing_ok=True)
        os.close(lock)
    for ident in captured:
        core.say(f"captured {ident}")
    return 0 if captured else core.fail("shima window previews: no window preview captured", 1)
