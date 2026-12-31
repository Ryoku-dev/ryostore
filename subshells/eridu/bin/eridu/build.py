"""Turn one downloaded agent into the folder the shell loads: body-SUM.mesh, moves.bin, agent.json, textures."""
from __future__ import annotations

import array
import json
import struct
import zlib
from pathlib import Path

from . import capture, flesh, motion, moves, pmx, smooth

SCALE = 10.0


def tga_to_png(src: Path, dst: Path) -> None:
    d = src.read_bytes()
    idlen, cmap, kind = d[0], d[1], d[2]
    w, h, bpp, desc = struct.unpack_from("<HHBB", d, 12)
    if cmap or kind not in (2, 10) or bpp not in (24, 32) or not (0 < w <= 8192 and 0 < h <= 8192):
        raise ValueError(f"{src.name}: unsupported TGA")
    n, p, need = bpp // 8, 18 + idlen, w * h * (bpp // 8)
    if kind == 2:
        px = bytearray(d[p:p + need])
    else:
        px = bytearray()
        while len(px) < need:
            c = d[p]; p += 1
            k = (c & 127) + 1
            if c & 128:
                px += d[p:p + n] * k; p += n
            else:
                px += d[p:p + n * k]; p += n * k
    if len(px) < need:
        raise ValueError(f"{src.name}: ends too early")
    px[0::n], px[2::n] = px[2::n], px[0::n]
    row = w * n
    rows = range(h) if desc & 0x20 else range(h - 1, -1, -1)
    raw = b"".join(b"\0" + px[y * row:(y + 1) * row] for y in rows)

    def chunk(t, b): return struct.pack(">I", len(b)) + t + b + struct.pack(">I", zlib.crc32(t + b))
    dst.write_bytes(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6 if n == 4 else 2, 0, 0, 0))
                    + chunk(b"IDAT", zlib.compress(raw, 1)) + chunk(b"IEND", b""))


def subtree(bones, roots):
    inside = set(r for r in roots if r >= 0)
    grown = True
    while grown:
        grown = False
        for i, b in enumerate(bones):
            if i not in inside and b["parent"] in inside:
                inside.add(i); grown = True
    return inside


KINDS = [("face", ("颜", "顔", "脸", "face", "かお")), ("line", ("眉", "睫", "二重", "口线", "口線", "まゆ", "まつげ")),
         ("eye", ("目", "瞳", "眼", "eye")), ("mouth", ("口", "舌", "齿", "歯")), ("hair", ("髮", "发", "髪", "hair", "耳")),
         ("skin", ("肌", "skin", "脚", "手"))]


def kind_of(name: str) -> str:
    low = name.lower()
    for kind, keys in KINDS:
        if any(k in low for k in keys):
            return kind
    return "cloth"


def along(below: float) -> float:
    """How much of the head's look a point goes along with, by how far it hangs below the chin: the ends of long hair stay."""
    low = min(1.0, max(0.0, below / 35))
    return 1 - low * low * (3 - 2 * low)


