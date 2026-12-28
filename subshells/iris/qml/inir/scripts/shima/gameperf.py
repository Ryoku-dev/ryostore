#!/usr/bin/env python3
"""The newest MangoHud sample of the focused game, one JSON object a line.

MangoHud writes its CSV from inside the game, so the log is the one the game's process tree
holds open; an XWayland window has no such tree, so its configured log folders are searched.
"""
from __future__ import annotations

import csv
import json
import math
import os
from pathlib import Path
import re
import time

from . import core

PROC = Path("/proc")
METRICS = ("fps", "frametime", "cpu_load", "cpu_power", "gpu_load", "cpu_temp", "gpu_temp",
           "gpu_core_clock", "gpu_mem_clock", "gpu_vram_used", "gpu_power", "gpu_voltage", "ram_used",
           "swap_used", "process_rss", "cpu_mhz", "elapsed")
METADATA = {"os": "osName", "cpu": "cpuName", "gpu": "gpuName", "kernel": "kernelVersion",
            "driver": "gpuDriver", "cpuscheduler": "cpuScheduler"}
FRESH_MS = 3000
IGNORED = {"app", "com", "game", "gamescope", "net", "org", "proton", "steam", "wine"}


def _fields(line: str):
    return [f.strip() for f in next(csv.reader([line]), [])] if line else []


def _number(text):
    try:
        value = float(text)
    except (TypeError, ValueError):
        return None
    return value if math.isfinite(value) else None


def _head(path: Path, limit=65536):
    try:
        with open(path, "rb") as handle:
            return handle.read(limit).decode("utf-8", "replace").splitlines()
    except OSError:
        return []


def _bytes(path: Path) -> bytes:
    try:
        return path.read_bytes()
    except OSError:
        return b""


def _header(path: Path):
    return next((f for f in map(_fields, _head(path)) if f[:2] == ["fps", "frametime"]), [])


def _is_log(path: Path) -> bool:
    return path.name.lower().endswith(".csv") and not path.name.endswith("_summary.csv") and path.is_file()


def _tree(root: int):
    pending, seen = [root], []
    while pending:
        pid = pending.pop()
        if pid > 0 and pid not in seen:
            seen.append(pid)
            children = _bytes(PROC / str(pid) / "task" / str(pid) / "children").split()
            pending += [int(c) for c in children if c.isdigit()]
    return seen


def _ancestors(pid: int):
    seen = []
    while pid > 0 and pid not in seen:
        seen.append(pid)
        found = re.search(rb"^PPid:\t(\d+)", _bytes(PROC / str(pid) / "status"), re.M)
        pid = int(found.group(1)) if found else 0
    return seen


def _open_files(pid):
    try:
        links = list((PROC / str(pid) / "fd").iterdir())
    except OSError:
        return []
    out = []
    for link in links:
        try:
            out.append(os.readlink(link))
        except OSError:
            pass
    return out


def _command(pid: int) -> str:
    return " ".join(p for p in _bytes(PROC / str(pid) / "cmdline").decode("utf-8", "replace").split("\0") if p)


def _details(pid: int) -> dict:
    if pid <= 0:
        return {}
    pids = _tree(pid)
    pids += [p for p in _ancestors(pid) if p not in pids]
    commands = [_command(p).lower() for p in pids]
    maps = "\n".join(_bytes(PROC / str(p) / "maps").decode("utf-8", "replace") for p in pids).lower()
    api = "Vulkan" if "libvulkan" in maps or "winevulkan" in maps else \
        "OpenGL" if any(t in maps for t in ("libgl.so", "libglx", "libgles")) else ""
    wine = ""
    for command in commands:
        if "proton" in command:
            wine = re.search(r"proton[^/\s]*", command).group(0)
            break
        if "wine" in command:
            wine = "Wine"
    fex = "fex" in "\n".join(commands) or "fex" in maps
    return {"sourcePid": pid, "graphicsApi": api, "wineProton": wine,
            "fexStats": "FEX detected" if fex else ""}


