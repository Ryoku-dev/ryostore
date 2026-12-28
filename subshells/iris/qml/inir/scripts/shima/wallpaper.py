#!/usr/bin/env python3
"""Thumbnails, stills and playback copies for the item's own picker.

Ryogami paints the desktop; this only prepares pictures. Thumbnails live where the
freedesktop spec and ThumbnailImage.qml look: ~/.cache/thumbnails/<size>/<md5 of URI>.png.
"""
from __future__ import annotations

from concurrent.futures import ThreadPoolExecutor, as_completed
import fcntl
import hashlib
import json
import os
from pathlib import Path
import select
import shutil
import stat
import subprocess
import sys
import tempfile
import time
import urllib.parse
import zlib

from . import core

SIZES = {"normal": 128, "large": 256, "x-large": 512, "xx-large": 1024}
VIDEO = (".mp4", ".webm", ".mkv", ".avi", ".mov")
MEDIA = (".jpg", ".jpeg", ".png", ".gif", ".webp", ".avif", ".bmp", ".svg") + VIDEO


def _stat(path: Path):
    try:
        info = path.stat()
    except OSError:
        return None
    return info if stat.S_ISREG(info.st_mode) else None


def _identity(info) -> str:
    seconds, nanos = divmod(info.st_mtime_ns, 10**9)
    csec, cnanos = divmod(info.st_ctime_ns, 10**9)
    return f"{info.st_dev}:{info.st_ino}:{info.st_size}:{seconds}:{csec}:{nanos:09}:{cnanos:09}"


def _file_id(info) -> str:
    seconds, nanos = divmod(info.st_mtime_ns, 10**9)
    return f"{info.st_dev}:{info.st_ino}:{info.st_size}:{seconds}:{nanos:09}"


def _uri(path: str) -> str:
    return "file://" + urllib.parse.quote(path, safe="/")


def thumbnail_path(source: str, size: str) -> Path:
    cache = os.environ.get("XDG_CACHE_HOME", "")
    if not cache.startswith("/"):
        cache = f"{core.home()}/.cache"
    return Path(cache, "thumbnails", size, hashlib.md5(_uri(source).encode()).hexdigest() + ".png")


def _tags(path: Path) -> dict:
    """The tEXt chunks before the pixels."""
    found = {}
    try:
        with open(path, "rb") as handle:
            if handle.read(8) != b"\x89PNG\r\n\x1a\n":
                return {}
            while True:
                head = handle.read(8)
                length, kind = int.from_bytes(head[:4], "big"), head[4:]
                if len(head) < 8 or kind in (b"IDAT", b"IEND") or length > 1 << 20:
                    return found
                body = handle.read(length + 4)[:-4]
                if kind == b"tEXt":
                    key, _, value = body.partition(b"\0")
                    found[key.decode("latin-1")] = value.decode("latin-1")
    except OSError:
        return {}


def _tag(png: Path, tags: dict) -> None:
    data = png.read_bytes()
    chunks = b""
    for key, value in tags.items():
        body = b"tEXt" + key.encode("latin-1") + b"\0" + value.encode("latin-1")
        chunks += (len(body) - 4).to_bytes(4, "big") + body + zlib.crc32(body).to_bytes(4, "big")
    # 8 bytes of signature and 25 of IHDR come first.
    png.write_bytes(data[:33] + chunks + data[33:])


def _thumbnail_current(output: Path, source: str, info) -> bool:
    tags = _tags(output)
    return (tags.get("Thumb::URI") == _uri(source)
            and tags.get("Thumb::MTime") == str(int(info.st_mtime))
            and tags.get("X-Inir::SourceIdentity", _identity(info)) == _identity(info))


def _run_quiet(argv, timeout=20) -> bool:
    if not shutil.which(argv[0]):
        return False
    return core.run(argv, timeout=timeout)[0] == 0


def _make_thumbnail(source: str, size: str) -> bool:
    """True when a new picture was written."""
    path, output, pixels = Path(source), thumbnail_path(source, size), SIZES[size]
    info = _stat(path)
    if info is None or _thumbnail_current(output, source, info):
        return False
    output.parent.mkdir(mode=0o700, parents=True, exist_ok=True)
    handle, name = tempfile.mkstemp(dir=output.parent, prefix=".shima-", suffix=".png")
    os.close(handle)
    stage = Path(name)
    try:
        if path.suffix.lower() in VIDEO:
            made = _run_quiet(["ffmpeg", "-nostdin", "-hide_banner", "-loglevel", "error", "-y",
                               "-i", source, "-vf",
                               f"thumbnail=n=100,scale='min({pixels},iw)':'min({pixels},ih)'"
                               ":force_original_aspect_ratio=decrease",
                               "-frames:v", "1", "-update", "1", name])
        else:
            made = _run_quiet(["magick", f"{source}[0]", "-auto-orient", "-thumbnail",
                               f"{pixels}x{pixels}>", f"png32:{name}"])
        if not made or not stage.read_bytes().startswith(b"\x89PNG"):
            return False
        _tag(stage, {"Thumb::URI": _uri(source), "Thumb::MTime": str(int(info.st_mtime)),
                     "Thumb::Size": str(info.st_size), "X-Inir::SourceIdentity": _identity(info),
                     "Software": "shima"})
        os.replace(stage, output)
        return True
    finally:
        stage.unlink(missing_ok=True)


