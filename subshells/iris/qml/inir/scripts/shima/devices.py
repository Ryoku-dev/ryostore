#!/usr/bin/env python3
"""Host facts the cards read: camera, USB, sensors, screen time and lock keys."""
from __future__ import annotations

import importlib.util
import json
import os
from pathlib import Path
import re

from . import core

DEV = Path("/dev")
PROC = Path("/proc")
USB_ROOT = Path("/sys/bus/usb/devices")


def _read(path: Path) -> str:
    try:
        return path.read_text(errors="replace").strip()
    except OSError:
        return ""


def camera(args):
    """camera-snapshot: {"hasCamera", "apps"}; a camera is never opened to find its owner."""
    if args:
        return core.fail("usage: shima-accel camera-snapshot", 2)
    cameras = {str(node) for node in DEV.glob("video*") if re.fullmatch(r"video\d+", node.name)}
    apps = set()
    for process in PROC.iterdir() if cameras else ():
        if not process.name.isdigit():
            continue
        try:
            held = any(os.readlink(link) in cameras for link in (process / "fd").iterdir())
        except OSError:
            continue
        name = _read(process / "comm") if held else ""
        if name and name not in ("pipewire", "wireplumber"):
            apps.add(name)
    core.dump({"hasCamera": bool(cameras), "apps": sorted(apps)})
    return 0


GENERIC = re.compile(r"(?i)^(usb|gaming|wireless|2\.4g|generic|hid)\b|receiver|device|composite")
JUNK = re.compile(r"(?i)demo|^uac\d*\b|^usb(\s*(device|audio|composite device))?$|^[0-9a-f]{4}$")
PAD = re.compile(r"(?i)pad|controller|joystick|dualsense|dualshock|xbox|8bitdo|joy-?con")
WEARABLE = re.compile(r"(?i)head(set|phone)|buds|earphone|airpods")
NOISE = re.compile(r"(?i)[,.]?\s*(co\.?|ltd\.?|inc\.?|corp(oration)?\.?|llc|gmbh|technology|technologies"
                   r"|electronics?|semiconductor|international|computer|limited)\b")


def _short_vendor(vendor: str) -> str:
    cleaned = vendor
    for _ in range(3):
        cleaned = NOISE.sub("", cleaned).strip(" ,.-")
    return cleaned or vendor


def _usb_kind(interfaces, device_class, name):
    """What the plug is, or None for hubs and storage (a drive is announced elsewhere)."""
    classes = [i[:2] for i in interfaces] or [device_class]
    if set(classes) == {"09"}:
        return None
    for one in interfaces:
        if one.startswith("03") and one.endswith("02"):
            return "mouse"
        if one.startswith("03") and one.endswith("01"):
            return "keyboard"
    if any(i[:4] in ("ff5d", "ff47", "ff58") for i in interfaces) or "03" in classes and PAD.search(name):
        return "controller"
    if "08" in classes:
        return None
    if "0e" in classes:
        return "webcam"
    if "01" in classes:
        return "headset" if WEARABLE.search(name) else "audio"
    if "06" in classes or any(i.startswith("ff42") for i in interfaces) \
            or "e0" in classes and ("0a" in classes or "02" in classes):
        return "phone"
    for code, kind in (("e0", "bluetooth"), ("07", "printer"), ("0b", "smartcard"),
                       ("02", "serial"), ("0a", "serial"), ("03", "input")):
        if code in classes:
            return kind
    return "device"


def usb(args):
    """usb-snapshot: {"devices":[{"id","name","kind"}]} from the kernel's USB tree."""
    if args:
        return core.fail("usage: shima-accel usb-snapshot", 2)
    devices = []
    for entry in sorted(USB_ROOT.iterdir()) if USB_ROOT.is_dir() else ():
        vendor_id = _read(entry / "idVendor")
        if ":" in entry.name or entry.name.startswith("usb") or not vendor_id:
            continue
        triples = ["".join(_read(sub / f"bInterface{part}") for part in ("Class", "SubClass", "Protocol"))
                   for sub in sorted(entry.glob(entry.name + ":*"))]
        product = _read(entry / "product")
        kind = _usb_kind([t.lower() for t in triples if len(t) == 6],
                         _read(entry / "bDeviceClass").lower(), product)
        if not kind:
            continue
        vendor = _short_vendor(_read(entry / "manufacturer"))
        name = product
        if not product or vendor and JUNK.search(product):
            name = vendor or product
        elif vendor and vendor.lower() not in product.lower() and (GENERIC.search(product) or re.fullmatch(
                r"(?=.*\d)(?=.*[A-Za-z])[A-Za-z0-9-]{4,14}", product)):
            name = f"{vendor} {product}"
        devices.append({"id": f"{entry.name}/{vendor_id}:{_read(entry / 'idProduct')}",
                        "name": " ".join(name.split()), "kind": kind})
    core.dump({"devices": devices})
    return 0


# -------------------------------------------------------------- sensors

CPU_HWMON = ("coretemp", "k10temp", "zenpower", "fam15h_power", "cpu_thermal", "via_cputemp")
GPU_HWMON = ("amdgpu", "radeon", "nouveau", "nvidia", "i915", "xe", "panfrost", "lima", "v3d", "vc4")
BOARD_HWMON = ("nct6775", "it87", "w83627ehf", "lm75", "lm78", "lm85")


