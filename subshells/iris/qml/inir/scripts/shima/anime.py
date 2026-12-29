#!/usr/bin/env python3
"""Anime watching: the ani-cli runner, its two shims and the cover cache.

The runner puts a private bin directory first on PATH, holding symlinks to this
helper named ``rofi`` and ``inir-mpv``; the entry point sends those to the two
shims below, so ani-cli talks to files in the run directory instead of a screen.
"""
from __future__ import annotations

import hashlib
import json
import os
import re
import shutil
import signal
import socket
import subprocess
import sys
import tempfile
import time
from pathlib import Path

from . import core

ANSI = re.compile(r"\x1b\[[0-9;]*[A-Za-z]")
EPISODE = re.compile(r"\s+[Ee]pisode\s+([0-9]+(?:\.[0-9]+)?)\s*$")
COVER_NAME = re.compile(r"^[0-9a-f]{64}\.png$")
COVER_INPUT_MAX = 8 * 1024 * 1024
MENU_LIMIT = 4 * 1024 * 1024


def _key(title: str) -> str:
    # The same key AnimeWatch.qml stores progress under.
    return re.sub(r"[^a-z0-9]+", " ", title.lower()).strip()


def _last_message(path: Path) -> str:
    """The last plain line of the run's log, which is what ani-cli prints on error."""
    try:
        raw = path.read_bytes()[-65536:] if path.is_file() else b""
    except OSError:
        return ""
    text = ANSI.sub("", raw.decode("utf-8", "replace")).replace("\r", "\n")
    for line in reversed(text.split("\n")):
        if line.strip():
            return line.strip()
    return ""


def _finish(run: Path, code: int) -> int:
    try:
        core.write_private(run / "exit", f"{code}\n{_last_message(run / 'log')}\n".encode())
    except OSError as error:
        return core.fail(f"shima anime: {error.strerror or error}", 1)
    return code


def _alive(run: Path) -> bool:
    try:
        pid = int((run / "pid").read_text().strip())
    except (OSError, ValueError):
        return False
    if pid <= 0 or (run / "exit").exists():
        return False
    try:
        os.kill(pid, 0)
    except ProcessLookupError:
        return False
    except PermissionError:
        return True
    except OSError:
        return False
    return True


def _listening(run: Path) -> bool:
    sock = run / "mpv.sock"
    if not sock.exists():
        return False
    try:
        probe = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
        probe.settimeout(1.0)
        probe.connect(str(sock))
        probe.close()
    except OSError:
        return False
    return True


def _shim(run: Path, name: str) -> bool:
    target = Path(sys.argv[0]).resolve()
    link = run / "bin" / name
    try:
        if link.is_symlink():
            link.unlink()
        os.symlink(str(target), str(link))
    except OSError:
        return False
    return True


def run(args):
    """__ani-run <runDir> [ani-cli args...]: watch one episode, watched through files."""
    if not args or not args[0]:
        return core.fail("usage: shima __ani-run <run-dir> [ani-cli args...]", 2)
    home = Path(args[0])
    bin_dir = home / "bin"
    try:
        os.makedirs(bin_dir, mode=0o700, exist_ok=True)
    except OSError as error:
        return core.fail(f"shima anime: {error.strerror or error}", 2)
    if not _shim(home, "rofi") or not _shim(home, "inir-mpv"):
        return core.fail("shima anime: the run directory is not writable", 2)
    cli = shutil.which("ani-cli")
    if not cli:
        return core.fail("shima anime: ani-cli is not installed", 127)
    log = home / "log"
    try:
        log.touch(exist_ok=True)
        core.write_private(home / "pid", str(os.getpid()).encode())
    except OSError as error:
        return core.fail(f"shima anime: {error.strerror or error}", 1)
    env_map = dict(os.environ)
    env_map["PATH"] = f"{bin_dir}{os.pathsep}{env_map.get('PATH', '')}"
    env_map["ANI_CLI_MENU"] = str(bin_dir / "rofi")
    env_map["ANI_CLI_PLAYER"] = str(bin_dir / "inir-mpv")
    env_map["INIR_ANI_RUN"] = str(home)
    stop = {"signal": 0}

    def notice(signum, frame):
        stop["signal"] = signum

    for signum in (signal.SIGINT, signal.SIGTERM, signal.SIGHUP):
        signal.signal(signum, notice)
    code = 1
    try:
        with open(log, "ab") as handle:
            child = subprocess.Popen([cli, *args[1:]], stdout=subprocess.DEVNULL,
                                     stderr=handle, start_new_session=True, env=env_map)
        stop["child"] = child
        while child.poll() is None:
            if stop["signal"]:
                break
            time.sleep(0.1)
        if stop["signal"]:
            _kill_group(child)
            code = 143
        else:
            code = child.returncode
    except OSError as error:
        return core.fail(f"shima anime: {error.strerror or error}", 1)
    return _finish(home, code)


