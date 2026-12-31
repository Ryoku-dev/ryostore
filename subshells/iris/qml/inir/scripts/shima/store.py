#!/usr/bin/env python3
"""Packages and the equalizer. Queries read the package manager; every change goes to Ryoku."""
from __future__ import annotations

import json
import re
import shutil
import sys

from . import core

PACKAGE = re.compile(r"^[A-Za-z0-9@._+][A-Za-z0-9@._+-]*$")
FREQUENCIES = (31, 63, 125, 250, 500, 1000, 2000, 4000, 8000, 16000)


def _manager() -> str:
    if shutil.which("ryoku-host"):
        code, out, _ = core.text(["ryoku-host", "capabilities"], timeout=8)
        try:
            found = json.loads(out).get("packageManager") if code == 0 else ""
        except (ValueError, AttributeError):
            found = ""
        if found:
            return str(found)
    for program, name in (("pacman", "pacman"), ("xbps-query", "xbps"), ("apt", "apt"),
                          ("dnf", "dnf")):
        if shutil.which(program):
            return name
    return "unknown"


def _aur_helper() -> str:
    return next((name for name in ("yay", "paru") if shutil.which(name)), "noaur")


def _installed(manager: str, flatpak: bool) -> int:
    queries = {"pacman": ["pacman", "-Qq"], "xbps": ["xbps-query", "-l"],
               "apt": ["dpkg", "--get-selections"], "dnf": ["rpm", "-qa", "--qf", "%{NAME}\\n"]}
    if manager not in queries:
        return core.fail("shima catalog: unknown package manager", 1)
    code, out, _ = core.text(queries[manager], timeout=30)
    if code:
        return core.fail(f"shima catalog: {manager} installed query failed (exit {code})", 1)
    for fields in map(str.split, out.splitlines()):
        if manager == "xbps":
            if len(fields) > 1 and fields[0] == "ii":
                core.say(fields[1].rsplit("-", 1)[0])
        elif fields and not (manager == "apt" and fields[1:2] == ["deinstall"]):
            core.say(fields[0])
    if flatpak:
        core.say("---FLATPAK---")
        if shutil.which("flatpak"):
            code, out, _ = core.text(["flatpak", "list", "--app", "--columns=application"],
                                     timeout=30)
            if code == 0:
                sys.stdout.write(out)
    return 0


def _nearest_first(text: str, query: str, limit: int) -> list:
    """Order pacman's rows by how well the name answers, so the limit never drops an exact one."""
    found = []
    for line in text.splitlines():
        if not line.strip():
            continue
        if line[0] in " \t":
            if found:
                found[-1][1].append(line)
            continue
        found.append((line.split("/", 1)[-1].split(" ", 1)[0].lower(), [line]))
    want = query.strip().lower()
    found.sort(key=lambda row: 0 if row[0] == want else 1 if row[0].startswith(want)
               else 2 if want in row[0] else 3)
    seen, out, count = set(), [], 0
    for name, lines in found:
        if name not in seen and count < limit:
            seen.add(name)
            out += lines
            count += 1
    return out


def _search(query: str, installed: bool) -> int:
    if not query.strip():
        return 0
    limit = 100 if installed else 200
    if shutil.which("pacman"):
        program = "pacman"
        if not installed and _aur_helper() != "noaur":
            program = _aur_helper()
        code, out, err = core.text([program, "-Qs" if installed else "-Ss", "--", query],
                                   timeout=60)
        if code and not out.strip():
            return core.fail(f"shima catalog: {program} search failed: {err.strip()}", 1)
        core.say("\n".join(_nearest_first(out, query, limit)))
        return 0
    if shutil.which("xbps-query"):
        code, out, _ = core.text(["xbps-query", "-s" if installed else "-Rs", "--", query],
                                 timeout=60)
        rows = re.findall(r"^\[(.)[^\]]*\]\s+(\S+)-([^-\s]+)\s+(.*)$", out, re.M)
        for status, name, version, summary in rows[:limit]:
            core.say(f"__ROW__\txbps\t{status}\t{name}\t{version}\t{summary}")
        return 0
    return core.fail("shima catalog: package search needs pacman or xbps", 1)