def thumbgen_one(args):
    """thumbgen-one <file> <size> [--replace]: 10 written, 0 current, 20 failed."""
    core.say("THUMB_ONE")
    if not 2 <= len(args) <= 3 or args[1] not in SIZES:
        return 20
    source, size = args[0], args[1]
    if args[2:] == ["--replace"]:
        thumbnail_path(source, size).unlink(missing_ok=True)
    if _make_thumbnail(source, size):
        return 10
    info = _stat(Path(source))
    return 0 if info and _thumbnail_current(thumbnail_path(source, size), source, info) else 20


def thumbgen(args):
    """thumbgen -d <dir> [--size S] [--workers N] [--machine_progress] [-r] [-i]."""
    directory, size, workers, progress, recursive = "", "normal", 4, False, False
    rest = list(args)
    while rest:
        flag = rest.pop(0)
        if flag in ("-d", "--img_dirs") and rest:
            directory = rest.pop(0)
        elif flag in ("-s", "--size") and rest:
            size = rest.pop(0)
        elif flag in ("-w", "--workers") and rest:
            value = rest.pop(0)
            workers = int(value) if value.isdigit() else 4
        elif flag == "--machine_progress":
            progress = True
        elif flag in ("-r", "--recursive"):
            recursive = True
        elif flag not in ("-i", "--only_images"):
            return core.fail(f"thumbgen: unsupported argument {flag}", 1)
    if not directory or size not in SIZES:
        return core.fail("thumbgen: missing -d or unknown --size", 1)
    if progress:
        core.say("THUMB_PROTOCOL 1")
    root = Path(directory)
    if root.is_dir():
        entries = root.rglob("*") if recursive else root.iterdir()
        files = sorted(str(p) for p in entries if p.is_file() and p.suffix.lower() in MEDIA)
        with ThreadPoolExecutor(max_workers=max(1, min(workers, 4))) as pool:
            jobs = {pool.submit(_make_thumbnail, name, size): name for name in files}
            for done, job in enumerate(as_completed(jobs), 1):
                name = jobs[job]
                if progress:
                    shown = name.replace("\n", " ").replace("\r", " ")
                    core.say(f"PROGRESS {done}/{len(files)} FILE {shown}")
                    if not job.exception() and job.result():
                        core.say(f"THUMB_UPDATED {json.dumps(name)}")
    core.say("Thumbnail Generation Completed!")
    return 0


def thumbgen_check(args):
    """thumbgen-check <source> <output> ...: the revision of each tile that is still current."""
    if len(args) % 2:
        return 2
    found, sources = {}, {}
    for source, output in zip(args[::2], args[1::2]):
        info = _stat(Path(source)) if source else None
        target = Path(output)
        if source:
            sources[source] = _identity(info) if info else None
        current = not source or bool(info) and (
            _still_current(target, info) if target.suffix == ".jpg"
            else _thumbnail_current(target, source, info))
        made = _stat(target) if current else None
        if made and made.st_size:
            seconds, nanos = divmod(made.st_mtime_ns, 10**9)
            found[output] = f"{made.st_ino}:{seconds}:{nanos}:{made.st_size}"
        else:
            found[output] = False
    core.dump({"found": found, "sources": sources, "mediaCache": 1})
    return 0


# ------------------------------------------------------- stills and playback


def _record(output: Path) -> Path:
    return Path(f"{output}.inir-cache")


def _record_text(output: Path) -> str:
    try:
        with open(_record(output), encoding="utf-8", errors="replace") as handle:
            return handle.read(1024).rstrip()
    except OSError:
        return ""


def _still_current(output: Path, info) -> bool:
    made = _stat(output)
    if not made or not made.st_size or output.is_symlink():
        return False
    return _record_text(output) == f"still-v1\n{_identity(info)}\n{_file_id(made)}"


def _lock(output: Path):
    handle = open(f"{output}.lock", "a")
    fcntl.flock(handle, fcntl.LOCK_EX)
    return handle


