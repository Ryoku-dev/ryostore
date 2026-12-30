#!/usr/bin/env python3
"""Tells where the pointer is, on compositors that say so (ext-image-copy-capture): a line `OUTPUT X Y WIDE TALL`, in the
screen's own pixels, whenever it has moved, and `OUTPUT` alone when it leaves. No picture is ever taken. Ends with 3 where there is no such thing."""
import os
import socket
import struct
import sys
import time

BEAT = 1 / 60
MANAGERS = {"wl_seat": 1, "ext_output_image_capture_source_manager_v1": 1, "ext_image_copy_capture_manager_v1": 1}


def text(s: str) -> bytes:
    b = s.encode() + b"\0"
    return struct.pack("=I", len(b)) + b + b"\0" * (-len(b) % 4)


def read_text(b: bytes, at: int) -> tuple[str, int]:
    n = struct.unpack_from("=I", b, at)[0]
    return b[at + 4:at + 3 + n].decode(errors="replace"), at + 4 + (n + 3) // 4 * 4


class Wayland:
    def __init__(self) -> None:
        path = os.path.join(os.environ.get("XDG_RUNTIME_DIR", ""), os.environ.get("WAYLAND_DISPLAY", "wayland-0"))
        self.sock = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
        self.sock.connect(path)
        self.last, self.rest = 1, b""

    def new(self) -> int:
        self.last += 1
        return self.last

    def send(self, who: int, what: int, body: bytes = b"") -> None:
        self.sock.sendall(struct.pack("=II", who, (len(body) + 8) << 16 | what) + body)

    def events(self):
        got = self.sock.recv(65536)
        if not got:
            raise SystemExit(0)
        self.rest += got
        while len(self.rest) >= 8:
            who, head = struct.unpack_from("=II", self.rest)
            size = head >> 16
            if size < 8 or len(self.rest) < size:
                return
            body, self.rest = self.rest[8:size], self.rest[size:]
            yield who, head & 0xFFFF, body


def main() -> int:
    w = Wayland()
    registry, ready = w.new(), w.new()
    w.send(1, 1, struct.pack("=I", registry))
    w.send(1, 0, struct.pack("=I", ready))
    have, screens, sessions, waiting, pointer = {}, {}, {}, True, 0

    def bind(name: int, kind: str, version: int) -> int:
        new = w.new()
        w.send(registry, 0, struct.pack("=I", name) + text(kind) + struct.pack("=II", version, new))
        return new

    def watch(screen: int) -> None:
        source, session = w.new(), w.new()
        w.send(have["ext_output_image_capture_source_manager_v1"], 0, struct.pack("=II", source, screen))
        w.send(have["ext_image_copy_capture_manager_v1"], 1, struct.pack("=III", session, source, pointer))
        w.send(source, 0)
        sessions[session] = screen

    while True:
        news = {}
        for who, what, b in w.events():
            if who == 1 and what == 0:
                print(read_text(b, 8)[0], file=sys.stderr)
                return 1
            if who == registry and what == 0:
                name = struct.unpack_from("=I", b)[0]
                kind, at = read_text(b, 4)
                version = struct.unpack_from("=I", b, at)[0]
                if kind == "wl_output" and version >= 4:
                    screen = bind(name, kind, 4)
                    screens[screen] = {"id": name, "name": "", "size": (0, 0), "turned": False}
                    if not waiting:
                        watch(screen)
                elif kind in MANAGERS and kind not in have:
                    have[kind] = bind(name, kind, MANAGERS[kind])
            elif who == registry and what == 1:
                gone = struct.unpack("=I", b)[0]
                for session, screen in list(sessions.items()):
                    if screens[screen]["id"] == gone:
                        w.send(session, 0)
                        del sessions[session]
            elif who == ready and waiting:
                waiting = False
                if len(have) < len(MANAGERS):
                    return 3
                pointer = w.new()
                w.send(have["wl_seat"], 0, struct.pack("=I", pointer))
                for screen in screens:
                    watch(screen)
            elif who in screens:
                s = screens[who]
                if what == 0:
                    at = read_text(b, read_text(b, 20)[1])[1]
                    s["turned"] = struct.unpack_from("=i", b, at)[0] % 2 == 1
                elif what == 1 and struct.unpack_from("=I", b)[0] & 1:
                    s["size"] = struct.unpack_from("=ii", b, 4)
                elif what == 4:
                    s["name"] = read_text(b, 0)[0]
            elif who in sessions:
                s = screens[sessions[who]]
                if what == 1:
                    news[s["name"]] = ""
                elif what == 2 and s["size"][0] > 0:
                    wide, tall = s["size"][::-1] if s["turned"] else s["size"]
                    x, y = struct.unpack("=ii", b)
                    news[s["name"]] = f" {x} {y} {wide} {tall}"
        for name, at in news.items():
            print(name + at, flush=True)
        if news:
            time.sleep(BEAT)        # a fast mouse speaks a thousand times a second; what came meanwhile is read in one go


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (OSError, KeyboardInterrupt):
        sys.exit(3)