def _kill_group(child):
    for signum in (signal.SIGTERM, signal.SIGKILL):
        try:
            os.killpg(os.getpgid(child.pid), signum)
        except OSError:
            return
        for _ in range(20):
            if child.poll() is not None:
                return
            time.sleep(0.1)


def detect(args):
    """__ani-detect: one line, 'skip <cli>' or '<cli>' or nothing."""
    found = []
    if shutil.which("ani-skip"):
        found.append("skip")
    for cli in ("ani-cli", "jerry", "curd"):
        if shutil.which(cli):
            found.append(cli)
            break
    core.say(" ".join(found))
    return 0


def find(args):
    """__ani-find <home>: the newest live run, as '<dir>\\t<listening>' with no newline."""
    if len(args) != 1:
        return core.fail("usage: shima __ani-find <runs-home>", 2)
    home = Path(args[0])
    try:
        entries = sorted(home.iterdir(), key=lambda item: item.name)
    except OSError:
        return 0
    now = time.time()
    for entry in reversed(entries):
        if not entry.name.isdigit() or entry.is_symlink() or not entry.is_dir():
            continue
        if _alive(entry):
            core.say(f"{entry}\t{'1' if _listening(entry) else '0'}")
            return 0
        try:
            if now - entry.stat().st_mtime > 5:
                shutil.rmtree(entry, ignore_errors=True)
        except OSError:
            pass
    return 0


def _prompt(args):
    prompt, last = "", ""
    index = 0
    while index < len(args):
        if args[index] == "-p" and index + 1 < len(args):
            index += 1
            prompt = args[index]
        elif not prompt:
            last = args[index]
        index += 1
    return prompt or last


def menu(args):
    """The ``rofi`` shim: the picker becomes request.json, the answer comes back as text."""
    run_path = os.environ.get("INIR_ANI_RUN", "")
    prompt = _prompt(args)
    try:
        raw = sys.stdin.read(MENU_LIMIT)
    except OSError:
        raw = ""
    lines = [line.strip() for line in raw.split("\n") if line.strip()]
    if not run_path:
        core.say("quit" if prompt.startswith("Playing episode") else (lines[0] if lines else ""))
        return 0 if lines else 1
    home = Path(run_path)
    expect = os.environ.get("INIR_ANI_EXPECT", "")
    if expect and prompt == "Select anime: ":
        for line in lines:
            parts = line.split(" ", 1)
            if len(parts) == 2 and _key(parts[1]) == _key(expect):
                core.say(parts[0])
                return 0
        return 1
    request = home / "request.json"
    response = home / "response"
    try:
        core.write_private(request, json.dumps({
            "id": str(time.time_ns()), "prompt": prompt, "items": lines},
            separators=(",", ":")).encode() + b"\n")
        response.unlink(missing_ok=True)
    except OSError as error:
        return core.fail(f"shima anime: {error.strerror or error}", 1)
    deadline = time.time() + 600
    stop = {"gone": False}

    def notice(signum, frame):
        stop["gone"] = True

    for signum in (signal.SIGINT, signal.SIGTERM, signal.SIGHUP):
        signal.signal(signum, notice)
    answer = None
    while time.time() < deadline and not stop["gone"]:
        try:
            if response.is_file():
                answer = response.read_text(errors="replace").strip()
                break
        except OSError:
            break
        time.sleep(0.2)
    try:
        request.unlink()
    except OSError:
        pass
    if answer is None or not answer:
        return 1
    core.say(answer)
    return 0


