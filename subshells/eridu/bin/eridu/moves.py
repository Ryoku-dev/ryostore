"""What an agent does: stands, breathes, spins to the next workspace, says hello."""
from __future__ import annotations

import math

from .motion import REST, pose, sample, lerp_pose, V0

TAU = 2 * math.pi

STAND = pose(
    drop=2.2, hips=(0, -6, -4), spine=(1, 3, 3), chest=(-2, 5, 2), neck=(2, -3, -1), head=(3, -5, -5), shift=(2.2, 0.0),
    footL=(-3.0, 1.0, 0.0, 12.0, 0.0), footR=(0.0, 5.0, 0.0, -24.0, 0.0),
)

# Arms and weight per character; agents.json names one in "stance".
HIP_R = {"upR": (-0.74, -0.62, -0.26), "foreR": (0.66, -0.66, 0.36), "handR": (0.35, -0.62, 0.70), "palmR": (0.92, 0.30, -0.10), "fingR": (0.1, 0.35, 0.45, 0.5, 0.55), "shR": (0, 0, 3)}
HIP_L = {"upL": (0.74, -0.62, -0.26), "foreL": (-0.66, -0.66, 0.36), "handL": (-0.35, -0.62, 0.70), "palmL": (-0.92, 0.30, -0.10), "fingL": (0.1, 0.35, 0.45, 0.5, 0.55), "shL": (0, 0, -3)}
STANCES = {
    "ease": STAND,
    "hip": pose(STAND, **HIP_R, hips=(0, -8, -6), spine=(1, 3, 4), chest=(-3, 7, 4), head=(3, -7, -7), shift=(3.0, 0.0)),
    "proud": pose(STAND, **HIP_R, **HIP_L, hips=(0, -3, -2), spine=(-1, 1, 1), chest=(-5, 3, 1), head=(1, -4, -3), neck=(0, -2, 0),
                  shift=(0.8, 0.0), footL=(3.5, 1.0, 0.0, 20.0, 0.0), footR=(-3.5, 2.0, 0.0, -20.0, 0.0)),
    "fold": pose(STAND, chest=(-3, 5, 2), upR=(-0.30, -0.90, 0.30), foreR=(0.86, 0.10, 0.50), handR=(0.95, 0.12, 0.10), palmR=(0.0, -0.4, -0.9), fingR=(0.1, 0.25, 0.3, 0.35, 0.4),
                 upL=(0.30, -0.93, 0.22), foreL=(-0.82, 0.02, 0.62), handL=(-0.93, 0.10, 0.25), palmL=(0.0, -0.4, -0.9), fingL=(0.1, 0.25, 0.3, 0.35, 0.4)),
    "behind": pose(STAND, chest=(-4, 4, 1), upR=(-0.42, -0.86, -0.30), foreR=(0.52, -0.62, -0.60), handR=(0.80, -0.50, -0.30), palmR=(0.2, 0.2, -1.0),
                   upL=(0.42, -0.86, -0.30), foreL=(-0.52, -0.60, -0.62), handL=(-0.80, -0.50, -0.30), palmL=(-0.2, 0.2, -1.0),
                   footL=(-1.5, 1.0, 0.0, 14.0, 0.0), footR=(1.0, 3.0, 0.0, -18.0, 0.0)),
    "clasp": pose(STAND, head=(4, -4, -4), upR=(-0.34, -0.93, 0.10), foreR=(0.62, -0.62, 0.48), handR=(0.62, -0.72, 0.30), palmR=(0.4, 0.2, -0.9), fingR=(0.1, 0.3, 0.35, 0.4, 0.45),
                  upL=(0.34, -0.93, 0.14), foreL=(-0.60, -0.58, 0.56), handL=(-0.62, -0.72, 0.30), palmL=(-0.4, 0.2, -0.9), fingL=(0.1, 0.3, 0.35, 0.4, 0.45),
                  footL=(-3.5, 1.0, 0.0, 6.0, 0.0), footR=(2.5, 1.0, 0.0, -10.0, 0.0)),
    "chin": pose(STAND, chest=(-2, 7, 3), head=(4, -8, -8), upR=(-0.22, -0.86, 0.46), foreR=(0.40, 0.84, 0.38), handR=(0.30, 0.90, 0.10), palmR=(0.3, 0.1, -0.95), fingR=(0.2, 0.15, 0.7, 0.9, 0.95),
                 upL=(0.26, -0.94, 0.24), foreL=(-0.84, 0.02, 0.56), handL=(-0.95, 0.10, 0.15), palmL=(0.0, 0.5, -0.85), fingL=(0.1, 0.25, 0.3, 0.35, 0.4), shift=(3.0, 0.0)),
}


