#!/usr/bin/env python3
"""Clipboard verbs: __clipboard-copy and __cliphist (Shima's own clipboard shelf)."""
from __future__ import annotations

import html
import os
import re
import shutil
import sys
import tempfile
import time
from pathlib import Path

from . import core, osk

PREFIX = "shima cliphist:"


def undo_dir() -> Path:
    return Path(core.runtime_dir()) / "shima-undo"


def sniff(data: bytes) -> str:
    if data.startswith(b"\x89PNG\r\n\x1a\n"):
        return "image/png"
    if data.startswith(b"\xff\xd8\xff"):
        return "image/jpeg"
    if data[:4] == b"RIFF" and data[8:12] == b"WEBP":
        return "image/webp"
    return "image/gif" if data.startswith(b"GIF8") else ""


def clipboard_copy(args):
    """__clipboard-copy [--primary] [--type MIME] [--screen] [--] [text...]"""
    flags, mime, screen, words = [], "", False, []
    rest = list(args)
    while rest:
        head = rest.pop(0)
        if head == "--primary":
            flags.append("--primary")
        elif head == "--screen":
            screen = True
        elif head == "--type" and rest:
            mime = rest.pop(0)
        elif head.startswith("--type="):
            mime = head[7:]
        elif head == "--type":
            return core.fail("shima clipboard: missing clipboard MIME type", 1)
        else:
            words = rest if head == "--" else [head, *rest]
            break
    if screen and (words or mime not in ("", "image/png")):
        return core.fail("shima clipboard: screen capture accepts only PNG data", 1)
    if not shutil.which("wl-copy"):
        return core.missing("wl-copy")
    if screen:
        if not shutil.which("grim"):
            return core.missing("grim", "needed to copy the screen")
        code, data, err = core.run(["grim", "-"], timeout=30)
        # A failed capture must not replace the selection with an empty image.
        if code or sniff(data) != "image/png":
            sys.stderr.write(err.decode("utf-8", "replace"))
            return core.fail("shima clipboard: the screen grab failed", 1)
    else:
        data = " ".join(words).encode() if words else sys.stdin.buffer.read()
    mime = mime or sniff(data)
    if mime:
        flags += ["--type", mime]
    if core.feed(["wl-copy", *flags], data):
        return core.fail("shima clipboard: the clipboard refused the data", 1)
    return 0


def cliphist(args):
    """__cliphist <operation> <cliphist binary> <accel path> <entry> [extra]."""
    def fail(message):
        return core.fail(f"{PREFIX} {message}", 1)

    if len(args) < 2:
        return fail("expected operation and history binary")
    op, binary = args[0], args[1]
    accel = args[2] if len(args) > 2 else ""
    if op in ("decode", "cache", "save", "copy", "paste", "superpaste"):
        if len(args) < 4 or not args[2]:
            return fail(f"invalid history operation {op!r}")
        entry = args[3]
        if op == "decode":
            if len(args) not in (4, 5):
                return fail(f"invalid history operation {op!r}")
            limit = None
            if len(args) == 5:
                try:
                    limit = int(args[4])
                except ValueError:
                    return fail("invalid preview limit")
                if limit < 0 or limit > 1000000:
                    return fail("invalid preview limit")
            data = _decode(binary, accel, entry)
            if data is None:
                return 1
            os.write(1, data[:limit] if limit is not None else data)
            return 0
        if op in ("cache", "save"):
            if len(args) != 5:
                return fail(f"invalid history operation {op!r}")
            return _to_file(binary, accel, entry, args[4], op == "cache")
        if op == "superpaste":
            try:
                seconds = float(entry)
            except ValueError:
                return fail("invalid paste sequence")
            if not 0 <= seconds <= 5 or len(args) > 404:
                return fail("invalid paste sequence")
            entries = list(args[4:])
        elif op in ("copy", "paste"):
            if len(args) != 4:
                return fail(f"invalid history operation {op!r}")
            entries, seconds = [entry], 0.0
        else:
            return fail(f"invalid history operation {op!r}")
        for index, one in enumerate(entries):
            data = _decode(binary, accel, one)
            if data is None:
                return 1
            if not data:
                return fail("empty history entry")
            code = _to_clipboard(data)
            if code:
                return code
            if op != "copy":
                time.sleep(seconds)
                if osk.type_keys(["English (US)", "29:1", "47:1", "47:0", "29:0"]):
                    return fail("the paste keystroke failed")
            if index + 1 < len(entries):
                time.sleep(seconds)
        return 0
    if op == "keep":
        if len(args) != 3:
            return fail("invalid history operation keep")
        target = _new_undo_file()
        data = _decode(binary, "", args[2], filtered=False)
        if data is None:
            target.unlink(missing_ok=True)
            return 1
        try:
            core.write_private(target, data)
        except OSError as error:
            return fail(str(error))
        core.say(str(target))
        return 0
    if op == "restore":
        if len(args) != 3:
            return fail("invalid history operation restore")
        path = Path(os.path.normpath(args[2]))
        if str(path.parent) != str(undo_dir()) or not path.name.startswith("clip-"):
            return fail("invalid undo entry")
        try:
            handle = os.open(path, os.O_RDONLY | os.O_NOFOLLOW)
        except OSError as error:
            return fail(str(error))
        with open(handle, "rb") as entry_file:
            data = entry_file.read()
        code, _, err = core.run([binary, "store"], stdin=data)
        if code:
            sys.stderr.write(err.decode("utf-8", "replace"))
            return fail("the history store failed")
        try:
            path.unlink()
        except OSError as error:
            return fail(str(error))
        return 0
    return fail(f"invalid history operation {op!r}")


