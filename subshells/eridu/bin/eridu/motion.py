"""Bake an agent's moves: poses, balance, legs, hair and cloth become one table of bone transforms.

The shell plays the table on the graphics card, so a moving agent costs it no work per bone.
Coordinates: the agent faces +Z, their left hand is on +X, Y is up.
"""
from __future__ import annotations

import array
import math

V0 = (0.0, 0.0, 0.0)
QI = (0.0, 0.0, 0.0, 1.0)


def add(a, b): return (a[0] + b[0], a[1] + b[1], a[2] + b[2])
def sub(a, b): return (a[0] - b[0], a[1] - b[1], a[2] - b[2])
def mul(a, k): return (a[0] * k, a[1] * k, a[2] * k)
def dot(a, b): return a[0] * b[0] + a[1] * b[1] + a[2] * b[2]
def cross(a, b): return (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])
def length(a): return math.sqrt(a[0] * a[0] + a[1] * a[1] + a[2] * a[2])


def unit(a):
    n = length(a)
    return (a[0] / n, a[1] / n, a[2] / n) if n > 1e-9 else (0.0, 1.0, 0.0)


def qmul(a, b):
    ax, ay, az, aw = a
    bx, by, bz, bw = b
    return (aw * bx + ax * bw + ay * bz - az * by, aw * by - ax * bz + ay * bw + az * bx,
            aw * bz + ax * by - ay * bx + az * bw, aw * bw - ax * bx - ay * by - az * bz)


def qconj(q): return (-q[0], -q[1], -q[2], q[3])


def qrot(q, v):
    x, y, z, w = q
    tx, ty, tz = 2 * (y * v[2] - z * v[1]), 2 * (z * v[0] - x * v[2]), 2 * (x * v[1] - y * v[0])
    return (v[0] + w * tx + y * tz - z * ty, v[1] + w * ty + z * tx - x * tz, v[2] + w * tz + x * ty - y * tx)


def qaxis(axis, angle):
    s = math.sin(angle / 2)
    a = unit(axis)
    return (a[0] * s, a[1] * s, a[2] * s, math.cos(angle / 2))


def qeuler(e):
    """Degrees: pitch forward, turn to their left, lean to their left."""
    rx, ry, rz = (math.radians(k) for k in e)
    return qmul(qaxis((0, 1, 0), ry), qmul(qaxis((1, 0, 0), rx), qaxis((0, 0, 1), -rz)))


def qbetween(a, b):
    a, b = unit(a), unit(b)
    d = dot(a, b)
    if d < -0.99999:
        return qaxis(cross(a, (0.3, 1.0, 0.2)), math.pi)
    c = cross(a, b)
    q = (c[0], c[1], c[2], 1 + d)
    n = math.sqrt(sum(k * k for k in q))
    return tuple(k / n for k in q)


def qnorm(q):
    n = math.sqrt(q[0] * q[0] + q[1] * q[1] + q[2] * q[2] + q[3] * q[3])
    return (q[0] / n, q[1] / n, q[2] / n, q[3] / n)


def qslerp(a, b, t):
    d = a[0] * b[0] + a[1] * b[1] + a[2] * b[2] + a[3] * b[3]
    if d < 0:
        b, d = (-b[0], -b[1], -b[2], -b[3]), -d
    if d > 0.9995:
        return qnorm(tuple(x + (y - x) * t for x, y in zip(a, b)))
    th = math.acos(min(1, d))
    s = math.sin(th)
    ka, kb = math.sin((1 - t) * th) / s, math.sin(t * th) / s
    return tuple(x * ka + y * kb for x, y in zip(a, b))


def frame_quat(x, y, z):
    """The rotation whose axes are x, y, z."""
    m00, m10, m20 = x
    m01, m11, m21 = y
    m02, m12, m22 = z
    t = m00 + m11 + m22
    if t > 0:
        s = math.sqrt(t + 1) * 2
        q = ((m21 - m12) / s, (m02 - m20) / s, (m10 - m01) / s, s / 4)
    elif m00 > m11 and m00 > m22:
        s = math.sqrt(1 + m00 - m11 - m22) * 2
        q = (s / 4, (m01 + m10) / s, (m02 + m20) / s, (m21 - m12) / s)
    elif m11 > m22:
        s = math.sqrt(1 + m11 - m00 - m22) * 2
        q = ((m01 + m10) / s, s / 4, (m12 + m21) / s, (m02 - m20) / s)
    else:
        s = math.sqrt(1 + m22 - m00 - m11) * 2
        q = ((m02 + m20) / s, (m12 + m21) / s, s / 4, (m10 - m01) / s)
    return qnorm(q)