class Monitor:
    def __init__(self, options):
        self.pid = options["pid"]
        self.options = options
        words = options["app_id"] + " " + (options["name"] if options["allow_title"] else "")
        self.identity = {t for t in re.findall(r"[a-z0-9]+", words.lower())
                         if len(t) >= 3 and re.search("[a-z]", t) and t not in IGNORED}
        self.path, self.header, self.static, self.details = None, [], {}, {}
        self.last_discovery, self.ambiguous = 0.0, False

    def use(self, path: Path, owned: bool) -> bool:
        header = _header(path)
        if not header:
            return False
        lines, static = _head(path), {}
        for row, following in zip(lines, lines[1:]):
            names = _fields(row)
            if names[:1] == ["os"]:
                static = {METADATA[n]: v for n, v in zip(names, _fields(following)) if n in METADATA}
                break
        static["mangoHudVersion"] = next((v.strip() for v in _head(path, 4096)
                                          if re.fullmatch(r"v\d+(?:\.\d+)+", v.strip())), "")
        owners = [] if owned else sorted(int(p.name) for p in PROC.iterdir()
                                         if p.name.isdigit() and str(path) in _open_files(p.name))
        self.details = _details(owners[0] if owners else self.pid)
        self.path, self.header, self.static = path, header, static
        return True

    def discover(self, now: float):
        self.last_discovery, self.ambiguous = now, False
        if self.options["log_file"]:
            self.use(Path(self.options["log_file"]), False)
            return
        held = [Path(f) for pid in _tree(self.pid) for f in _open_files(pid) if not f.endswith(" (deleted)")]
        held = [p for p in held if _is_log(p)]
        if held and self.use(max(held, key=lambda p: p.stat().st_mtime), True):
            return
        if not self.options["allow_directory"]:
            return
        if not (_bytes(PROC / str(self.pid) / "comm").strip().lower().startswith(b"xwayland")
                or re.search(r"(?:^|/)xwayland(?:-satellite)?(?:\s|$)", _command(self.pid).lower())):
            return
        found = set()
        for folder in self.options["log_dirs"]:
            found.update(p for p in Path(os.path.expanduser(folder)).glob("*.csv") if _is_log(p))
        valid = [p for p in found
                 if any(t in re.sub("[^a-z0-9]", "", p.stem.lower()) for t in self.identity)
                 and 0 <= (now - p.stat().st_mtime) * 1000 <= FRESH_MS and _header(p)]
        if len(valid) == 1:
            self.use(valid[0], False)
        self.ambiguous = len(valid) > 1

    def sample(self) -> dict:
        try:
            with open(self.path, "rb") as handle:
                handle.seek(max(handle.seek(0, os.SEEK_END) - 131072, 0))
                tail = handle.read().decode("utf-8", "replace").splitlines()
            info = self.path.stat()
        except OSError:
            return {"available": False}
        for line in reversed(tail):
            row = _fields(line)
            if len(row) >= len(self.header) and None not in map(_number, row[:2]):
                break
        else:
            return {"available": False}
        values = dict(zip(self.header, row))
        out = {"available": True, **{name: _number(values.get(name)) for name in METRICS}, **self.static}
        out["sampleId"] = f"{info.st_ino}:{info.st_size}:{info.st_mtime_ns}"
        out["logAgeMs"] = max(int((time.time() - info.st_mtime) * 1000), 0)
        return out

    def snapshot(self) -> dict:
        now = time.time()
        if self.path is None and now - self.last_discovery >= self.options["discovery"]:
            self.discover(now)
        out = {"pid": self.pid, "targetKey": self.options["target_key"], "available": False, "logAgeMs": -1}
        if self.ambiguous:
            out["ambiguous"] = True
        if self.path is None:
            return out
        out.update(self.sample())
        out.update(self.details)
        if not out["available"] or out["logAgeMs"] > FRESH_MS:
            self.path, self.header, self.static, self.details = None, [], {}, {}
        return out


VALUES = {"--pid": "pid", "--target-key": "target_key", "--target-app-id": "app_id",
          "--target-name": "name", "--log-file": "log_file", "--log-dir": "log_dirs",
          "--interval-ms": "interval", "--discovery-interval-ms": "discovery"}
FLAGS = {"--allow-directory-fallback": "allow_directory", "--allow-title-match": "allow_title",
         "--watch": "watch"}


def game_monitor(args):
    """game-performance-monitor --pid N [--watch] [--log-dir D]...: see VALUES and FLAGS."""
    options = {"pid": None, "target_key": "", "app_id": "", "name": "", "log_file": "", "log_dirs": [],
               "interval": 500, "discovery": 2000, "allow_directory": False, "allow_title": False,
               "watch": False}
    rest = list(args)
    while rest:
        arg = rest.pop(0)
        flag, inline = arg.split("=", 1) if arg.startswith("--") and "=" in arg else (arg, None)
        if flag in FLAGS:
            options[FLAGS[flag]] = True
            continue
        if flag not in VALUES:
            return core.fail(f"game-performance-monitor: unrecognized argument: {flag}", 2)
        value = inline if inline is not None else rest.pop(0) if rest else ""
        key = VALUES[flag]
        if key == "log_dirs":
            options[key].append(value)
        elif key in ("pid", "interval", "discovery"):
            if value.strip().isdigit():
                options[key] = int(value)
        else:
            options[key] = value
    if options["pid"] is None:
        return core.fail("game-performance-monitor: --pid is required", 2)
    options["discovery"] = max(options["discovery"] / 1000, 0.1)
    monitor = Monitor(options)
    if options["watch"] and not core.die_with_parent():
        return 1
    while True:
        print(json.dumps(monitor.snapshot()), flush=True)
        if not options["watch"]:
            return 0
        time.sleep(max(options["interval"] / 1000, 0.05))
