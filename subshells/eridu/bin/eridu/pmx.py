#!/usr/bin/env python3
"""Read an MMD model (.pmx) and write a Qt Quick 3D .mesh file.

Standard library only, because it runs on the user's machine when an agent is installed.
The .mesh layout is Qt's own, version 7 (qtquick3d, src/utils/qssgmesh.cpp).
"""
from __future__ import annotations

import array
import json
import math
import struct
import sys
from pathlib import Path

SCALE = 10.0   # MMD units are about 8 cm; the scene works in roughly centimetres / 0.8
FLOAT32, UINT32, INT32 = 10, 5, 6

# The expressions the shell plays, by their usual MMD names. At most 8 morph targets reach the shader.
FACE = [
    ("blink", ("まばたき", "眨眼", "blink")),
    ("smile", ("笑い", "笑眼", "smile")),
    ("wink", ("ウィンク", "ウインク", "wink", "ウィンク２", "ウインク２")),
    ("happy", ("にこり", "にっこり", "口角上げ", "微笑", "ω", "mouth smile")),
    ("open", ("あ", "a")),
    ("half", ("じと目", "ジト目", "half")),
    ("frown", ("真面目", "怒り", "生气", "angry")),
    ("lift", ("上", "困る", "惊讶")),
]


class Reader:
    def __init__(self, data: bytes):
        self.d, self.p = data, 0

    def get(self, fmt: str):
        s = struct.Struct("<" + fmt)
        if self.p + s.size > len(self.d):
            raise ValueError("model file ends too early")
        v = s.unpack_from(self.d, self.p)
        self.p += s.size
        return v if len(v) > 1 else v[0]

    def text(self) -> str:
        n = self.get("i")
        if n < 0 or self.p + n > len(self.d):
            raise ValueError("bad text length")
        s = self.d[self.p:self.p + n].decode(self.enc, "replace")
        self.p += n
        return s

    def index(self, size: int, signed: bool = True) -> int:
        return self.get({1: "b" if signed else "B", 2: "h" if signed else "H", 4: "i"}[size])