def aim(rest_dir, rest_up, to_dir, to_up):
    """Turn rest_dir onto to_dir, with rest_up as close to to_up as it goes."""
    def basis(d, u):
        d = unit(d)
        s = unit(cross(d, u))
        return d, cross(s, d), s
    return qnorm(qmul(frame_quat(*basis(to_dir, to_up)), qconj(frame_quat(*basis(rest_dir, rest_up)))))


# ---------------------------------------------------------------- poses

def lerp_pose(a, b, t):
    out = {}
    for k in a:
        x, y = a[k], b.get(k, a[k])
        if isinstance(x, (int, float)):
            out[k] = x + (y - x) * t
        else:
            out[k] = tuple(p + (q - p) * t for p, q in zip(x, y))
    return out


def ease(t, kind):
    t = min(1.0, max(0.0, t))
    if kind == "in":
        return t * t * t
    if kind == "out":
        return 1 - (1 - t) ** 3
    if kind == "snap":
        return 1 - (1 - t) ** 5
    if kind == "back":
        c = 1.45
        return 1 + (c + 1) * (t - 1) ** 3 + c * (t - 1) ** 2
    if kind == "line":
        return t
    return t * t * (3 - 2 * t)


def sample(keys, t):
    """keys: [(time, pose, easing into it)]"""
    if t <= keys[0][0]:
        return keys[0][1]
    for (t0, a, _), (t1, b, e) in zip(keys, keys[1:]):
        if t <= t1:
            return lerp_pose(a, b, ease((t - t0) / (t1 - t0), e))
    return keys[-1][1]


REST = {
    "root": (0.0, 0.0, 0.0), "yaw": 0.0, "tilt": (0.0, 0.0, 0.0), "drop": 1.5,
    "hips": (0.0, 0.0, 0.0), "spine": (0.0, 0.0, 0.0), "chest": (0.0, 0.0, 0.0),
    "neck": (0.0, 0.0, 0.0), "head": (0.0, 0.0, 0.0),
    # feet: x and z from the resting place, height, turn out, point of the toes
    "footL": (0.0, 0.0, 0.0, 8.0, 0.0), "footR": (0.0, 0.0, 0.0, -8.0, 0.0),
    "kneeL": (0.15, 0.0, 1.0), "kneeR": (-0.15, 0.0, 1.0),
    # arms, in the chest's own frame: where the upper arm, forearm and hand point, and where the palm faces
    "shL": (0.0, 0.0, 0.0), "upL": (0.32, -0.95, 0.02), "foreL": (0.22, -0.94, 0.25), "handL": (0.12, -0.96, 0.24), "palmL": (-1.0, -0.1, 0.1),
    "shR": (0.0, 0.0, 0.0), "upR": (-0.32, -0.95, 0.02), "foreR": (-0.22, -0.94, 0.25), "handR": (-0.12, -0.96, 0.24), "palmR": (1.0, -0.1, 0.1),
    # curl of thumb, index, middle, ring, little finger: 0 straight, 1 fist
    "fingL": (0.15, 0.12, 0.2, 0.26, 0.32), "fingR": (0.15, 0.12, 0.2, 0.26, 0.32),
}


def pose(base=None, **over):
    p = dict(base or REST)
    p.update(over)
    return p


# ---------------------------------------------------------------- the rig

