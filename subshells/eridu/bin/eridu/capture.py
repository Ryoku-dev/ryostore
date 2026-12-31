"""An agent's own moves: poses they live in and the turns that lead from one to the next, with hair, cloth and tail already played out.

data/moves/ID.bin: one line of JSON, then zlib over, per row, the waist's place and whether the thing in their hand is out
(4 floats), the place of each bone named in "free" (3 floats: things not hung on a hand), and per bone four shorts of its
world turn, each the step from the row before.
"""
from __future__ import annotations

import array
import json
import math
import sys
import zlib
from itertools import accumulate
from pathlib import Path

from . import motion
from .motion import QI, V0, add, qconj, qnorm, qrot, sub, unit

TAU = math.tau
# the face rides in the spare fourth number of the first bones' places, the soft body (flesh.py) in the ones after
FACE = ("blink", "smile", "wink", "happy", "open", "half", "frown", "lift", "eyeX", "eyeY")


def head(path: Path) -> dict:
    with path.open("rb") as f:
        return json.loads(f.readline())


def load(path: Path) -> dict:
    line, _, body = path.read_bytes().partition(b"\n")
    d = json.loads(line)
    n, rows = len(d["bones"]), d["rows"]
    loose = rows * 12 * len(d.setdefault("free", []))
    want = rows * 16 + loose + n * rows * 8
    try:
        raw = zlib.decompressobj().decompress(body, want + 1)
    except zlib.error:
        raw = b""
    if d.get("v") != 2 or len(raw) != want:
        raise ValueError("the moves of this agent are damaged")
    d["at"], d["free_"], steps = array.array("f", raw[:rows * 16]), array.array("f", raw[rows * 16:rows * 16 + loose]), array.array("h", raw[rows * 16 + loose:])
    if sys.byteorder == "big":
        d["at"].byteswap(); d["free_"].byteswap(); steps.byteswap()
    d["turns_"] = [[[((v + 32768) & 65535) - 32768 for v in accumulate(steps[(k * 4 + c) * rows:(k * 4 + c + 1) * rows])] for c in range(4)] for k in range(n)]
    return d


def bump(t, at, wide):
    x = abs(t - at) / wide
    return 0.0 if x >= 1 else (1 - x * x) ** 2


def eyes(rig, turns, at, share):
    """How far the eyes slide to keep looking at the viewer."""
    head = rig.find("頭")
    v = qrot(qconj(turns[head]), unit(at))
    return max(-0.62, min(0.62, 1.1 * v[0] * share)), max(-0.28, min(0.34, 0.8 * v[1] * share))


def face(d, clip, t, turns, rig):
    k = int(clip["name"].lstrip("goidle"))
    shot, before = d["shots"][k], d["shots"][k - 1]
    mood, was, whirl = shot["face"], before["face"], shot["blink"]
    to = d["eye"]
    if not clip["loop"]:
        f = motion.ease((t - whirl) / 0.45, "smooth")
        v = {c: was.get(c, 0) + (mood.get(c, 0) - was.get(c, 0)) * f for c in FACE[:8]}
        v["blink"] = max(v["blink"], min(bump(t, whirl, 0.16), 1 - v["smile"]))      # smiling eyes are shut already: twice shut folds the lashes in
        v["lift"] += 0.35 * bump(t, whirl + 0.42, 0.3)
        return [v[c] for c in FACE[:8]] + list(eyes(rig, turns, to, was.get("watch", 1) * (1 - f) + mood.get("watch", 1) * f))
    v = {c: mood.get(c, 0) for c in FACE[:8]}
    v["half"] = max(0.0, v["half"] + 0.10 * math.sin(TAU * t / clip["length"]))
    v["happy"] += 0.22 * bump(t, 5.4, 1.3)
    v["lift"] += 0.30 * bump(t, 5.2, 0.8)
    v["frown"] += 0.18 * bump(t, 2.6, 0.7)
    # the eyes hold still, then jump: short glances, never a drift
    x, y = eyes(rig, turns, to, mood.get("watch", 1.0))
    for t0, t1, gx, gy in ((1.5, 2.0, 0.10, -0.03), (3.2, 4.3, -0.22, -0.05), (6.1, 6.7, 0.12, 0.05)):
        g = motion.ease((t - t0) / 0.05, "smooth") * (1 - motion.ease((t - t1) / 0.06, "smooth"))
        x, y = x + gx * g, y + gy * g
    return [v[c] for c in FACE[:8]] + [x, y]


def table(rig, d, used, flesh=()):
    """-> what motion.bake gives: the float table, the clips, the rows. The poses: idle0, idle1...; go1 leads from pose 0 to pose 1."""
    ids = {rig.find(b): k for k, b in enumerate(d["bones"])}
    ids.pop(-1, None)
    waist, order, thing = rig.find(d["waist"]), rig.order + rig.hang, rig.find("prop0")
    free = {rig.find(b): k * 3 * d["rows"] for k, b in enumerate(d["free"])}
    things = {i for i, b in enumerate(rig.bones) if b["name"].startswith("prop")}
    n = len(rig.bones)
    out = array.array("f")
    for clip in d["clips"]:
        for r in range(clip["count"]):
            row = clip["start"] + r
            world, place = [QI] * n, [V0] * n
            for i in order:
                p = rig.parent[i]
                pw = world[p] if p >= 0 else QI
                k = ids.get(i)
                world[i] = qnorm(tuple(c[row] / 32767 for c in d["turns_"][k])) if k is not None else pw
                place[i] = tuple(d["at"][row * 4:row * 4 + 3]) if i == waist else add(place[p], qrot(pw, rig.off[i])) if p >= 0 else rig.off[i]
                if i in free:
                    place[i] = tuple(d["free_"][free[i] + row * 3:free[i] + row * 3 + 3])
            if thing >= 0 and d["at"][row * 4 + 3] < 0.5:     # put away: far below the stage
                for i in things:
                    place[i] = (0.0, -5000.0, 0.0)
            shows = face(d, clip, r / clip["fps"], world, rig) + [a[row] for a in flesh]
            for k, i in enumerate(used):
                q = world[i]
                if q[3] < 0:
                    q = (-q[0], -q[1], -q[2], -q[3])
                p = sub(place[i], qrot(q, rig.rest[i]))
                out.extend((*q, *p, shows[k] if k < len(shows) else 0.0))
    return out, [{c: x[c] for c in ("name", "start", "count", "length", "loop")} for x in d["clips"]], d["rows"]