def catalog(args):
    """__package-catalog detect | installed <manager> <flatpak|noflatpak> | search[-installed] <q>"""
    if args == ["detect"]:
        core.say(_manager())
        core.say("flatpak" if shutil.which("flatpak") else "noflatpak")
        core.say(_aur_helper())
        return 0
    if len(args) == 3 and args[0] == "installed" and args[2] in ("flatpak", "noflatpak"):
        return _installed(args[1], args[2] == "flatpak")
    if len(args) == 2 and args[0] in ("search", "search-installed"):
        return _search(args[1], args[0] == "search-installed")
    return core.fail("usage: shima __package-catalog <detect|installed|search|search-installed>", 2)


def _package_command(action: str, manager: str, package: str):
    """The one command for this action, or the line that says why there is none."""
    if action == "update":
        return ["ryoku", "update"], ""
    if action not in ("install", "remove", "uninstall"):
        return None, "cleaning the package cache is Ryoku's (ryoku doctor)"
    if not PACKAGE.match(package):
        return None, "invalid package name"
    verb = "install" if action == "install" else "remove"
    if manager == "flatpak":
        flatpak = "install" if verb == "install" else "uninstall"
        return ["flatpak", flatpak, "-y", "--", package], ""
    # The desktop's helpers ask for the sudo password in this terminal; ryoku-host itself does not.
    if verb == "remove":
        return ["ryoku-pkg-remove", package], ""
    aur = manager in ("yay", "paru", "auto-aur")
    return ["ryoku-pkg-aur-add" if aur else "ryoku-pkg-add", package], ""


def terminal(args):
    """__package-terminal <action> <manager> [package]: the shell already opened the terminal."""
    if len(args) not in (2, 3):
        return core.fail("usage: shima __package-terminal <action> <manager> [package]", 2)
    command, why = _package_command(args[0], args[1], args[2] if len(args) == 3 else "")
    code = 1
    if command is None:
        core.fail(f"shima packages: {why}")
    elif not shutil.which(command[0]):
        code = core.missing(command[0], "packages are managed by Ryoku")
    else:
        sys.stdout.flush()
        code = core.spawn(command)
    core.say("\nPress Enter to close...")
    sys.stdin.readline()
    return code


def _equalizer_state(error: str = "") -> int:
    """ryoku-eq's state in the shape the equalizer page reads."""
    code, out, _ = core.text(["ryoku-eq", "get"], timeout=8)
    try:
        state = json.loads(out) if code == 0 else None
        bands = [{"index": i, "frequency": hz, "gain": state[f"b{i + 1}"]}
                 for i, hz in enumerate(FREQUENCIES)]
    except (ValueError, KeyError, TypeError):
        state, bands = None, []
    core.dump({"serverAvailable": state is not None, "pluginAvailable": state is not None,
               "supported": True, "numBands": len(bands), "splitChannels": False,
               "bypassed": not (state or {}).get("on", False), "bands": bands,
               "error": error or ("" if state is not None else "server_unavailable")})
    return 0


def easyeffects_eq(args):
    """__easyeffects-eq get|bootstrap|configure|set-band <0-9> <dB>|preset <name>, on ryoku-eq."""
    if not shutil.which("ryoku-eq"):
        return core.missing("ryoku-eq", "the equalizer belongs to the desktop")
    action = args[0] if args else "get"
    change = []
    if action == "configure":
        change = ["on"]
    elif action == "set-band" and len(args) == 3:
        try:
            index, gain = int(args[1]), round(float(args[2]))
        except (ValueError, OverflowError):
            return _equalizer_state("invalid_band")
        change = ["set-band", str(index + 1), str(gain)]
    elif action == "preset" and len(args) == 2:
        change = ["preset", args[1]]
    elif action not in ("get", "bootstrap"):
        return core.fail("usage: shima __easyeffects-eq"
                         " <get|bootstrap|configure|set-band INDEX GAIN|preset NAME>", 2)
    if change and core.run(["ryoku-eq", *change], timeout=15)[0]:
        return _equalizer_state("write_failed")
    return _equalizer_state()
