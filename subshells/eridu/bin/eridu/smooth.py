"""Round the body: a model is flat triangles, so a cuff or a hem shows its corners when it stands large on the stage.
Every bent edge is cut in two and the new point set on the curve the surface describes there; flat and sharp parts stay as they are."""
from __future__ import annotations

import array
import math
from collections import defaultdict

LEAST = 0.004        # an edge that bends less than this is left alone; 1 is 8 cm
FOLD = -0.17        # cosine of the widest angle still taken for a round surface (100 degrees), where the maker shaded it round
CELL = 0.3
TURN = 0.45          # and of the widest corner still taken for a round rim (63 degrees)


def sub(a, b): return (a[0] - b[0], a[1] - b[1], a[2] - b[2])
def dot(a, b): return a[0] * b[0] + a[1] * b[1] + a[2] * b[2]
def cross(a, b): return (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])


def unit(a):
    n = math.sqrt(dot(a, a))
    return (a[0] / n, a[1] / n, a[2] / n) if n > 1e-12 else (0.0, 0.0, 0.0)


def once(m: dict) -> list:
    """One round of cuts, in place. Returns the pair of points each new point lies between."""
    pos, nor, idx = m["pos"], m["nor"], m["idx"]
    seat, at = {}, []                                      # points that share a place are one corner of the surface
    for p in pos:
        at.append(seat.setdefault((round(p[0], 4), round(p[1], 4), round(p[2], 4)), len(seat)))
    place = [None] * len(seat)
    for i, k in enumerate(at):
        if place[k] is None:
            place[k] = pos[i]

    tris, size, sides, seen = [], [], defaultdict(list), set()
    for t in range(0, len(idx), 3):
        v = idx[t:t + 3]
        a, b, c = at[v[0]], at[v[1]], at[v[2]]
        same = tuple(sorted((a, b, c)))
        if a == b or b == c or a == c or same in seen:     # a lining on the very same place counts once
            continue
        seen.add(same)
        face = cross(sub(place[b], place[a]), sub(place[c], place[a]))
        k = len(tris)
        tris.append((v, (a, b, c), unit(face)))
        size.append(math.sqrt(dot(face, face)))
        for e in range(3):
            i, j = (a, b, c)[e], (a, b, c)[(e + 1) % 3]
            sides[(i, j) if i < j else (j, i)].append((k, e))

    # corners that belong to one round stretch of surface share a direction
    boss = list(range(3 * len(tris)))

    def top(i):
        while boss[i] != i:
            boss[i] = boss[boss[i]]
            i = boss[i]
        return i
    round_, rims = {}, defaultdict(list)
    for (i, j), on in sides.items():
        ok = len(on) == 2
        if ok:
            (k, e), (l, f) = on
            tk, tl = tris[k], tris[l]
            pair = []
            for w in (i, j):
                x, y = tk[1].index(w), tl[1].index(w)
                pair.append((3 * k + x, 3 * l + y))
                ok = ok and dot(nor[tk[0][x]], nor[tl[0][y]]) > 0.9
            fold = dot(tk[2], tl[2])
            if tk[1][(tk[1].index(i) + 1) % 3] == j and tl[1][(tl[1].index(i) + 1) % 3] == j:
                fold = -fold                               # the two are wound against each other
            ok = ok and fold > FOLD
            d = sub(place[j], place[i])
            ok = ok and (fold > TURN or dot(d, d) > 0.2 * min(size[k], size[l]))     # the corner of a sheet of paper, however it is shaded
        if ok:
            for x, y in pair:
                boss[top(x)] = top(y)
            round_[(i, j)] = pair
        else:
            rims[i].append(j)
            rims[j].append(i)
    face = defaultdict(lambda: [0.0, 0.0, 0.0])
    for k, (v, w, n) in enumerate(tris):
        for x in range(3):
            a, b = unit(sub(place[w[(x + 1) % 3]], place[w[x]])), unit(sub(place[w[(x + 2) % 3]], place[w[x]]))
            wide = math.acos(max(-1.0, min(1.0, dot(a, b))))
            s = face[top(3 * k + x)]
            for c in range(3):
                s[c] += n[c] * wide * size[k] ** 2            # a plate with cut corners stays a plate: its wide side decides

    along = {}                                             # the way a rim runs through a point, unless it has a corner there
    for i, near in rims.items():
        if len(near) == 2:
            if dot(unit(sub(place[i], place[near[0]])), unit(sub(place[near[1]], place[i]))) > TURN:
                along[i] = unit(sub(place[near[1]], place[near[0]]))

    bulge = {}
    for key in sides:
        i, j = key
        d = sub(place[j], place[i])
        long = math.sqrt(dot(d, d))
        if key in round_:
            ni, nj = (unit(face[top(x[0])]) for x in round_[key])
            a, b = dot(d, ni), dot(d, nj)
            o = tuple((b * nj[c] - a * ni[c]) / 8 for c in range(3))
        else:
            ti, tj = (along.get(w) for w in key)
            ti = d if ti is None else tuple(c * long * (1 if dot(ti, d) > 0 else -1) for c in ti)
            tj = d if tj is None else tuple(c * long * (1 if dot(tj, d) > 0 else -1) for c in tj)
            o = tuple((ti[c] - tj[c]) / 8 for c in range(3))
        far = math.sqrt(dot(o, o))
        if far > LEAST:
            k = min(1.0, 0.16 * long / far)
            bulge[key] = tuple(c * k for c in o)

    # what lies right under something else, as a bullet in its loop, may not swell through it
    cells = defaultdict(list)
    for k, (_, w, n) in enumerate(tris):
        box = [[math.floor(f(place[x][c] for x in w) / CELL) for c in range(3)] for f in (min, max)]
        for x in range(box[0][0], box[1][0] + 1):
            for y in range(box[0][1], box[1][1] + 1):
                for z in range(box[0][2], box[1][2] + 1):
                    cells[(x, y, z)].append(k)
    for (i, j), o in bulge.items():
        far = math.sqrt(dot(o, o))
        way = (o[0] / far, o[1] / far, o[2] / far)
        mid = tuple((a + b) / 2 for a, b in zip(place[i], place[j]))
        free = clear = max(4 * far, 0.2)
        for k in {k for u in (0, 0.5, 1) for k in cells.get(tuple(math.floor((mid[c] + way[c] * free * u) / CELL) for c in range(3)), ())}:
            _, w, n = tris[k]
            lean = dot(n, way)
            if i in w or j in w or abs(lean) < 0.2:
                continue
            h = dot(sub(place[w[0]], mid), n) / lean
            if not 1e-4 < h < free:
                continue
            q = tuple(mid[c] + way[c] * h for c in range(3))
            if all(dot(cross(sub(place[w[(e + 1) % 3]], place[w[e]]), sub(q, place[w[e]])), n) >= -1e-5 for e in range(3)):
                free = h
        if free < clear:
            bulge[(i, j)] = tuple(c * min(far, 0.3 * free) for c in way)

    made, new = [], {}
    uv, joints, weights, edges = m["uv"], m["joints"], m["weights"], m["edges"]

    def cut(a, b):
        key = (a, b) if a < b else (b, a)
        if key in new:
            return new[key]
        i, j = at[a], at[b]
        o = bulge.get((i, j) if i < j else (j, i))
        if o is None:
            return -1
        pa, pb, share = pos[a], pos[b], defaultdict(float)
        for v in key:
            for g, w in zip(joints[v], weights[v]):
                if w > 0:
                    share[g] += w / 2
        best = sorted(share.items(), key=lambda x: -x[1])[:4]
        total = sum(w for _, w in best) or 1.0
        best += [(0, 0.0)] * (4 - len(best))
        new[key] = len(pos)
        made.append(key)
        pos.append(tuple((pa[c] + pb[c]) / 2 + o[c] for c in range(3)))
        nor.append(unit(tuple(nor[a][c] + nor[b][c] for c in range(3))))
        uv.append(((uv[a][0] + uv[b][0]) / 2, (uv[a][1] + uv[b][1]) / 2))
        joints.append([g for g, _ in best])
        weights.append([w / total for _, w in best])
        edges.append((edges[a] + edges[b]) / 2)
        return new[key]

    out, t = array.array("I"), 0
    for mat in m["materials"]:
        start = len(out)
        for t in range(t, t + mat["count"], 3):
            a, b, c = idx[t], idx[t + 1], idx[t + 2]
            ab, bc, ca = cut(a, b), cut(b, c), cut(c, a)
            n = (ab >= 0) + (bc >= 0) + (ca >= 0)
            if n == 3:
                out.extend((a, ab, ca, ab, b, bc, ca, bc, c, ab, bc, ca))
            elif n == 0:
                out.extend((a, b, c))
            else:
                while not (ab >= 0 and (n == 1 or ca < 0)):      # turn it until the cut sides lie the one way
                    a, b, c, ab, bc, ca = b, c, a, bc, ca, ab
                out.extend((a, ab, c, ab, b, c) if n == 1 else (ab, b, bc, a, ab, bc, a, bc, c))
        t += 3 if mat["count"] else 0
        mat["count"] = len(out) - start
    m["idx"] = out
    return made