def read_pmx(path: Path) -> dict:
    r = Reader(path.read_bytes())
    if r.get("4s") != b"PMX ":
        raise ValueError(f"{path.name} is not a PMX model")
    r.get("f")
    g = list(r.get(f"{r.get('B')}B"))
    r.enc = "utf-8" if g[0] else "utf-16-le"
    extra, vs, ts, ms, bs, fs, rs = g[1:8]
    m = {"name": r.text(), "nameEn": r.text(), "comment": r.text(), "commentEn": r.text()}

    pos, nor, uv, joints, weights, edges = [], [], [], [], [], []
    for _ in range(r.get("i")):
        x, y, z, nx, ny, nz, u, v = r.get("8f")
        r.p += 16 * extra
        kind = r.get("B")
        if kind == 0:
            j, w = [r.index(bs), 0, 0, 0], [1.0, 0, 0, 0]
        elif kind in (1, 3):
            a, b, wa = r.index(bs), r.index(bs), r.get("f")
            j, w = [a, b, 0, 0], [wa, 1 - wa, 0, 0]
            if kind == 3:
                r.p += 36
        else:
            j = [r.index(bs) for _ in range(4)]
            w = list(r.get("4f"))
        edges.append(r.get("f"))
        for k in range(4):
            if j[k] < 0 or w[k] <= 0:
                j[k], w[k] = 0, 0.0
        total = sum(w) or 1.0
        # MMD is left handed, Qt Quick 3D right handed: mirror Z.
        pos.append((x, y, -z)); nor.append((nx, ny, -nz)); uv.append((u, 1 - v))
        joints.append(j); weights.append([k / total for k in w])
    m.update(pos=pos, nor=nor, uv=uv, joints=joints, weights=weights, edges=edges)

    n = r.get("i")
    code = {1: "B", 2: "H", 4: "I"}[vs]
    idx = array.array(code)
    idx.frombytes(r.d[r.p:r.p + n * vs]); r.p += n * vs
    m["idx"] = idx
    m["textures"] = [r.text().replace("\\", "/") for _ in range(r.get("i"))]

    mats = []
    for _ in range(r.get("i")):
        mat = {"name": r.text(), "nameEn": r.text()}
        mat["diffuse"] = r.get("4f"); r.p += 16; mat["ambient"] = r.get("3f")
        flags = r.get("B")
        mat["twoSided"], mat["edge"] = bool(flags & 1), bool(flags & 16)
        mat["edgeColor"] = r.get("4f"); mat["edgeSize"] = r.get("f")
        mat["tex"] = r.index(ts); mat["sphere"] = r.index(ts); mat["sphereMode"] = r.get("B")
        shared = r.get("B")
        mat["toon"] = r.get("B") if shared else r.index(ts)
        r.text()
        mat["count"] = r.get("i")
        mats.append(mat)
    m["materials"] = mats

    bones = []
    for _ in range(r.get("i")):
        b = {"name": r.text(), "nameEn": r.text()}
        x, y, z = r.get("3f"); b["pos"] = (x, y, -z)
        b["parent"] = r.index(bs); r.get("i")
        f = r.get("H")
        if f & 1:
            b["tail"] = r.index(bs)
        else:
            r.p += 12
        if f & 0x300:
            b["grantFrom"], b["grant"] = r.index(bs), r.get("f")
            b["grantRot"] = bool(f & 0x100)
        if f & 0x400: r.p += 12
        if f & 0x800: r.p += 24
        if f & 0x2000: r.p += 4
        if f & 0x20:
            b["ikTarget"] = r.index(bs); r.get("i"); r.get("f")
            b["ikLinks"] = []
            for _ in range(r.get("i")):
                b["ikLinks"].append(r.index(bs))
                if r.get("B"): r.p += 24
        bones.append(b)
    m["bones"] = bones

    morphs = []
    size = {2: bs + 28, 8: ms + 113, 9: fs + 4, 10: rs + 25}
    for _ in range(r.get("i")):
        mo = {"name": r.text(), "nameEn": r.text()}
        r.get("B"); kind = r.get("B"); count = r.get("i")
        mo["kind"], items = kind, []
        for _ in range(count):
            if kind == 1:
                i = r.index(vs, False); x, y, z = r.get("3f"); items.append((i, (x, y, -z)))
            elif kind == 0:
                items.append((r.index(fs), r.get("f")))
            elif 3 <= kind <= 7:
                r.p += vs + 16
            else:
                r.p += size[kind]
        mo["items"] = items
        morphs.append(mo)
    m["morphs"] = morphs

    for _ in range(r.get("i")):  # display frames
        r.text(); r.text(); r.get("B")
        for _ in range(r.get("i")):
            step = fs if r.get("B") else bs
            r.p += step

    bodies = []
    for _ in range(r.get("i")):
        b = {"name": r.text(), "nameEn": r.text(), "bone": r.index(bs), "group": r.get("B"), "mask": r.get("H"), "shape": r.get("B")}
        b["size"] = r.get("3f"); x, y, z = r.get("3f"); b["pos"] = (x, y, -z); b["rot"] = r.get("3f")
        b["mass"], b["linDamp"], b["angDamp"], b["rest"], b["fric"] = r.get("5f"); b["mode"] = r.get("B")
        bodies.append(b)
    m["bodies"] = bodies
    return m


def morph_offsets(m: dict, names: tuple[str, ...]) -> dict[int, tuple] | None:
    table = {mo["name"].strip(): mo for mo in m["morphs"]}
    table_en = {mo["nameEn"].strip().lower(): mo for mo in m["morphs"]}
    for n in names:
        mo = table.get(n) or table_en.get(n.lower())
        if mo is None:
            continue
        out: dict[int, tuple] = {}

        def add(morph, k):
            if morph["kind"] == 1:
                for i, (x, y, z) in morph["items"]:
                    a = out.get(i, (0.0, 0.0, 0.0))
                    out[i] = (a[0] + x * k, a[1] + y * k, a[2] + z * k)
            elif morph["kind"] == 0:
                for i, w in morph["items"]:
                    if 0 <= i < len(m["morphs"]) and m["morphs"][i]["kind"] == 1:
                        add(m["morphs"][i], w * k)
        add(mo, 1.0)
        if out:
            return out
    return None