def player(args):
    """The ``inir-mpv`` shim: resume position, wrong-title guard, socket for progress."""
    mpv = shutil.which("mpv")
    if not mpv:
        return core.missing("mpv")
    run_path = os.environ.get("INIR_ANI_RUN", "")
    argv = [mpv, *args]
    if not run_path:
        return core.follow(argv)
    home = Path(run_path)
    title = ""
    for item in args:
        if item.startswith("--force-media-title="):
            title = item.split("=", 1)[1]
    base, episode = title, ""
    match = EPISODE.search(title)
    if match:
        base, episode = title[:match.start()], match.group(1)
    expect = os.environ.get("INIR_ANI_EXPECT", "")
    if expect and _key(expect) != _key(base):
        try:
            core.write_private(home / "reject", f"{expect}\n{base}\n".encode())
        except OSError:
            pass
        return 1
    try:
        ratio = min(max(float(os.environ.get("INIR_ANI_FINISHED", "") or 0.9), 0.0), 1.0)
    except ValueError:
        ratio = 0.9
    seconds = _position(Path(os.environ.get("INIR_ANI_PROGRESS", "")), _key(base), episode, ratio)
    if seconds:
        argv = [mpv, f"--start={seconds}", *args]
    shared = _mprv_script()
    if shared:
        argv = [mpv, f"--script={shared}", *args]
    sock = home / "mpv.sock"
    try:
        sock.unlink(missing_ok=True)
    except OSError:
        pass
    code = core.supervise([argv[0], f"--input-ipc-server={sock}", *argv[1:]])
    try:
        sock.unlink(missing_ok=True)
    except OSError:
        pass
    return code


def _position(path: Path, key: str, episode: str, ratio: float) -> int:
    if not episode:
        return 0
    try:
        entries = json.loads(path.read_text())
    except (OSError, ValueError):
        return 0
    saved = entries.get(key, {}).get(episode, {}) if isinstance(entries, dict) else {}
    try:
        seconds = float(saved.get("seconds", 0))
        duration = float(saved.get("duration", 0))
    except (TypeError, ValueError):
        return 0
    if 0 < seconds < float("inf") and not (duration > 0 and seconds / duration > ratio):
        return int(seconds)
    return 0


def _mprv_script() -> str:
    shared = Path("/usr/lib/mpv-mpris/mpris.so")
    if not shared.is_file():
        return ""
    for path in (Path("/etc/mpv/scripts/mpris.so"), Path(core.home()) / ".config/mpv/scripts/mpris.so"):
        if path.exists():
            return ""
    return str(shared)


def _cover_format(path: Path) -> str:
    try:
        if not path.is_file() or path.stat().st_size > COVER_INPUT_MAX:
            return ""
        with open(path, "rb") as handle:
            head = handle.read(12)
    except OSError:
        return ""
    if head[:3] == b"\xff\xd8\xff":
        return "JPEG"
    if head[:8] == b"\x89PNG\r\n\x1a\n":
        return "PNG"
    if head[:4] == b"RIFF" and head[8:12] == b"WEBP":
        return "WEBP"
    return ""