def _new_undo_file() -> Path:
    directory = core.own_private_dir(undo_dir())
    handle, name = tempfile.mkstemp(prefix="clip-", dir=str(directory))
    os.close(handle)
    return Path(name)


def _decode(binary: str, accel: str, entry: str, filtered: bool = True) -> bytes | None:
    """One history entry back to its bytes, with browser markup removed."""
    ident = entry.strip().split("\t", 1)[0]
    if re.fullmatch(r"\d+", ident):
        argv = [binary, "decode", ident]
        feed = None
    else:
        if "cliphist" not in Path(binary).name:
            core.fail(f"{PREFIX} invalid history entry", 1)
            return None
        argv = [binary, "decode"]
        feed = (entry + "\n").encode()
    code, data, err = core.run(argv, stdin=feed)
    sys.stderr.write(err.decode("utf-8", "replace"))
    if code:
        return None
    if accel and filtered:
        code, data, err = core.run([accel, "clipboard-store", "--filter"], stdin=data)
        if code:
            sys.stderr.write(err.decode("utf-8", "replace"))
            return None
    return data


def _to_file(binary: str, accel: str, entry: str, path: str, cache: bool) -> int:
    target = Path(path)
    if cache:
        try:
            if target.is_file() and not target.is_symlink() and target.stat().st_size > 0:
                return 0
        except OSError:
            pass
    core.private_dir(target.parent)
    data = _decode(binary, accel, entry)
    if data is None:
        return 1
    if not data:
        return core.fail(f"{PREFIX} empty history entry", 1)
    try:
        core.write_private(target, data)
    except OSError as error:
        return core.fail(f"{PREFIX} {error}", 1)
    return 0


def _to_clipboard(data: bytes) -> int:
    if not shutil.which("wl-copy"):
        return core.missing("wl-copy")
    kind = sniff(data)
    if core.feed(["wl-copy", *(["--type", kind] if kind else [])], data):
        return core.fail(f"{PREFIX} the clipboard copy failed", 1)
    return 0


HTML_PREFIX = b'<meta http-equiv="content-type" content="text/html'
FRAGMENT_MARKER = b"<!--StartFragment-->"
BLOCK_CLOSE = {"/p", "/div", "/li", "/tr", "/h1", "/h2", "/h3", "/h4", "/h5", "/h6",
               "/blockquote", "/pre"}


def strip_browser_markup(payload: bytes) -> bytes:
    """Plain text out of an HTML clipboard payload, as the Rust helper did."""
    if not (payload.startswith(HTML_PREFIX) or FRAGMENT_MARKER in payload):
        return payload
    text = payload.decode("utf-8", "replace")
    if text.startswith("<meta"):
        cut = text.find(">")
        if cut >= 0:
            text = text[cut + 1:]
    lowered = text.lower()
    for tag in ("script", "style"):
        open_pat, close_pat = f"<{tag}", f"</{tag}>"
        start = 0
        while True:
            rel = lowered.find(open_pat, start)
            if rel < 0:
                break
            nxt = lowered[rel + len(open_pat):rel + len(open_pat) + 1]
            if nxt.isalnum() or nxt == "_":
                start = rel + len(open_pat)
                continue
            end = lowered.find(close_pat, rel)
            if end < 0:
                break
            text = text[:rel] + text[end + len(close_pat):]
            lowered = text.lower()
            start = rel
    while True:
        begin = text.find("<!--")
        if begin < 0:
            break
        end = text.find("-->", begin + 4)
        if end < 0:
            break
        text = text[:begin] + text[end + 3:]
    out, index, size = [], 0, len(text)
    while index < size:
        if text[index] == "<":
            stop = text.find(">", index)
            if stop >= 0:
                body = text[index + 1:stop].strip()
                low = body.lower()
                if low == "br" or low.startswith("br ") or low.startswith("br/"):
                    out.append("\n")
                elif low in BLOCK_CLOSE:
                    out.append("\n")
                elif low.startswith("img"):
                    src = _img_src(body)
                    if src:
                        out.append(src)
                index = stop + 1
                continue
        out.append(text[index])
        index += 1
    text = html.unescape("".join(out)).replace("\xa0", " ")
    lines = [line.rstrip(" \t") for line in text.split("\n")]
    joined, runs = [], 0
    for line in lines:
        if line == "":
            runs += 1
            if runs > 2:
                continue
        else:
            runs = 0
        joined.append(line)
    return "\n".join(joined).strip().encode("utf-8")


def _img_src(body: str) -> str:
    low = body.lower()
    at = low.find("src=")
    if at < 0:
        return ""
    after = body[at + 4:].lstrip()
    if not after or after[0] not in "\"'":
        return ""
    end = after.find(after[0], 1)
    return after[1:end] if end > 0 else ""


def clipboard_store(args):
    """clipboard-store [--filter]: the shelf's payload filter, stdin to stdout."""
    data = sys.stdin.buffer.read()
    if "--filter" in args:
        data = strip_browser_markup(data)
    sys.stdout.buffer.write(data)
    sys.stdout.buffer.flush()
    return 0