def alive(p, t, n, amount=1.0):
    """Breath and a slow shift of weight; every wave closes after n seconds."""
    a = amount
    b = math.sin(TAU * t / n * 2)
    c = math.sin(TAU * t / n)
    d = math.sin(TAU * t / n * 2 - 0.9)
    q = dict(p)
    q["drop"] = p["drop"] + 0.35 * a * (1 - b)
    q["chest"] = tuple(x + y for x, y in zip(p["chest"], (-1.5 * a * b, 1.2 * a * c, 0.5 * a * c)))
    q["spine"] = tuple(x + y for x, y in zip(p["spine"], (0.7 * a * b, 0, 0.9 * a * c)))
    q["hips"] = tuple(x + y for x, y in zip(p["hips"], (0, 0.8 * a * c, -1.0 * a * c)))
    q["neck"] = tuple(x + y for x, y in zip(p["neck"], (0.8 * a * d, -0.7 * a * c, 0)))
    q["head"] = tuple(x + y for x, y in zip(p["head"], (0.9 * a * d, -1.0 * a * c, -0.8 * a * c)))
    sx, sz = p.get("shift", (0, 0))
    q["shift"] = (sx + 0.7 * a * c, sz)
    for S, k in (("L", 1), ("R", -1)):
        sh = p["sh" + S]
        q["sh" + S] = (sh[0], sh[1], sh[2] - k * 1.4 * a * b)
        for key, m in (("up", 0.010), ("fore", 0.022), ("hand", 0.03)):
            v = p[key + S]
            q[key + S] = (v[0] + m * a * d * k, v[1], v[2] + m * a * b)
    return q


def spin(stand, way):
    """A full turn on the ball of one foot. way: 1 to their left, -1 to their right."""
    S, O = ("R", "L") if way > 0 else ("L", "R")
    k = 1 if S == "R" else -1

    def side(**kw):
        out = {}
        for key, v in kw.items():
            base, which = key[:-1], key[-1]
            T = S if which == "a" else O
            if base in ("up", "fore", "hand", "palm"):
                v = (v[0] * k * (1 if which == "a" else 1), v[1], v[2])
            elif base == "foot":
                v = (v[0] * k, v[1], v[2], v[3] * k, v[4])
            elif base == "knee":
                v = (v[0] * k, v[1], v[2])
            out[base + T] = v
        return out
    wind = pose(stand, drop=7.5, yaw=-22 * way, hips=(3, -10 * way, 0), spine=(4, -9 * way, 0), chest=(2, -12 * way, 0), head=(2, 16 * way, 0), neck=(0, 8 * way, 0),
                **side(upa=(-0.65, -0.72, -0.2), forea=(-0.1, -0.65, 0.75), handa=(0.1, -0.4, 0.9), upb=(0.6, -0.75, 0.1), foreb=(-0.35, -0.35, 0.85), handb=(-0.6, -0.1, 0.8)))
    up = pose(stand, drop=-1.0, yaw=150 * way, shift=(0.0, 0.0), hips=(0, 8 * way, 0), spine=(-3, 6 * way, 0), chest=(-4, 8 * way, 0), head=(-2, 14 * way, 0), neck=(0, 10 * way, 0),
              **side(foota=(4.0, -9.0, 16.0, 0.0, 38.0), footb=(-9.0, 0.0, 0.0, 8.0, 20.0), kneea=(-0.35, 0.0, 1.0),
                     upa=(-0.86, -0.42, 0.1), forea=(-0.72, -0.35, 0.6), handa=(-0.6, -0.1, 0.8), upb=(0.8, -0.5, 0.0), foreb=(0.75, -0.2, 0.6), handb=(0.6, 0.0, 0.8)))
    over = pose(up, drop=1.2, yaw=318 * way, chest=(0, 12 * way, 0), head=(2, 8 * way, 0),
                **side(foota=(1.0, -2.0, 6.0, -8.0, 24.0), footb=(-5.0, 0.0, 0.0, 6.0, 8.0),
                       upa=(-0.72, -0.66, 0.15), forea=(-0.4, -0.7, 0.55), handa=(-0.3, -0.6, 0.7), upb=(0.7, -0.68, 0.0), foreb=(0.55, -0.6, 0.5), handb=(0.4, -0.6, 0.7)))
    land = pose(stand, drop=5.5, yaw=367 * way, hips=(3, -7 - 3 * way, -4), spine=(4, 3 - 3 * way, 3), chest=(2, 5 - 6 * way, 2))
    end = pose(stand, yaw=360 * way)
    keys = [(0.0, stand, "line"), (0.16, wind, "out"), (0.46, up, "in2"), (0.66, over, "line"), (0.86, land, "out"), (1.35, end, "smooth")]
    return lambda t: sample(keys, t)