class Rig:
    def __init__(self, model, scale):
        self.s = scale
        self.bones = model["bones"]
        n = len(self.bones)
        self.rest = [tuple(c * scale for c in b["pos"]) for b in self.bones]
        self.parent = [b["parent"] if 0 <= b["parent"] < n else -1 for b in self.bones]
        self.off = [sub(self.rest[i], self.rest[p]) if p >= 0 else self.rest[i] for i, p in enumerate(self.parent)]
        self.id = {}
        for i, b in enumerate(self.bones):
            self.id.setdefault(b["name"], i)
        self.grant = [(b["grantFrom"], b["grant"]) if b.get("grantRot") and 0 <= b.get("grantFrom", -1) < n else None for b in self.bones]
        self.kids = [[] for _ in range(n)]
        for i, p in enumerate(self.parent):
            if p >= 0:
                self.kids[p].append(i)
        self.physics(model["bodies"])
        self.sort()
        self.height = max(p[1] for p in model["pos"]) * scale
        self.waist, self.pelvis = self.parent[self.find("下半身")], self.find("下半身")

    def find(self, *names):
        for n in names:
            if n in self.id:
                return self.id[n]
        return -1

    def sort(self):
        """Parents and rotation sources first, everything that hangs last."""
        n, state, order = len(self.bones), {}, []

        def visit(i):
            if state.get(i):
                return
            state[i] = 1
            if self.parent[i] >= 0:
                visit(self.parent[i])
            if self.grant[i]:
                visit(self.grant[i][0])
            order.append(i)
        for i in range(n):
            visit(i)
        hang = set(self.springs)
        for i in order:
            if self.parent[i] in hang:
                hang.add(i)
        self.order = [i for i in order if i not in hang]
        self.hang = [i for i in order if i in hang]
        self.hanging = hang

    def physics(self, bodies):
        self.springs, self.colliders = {}, []
        for b in bodies:
            i = b["bone"]
            if not 0 <= i < len(self.bones):
                continue
            name = self.bones[i]["name"]
            size = [c * self.s for c in b["size"]]
            pos = tuple(c * self.s for c in b["pos"])
            if b["mode"] == 0:
                if b["shape"] == 0:
                    self.colliders.append((i, sub(pos, self.rest[i]), sub(pos, self.rest[i]), size[0]))
                elif b["shape"] == 2:
                    rx, ry, rz = b["rot"]
                    q = qmul(qaxis((0, 1, 0), -ry), qmul(qaxis((1, 0, 0), -rx), qaxis((0, 0, 1), rz)))
                    d = qrot(q, (0, size[1] / 2, 0))
                    c = sub(pos, self.rest[i])
                    self.colliders.append((i, add(c, d), sub(c, d), size[0]))
            elif not any(k in name for k in ("胸", "おっぱい", "乳")) and i not in self.springs:
                soft = b["mass"]
                self.springs[i] = soft
        core = {"頭", "首", "上半身", "上半身1", "上半身2", "下半身", "左足", "右足", "左ひざ", "右ひざ", "左足D", "右足D", "左ひざD", "右ひざD", "左腕", "右腕", "左ひじ", "右ひじ"}
        self.colliders = [c for c in self.colliders if self.bones[c[0]]["name"] in core]
        # where each hanging bone points at rest
        self.tail = {}
        for i in self.springs:
            kids = [k for k in self.kids[i] if k in self.springs] or [k for k in self.kids[i]]
            if kids:
                t = self.off[kids[0]]
            elif self.parent[i] >= 0 and length(self.off[i]) > 0.5:
                t = mul(self.off[i], 0.8)
            else:
                t = (0.0, -6.0, 0.0)
            if length(t) < 0.5:
                t = (0.0, -4.0, 0.0)
            self.tail[i] = t
        self.find_tails()

    def find_tails(self):
        """Animal tails: long chains from the pelvis to behind the back. One that was modelled straight gets a curve."""
        self.curl = {}
        top = self.rest[self.find("頭")][1]
        for i in self.springs:
            if self.parent[i] in self.springs:
                continue
            chain = [i]
            while True:
                kids = [k for k in self.kids[chain[-1]] if k in self.springs]
                if len(kids) != 1:
                    break
                chain.append(kids[0])
            n, a, b = len(chain), self.rest[i], self.rest[chain[-1]]
            if n < 10 or not 0.45 * top < a[1] < 0.85 * top or a[2] - b[2] < 0.18 * top:
                continue
            flat = abs(b[1] - a[1]) < 0.3 * (a[2] - b[2])
            for j, k in enumerate(chain):
                u = j / (n - 1)
                # down behind the legs, then up again at the tip; two tails part a little
                bend = math.radians(-78 if u < 0.42 else 118 if u > 0.55 else 0) / (n * 0.43) if flat else 0.0
                part = math.radians(26 if a[0] > 0.1 * self.s else -26 if a[0] < -0.1 * self.s else 0) / n if flat else 0.0
                self.curl[k] = (bend, part, u, math.radians(64) / n, 1.0 if a[0] >= 0 else -1.0)

    # -------------------------------------------------------- one frame

    def solve(self, p):
        """World rotation and place of every bone that is not left to hang."""
        n = len(self.bones)
        local, world, place = [QI] * n, [QI] * n, [V0] * n
        moved = {}
        fid = self.find
        root, centre = fid("全ての親"), fid("センター")
        hip_drop = p["drop"] * self.height / 190
        k = self.height / 190
        yaw = qaxis((0, 1, 0), math.radians(p["yaw"]))
        moved[root] = mul(p["root"], k)
        local[root] = yaw
        moved[centre] = (p["shift"][0] * k if "shift" in p else 0.0, -hip_drop, p["shift"][1] * k if "shift" in p else 0.0)
        local[centre] = qeuler(p["tilt"])
        lower, upper, upper1, upper2 = fid("下半身"), fid("上半身"), fid("上半身1"), fid("上半身2")
        local[lower] = qeuler(p["hips"])
        chest = [b for b in (upper, upper1, upper2) if b >= 0]
        sp, ch = p["spine"], p["chest"]
        if len(chest) == 3:
            local[upper], local[upper1], local[upper2] = qeuler(mul(sp, 0.6)), qeuler(mul(sp, 0.4)), qeuler(ch)
        elif len(chest) == 2:
            local[chest[0]], local[chest[1]] = qeuler(sp), qeuler(ch)
        local[fid("首")] = qeuler(p["neck"])
        local[fid("頭")] = qeuler(p["head"])

        arms = {}
        for side, S in (("左", "L"), ("右", "R")):
            sh = fid(side + "肩")
            if sh >= 0:
                local[sh] = qeuler(p["sh" + S])
            arms[fid(side + "腕")] = (side, S)
        legs = {fid("左足"): ("左", "L"), fid("右足"): ("右", "R")}
        forced = {}

        for i in self.order:
            par = self.parent[i]
            g = self.grant[i]
            if par < 0:
                pw, pp = QI, V0
            else:
                pw, pp = world[par], place[par]
            place[i] = add(pp, qrot(pw, add(self.off[i], moved.get(i, V0)))) if par >= 0 else add(self.off[i], moved.get(i, V0))
            if i in forced:
                world[i] = forced[i]
                local[i] = qmul(qconj(pw), forced[i])
                continue
            q = local[i]
            if g:
                src, ratio = g
                q = qmul(q, qslerp(QI, local[src], ratio) if ratio >= 0 else qslerp(QI, qconj(local[src]), -ratio))
            if i in arms:
                q = self.arm(p, i, *arms[i], pw, world[upper2 if upper2 >= 0 else upper], local, forced)
            elif i in legs:
                q = self.leg(p, i, *legs[i], pw, place[i], yaw, moved[root], forced, k)
            local[i] = q
            world[i] = qmul(pw, q)
        return local, world, place

    def arm(self, p, i, side, S, pw, body, local, forced):
        fid = self.find
        elbow, wrist = fid(side + "ひじ"), fid(side + "手首")
        mid = fid(side + "中指１")
        d0 = unit(sub(self.rest[elbow], self.rest[i]))
        d1 = unit(sub(self.rest[wrist], self.rest[elbow]))
        d2 = unit(sub(self.rest[mid], self.rest[wrist])) if mid >= 0 else d1
        fwd = (0.0, 0.0, 1.0)
        up, fore, hand = (qrot(body, unit(p[key + S])) for key in ("up", "fore", "hand"))
        palm = qrot(body, unit(p["palm" + S]))
        # the elbow is a hinge: it folds the forearm forward, about an axis that rides on the upper arm
        fold = cross(up, fore)
        rest_fold = cross(d0, fwd)
        if length(fold) < 0.12:
            q = qmul(qbetween(qrot(body, d0), up), body)
        else:
            q = aim(d0, cross(rest_fold, d0), up, cross(unit(fold), up))
        qf = aim(d1, cross(rest_fold, d1), fore, cross(unit(fold), fore)) if length(fold) >= 0.12 else qmul(qbetween(qrot(q, d1), fore), q)
        rest_palm = unit(cross(fwd, d2)) if S == "R" else unit(cross(d2, fwd))
        qh = aim(d2, rest_palm, hand, palm)
        forced[elbow], forced[wrist] = qf, qh
        # the twist of the wrist is spread along the forearm by the model's own helper bones
        tw = fid(side + "手捩")
        if tw >= 0:
            rel = qmul(qconj(qf), qh)
            a = d1
            proj = dot((rel[0], rel[1], rel[2]), a)
            t = qnorm((a[0] * proj, a[1] * proj, a[2] * proj, rel[3])) if abs(proj) + abs(rel[3]) > 1e-6 else QI
            forced[tw] = qmul(qf, qslerp(QI, t, 0.85))
        curl = p["fing" + S]
        hinge = cross(d2, rest_palm)
        for name, c in zip(("親指", "人指", "中指", "薬指", "小指"), curl):
            for j, part in enumerate("０１２３"):
                f = fid(side + name + part)
                if f < 0:
                    continue
                if name == "親指":
                    ax = add(mul(hinge, 0.45), mul(d2, -0.8 if S == "L" else 0.8))
                    local[f] = qaxis(ax, math.radians(28 * c))
                else:
                    local[f] = qaxis(hinge, math.radians((78, 92, 60)[j - 1] * c))
        return qmul(qconj(pw), q)

    def leg(self, p, i, side, S, pw, hip, yaw, root, forced, k):
        fid = self.find
        knee, ankle = fid(side + "ひざ"), fid(side + "足首")
        toe = fid(side + "つま先")
        x, z, lift, turn, point = p["foot" + S]
        foot_q = qmul(yaw, qmul(qaxis((0, 1, 0), math.radians(turn)), qaxis((1, 0, 0), math.radians(point))))
        base = self.rest[ankle]
        ball = sub(self.rest[toe], base) if toe >= 0 else (0.0, -base[1], 12 * k)
        # pointing the toes lifts the heel around the ball of the foot
        flat = qmul(yaw, qaxis((0, 1, 0), math.radians(turn)))
        ankle_at = add(root, add(qrot(yaw, (base[0] + x * k, base[1] + lift * k, base[2] + z * k)), sub(qrot(flat, ball), qrot(foot_q, ball))))
        a, b = length(sub(self.rest[knee], self.rest[i])), length(sub(self.rest[ankle], self.rest[knee]))
        to = sub(ankle_at, hip)
        dist = min(length(to), (a + b) * 0.9995)
        d = unit(to)
        pole = qrot(yaw, p["knee" + S])
        pole = unit(sub(pole, mul(d, dot(pole, d))))
        ca = max(-1.0, min(1.0, (a * a + dist * dist - b * b) / (2 * a * dist)))
        up = add(mul(d, ca), mul(pole, math.sqrt(max(0.0, 1 - ca * ca))))
        knee_at = add(hip, mul(up, a))
        low = unit(sub(add(hip, mul(d, dist)), knee_at))
        r0, r1 = unit(sub(self.rest[knee], self.rest[i])), unit(sub(self.rest[ankle], self.rest[knee]))
        q = aim(r0, (0, 0, 1), up, pole)
        forced[knee] = aim(r1, (0, 0, 1), low, pole)
        forced[ankle] = foot_q
        return qmul(qconj(pw), q)