def smooth(m: dict, rounds: int = 2) -> list:
    return [pair for _ in range(rounds) for pair in once(m)]


def line(m: dict, gap: float = 1 / 80) -> None:
    """A lining is drawn from its own side only and lies exactly on the cloth, so the cloth's print shows through it.
    It moves a millimetre to the side it is seen from; `gap` is in the model's units."""
    pos, idx, parts, at = m["pos"], m["idx"], [], 0
    for mat in m["materials"]:
        parts.append((mat, at, at + mat["count"]))
        at += mat["count"]
    cloth = {tuple(round(c, 4) for c in pos[k]) for mat, a, b in parts if mat.get("twoSided", True) for k in idx[a:b]}
    out = sum(dot(cross(sub(pos[j], pos[i]), sub(pos[k], pos[i])), m["nor"][i]) for mat, a, b in parts if mat.get("twoSided", True) for i, j, k in zip(*[iter(idx[a:b])] * 3))
    way = 1 if out > 0 else -1          # which side of a triangle is its front in this file
    for mat, a, b in parts:
        if mat.get("twoSided", True):
            continue
        face = {}
        for i, j, k in zip(*[iter(idx[a:b])] * 3):
            n = cross(sub(pos[j], pos[i]), sub(pos[k], pos[i]))
            for v in (i, j, k):
                face[v] = tuple(x + y for x, y in zip(face.get(v, (0, 0, 0)), n))
        new = {}
        for v, n in face.items():
            if tuple(round(c, 4) for c in pos[v]) in cloth and dot(n, n) > 0:
                new[v] = len(pos)
                u = unit(n)
                pos.append(tuple(p + way * gap * c for p, c in zip(pos[v], u)))
                for key in ("nor", "uv", "joints", "weights", "edges"):
                    m[key].append(m[key][v])
        for e in range(a, b):
            idx[e] = new.get(idx[e], idx[e])
