#!/usr/bin/env python3
"""The picture inside a Wallpaper Engine scene (Clips.qml).

    scenepic.py scene.pkg OUT

Workshop covers carry the author's writing; the scene itself holds the real
picture. Its flat layers are laid over one another as the scene places them
and written to OUT.jpg, or OUT.mp4 when the scene is a video. What only the
engine can draw (warps, particles, scripts) is left out, and so are logos. Prints the file it
made; prints nothing when there is no picture to have. Reads one local file,
runs nothing from it, and needs only ffmpeg.
"""
import json
import os
import re
import shutil
import struct
import subprocess
import sys
import tempfile

BIG = 400 << 20  # the most any one picture may unpack to
WIDE = 2560
NOTES = re.compile(r"logo|watermark|signature|clock|album|visuali[sz]er", re.I)


class Puppet(Exception):
    """A figure cut in pieces, which only the engine puts together."""


class Bytes:
    def __init__(self, data):
        self.d, self.p = data, 0

    def take(self, n):
        if n < 0 or self.p + n > len(self.d):
            raise ValueError("short")
        self.p += n
        return self.d[self.p - n:self.p]

    def int(self):
        return struct.unpack("<i", self.take(4))[0]

    def word(self):
        end = self.d.index(b"\0", self.p, self.p + 4096)
        out = self.d[self.p:end]
        self.p = end + 1
        return out.decode("utf-8", "replace")


class Pack:
    def __init__(self, path):
        self.f = open(path, "rb")
        self.size = os.path.getsize(path)
        if not self.name().startswith("PKGV"):
            raise ValueError("not a pack")
        self.at = {}
        n = self.int()
        if not 0 <= n < 100000:
            raise ValueError("count")
        for _ in range(n):
            name = self.name()
            self.at[name] = (self.int(), self.int())
        self.base = self.f.tell()

    def int(self):
        return struct.unpack("<i", self.f.read(4))[0]

    def name(self):
        n = self.int()
        if not 0 <= n < 4096:
            raise ValueError("name")
        return self.f.read(n).decode("utf-8", "replace")

    def get(self, name):
        off, n = self.at[name]
        if off < 0 or n < 0 or self.base + off + n > self.size or n > BIG:
            raise ValueError("place")
        self.f.seek(self.base + off)
        return self.f.read(n)

    def json(self, name):
        return json.loads(self.get(name).decode("utf-8-sig"))