def join(m: dict, k: dict, how: dict, folder: str = "") -> None:
    """Put an agent's own thing into their hand: one of the pair in the file, laid into the grip and hung on the hand's bone."""
    sx, sy, sz, sw = how["turn"]

    def turned(v):
        tx, ty, tz = 2 * (sy * v[2] - sz * v[1]), 2 * (sz * v[0] - sx * v[2]), 2 * (sx * v[1] - sy * v[0])
        return (v[0] + sw * tx + sy * tz - sz * ty, v[1] + sw * ty + sz * tx - sx * tz, v[2] + sw * tz + sx * ty - sy * tx)
    size, had = how.get("size", 1), sum(b["name"].startswith("prop") for b in m["bones"])
    hand = next(i for i, b in enumerate(m["bones"]) if b["name"] == how["hand"])
    at = tuple(a + b for a, b in zip(m["bones"][hand]["pos"], how["at"]))

    def put(v): return tuple(a + b for a, b in zip(turned(tuple(size * x - y for x, y in zip(v, how["ring"]))), at))
    first, nb, nt = len(m["pos"]), len(m["bones"]), len(m["textures"])
    mine = how["bones"]
    for j, i in enumerate(mine):
        b = k["bones"][i]
        # the first one is the pivot it is spun about
        m["bones"].append({"name": f"prop{had + j}", "nameEn": "", "pos": put(b["pos"]) if j else at,
                           "parent": nb + mine.index(b["parent"]) if j and b["parent"] in mine else hand})
    slot = {i: nb + j for j, i in enumerate(mine)}
    place = {}
    for v, (js, ws) in enumerate(zip(k["joints"], k["weights"])):
        if js[max(range(4), key=lambda c: ws[c])] not in slot:
            continue
        place[v] = first + len(place)
        m["pos"].append(put(k["pos"][v])); m["nor"].append(turned(k["nor"][v])); m["uv"].append(k["uv"][v])
        m["joints"].append([slot.get(j, 0) if w > 0 else 0 for j, w in zip(js, ws)]); m["weights"].append(ws); m["edges"].append(k["edges"][v])
    skin = how.get("skin", {})      # a picture the file names but the archive has under another name
    m["textures"] += [folder + skin.get(t, t) for t in k["textures"]]
    idx, off = array.array("I", m["idx"]), 0
    for mat in k["materials"]:
        tri = k["idx"][off:off + mat["count"]]
        off += mat["count"]
        keep = [place[v] for c in range(0, len(tri), 3) if all(v in place for v in tri[c:c + 3]) for v in tri[c:c + 3]]
        idx.extend(keep)
        m["materials"].append({**mat, "count": len(keep), "tex": mat["tex"] + nt if mat["tex"] >= 0 else -1, "sphere": -1, "toon": -1})
    m["idx"] = idx


def pad(b: bytes) -> bytes:
    """Qt's MeshOffsetTracker writes 4 bytes when already aligned."""
    return b + b"\0" * (4 - len(b) % 4)


def square(layer: array.array) -> array.array:
    """Qt puts each face shape on a square texture and cuts the data by its size, so every layer is filled up to it."""
    side = math.isqrt(len(layer) // 4 - 1) + 1
    layer.extend([0.0] * (side * side * 4 - len(layer)))
    return layer


def write_mesh(path: Path, vertex: bytes, stride: int, attrs, index: bytes, subsets, targets: bytes, target_attrs, ntargets: int):
    out = bytearray()
    out += struct.pack("<14I", len(target_attrs), len(attrs), stride, len(targets), len(vertex),
                       UINT32, 0, len(index), ntargets, len(subsets), 0, 0, 7, 2)
    entries = b"".join(struct.pack("<4I", 0, t, c, o) for _, t, c, o in attrs)
    out += pad(entries)
    for name, *_ in attrs:
        raw = name.encode() + b"\0"
        out += struct.pack("<I", len(raw)) + raw + b"\0" * (4 - (4 + len(raw)) % 4)
    out += pad(vertex)
    out += pad(index)
    sub = b"".join(struct.pack("<2I6f5I", s["count"], s["offset"], *s["min"], *s["max"], 0, len(s["name"]) + 1, 0, 0, 0) for s in subsets)
    out += pad(sub)
    for s in subsets:
        out += pad((s["name"] + "\0").encode("utf-16-le"))
    out += pad(b"")
    if target_attrs:
        te = b"".join(struct.pack("<4I", 0, t, c, o) for _, t, c, o in target_attrs)
        out += pad(te)
        for name, *_ in target_attrs:
            raw = name.encode() + b"\0"
            out += struct.pack("<I", len(raw)) + raw + b"\0" * (4 - (4 + len(raw)) % 4)
        out += targets
    head = struct.pack("<IHHI", 3365961549, 7, 1, len(out))
    body = head + bytes(out)
    body += struct.pack("<QII", 0, 1, 0)
    body += struct.pack("<IIII", 555777497, 1, len(body) - 16, 1)
    path.write_bytes(body)