def build(model: Path, out: Path, agent: dict, say=print) -> dict:
    s = SCALE
    say("reading")
    m = pmx.read_pmx(model)
    own = Path(__file__).resolve().parents[2] / "data/moves" / f"{agent['id']}.bin"
    things = capture.head(own).get("prop", []) if own.is_file() else []
    for how in things if isinstance(things, list) else [things]:
        thing = next((p for p in sorted(model.parent.rglob("*.pmx")) if p.name == how["file"]), None)
        if thing is None:
            raise ValueError(f"{how['file']} is not in the archive")
        pmx.join(m, pmx.read_pmx(thing), how, "" if thing.parent == model.parent else f"{thing.parent.relative_to(model.parent)}/")
    whole, made = len(m["pos"]), smooth.smooth(m)
    smooth.line(m)
    out.mkdir(parents=True, exist_ok=True)
    bones = m["bones"]
    find = {b["name"]: i for i, b in reversed(list(enumerate(bones)))}
    head = subtree(bones, [find.get("頭", -1)])
    eyes = subtree(bones, [find.get("両目", -1), find.get("左目", -1), find.get("右目", -1)])
    neck = find.get("首", -1)
    chin = m["bones"][find["頭"]]["pos"][1] * s - 10

    used = sorted({j for js, ws in zip(m["joints"], m["weights"]) for j, w in zip(js, ws) if w > 0})
    slot = {b: i for i, b in enumerate(used)}
    soft = Path(__file__).resolve().parents[2] / "data/flesh" / f"{agent['id']}.bin"
    soft = flesh.load(soft) if soft.is_file() else None
    give = [0] * len(m["pos"])
    if soft:
        carry = {find[b] for b in soft["bones"] if b in find}
        say("softening")
        give, bend, wide, high = flesh.lay(soft, [[c * s for c in p] for p in m["pos"]], m["nor"], flesh.shares(soft, m, s, carry, {find[b] for b in ("首", "頭", "左手首", "右手首", "左足首", "右足首") if b in find}))
        (out / "flesh.bin").write_bytes(bend)
    n = len(m["pos"])
    vb = bytearray()
    pack = struct.Struct("<3f3f2f4i4f4f").pack
    for p, q, t, j, w, e, k in zip(m["pos"], m["nor"], m["uv"], m["joints"], m["weights"], m["edges"], give):
        hw = sum(x if b in head else 0.4 * x if b == neck else 0.0 for b, x in zip(j, w) if x > 0)
        hw *= along(chin - p[1] * s)
        ew = sum(x for b, x in zip(j, w) if x > 0 and b in eyes)
        vb += pack(p[0] * s, p[1] * s, p[2] * s, *q, *t, *(slot.get(b, 0) for b in j), *w, hw, ew, 1.0 + k, e)
    F, I = pmx.FLOAT32, pmx.INT32
    attrs = [("attr_pos", F, 3, 0), ("attr_norm", F, 3, 12), ("attr_uv0", F, 2, 24),
             ("attr_joints", I, 4, 32), ("attr_weights", F, 4, 48), ("attr_color", F, 4, 64)]

    idx = m["idx"]
    flipped = array.array("I", idx)
    flipped[1::3], flipped[2::3] = array.array("I", idx[2::3]), array.array("I", idx[1::3])
    subsets, mats, off, index = [], [], 0, array.array("I")
    for i, mat in enumerate(m["materials"]):
        part = flipped[off:off + mat["count"]]
        off += mat["count"]
        if mat["name"] in agent.get("show", []):     # what the maker hides until an MMD morph shows it
            mat = {**mat, "diffuse": (*mat["diffuse"][:3], 1.0)}
        if not len(part) or mat["diffuse"][3] <= 0.01 or mat["name"] in agent.get("hide", []):
            continue
        pts = [m["pos"][k] for k in set(part)]
        subsets.append({"name": f"m{i}", "count": len(part), "offset": len(index),
                        "min": [min(p[a] for p in pts) * s - 40 for a in range(3)], "max": [max(p[a] for p in pts) * s + 40 for a in range(3)]})
        index.extend(part)
        mats.append({"name": mat["name"], "kind": agent.get("kinds", {}).get(mat["name"]) or kind_of(mat["name"]),
                     "color": [round(c, 4) for c in mat["diffuse"]], "edge": mat["edge"], "edgeSize": round(mat["edgeSize"], 3),
                     "tex": mat["tex"], "sphere": mat["sphere"] if mat["sphereMode"] in (1, 2) else -1, "sphereMode": mat["sphereMode"], "toon": mat["toon"],
                     "blend": mat["diffuse"][3] < 0.99 or mat["name"].endswith("+") or "影" in mat["name"] or mat["name"] in agent.get("blend", []), "cut": 0.5})
        if mats[-1]["blend"]:
            mats[-1]["cut"] = 0.02
        elif mat["name"] in agent.get("soft", []):     # hair that fades out at its tips: the solid part, then the fading rest over it
            mats[-1]["cut"] = 0.98
            subsets.append(dict(subsets[-1], name=f"m{i}s"))
            mats.append(dict(mats[-1], blend=True, edge=False, cut=0.02))

    faces, tb = [], bytearray()
    base = array.array("f")
    for p in m["pos"]:
        base.extend((p[0] * s, p[1] * s, p[2] * s, 1.0))
    for key, names in pmx.FACE:
        offs = pmx.morph_offsets(m, names)
        for k, (a, b) in enumerate(made, whole) if offs else ():
            if a in offs or b in offs:
                offs[k] = tuple((x + y) / 2 for x, y in zip(offs.get(a, (0, 0, 0)), offs.get(b, (0, 0, 0))))
        faces.append(key if offs else "")
        a = array.array("f", base)
        for i, d in (offs or {}).items():
            for c in range(3):
                a[4 * i + c] += d[c] * s
        tb += pmx.square(a).tobytes()
    say("shaping")
    body = f"body-{zlib.crc32(vb):08x}.mesh"       # Qt keeps a mesh by its name: an agent made again on a running stage kept the old body
    pmx.write_mesh(out / body, bytes(vb), 80, attrs, index.tobytes(), subsets, bytes(tb), [("attr_pos", F, 4, 0)], len(faces))

    say("dressing")
    want = {k for x in mats for k in (x["tex"], x["sphere"], x["toon"]) if k >= 0}
    files = {}
    for k in sorted(want):
        if k >= len(m["textures"]):
            continue
        src = model.parent / m["textures"][k]
        if not src.is_file():
            low = m["textures"][k].lower()
            src = next((f for f in model.parent.rglob("*") if str(f.relative_to(model.parent)).lower() == low), src)
        if not src.is_file() or not src.resolve().is_relative_to(model.parent.resolve()):
            continue
        kind = src.suffix.lower()
        dst = out / f"t{k}{'.png' if kind == '.tga' else kind}"
        if kind == ".tga":
            tga_to_png(src, dst)
        elif kind in (".png", ".bmp", ".jpg", ".jpeg"):
            dst.write_bytes(src.read_bytes())
        else:
            continue
        files[k] = dst.name
    for x in mats:
        for key in ("tex", "sphere", "toon"):
            x[key] = files.get(x[key], "")

    say("rehearsing")
    rig = motion.Rig(m, s)
    taken = capture.load(own) if own.is_file() else None
    table, clips, rows = capture.table(rig, taken, used, soft["amounts"] if soft else []) if taken else motion.bake(rig, moves.clips(agent), used=used)
    (out / "moves.bin").write_bytes(table.tobytes())
    hp = rig.rest[find["頭"]]
    info = {"mesh": body, "height": round(rig.height, 2), "head": [round(c, 3) for c in hp], "bones": len(used), "skull": slot.get(find["頭"], -1), "rows": rows, "clips": clips, "faces": faces,
            "gloss": agent.get("gloss", 0.5), "materials": mats, "vertices": n, "triangles": len(index) // 3, "about": m["comment"] or m["commentEn"]}
    if taken:
        info.update(eye=taken["eye"], turns=taken["turns"], shots=[x["frame"] for x in taken["shots"]])
    if soft:
        info["flesh"] = {"shapes": soft["shapes"], "wide": wide, "high": high, "first": flesh.FIRST, "pace": soft["hz"], "yaw": soft["yaw"]}
    (out / "agent.json").write_text(json.dumps(info, ensure_ascii=False))
    return info