def _temps(hwmon: Path):
    return [(p, _read(p.with_name(p.name[:-len("_input")] + "_label")))
            for p in sorted(hwmon.glob("temp*_input"))]


def _says_cpu(label: str) -> bool:
    words = set(re.findall(r"[a-z0-9]+", label.lower()))
    return not words & {"vrm", "vr", "soc", "pch"} and bool(words & {"cpu", "package", "tdie", "tctl", "processor"})


def _cpu_input(hwmon: Path, name: str):
    found = _temps(hwmon)
    needles = ["package"] if name == "coretemp" else \
        ["tdie", "tctl"] if name in ("k10temp", "zenpower", "fam15h_power") else []
    for needle in needles:
        for path, label in found:
            if needle in label.lower():
                return path, label
    if not needles:
        for path, label in found:
            if _says_cpu(label):
                return path, label
    return found[0] if found else None


def sensors(args):
    """detect-sensors [sysfs]: the stable paths ResourceUsage.qml reads, one key:path a line."""
    root = Path(args[0] if args else "/sys")
    hwmons = sorted((root / "class/hwmon").glob("*"))
    names = {hw: _read(hw / "name").lower() for hw in hwmons}
    cpu = None
    for wanted in CPU_HWMON:
        cpu = next((c for hw in hwmons if names[hw] == wanted and (c := _cpu_input(hw, wanted))), None)
        if cpu:
            break
    if not cpu:
        for zone in sorted((root / "class/thermal").glob("*")):
            kind = _read(zone / "type").lower()
            if (zone / "temp").is_file() and (kind in ("x86_pkg_temp", "cpu", "cpu_thermal", "processor",
                                                       "package") or re.fullmatch(r"cpu\d+", kind)):
                cpu = (zone / "temp", kind)
                break
    if not cpu:
        cpu = next((c for hw in hwmons if names[hw] in BOARD_HWMON
                    and (c := _cpu_input(hw, "board")) and _says_cpu(c[1])), None)

    cards = []
    for card in (root / "class/drm").glob("card*"):
        number = card.name[4:]
        if number.isdigit() and (card / "device").exists():
            device = (card / "device").resolve()
            vendor = _read(device / "vendor").lower()
            cards.append(((vendor != "0x10de", not (device / "gpu_busy_percent").is_file(), int(number)),
                          card, device, vendor))
    out = {}
    if cpu:
        out["cpu"] = str(cpu[0].resolve())
        out["cpuLabel"] = cpu[1]
    if cards:
        _, card, device, vendor = min(cards)
        out.update(gpuDevice=str(device), gpuVendor=vendor, gpuCard=str(card))
        runtime = device / "power/runtime_status"
        if runtime.exists():
            out["gpuRuntime"] = str(runtime.resolve())
        for hw in hwmons:
            if names[hw] not in GPU_HWMON or (hw / "device").resolve() != device:
                continue
            found = _temps(hw)
            pick = next((f for f in found if "edge" in f[1].lower()), None) or \
                next((f for f in found if f[1].strip().lower() in ("", "gpu", "gpu core", "core")), None)
            if pick:
                out["gpu"], out["gpuLabel"] = str(pick[0].resolve()), pick[1]
                break
    for key in sorted(out):
        if out[key]:
            core.say(f"{key}:{out[key]}")
    return 0


# ---------------------------------------------------------- screen time


def _number(value) -> int:
    return value if isinstance(value, int) and not isinstance(value, bool) and value >= 0 else 0


def _add_hours(total, hours):
    if isinstance(hours, list) and len(hours) == 24:
        for index, value in enumerate(hours):
            total[index] += _number(value)


def screen_time(args):
    """screen-time-history <day files...>: the merged history in one JSON object."""
    history = {"totalSeconds": 0, "hourly": [0] * 24, "apps": {}}
    for name in args:
        try:
            raw = Path(name).read_bytes()
        except FileNotFoundError:
            continue
        except OSError as error:
            return core.fail(f"screen-time-history: {name}: {error.strerror or error}", 1)
        try:
            day = json.loads(raw)
        except ValueError:
            continue
        if not isinstance(day, dict) or not _number(day.get("totalSeconds")):
            continue
        history["totalSeconds"] += day["totalSeconds"]
        _add_hours(history["hourly"], day.get("hourly"))
        apps = day.get("apps")
        for key, entry in apps.items() if isinstance(apps, dict) else ():
            if not isinstance(entry, dict):
                continue
            app = history["apps"].setdefault(key, {
                "name": entry.get("name") or key, "originalId": entry.get("originalId") or "",
                "seconds": 0, "hourly": [0] * 24})
            app["seconds"] += _number(entry.get("seconds"))
            _add_hours(app["hourly"], entry.get("hourly"))
    core.dump(history)
    return 0


# ------------------------------------------------------------ lock keys


def keyboard_locks(args):
    """keyboard-lock-daemon [--once]: the shipped evdev reader, or an answer without it."""
    script = core.SCRIPTS / "daemon" / "keyboard_lock_state_daemon.py"
    if not script.is_file():
        return core.fail("shima: the keyboard state reader is not installed", 1)
    if importlib.util.find_spec("evdev") is None:
        return core.fail("shima: reading the keyboard lights needs the evdev module", 1)
    once = args[:1] == ["--once"]
    # Not tied to stdin: the shell closes a Process's stdin at once, so EOF means nothing.
    if not once and not core.die_with_parent():
        return 1
    return core.follow([core.PYTHON, str(script), *(["--once"] if once else [])])
