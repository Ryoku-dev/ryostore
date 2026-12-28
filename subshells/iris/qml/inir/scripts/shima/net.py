#!/usr/bin/env python3
"""Network probes: the two verbs that answer a capability word and then a series."""
from __future__ import annotations

import ipaddress
import os
from pathlib import Path
import signal
import socket
import sys
import time

from . import core


def latency_monitor(args):
    """__latency-monitor --probe | <address> <port>: one microsecond figure a second."""
    if len(args) == 1 and args[0] == "--probe":
        core.say("inir-latency-v1")
        return 0
    if len(args) != 2:
        return core.fail("usage: shima __latency-monitor <address> <port>", 2)
    host, port_text = args
    try:
        ipaddress.ip_address(host)
    except ValueError:
        return core.fail("usage: shima __latency-monitor <address> <port>", 2)
    try:
        port = int(port_text)
    except ValueError:
        return core.fail("usage: shima __latency-monitor <address> <port>", 2)
    if not 1 <= port <= 65535:
        return core.fail("usage: shima __latency-monitor <address> <port>", 2)
    if not core.die_with_parent():
        return 0
    signal.signal(signal.SIGINT, signal.SIG_DFL)
    while True:
        core.say(str(_sample(host, port)))
        time.sleep(1)


def _sample(host: str, port: int) -> int:
    """Connect time in microseconds; a refused port still answers, like the Go one did."""
    started = time.monotonic()
    link = socket.socket(socket.AF_INET if ":" not in host else socket.AF_INET6,
                         socket.SOCK_STREAM)
    link.settimeout(2)
    try:
        link.connect((host, port))
        return int((time.monotonic() - started) * 1_000_000)
    except ConnectionRefusedError:
        return int((time.monotonic() - started) * 1_000_000)
    except OSError:
        return -1
    finally:
        link.close()


def network_details(args):
    """__network-details: the default route, as four key=value lines."""
    if len(args) == 1 and args[0] == "--probe":
        core.say("inir-network-details-v1")
        return 0
    if args:
        return core.fail("usage: shima __network-details", 2)
    name, gateway = _default_route()
    local = ""
    mac = ""
    if name:
        try:
            mac = (Path("/sys/class/net") / name / "address").read_text().strip()
        except OSError:
            mac = ""
        local = _local_address(gateway or "8.8.8.8")
    core.say(f"interface={name}")
    core.say(f"local={local}")
    core.say(f"gateway={gateway}")
    core.say(f"mac={mac}")
    return 0


def _default_route():
    """(device, gateway) of the lowest-metric default IPv4 route in /proc/net/route."""
    try:
        rows = Path("/proc/net/route").read_text().splitlines()[1:]
    except OSError:
        return "", ""
    best = None
    for row in rows:
        fields = row.split()
        if len(fields) < 8 or fields[1] != "00000000" or fields[7] != "00000000":
            continue
        try:
            flags = int(fields[3], 16)
            metric = int(fields[6])
        except ValueError:
            continue
        if not flags & 1:
            continue
        if best is not None and metric >= best[0]:
            continue
        best = (metric, fields[0], _hex_ip(fields[2]))
    if best is None:
        return "", ""
    return best[1], best[2]


def _hex_ip(value: str) -> str:
    try:
        raw = bytes.fromhex(value)
    except ValueError:
        return ""
    if len(raw) != 4:
        return ""
    return ".".join(str(byte) for byte in reversed(raw))


def _local_address(via: str) -> str:
    """The source address this host would use for that next hop, without sending anything."""
    link = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    try:
        link.connect((via, 53))
        return link.getsockname()[0]
    except OSError:
        return ""
    finally:
        link.close()


# Ryoku's own hotspot profile: its Wi-Fi page and the switches here are one hotspot.
HOTSPOT = "RyokuHotspot"
HOTSPOT_FIELDS = {"ssid": "802-11-wireless.ssid", "band": "802-11-wireless.band",
                  "password": "802-11-wireless-security.psk"}


def hotspot(args):
    """hotspot show | set <ssid|band|password> <value> | start <ssid> <band> [password]."""
    if args == ["show"]:
        code, out, _ = core.run(["nmcli", "-s", "-e", "no", "-g", ",".join(HOTSPOT_FIELDS.values()),
                                 "connection", "show", "id", HOTSPOT])
        values = out.decode("utf-8", "replace").split("\n") if code == 0 else []
        core.dump({name: value for name, value in zip(HOTSPOT_FIELDS, values) if value})
        return 0
    if len(args) == 3 and args[0] == "set" and args[1] in HOTSPOT_FIELDS:
        code, _, err = core.run(["nmcli", "connection", "modify", "id", HOTSPOT, HOTSPOT_FIELDS[args[1]], args[2]])
        # 10: no profile yet, and `start` makes it with these values
        return 0 if code in (0, 10) else core.fail(err.decode("utf-8", "replace").strip())
    if len(args) in (3, 4) and args[0] == "start":
        code, _, err = core.run(["nmcli", "-w", "45", "connection", "up", "id", HOTSPOT])
        if code == 10:
            password = ["password", args[3]] if len(args) == 4 and args[3] else []
            code, _, err = core.run(["nmcli", "device", "wifi", "hotspot", "con-name", HOTSPOT,
                                     "ssid", args[1], "band", args[2], *password])
        return 0 if code == 0 else core.fail(err.decode("utf-8", "replace").strip())
    return core.fail("usage: shima hotspot show | set <ssid|band|password> <value> | start <ssid> <band> [password]", 2)