def video_still(args):
    """video-still-native [--again] <source> <output.jpg>: one frame, with its cache record."""
    if args == ["--capability"]:
        core.say("video-still-native-v1")
        return 0
    again = args[:1] == ["--again"]
    rest = args[1:] if again else args
    if len(rest) != 2:
        return 2
    source, output = Path(rest[0]).absolute(), Path(rest[1]).absolute()
    info = _stat(source)
    if not info or not info.st_size or (output.exists() and os.path.samefile(source, output)):
        return core.fail("video-still: no usable source", 1)
    if not again and _still_current(output, info):
        return 0
    if not shutil.which("ffmpeg"):
        return core.missing("ffmpeg", "needed for a still from a video")
    output.parent.mkdir(parents=True, exist_ok=True)
    with _lock(output), tempfile.TemporaryDirectory(dir=output.parent, prefix=".still-") as stage:
        frame = Path(stage, "frame.jpg")
        common = ["ffmpeg", "-nostdin", "-hide_banner", "-loglevel", "error", "-y"]
        tail = ["-frames:v", "1", "-update", "1", "-q:v", "2", str(frame)]
        if source.suffix.lower() in VIDEO:
            attempts = [[*common, "-ss", "1", "-i", str(source), "-vf", "thumbnail=n=30", *tail]]
        else:
            attempts = [["magick", f"{source}[0]", "-quality", "95", str(frame)]]
        attempts.append([*common, "-i", str(source), *tail])
        for argv in attempts:
            if _run_quiet(argv) and frame.is_file() and frame.stat().st_size:
                break
        else:
            return core.fail("video-still: cannot extract media still", 1)
        os.replace(frame, output)
        core.write_private(_record(output),
                           f"still-v1\n{_identity(info)}\n{_file_id(output.stat())}\n".encode())
    return 0


class _Cancelled(Exception):
    pass


def _cancelled() -> bool:
    """The playback queue writes to our stdin to give up a job."""
    if os.environ.get("INIR_VIDEO_CANCEL_STDIN") != "1":
        return False
    return bool(select.select([sys.stdin], [], [], 0)[0])


def _encode(argv) -> int:
    child = subprocess.Popen(argv, stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL,
                             stderr=subprocess.DEVNULL, preexec_fn=core.pdeathsig)
    deadline = time.monotonic() + 1800
    try:
        while True:
            try:
                return child.wait(timeout=0.1)
            except subprocess.TimeoutExpired:
                if _cancelled():
                    raise _Cancelled
                if time.monotonic() > deadline:
                    return 1
    finally:
        if child.poll() is None:
            child.kill()
            child.wait()