def hello(stand):
    """A small wave, for the moment an agent is picked."""
    raise_ = pose(stand, drop=1.6, chest=(-3, -4, -4), head=(-2, 6, 9), neck=(0, 2, 3), upR=(-0.72, -0.62, 0.32), foreR=(-0.3, 0.9, 0.35), handR=(-0.12, 0.97, 0.2), palmR=(0.1, -0.2, 1.0),
                  fingR=(0.1, 0.02, 0.0, 0.02, 0.05), shR=(0, 0, 8))
    a = pose(raise_, foreR=(-0.55, 0.8, 0.32), handR=(-0.5, 0.86, 0.15))
    b = pose(raise_, foreR=(-0.12, 0.95, 0.35), handR=(0.15, 0.97, 0.2))
    keys = [(0.0, stand, "line"), (0.38, a, "out"), (0.6, b, "smooth"), (0.82, a, "smooth"), (1.04, b, "smooth"), (1.26, a, "smooth"), (1.9, stand, "smooth")]
    return lambda t: sample(keys, t)


def look(stand):
    """Checks something behind their shoulder, then stretches the neck."""
    left = pose(stand, head=(2, 38, 2), neck=(0, 14, 0), chest=(-2, 14, 1), spine=(1, 6, 2), shift=(3.0, 0.0))
    down = pose(stand, head=(16, -12, -8), neck=(6, -6, -2), chest=(3, -2, 1))
    keys = [(0.0, stand, "line"), (0.7, left, "smooth"), (1.7, left, "line"), (2.4, down, "smooth"), (3.1, down, "line"), (3.9, stand, "smooth")]
    return lambda t: sample(keys, t)


def clips(agent):
    stand = STANCES[agent.get("stance", "ease")]
    n = 6.0
    calm = lambda t: alive(stand, t, n)

    def on(f, length):
        # a move starts and ends inside the breathing, so it can be blended in and out anywhere
        return lambda t: alive(f(t), t, n, 0.6)
    return [
        {"name": "idle", "length": n, "loop": True, "pose": calm, "warm": 3.0},
        {"name": "spinL", "length": 1.9, "pose": on(spin(stand, 1), 1.9), "calm": 0.97},
        {"name": "spinR", "length": 1.9, "pose": on(spin(stand, -1), 1.9), "calm": 0.97},
        {"name": "hello", "length": 2.3, "pose": on(hello(stand), 2.3)},
        {"name": "look", "length": 4.4, "pose": on(look(stand), 4.4)},
    ]