class Cloth:
    """Hair, tails and hems: each hanging bone is a rod that keeps its length and wants its natural shape."""

    def __init__(self, rig: Rig):
        self.rig = rig
        self.now, self.was = {}, {}
        self.anchor, depth = {}, {}
        for i in rig.hang:
            p = rig.parent[i]
            self.anchor[i] = self.anchor.get(p, p)
            depth[i] = depth.get(p, 0) + (1 if i in rig.springs else 0)
        longest = {}
        for i in reversed(rig.hang):
            longest[i] = max([depth[i]] + [longest[k] for k in rig.kids[i] if k in longest])
        self.tune = {}
        for i in rig.springs:
            n = longest[i]
            # a long chain bends a little at every joint, a short lock bends a lot at few
            long = n >= 14
            limit = math.radians(max(5.0, min(34.0, (115.0 if long else 120.0) / n)))
            free = (1.25 - 0.45 * depth[i] / n) if long else 0.55 + 0.45 * depth[i] / n
            # long hair is a slow pendulum and trails a turn; short locks follow the head at once
            k = 72.0 if long else 150.0 if n >= 6 else 260.0
            self.tune[i] = (k, 0.962 if long else 0.94 if n >= 6 else 0.925, math.cos(limit * free), limit * free,
                            0.85 if n >= 14 else 0.6 if n >= 6 else 0.35)
        # long hair that grows behind the back stays behind it: in a fast turn it slides round the shoulders, never through them
        self.chest = rig.find("上半身2")
        if self.chest < 0:
            self.chest = rig.find("上半身")
        cx, cy, cz = rig.rest[self.chest]
        # how far behind is what the modeller drew: their ponytail lies on the clothes, a body shape lies under them
        self.behind = {i: cz - rig.rest[i][2] - rig.tail[i][2] for i in rig.springs if longest[i] >= 14 and i not in rig.curl and rig.rest[i][2] < cz}
        near = [d for i, d in self.behind.items() if rig.rest[i][1] > cy]
        self.behind = {i: min(d, 1.15 * max(near)) for i, d in self.behind.items()} if near else {}
        self.neck = rig.rest[rig.find("首", "頭")][1] - cy

    def step(self, world, place, dt, wind=V0, stiff=1.0, calm=1.0, t=0.0):
        r = self.rig
        cols = []
        for i, a, b, rad in r.colliders:
            pa, pb = add(place[i], qrot(world[i], a)), add(place[i], qrot(world[i], b))
            ab = sub(pb, pa)
            cols.append((pa, ab, dot(ab, ab), rad))
        d60 = dt * 60
        for i in r.hang:
            par = r.parent[i]
            pw = world[par]
            head = add(place[par], qrot(pw, r.off[i]))
            place[i] = head
            if i not in r.springs:
                world[i] = pw
                continue
            t0 = r.tail[i]
            ln = length(t0)
            k, keep, cosl, limit, heavy = self.tune[i]
            # how it hangs when they stand straight, turned the way they face now: what gravity asks for
            sy, sw = world[self.anchor[i]][1], world[self.anchor[i]][3]
            sn = math.sqrt(sy * sy + sw * sw) or 1.0
            stood = (0.0, sy / sn, 0.0, sw / sn)
            if i in r.curl:
                bend, part, u, sway, side = r.curl[i]
                # one slow wave runs from the root to the tip and closes with the idle loop
                turn = part + sway * side * math.sin(math.tau * (t / 6.0 - 0.7 * u))
                shape = qmul(pw, qmul(qaxis((0, 1, 0), turn), qaxis((1, 0, 0), bend)))
                own = want = qrot(shape, t0)
            else:
                shape = qslerp(pw, world[self.anchor[i]], 0.35)
                own = qrot(shape, t0)
                want = mul(unit(add(mul(own, 1 - heavy), mul(qrot(stood, t0), heavy))), ln)
            cur = self.now.get(i)
            if cur is None:
                cur = add(head, want)
                self.now[i] = self.was[i] = cur
            old = self.was[i]
            pull, damp = min(0.6, k * stiff * dt * dt), (keep * calm) ** d60
            tx, ty, tz = head[0] + want[0], head[1] + want[1], head[2] + want[2]
            nx = cur[0] + (cur[0] - old[0]) * damp + (tx - cur[0]) * pull + wind[0] * dt * dt
            ny = cur[1] + (cur[1] - old[1]) * damp + (ty - cur[1]) * pull + wind[1] * dt * dt
            nz = cur[2] + (cur[2] - old[2]) * damp + (tz - cur[2]) * pull + wind[2] * dt * dt
            held = 0.0
            for pa, ab, ab2, rad in cols:
                dx, dy, dz = nx - pa[0], ny - pa[1], nz - pa[2]
                u = (dx * ab[0] + dy * ab[1] + dz * ab[2]) / ab2 if ab2 > 1e-6 else 0.0
                u = 0.0 if u < 0 else 1.0 if u > 1 else u
                ex, ey, ez = dx - ab[0] * u, dy - ab[1] * u, dz - ab[2] * u
                d2 = ex * ex + ey * ey + ez * ez
                if 1e-9 < d2 < rad * rad:
                    # a strand whose natural place is inside the body shape may stay there
                    d = math.sqrt(d2)
                    hx, hy, hz = tx - pa[0] - ab[0] * u, ty - pa[1] - ab[1] * u, tz - pa[2] - ab[2] * u
                    lim = min(rad, math.sqrt(hx * hx + hy * hy + hz * hz))
                    if d < lim:
                        f = lim / d - 1
                        nx, ny, nz = nx + ex * f, ny + ey * f, nz + ez * f
                        held = 0.8
            if i in self.behind:
                out = qrot(world[self.chest], (0.0, 0.0, -1.0))
                up = qrot(world[self.chest], (0.0, 1.0, 0.0))
                d = (nx - place[self.chest][0], ny - place[self.chest][1], nz - place[self.chest][2])
                gap = self.behind[i] - dot(d, out)
                if gap > 0 and dot(d, up) < self.neck:
                    nx, ny, nz = nx + out[0] * gap, ny + out[1] * gap, nz + out[2] * gap
                    held = 0.8
            dirn = unit((nx - head[0], ny - head[1], nz - head[2]))
            # long hair may bend this far from the piece above it, so that the whole length can fly; the rest from where it wants to be
            wu = unit(qrot(pw, t0)) if heavy > 0.8 else unit(want)
            c = dot(dirn, wu)
            if c < cosl:
                side = sub(dirn, mul(wu, c))
                dirn = add(mul(wu, cosl), mul(unit(side), math.sin(limit))) if length(side) > 1e-6 else wu
                held = 0.8
            new = add(head, mul(dirn, ln))
            # a push from the body or from the bend limit must not become speed, or the hem never comes to rest
            self.was[i] = add(cur, mul(sub(new, cur), held)) if held else cur
            self.now[i] = new
            world[i] = qmul(qbetween(own, dirn), shape)