def video_playback(args):
    """video-playback-native [--check|--again] <source> <output> <height> [fps] [glyph].

    0 ready, 1 no current copy (--check), 2 bad call, 3 no ffmpeg, 4 unreadable, 5 failed,
    6 cancelled. A source that is already small enough is linked, not encoded again.
    """
    if args == ["--capability"]:
        core.say("video-playback-native-v1")
        return 0
    check, again = args[:1] == ["--check"], args[:1] == ["--again"]
    rest = args[1:] if check or again else args
    if not 3 <= len(rest) <= 5 or not rest[1] or rest[4:] not in ([], [""], ["glyph"]):
        return core.fail("video-playback: invalid playback arguments", 2)
    numbers = rest[2:4]
    if not all(n.isdigit() for n in numbers) or int(numbers[0]) <= 0:
        return core.fail("video-playback: invalid playback height or frame rate", 2)
    height, fps = int(numbers[0]), int(numbers[1]) if len(numbers) > 1 else 0
    glyph = rest[4:] == ["glyph"]
    source, output = Path(rest[0]).absolute(), Path(rest[1]).absolute()
    info = _stat(source)
    if not info:
        return core.fail("video-playback: no such video", 2)
    if output.exists() and not output.is_symlink() and os.path.samefile(source, output):
        return core.fail("video-playback: output would replace its source", 2)
    recipe = f"{'playback-glyph-v1' if glyph else 'playback-v1'}:{height}:{fps}"
    made = _stat(output)
    if not again and made and made.st_size:
        own = os.lstat(output)
        if _record_text(output) == f"{recipe}\n{_identity(info)}\n{_file_id(own)}":
            return 0
    if check:
        return 1
    if not shutil.which("ffmpeg") or not shutil.which("ffprobe"):
        core.missing("ffmpeg", "needed for a moving wallpaper")
        return 3
    output.parent.mkdir(parents=True, exist_ok=True)
    with _lock(output), tempfile.TemporaryDirectory(dir=output.parent, prefix=".playback-") as stage:
        temporary = Path(stage, "video.mp4")
        code, out, _ = core.text(["ffprobe", "-v", "error", "-select_streams", "v:0",
                                  "-show_entries", "stream=width,height,avg_frame_rate",
                                  "-of", "csv=p=0", str(source)], timeout=30)
        fields = out.splitlines()[0].split(",") if out.strip() else []
        if code or len(fields) < 2 or not all(f.isdigit() and int(f) for f in fields[:2]):
            return core.fail("video-playback: cannot probe playback source", 4)
        wide, high = int(fields[0]), int(fields[1])
        top, _, bottom = (fields[2] if len(fields) > 2 else "0/1").partition("/")
        fast = fps and top.isdigit() and bottom.isdigit() and int(bottom) \
            and int(top) > fps * int(bottom)
        if high * 100 <= height * 115 and not fast:
            temporary.symlink_to(source)
        else:
            tall = max(min(high, height) // 2 * 2, 2)
            width = max((wide * tall // high + 1) // 2 * 2, 2)
            rate = f"fps={fps}," if fast else ""
            # shortcut: software x264 only; add VAAPI when a long transcode is reported.
            try:
                failed = _encode([
                    "ffmpeg", "-nostdin", "-hide_banner", "-loglevel", "error", "-y",
                    "-i", str(source), "-vf", f"{rate}scale={width}:{tall}:flags=lanczos,format=yuv420p",
                    "-c:v", "libx264", "-preset", "veryfast",
                    "-crf", str((24 if glyph else 16 if tall >= 720 else 22) + 1),
                    "-map", "0:v:0", "-an", "-sn", "-dn", "-fps_mode", "passthrough", "-g", "60",
                    "-movflags", "+faststart", str(temporary)])
            except _Cancelled:
                return 6
            if failed:
                return core.fail("video-playback: video transcode failed", 5)
        after = _stat(source)
        if not temporary.stat().st_size or not after or _identity(after) != _identity(info):
            return core.fail("video-playback: source changed during playback generation", 5)
        record = f"{recipe}\n{_identity(info)}\n{_file_id(os.lstat(temporary))}\n"
        os.replace(temporary, output)
        core.write_private(_record(output), record.encode())
    _prune(output)
    return 0


def _prune(current: Path) -> None:
    """Keep the twelve newest playback copies this helper made."""
    copies = []
    for record in current.parent.glob("*.mp4.inir-cache"):
        output = record.with_name(record.name[:-len(".inir-cache")])
        lines = _record_text(output).split("\n")
        if len(lines) == 3 and lines[0].startswith("playback-") and os.path.lexists(output) \
                and _file_id(os.lstat(output)) == lines[2]:
            copies.append((record.stat().st_mtime, output, record))
    for _, output, record in sorted(copies, reverse=True)[12:]:
        if output != current:
            output.unlink(missing_ok=True)
            record.unlink(missing_ok=True)


# ------------------------------------------------------------- picker's files


def paths(args):
    """wallpaper-paths missing|directories <paths...> | type <path> | first <dirs...>."""
    if not args:
        return 2
    mode, rest = args[0], args[1:]
    if mode == "missing":
        core.dump([p for p in rest if not os.path.exists(p) or not os.path.getsize(p)])
    elif mode == "directories":
        core.dump([p for p in rest if os.path.isdir(p)])
    elif mode == "type" and len(rest) == 1:
        return 0 if os.path.isdir(rest[0]) else 1 if os.path.isfile(rest[0]) else 2
    elif mode == "first":
        for folder in rest:
            try:
                found = sorted(e.path for e in os.scandir(folder)
                               if e.is_file(follow_symlinks=False)
                               and e.name.lower().endswith((".png", ".jpg", ".jpeg", ".webp")))
            except OSError:
                continue
            if found:
                core.dump(found[0])
                return 0
        return 1
    else:
        return 2
    return 0


def scan_folders(args):
    """scan-wallpaper-folders <dir> <extension...>: count and cover of each folder in it."""
    if len(args) < 2 or not args[0]:
        return 2
    wanted = {"." + name.lower() for name in args[1:]}

    def visible(directory):
        try:
            return [e for e in os.scandir(directory) if not e.name.startswith(".")]
        except OSError:
            return []

    folders = {}
    for folder in visible(args[0]):
        if folder.is_dir(follow_symlinks=False):
            found = [e.path for e in visible(folder.path) if e.is_file(follow_symlinks=False)
                     and os.path.splitext(e.name)[1].lower() in wanted]
            folders[folder.path] = {"count": len(found), "cover": min(found, default="")}
    core.dump({"folders": folders})
    return 0
