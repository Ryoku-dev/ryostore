#!/usr/bin/env python3
"""Custom widget catalogue: what the shell may load, and the reload handshake."""
from __future__ import annotations

import fcntl
import hashlib
import json
import os
import re
import shutil
import tempfile
from pathlib import Path

from . import core

USAGE, CONFLICT, INTEGRITY, UNKNOWN = 2, 3, 6, 7
NAME = re.compile(r"^[A-Za-z0-9][A-Za-z0-9_-]{0,63}$")
CREATE = re.compile(r"^[a-z][a-z0-9-]{0,63}$")
NONCE = re.compile(r"^[0-9]{1,20}$")
UNDO = re.compile(r"^\.local-undo-[A-Za-z0-9_]+$")  # mkdtemp draws "_" too
SESSION = re.compile(r"^p([1-9][0-9]*)-([0-9]+)-[0-9]{1,20}$")
LIMIT = 1 << 20


def widgets_root() -> Path:
    return Path(core.config_dir()) / "inir" / "widgets"


def _lock():
    root = widgets_root()
    root.mkdir(mode=0o755, parents=True, exist_ok=True)
    handle = open(root / ".lock", "w")
    fcntl.flock(handle, fcntl.LOCK_EX)
    return handle


def _start_time(pid: str) -> str:
    fields = Path(f"/proc/{pid}/stat").read_text().rsplit(")", 1)[-1].split()
    return fields[19]


def _session_dir(pid: str, nonce: str) -> Path:
    if not pid.isdigit() or int(pid) <= 0 or not NONCE.match(nonce):
        raise _Error(USAGE, "invalid widget loader identity")
    try:
        start = _start_time(pid)
    except OSError:
        raise _Error(UNKNOWN, f"widget loader is gone: {pid}")
    base = Path(core.runtime_dir()) / "shima" / "widget-sessions"
    core.private_dir(base)
    for folder in base.iterdir():
        match = SESSION.match(folder.name)
        if not match or not folder.is_dir():
            continue
        try:
            if _start_time(match.group(1)) != match.group(2):
                shutil.rmtree(folder, ignore_errors=True)
        except OSError:
            shutil.rmtree(folder, ignore_errors=True)
    session = base / f"p{pid}-{start}-{nonce}"
    session.mkdir(mode=0o700, exist_ok=True)
    return session


class _Error(Exception):
    def __init__(self, code: int, message: str):
        super().__init__(message)
        self.code = code


def _manifest_bytes(path: Path) -> bytes:
    if path.is_symlink():
        raise _Error(INTEGRITY, "manifest is not a regular file within 1 MiB")
    info = path.stat()
    if not os.path.isfile(path) or info.st_size > LIMIT:
        raise _Error(INTEGRITY, "manifest is not a regular file within 1 MiB")
    return path.read_bytes()


def _revision(folder: Path, body: bytes) -> str:
    # shortcut: the Hub's own package digest is not ported, so the revision is
    # this folder's identity plus its manifest bytes.
    info = folder.stat()
    seed = f"{info.st_dev}:{info.st_ino}:{int(info.st_ctime_ns)}:{body!r}"
    return hashlib.sha256(seed.encode()).hexdigest()


def _load_valid(session: Path, item: dict) -> bool:
    load = Path(item.get("load", ""))
    parent = load.parent
    return (load.name == item.get("id") and parent.parent == session
            and parent.name.startswith("g-")
            and os.path.islink(load) and os.readlink(load) == item.get("dir"))


def _entry(folder: Path, session: Path, body: bytes) -> dict:
    return {"id": folder.name, "dir": str(folder), "load": "",
            "manifest": json.loads(body), "revision": _revision(folder, body),
            "managed": False}


def _scan(pid: str, nonce: str, force: bool) -> dict:
    result = {"entries": [], "issues": []}
    session = _session_dir(pid, nonce)
    previous = {}
    try:
        old = json.loads((session / "state.json").read_text())
        previous = {item["id"]: item for item in old.get("entries", [])}
    except (OSError, ValueError, KeyError, TypeError):
        pass
    root = widgets_root()
    generation: Path | None = None
    staged: Path | None = None
    folders = sorted(root.iterdir()) if root.is_dir() else []
    try:
        for folder in folders:
            if folder.name.startswith(".") or not folder.is_dir():
                continue
            try:
                body = _manifest_bytes(folder / "widget.json")
            except OSError:
                continue
            except _Error as error:
                if error.code != INTEGRITY:
                    raise
                result["issues"].append(f"{folder.name}: {error}")
                continue
            if not NAME.match(folder.name) or folder.name in ("constructor", "prototype"):
                result["issues"].append(f"{folder.name}: invalid widget id or manifest")
                continue
            try:
                item = _entry(folder, session, body)
                if not isinstance(item["manifest"], dict):
                    raise ValueError("not an object")
            except ValueError:
                result["issues"].append(f"{folder.name}: invalid widget id or manifest")
                continue
            old = previous.get(item["id"])
            if not force and old and old.get("revision") == item["revision"] \
                    and old.get("dir") == item["dir"] and _load_valid(session, old):
                item["load"] = old["load"]
            else:
                if staged is None:
                    staged = Path(tempfile.mkdtemp(prefix="g-", dir=str(session)))
                link = staged / item["id"]
                link.symlink_to(item["dir"], target_is_directory=True)
                item["load"] = str(link)
            result["entries"].append(item)
        core.write_private(session / "state.json",
                           (json.dumps(result) + "\n").encode())
        staged = None
    finally:
        if staged is not None:
            shutil.rmtree(staged, ignore_errors=True)
    return result


