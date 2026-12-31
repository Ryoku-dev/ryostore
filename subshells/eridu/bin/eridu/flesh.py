"""Soft flesh under the skin and the clothes on it, as a few shapes and how much of each is on, row by row.

It was worked out once, away from here, with finite elements: every part of the body as elastic bricks round the bones,
with weight, contact and damping. data/flesh/ID.bin keeps what is left when that is boiled down: one line of JSON, then
zlib over the lattice places in use, each shape there as signed bytes, and each shape's amount per row as steps.
Here the shapes are read at every point of the downloaded body, so no part of a model is in that file.
"""
from __future__ import annotations

import array
import json
import math
import struct
import sys
import zlib
from itertools import accumulate
from pathlib import Path

FIRST = 10            # the spare number of the bones from here on holds the amounts; the ones before hold the face
MOST = 16             # as many as the stage's shader and its matrix of live swings take
ACROSS = 24           # points side by side in the texture


def load(path: Path) -> dict:
    line, _, body = path.read_bytes().partition(b"\n")
    d = json.loads(line)
    m, n, rows = d["shapes"], d["nodes"], d["rows"]
    want = n * 4 + m * n * 3 + m * rows * 2
    try:
        raw = zlib.decompressobj().decompress(body, want + 1)
    except zlib.error:
        raw = b""
    if len(raw) != want or not 0 < m <= MOST:
        raise ValueError("the soft body of this agent is damaged")
    keys, steps = array.array("i", raw[:n * 4]), array.array("h", raw[n * 4 + m * n * 3:])
    if sys.byteorder == "big":
        keys.byteswap(); steps.byteswap()
    d["at"] = {k: i for i, k in enumerate(accumulate(keys))}
    d["values"] = array.array("b", raw[n * 4:n * 4 + m * n * 3])
    d["amounts"] = [[(((v + 32768) & 65535) - 32768) / 32767 for v in accumulate(steps[k * rows:(k + 1) * rows])] for k in range(m)]
    return d


def near(d: dict, x: float, y: float, z: float):
    """-> the lattice places round a point, each with its weight and slope, and how much of the lattice is there (1: all of it)"""
    (ox, oy, oz), (ny, nz), step = d["origin"], d["dims"][1:], d["step"]
    x, y, z = (x - ox) / step, (y - oy) / step, (z - oz) / step
    i, j, k = math.floor(x), math.floor(y), math.floor(z)
    x, y, z = x - i, y - j, z - k
    got, whole = [], 0.0
    if min(i, j, k) < 0:
        return got, whole
    for a in (0, 1):
        for b in (0, 1):
            for c in (0, 1):
                node = d["at"].get(((i + a) * ny + j + b) * nz + k + c) if j + b < ny and k + c < nz else None
                if node is not None:
                    p, q, r = x if a else 1 - x, y if b else 1 - y, z if c else 1 - z
                    whole += p * q * r
                    got.append((node * 3, p * q * r, (q * r if a else -q * r), (p * r if b else -p * r), (p * q if c else -p * q)))
    return got, whole


def shares(d: dict, m: dict, scale: float, carry: set[int], still: set[int]) -> list[float]:
    """How much each point of the model goes along. All of what is on a soft part's own bones; and of the pieces with a swing of their
    own that hang on one (a pendant, flaps, a skirt) as much as they lie near the skin, the same for all layers of a piece.
    Nothing that hangs on `still` (the head, the hands)."""
    bones, part = m["bones"], {b: 1.0 for b in carry}
    for i in {b["bone"] for b in m["bodies"] if b["mode"]} - carry:
        k = i
        while k >= 0 and k not in carry and k not in still:
            k = bones[k]["parent"]
        if k in carry:
            part[i] = min(1.0, near(d, *(c * scale for c in bones[i]["pos"]))[1])
    return [sum(w * part.get(b, 0.0) for b, w in zip(j, ws)) for j, ws in zip(m["joints"], m["weights"])]


def lay(d: dict, points, normals, shares) -> tuple[list[int], bytes, int, int]:
    """-> each point's place in the texture (from 1; 0: this one does not give), the texture as half floats, its width and height.
    Two texels a shape: how far the point goes, how its normal tips."""
    m, n, step, val = d["shapes"], d["nodes"], d["step"], d["values"]
    grain = [p / 127 for p in d["peak"]]
    slots, out, many = [], bytearray(), 0
    half = struct.Struct(f"<{m * 8}e").pack
    for at, nor, share in zip(points, normals, shares):
        slots.append(0)
        if share < 0.02:
            continue
        places, whole = near(d, *at)
        if whole < 0.3:
            continue
        share *= min(1.0, (whole - 0.3) / 0.2)
        texels = []
        for s in range(m):
            base, g = s * n * 3, grain[s] * share
            ux = uy = uz = gx = gy = gz = 0.0
            for node, w, da, db, dc in places:
                vx, vy, vz = val[base + node], val[base + node + 1], val[base + node + 2]
                ux += w * vx; uy += w * vy; uz += w * vz
                along = vx * nor[0] + vy * nor[1] + vz * nor[2]
                gx += da * along; gy += db * along; gz += dc * along
            u, t = g / whole, -g / step if whole > 0.98 else 0.0       # at the lattice's own edge its slope means nothing
            texels += (ux * u, uy * u, uz * u, 0.0, gx * t, gy * t, gz * t, 0.0)
        many += 1
        slots[-1] = many
        out += half(*texels)
    high = max(1, -(-many // ACROSS))
    out += bytes(high * ACROSS * m * 16 - len(out))
    return slots, bytes(out), ACROSS * m * 2, high