def bake(rig: Rig, clips, fps=30, sub_steps=2, used=None):
    """clips: [{name, length, loop, pose(t), face, warm, calm}] -> float table, clip list.
    calm damps the cloth: a chain that hangs from a body at rest otherwise swings for ever; a turn wants more life."""
    used = used or list(range(len(rig.bones)))
    table = array.array("f")
    out, row = [], 0
    for clip in clips:
        rate, loop, long = clip.get("fps", fps), bool(clip.get("loop")), clip["length"]
        frames = max(2, round(long * rate))
        steps = 1 if rate >= 50 else sub_steps
        cloth = Cloth(rig)
        dt = 1 / rate / steps

        def at(t):
            t = t % long if loop else max(0.0, t)
            return rig.solve(clip["pose"](t))

        def step(world, place, t):
            cloth.step(world, place, dt, clip["wind"](t) if "wind" in clip else V0, clip.get("stiff", 1.0), clip.get("calm", 0.86), t)
        for w in range(int(clip.get("warm", 1.5) / dt), 0, -1):  # let the cloth fall before the clip starts
            _, world, place = at(-w * dt if loop else 0.0)
            step(world, place, -w * dt)
        count = frames + (0 if loop else 1)
        for f in range(count):
            for s in range(steps):
                t = (f + (s + 1) / steps - 1) / rate
                _, world, place = at(t)
                step(world, place, t)
            face = clip["face"](t % long if loop else max(0.0, t), world) if "face" in clip else ()
            for k, i in enumerate(used):
                q = world[i]
                p = sub(place[i], qrot(q, rig.rest[i]))
                if q[3] < 0:
                    q = (-q[0], -q[1], -q[2], -q[3])
                table.extend((q[0], q[1], q[2], q[3], p[0], p[1], p[2], face[k] if k < len(face) else 0.0))
        out.append({"name": clip["name"], "start": row, "count": count, "length": long, "loop": loop})
        row += count
    return table, out, row
