#!/usr/bin/env python3
"""The account picture in the profile card, through AccountsService."""
from __future__ import annotations

import os
import shutil
from pathlib import Path

from . import core

LARGE = 1048576
KEEP = (".png", ".jpg", ".jpeg")


def _account_user() -> str:
    return os.environ.get("USER") or os.environ.get("LOGNAME") or str(os.getuid())


def _object_path(busctl: str) -> str:
    code, out, _ = core.text([busctl, "--system", "call", "org.freedesktop.Accounts",
                              "/org/freedesktop/Accounts", "org.freedesktop.Accounts",
                              "FindUserByName", "s", _account_user()])
    if code != 0:
        return ""
    value = out.strip()
    if value.startswith("o "):
        value = value[2:].strip()
    if value.startswith('"') and value.endswith('"'):
        value = value[1:-1].replace('\\"', '"')
    return value if value.startswith("/org/freedesktop/Accounts/User") else ""


def _shrink(image: Path, work: Path) -> str:
    """Square, 8-bit, under the AccountsService size limit, or no path at all."""
    magick = shutil.which("magick") or shutil.which("convert")
    if not magick:
        return ""
    target = work / "avatar.png"
    for side in ("512", "256"):
        dims = f"{side}x{side}"
        code, _, _ = core.text([magick, f"{image}[0]", "-auto-orient", "-resize", f"{dims}^",
                                "-gravity", "center", "-extent", dims, "-depth", "8",
                                "-strip", str(target)])
        if code != 0:
            return ""
        if target.is_file() and 0 < target.stat().st_size <= LARGE:
            return str(target)
    return ""


def set_avatar(args):
    """__set-avatar [--check] IMAGE_FILE: the object path, or the new icon."""
    check = bool(args) and args[0] == "--check"
    rest = args[1:] if check else args
    if len(rest) != 1:
        return core.fail("usage: shima __set-avatar [--check] IMAGE_FILE", 2)
    image = Path(rest[0])
    try:
        info = image.stat()
    except OSError:
        return core.fail("usage: shima __set-avatar [--check] IMAGE_FILE", 2)
    if not os.path.isfile(image) or image.is_symlink():
        return core.fail("usage: shima __set-avatar [--check] IMAGE_FILE", 2)
    busctl = shutil.which("busctl")
    if not busctl:
        return core.fail("shima avatar: busctl is not installed", 1)
    path = str(image.resolve())
    object_path = _object_path(busctl)
    if not object_path:
        return core.fail("shima avatar: could not resolve AccountsService user object", 1)
    if check:
        core.say(object_path)
        return 0
    work = core.private_temp("avatar-") if info.st_size > LARGE or \
        image.suffix.lower() not in KEEP else None
    if work is not None:
        shrunk = _shrink(image, work)
        if not shrunk:
            shutil.rmtree(work, ignore_errors=True)
            magick = shutil.which("magick") or shutil.which("convert")
            if not magick:
                return core.fail("shima avatar: ImageMagick is needed to shrink the avatar", 1)
            return core.fail("shima avatar: avatar exceeds the AccountsService size limit", 1)
        path = shrunk
    code, _, _ = core.text([busctl, "--system", "call", "org.freedesktop.Accounts",
                            object_path, "org.freedesktop.Accounts.User", "SetIconFile",
                            "s", path])
    if work is not None:
        shutil.rmtree(work, ignore_errors=True)
    if code != 0:
        return core.fail("shima avatar: AccountsService refused the new picture", 1)
    return 0