def unlz4(src, size):
    """One LZ4 block."""
    if not 0 < size <= BIG:
        raise ValueError("size")
    out, i, end = bytearray(), 0, len(src)
    while i < end:
        t = src[i]
        i += 1
        n = t >> 4
        if n == 15:
            while True:
                b = src[i]
                i += 1
                n += b
                if b != 255:
                    break
        out += src[i:i + n]
        i += n
        if i >= end:
            break
        back = src[i] | src[i + 1] << 8
        i += 2
        n = (t & 15) + 4
        if n == 19:
            while True:
                b = src[i]
                i += 1
                n += b
                if b != 255:
                    break
        at = len(out) - back
        if back == 0 or at < 0 or len(out) + n > size:
            raise ValueError("lz4")
        if back >= n:
            out += out[at:at + n]
        else:
            piece = bytes(out[at:])
            out += (piece * (n // back + 1))[:n]
    return bytes(out)


def texture(data):
    """(kind, bytes, width, height, seen width, seen height) of a .tex file."""
    b = Bytes(data)
    if not b.word().startswith("TEXV") or not b.word().startswith("TEXI"):
        raise ValueError("tex")
    form, flags, tw, th, iw, ih, _ = (b.int() for _ in range(7))
    box = b.word()
    count, kind, video = b.int(), -1, False
    if box in ("TEXB0003", "TEXB0004"):
        kind = b.int()
    if box == "TEXB0004":
        video = b.int() == 1 and kind == -1
    if flags & 4 or count < 1:
        raise ValueError("moving")
    if not 0 < b.int() < 32:
        raise ValueError("mips")
    if video:
        b.int(), b.int(), b.word(), b.int()
    w, h = b.int(), b.int()
    if not (0 < w <= 16384 and 0 < h <= 16384):
        raise ValueError("size")
    packed, size = (b.int(), b.int()) if box != "TEXB0001" else (0, 0)
    raw = b.take(b.int())
    if packed:
        raw = unlz4(raw, size)
    if video or raw[4:8] == b"ftyp":
        return "mp4", raw, w, h, iw, ih
    if kind != -1:
        return "file", raw, w, h, iw, ih
    name = {0: "rgba", 4: "DXT5", 6: "DXT3", 7: "DXT1"}.get(form)
    if name is None:
        raise ValueError("format")
    return name, raw, w, h, iw, ih


def dds(four, raw, w, h):
    head = struct.pack("<4s7I44x", b"DDS ", 124, 0x81007, h, w, len(raw), 0, 0)
    head += struct.pack("<2I4s5I", 32, 4, four.encode(), 0, 0, 0, 0, 0)
    return head + struct.pack("<5I", 0x1000, 0, 0, 0, 0) + raw


def val(x, other=None):
    if isinstance(x, dict):
        x = x.get("value")
    return other if x is None else x


def nums(x, other):
    x = val(x)
    try:
        out = [float(v) for v in str(x).split()] if x is not None else []
    except ValueError:
        out = []
    return out if len(out) >= len(other) else list(other)


def layers(pack, scene, W, H):
    for o in scene.get("objects", []):
        try:
            if not o.get("image") or not val(o.get("visible"), True) or NOTES.search(str(o.get("name"))):
                continue
            if o.get("parent") is not None:
                w, h = nums(o.get("size"), (0, 0))[:2]
                if w * h > 0.02 * W * H and pack.json(o["image"]).get("puppet"):
                    raise Puppet
                continue
            alpha = float(val(o.get("alpha"), 1))
            if alpha < 0.05 or int(val(o.get("colorBlendMode"), 0)) != 0:
                continue
            if abs(nums(o.get("angles"), (0, 0, 0))[2]) > 0.02:
                continue
            model = pack.json(o["image"])
            one = pack.json(model["material"])["passes"][0]
            if one.get("blending", "translucent") not in ("translucent", "normal"):
                continue
            if NOTES.search(str(one["textures"][0])):
                continue
            sx, sy = nums(o.get("scale"), (1, 1))[:2]
            if model.get("puppet"):
                w, h = nums(o.get("size"), (0, 0))[:2]
                if abs(w * sx * h * sy) > 0.25 * W * H:
                    raise Puppet
            kind, raw, w, h, iw, ih = texture(pack.get("materials/%s.tex" % one["textures"][0]))
            dw, dh = nums(o.get("size"), (iw, ih))[:2]
            x, y = nums(o.get("origin"), (W / 2, H / 2))[:2]
            yield kind, raw, w, h, iw, ih, x, y, dw * sx, dh * sy, alpha
        except (KeyError, IndexError, ValueError, TypeError, AttributeError, struct.error):
            continue


PIPES = ((b"\x89PNG", "png_pipe"), (b"\xff\xd8\xff", "jpeg_pipe"), (b"GIF8", "gif"), (b"BM", "bmp_pipe"), (b"DDS ", "dds_pipe"), (b"RIFF", "webp_pipe"))


def main(path, out):
    pack = Pack(path)
    scene = pack.json("scene.json")
    size = (scene.get("general") or {}).get("orthogonalprojection") or {}
    W, H = float(size.get("width") or 1920), float(size.get("height") or 1080)
    if not (16 <= W <= 32768 and 16 <= H <= 32768):
        return
    s = min(1.0, WIDE / W)
    cw, ch = int(W * s) // 2 * 2, int(H * s) // 2 * 2
    tmp = tempfile.mkdtemp(prefix="sparkfrost-")
    # Under another name until it is whole.
    half = os.path.join(os.path.dirname(out), "." + os.path.basename(out))
    try:
        args, chain, last, n, covered = [], ["color=black:s=%dx%d,format=rgba[v0]" % (cw, ch)], "v0", 0, 0.0
        for kind, raw, w, h, iw, ih, x, y, dw, dh, alpha in layers(pack, scene, W, H):
            tw, th = round(abs(dw) * s), round(abs(dh) * s)
            left, top = round(x * s - tw / 2), round(ch - y * s - th / 2)
            over = max(0, min(cw, left + tw) - max(0, left)) * max(0, min(ch, top + th) - max(0, top)) / (cw * ch)
            if tw < 2 or th < 2 or tw > 20000 or th > 20000 or over < 0.002:
                continue
            if kind == "mp4":
                if over > 0.6:
                    with open(half + ".mp4", "wb") as f:
                        f.write(raw)
                    os.replace(half + ".mp4", out + ".mp4")
                    print(out + ".mp4", end="")
                    return
                continue
            # Named by what it begins with: ffmpeg is not left to guess what a
            # file from somebody else's wallpaper is.
            shape = "dds_pipe" if kind.startswith("DXT") else next((p for m, p in PIPES if raw.startswith(m)), None)
            if kind != "rgba" and not shape:
                continue
            name = os.path.join(tmp, "%d.%s" % (n, "dds" if kind.startswith("DXT") else "bin"))
            with open(name, "wb") as f:
                f.write(dds(kind, raw, w, h) if kind.startswith("DXT") else raw)
            if kind == "rgba":
                if len(raw) != w * h * 4:
                    continue
                args += ["-f", "rawvideo", "-pix_fmt", "rgba", "-s", "%dx%d" % (w, h)]
            else:
                args += ["-f", shape]
            args += ["-i", name]
            flip = (",hflip" if dw < 0 else "") + (",vflip" if dh < 0 else "")
            chain.append("[%d:v]format=rgba,crop='min(iw,%d)':'min(ih,%d)':0:0,scale=%d:%d%s,colorchannelmixer=aa=%.3f[l%d]" % (n, iw, ih, tw, th, flip, alpha, n))
            chain.append("[%s][l%d]overlay=%d:%d:eof_action=repeat[v%d]" % (last, n, left, top, n + 1))
            n += 1
            last = "v%d" % n
            covered = max(covered, over)
            if n >= 24:
                break
        if covered < 0.5:
            return
        made = subprocess.run(["ffmpeg", "-nostdin", "-v", "error", "-y"] + args + ["-filter_complex", ";".join(chain), "-map", "[%s]" % last, "-frames:v", "1", "-q:v", "2", "-pix_fmt", "yuvj444p", half + ".jpg"], stdin=subprocess.DEVNULL, stderr=subprocess.PIPE, timeout=60)
        if os.environ.get("SCENEPIC_DEBUG"):
            sys.stderr.write("%d layers %s\n" % (n, made.stderr.decode()[-300:]))
        if made.returncode == 0 and os.path.getsize(half + ".jpg") > 0:
            os.replace(half + ".jpg", out + ".jpg")
            print(out + ".jpg", end="")
    finally:
        for end in (".mp4", ".jpg"):
            if os.path.exists(half + end):
                os.remove(half + end)
        shutil.rmtree(tmp, ignore_errors=True)


if __name__ == "__main__":
    try:
        main(sys.argv[1], sys.argv[2])
    except Exception as e:  # a pack this cannot read: the cover stands in
        if os.environ.get("SCENEPIC_DEBUG"):
            raise
        sys.exit(0)