def cover(args):
    """__anime-cover <https url> <cache dir>: one 512px PNG, printed as a path."""
    if len(args) != 2 or not args[1]:
        return core.fail("usage: shima __anime-cover <url> <cache-dir>", 2)
    url, cache = args[0], Path(args[1])
    if not url.startswith("https://") or "://" in url[8:] or " " in url:
        return core.fail("shima anime cover: expected HTTPS cover URL and cache directory", 1)
    try:
        os.makedirs(cache, mode=0o755, exist_ok=True)
    except OSError as error:
        return core.fail(f"shima anime cover: {error.strerror or error}", 1)
    out = cache / (hashlib.sha256(url.encode()).hexdigest() + ".png")
    try:
        if out.is_file() and not out.is_symlink() and out.stat().st_size > 0:
            now = time.time()
            os.utime(out, (now, now))
            core.say(str(out))
            return 0
    except OSError:
        pass
    im = shutil.which("magick") or shutil.which("convert")
    if not im or not shutil.which("curl"):
        return core.fail("shima anime cover: curl and ImageMagick are needed for a cover", 1)
    work = Path(tempfile.mkdtemp(prefix=".cover-", dir=cache))
    source, thumb = work / "input", work / "thumb.png"
    code, _, _ = core.text(["prlimit", "--fsize=8388608", "--", "curl", "-q", "-fsSL",
                            "--proto", "=https", "--proto-redir", "=https",
                            "--max-redirs", "3", "--connect-timeout", "4", "--max-time", "12",
                            "--max-filesize", "8388608", "-o", str(source), "--", url])
    fmt = _cover_format(source) if code == 0 else ""
    if not fmt:
        shutil.rmtree(work, ignore_errors=True)
        return core.fail("shima anime cover: cover download failed", 1)
    limits = [im, "-limit", "memory", "96MiB", "-limit", "map", "0", "-limit", "disk", "0",
              "-limit", "width", "4096", "-limit", "height", "4096", "-limit", "thread", "1"]
    env_map = dict(os.environ, MAGICK_THREAD_LIMIT="1")
    code, out_text, _ = core.text(limits + ["-ping", f"{fmt}:{source}[0]", "-format",
                                            "%w %h\n", "info:"], env_map=env_map)
    size = out_text.split() if code == 0 else []
    if len(size) != 2 or not all(part.isdigit() for part in size):
        shutil.rmtree(work, ignore_errors=True)
        return core.fail("shima anime cover: cover dimensions unavailable", 1)
    wide, high = int(size[0]), int(size[1])
    if wide <= 0 or high <= 0 or wide > 4096 or high > 4096 or wide * high > 8000000:
        shutil.rmtree(work, ignore_errors=True)
        return core.fail("shima anime cover: cover dimensions exceed limits", 1)
    code, _, _ = core.text(limits + [f"{fmt}:{source}[0]", "-auto-orient", "-thumbnail",
                                     "512x512>", "-strip", f"PNG:{thumb}"], env_map=env_map)
    try:
        if code != 0 or not thumb.is_file() or thumb.stat().st_size == 0:
            raise OSError("cover thumbnail missing")
        core.write_private(out, thumb.read_bytes())
    except OSError as error:
        shutil.rmtree(work, ignore_errors=True)
        return core.fail(f"shima anime cover: {error.strerror or error}", 1)
    shutil.rmtree(work, ignore_errors=True)
    _prune(cache)
    core.say(str(out))
    return 0


def _prune(cache: Path) -> None:
    """Drop covers nobody looked at for a month, then the oldest past 256."""
    try:
        entries = list(cache.iterdir())
    except OSError:
        return
    recent, now = [], time.time()
    for entry in entries:
        if not COVER_NAME.match(entry.name):
            continue
        try:
            info = entry.stat()
        except OSError:
            continue
        if not os.path.isfile(entry) or entry.is_symlink():
            continue
        if now - info.st_mtime > 30 * 86400:
            entry.unlink(missing_ok=True)
        else:
            recent.append((info.st_mtime, entry))
    recent.sort(key=lambda item: item[0], reverse=True)
    for _, entry in recent[256:]:
        entry.unlink(missing_ok=True)