def _file_name(name: str) -> bool:
    return bool(name) and name not in (".", "..") and os.path.basename(name) == name \
        and not set(name) & set("\\\x00\r\n")


def _publish(id: str, fill) -> None:
    if not CREATE.match(id) or id in ("constructor", "prototype"):
        raise _Error(USAGE, "widget id: lowercase letters, digits and dashes,"
                            " starting with a letter")
    root = widgets_root()
    root.mkdir(mode=0o755, parents=True, exist_ok=True)
    if (root / id).exists():
        raise _Error(CONFLICT, f"{id} already exists; preserved")
    stage = Path(tempfile.mkdtemp(prefix=".local-create-", dir=str(root)))
    try:
        fill(stage)
        stage.chmod(0o755)
        os.rename(stage, root / id)
    finally:
        shutil.rmtree(stage, ignore_errors=True)


def _create(id: str, manifest: str, source: str, templates: list) -> None:
    try:
        main = json.loads(manifest).get("main")
    except (ValueError, AttributeError):
        raise _Error(USAGE, "invalid widget scaffold manifest")
    if not isinstance(main, str) or not _file_name(main) or not main.endswith(".qml"):
        raise _Error(USAGE, "invalid widget scaffold manifest")
    for path in templates:
        if not os.path.isfile(path):
            raise _Error(UNKNOWN, f"no such file: {path}")

    def fill(stage: Path) -> None:
        for template in templates:
            name = os.path.basename(template)
            if not _file_name(name) or name in (main, "widget.json") \
                    or not name.endswith(".qml"):
                raise _Error(USAGE, "invalid face template")
            shutil.copyfile(template, stage / name)
        (stage / "widget.json").write_text(manifest + "\n")
        (stage / main).write_text(source)

    _publish(id, fill)


def _example(source: str) -> None:
    if not os.path.isdir(source):
        raise _Error(UNKNOWN, f"no such widget: {source}")

    def fill(stage: Path) -> None:
        copied = stage / "example"
        shutil.copytree(source, copied)
        if not (copied / "widget.json").is_file():
            raise _Error(INTEGRITY, "example widget manifest missing")
        for item in copied.iterdir():
            shutil.move(str(item), stage / item.name)
        copied.rmdir()

    _publish("example-widget", fill)


def _remove(id: str) -> dict:
    if not NAME.match(id):
        raise _Error(USAGE, "invalid widget id")
    root = widgets_root()
    target = root / id
    if not target.is_dir() or not (target / "widget.json").is_file():
        raise _Error(UNKNOWN, f"{id} is not a widget")
    held = Path(tempfile.mkdtemp(prefix=".local-undo-", dir=str(root)))
    try:
        (held / "id").write_text(id)
        shutil.move(str(target), held / "widget")
    except OSError:
        shutil.rmtree(held, ignore_errors=True)
        raise
    return {"managed": False, "undo": held.name}


def _finish(id: str, token: str, restore: bool) -> None:
    if not NAME.match(id) or not UNDO.match(token):
        raise _Error(USAGE, "invalid widget undo token")
    root = widgets_root()
    held = root / token
    info = held.lstat()
    if not held.is_dir() or info.st_mode & 0o077:
        raise _Error(INTEGRITY, "invalid widget undo directory")
    if (held / "id").read_text() != id:
        raise _Error(INTEGRITY, "widget undo identity changed")
    if restore:
        if (root / id).exists():
            raise _Error(CONFLICT, f"{id} already exists; preserved")
        shutil.move(str(held / "widget"), root / id)
    shutil.rmtree(held, ignore_errors=True)


def cli(args):
    """cli widgets <scan|create|example|remove|restore|discard|--probe> …, cli maker-hub …"""
    if args[:1] == ["maker-hub"]:
        from . import makerhub  # it imports this module
        return makerhub.cli(args[1:])
    if not args or args[0] != "widgets":
        return core.fail("shima cli: only widgets; Ryoku updates the shell and its runtime", USAGE)
    rest = args[1:]
    if rest == ["--probe"]:
        core.say("widgets-v1")
        return 0
    handle = None
    try:
        handle = _lock()
        if len(rest) == 4 and rest[0] == "scan" and rest[3] in ("refresh", "reload"):
            core.dump(_scan(rest[1], rest[2], rest[3] == "reload"))
        elif len(rest) >= 4 and rest[0] == "create":
            _create(rest[1], rest[2], rest[3], rest[4:])
            core.dump({})
        elif len(rest) == 2 and rest[0] == "example":
            _example(rest[1])
            core.dump({})
        elif len(rest) == 2 and rest[0] == "remove":
            core.dump(_remove(rest[1]))
        elif len(rest) == 3 and rest[0] in ("restore", "discard"):
            _finish(rest[1], rest[2], rest[0] == "restore")
            core.dump({})
        else:
            return core.fail(
                "widgets: scan PID SESSION refresh|reload; create ID MANIFEST QML"
                " [FACES...]; example SOURCE; remove ID; restore|discard ID TOKEN",
                USAGE)
        return 0
    except _Error as error:
        return core.fail(f"widgets: {error}", error.code)
    except OSError as error:
        return core.fail(f"widgets: {error.strerror or error}", UNKNOWN)
    finally:
        if handle is not None:
            fcntl.flock(handle, fcntl.LOCK_UN)
            handle.close()
