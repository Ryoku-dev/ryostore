#!/usr/bin/env python3
"""Verbs that touch files: __private-file."""
from __future__ import annotations

import mimetypes
import os
from pathlib import Path
import shutil
import sys
import tempfile

from . import core

PREFIX = "helper private file:"


def _err(message: str) -> int:
    return core.fail(f"{PREFIX} {message}", 1)


def _write(path: str) -> int:
    core.write_private(path, sys.stdin.buffer.read())
    return 0


def _copy(source: str, target_path: str) -> int:
    """Stage beside the target, so only a complete copy ever takes its name."""
    src, target = Path(source), Path(target_path)
    if not src.exists():
        return _err(f"nothing to copy: {src.name}")
    core.private_dir(target.parent)
    stage = Path(tempfile.mkdtemp(prefix=".shima-copy-", dir=str(target.parent)))
    staged = stage / "data"
    try:
        if src.is_dir():
            shutil.copytree(src, staged, symlinks=True)
        else:
            shutil.copy2(src, staged, follow_symlinks=False)
        if os.path.lexists(target):
            return _err("copy target already exists or cannot be accessed")
        os.replace(staged, target)
    except (OSError, shutil.Error) as error:
        return _err(str(error))
    finally:
        shutil.rmtree(stage, ignore_errors=True)
    return 0


def _hold(source: str, target_path: str) -> int:
    """Move a removed file aside for Undo, across filesystems too."""
    src, target = Path(source), Path(target_path)
    if target.is_symlink():
        return _err(f"refusing a symlink: {target.name}")
    if not os.path.lexists(src):
        return _err(f"nothing to hold: {src.name}")
    core.private_dir(target.parent)
    shutil.move(str(src), str(target))
    return 0


def _prepare_shelf(directory: str, shots: str) -> int:
    if shots:
        try:
            Path(shots).mkdir(mode=0o755, parents=True, exist_ok=True)
        except OSError:
            pass  # a removed drive must not hide what the shelf already holds
    shelf = core.own_private_dir(directory)
    try:
        handle = os.open(shelf / "state.json", os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
    except FileExistsError:
        return 0
    with os.fdopen(handle, "wb") as store:
        store.write(b"{}")
    return 0


def _prepare_gowall(directory: str) -> int:
    true_bin = shutil.which("true") or "/usr/bin/true"
    target = Path(true_bin).resolve()
    root = Path(directory)
    core.private_dir(root)
    for name in ("kitty", "xdg-open"):
        link = root / name
        try:
            if link.is_symlink() and os.readlink(str(link)) == str(target):
                continue
            if link.exists() or link.is_symlink():
                link.unlink()
            link.symlink_to(str(target))
        except OSError as error:
            return _err(str(error))
    return 0


def _selection(kind: str, path: str) -> int:
    if kind not in ("text", "image"):
        return _err("invalid selection type")
    source = Path(path)
    argv = ["wl-copy"]
    if kind == "image":
        mime, _ = mimetypes.guess_type(source.name)
        if mime:
            argv += ["--type", mime]
    if core.feed(argv, source.read_bytes()):
        return _err("the clipboard refused the data")
    return 0


def private_file(args):
    """__private-file <operation> ...: private output the shell keeps for itself."""
    os.umask(0o077)
    try:
        return _operate(args)
    except OSError as error:
        return _err(str(error))


def _operate(args):
    if not args:
        return _err("missing operation")
    op, rest = args[0], list(args[1:])
    if op == "write":
        if len(rest) != 1:
            return _err("write requires a path")
        return _write(rest[0])
    if op in ("copy", "hold"):
        if len(rest) != 2:
            return _err("copy/hold requires source and target")
        return _copy(*rest) if op == "copy" else _hold(*rest)
    if op == "prepare-shelf":
        if len(rest) != 2:
            return _err("prepare-shelf requires state and screenshot paths")
        return _prepare_shelf(rest[0], rest[1])
    if op == "prepare-gowall":
        if len(rest) != 1:
            return _err("prepare-gowall requires shim directory")
        return _prepare_gowall(rest[0])
    if op == "selection":
        if len(rest) != 2:
            return _err("selection requires type and path")
        return _selection(rest[0], rest[1])
    return _err(f"unknown operation {op!r}")
