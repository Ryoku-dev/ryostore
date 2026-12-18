#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-only
"""Raymarched cartoony 3D Valen Synthesizer (VALEN-01), using the exact SDF
materials, 3-point studio lighting, AO, soft shadows, and body/detail tinting
architecture of Valen's retro CRT television (`valen/tools/tv/render_tv.py`).

Outputs into `valentines/qml/assets/synth/`:
  - synth_body.webp         Tintable Valen plastic shell + power LED (multiplied by Primary)
  - synth_detail.webp       Dark recessed bays, chrome screen trim, speaker slots, feet & shell gloss
  - synth_glass.webp        Curved glossy display glass overlay (layered above live QML screen)
  - knob_small.webp         Chunky fluted warm-cream rotary knob (BANK / VIEW)
  - knob_hero.webp          Big fluted warm-cream master encoder with chrome cap (DIAL)
  - dpad_dark.webp          Sculpted glossy obsidian D-pad cross
  - key_white_up.webp       Plump 3D rounded warm-cream synth key (resting)
  - key_white_down.webp     Plump 3D rounded warm-cream synth key (pressed)
  - key_black_up.webp       Raised glossy obsidian 3D sharp/flat key (resting)
  - key_black_down.webp     Raised glossy obsidian 3D sharp/flat key (pressed)
  - btn_cream.webp          Chunky warm-cream pill hardware button (PIN)
  - btn_body.webp           Chunky tintable primary pill hardware button (RUN, body layer)
  - btn_body_gloss.webp     Specular gloss highlight for primary pill button
  - layout.json             Exact projected pixel coordinates for every control & screen corner
"""
import json
import math
import os
import sys
from multiprocessing import Pool
import numpy as np
from PIL import Image

OUT = sys.argv[1] if len(sys.argv) > 1 else os.path.join(
    os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
    "qml", "assets", "synth"
)
W = int(sys.argv[2]) if len(sys.argv) > 2 else 1040
H = int(sys.argv[3]) if len(sys.argv) > 3 else 680
SS = int(sys.argv[4]) if len(sys.argv) > 4 else 2

f32 = np.float32

def length3(x, y, z):
    return np.sqrt(x * x + y * y + z * z)

def round_box(px, py, pz, bx, by, bz, r):
    qx = np.abs(px) - bx + r
    qy = np.abs(py) - by + r
    qz = np.abs(pz) - bz + r
    out = length3(np.maximum(qx, 0), np.maximum(qy, 0), np.maximum(qz, 0))
    return out + np.minimum(np.maximum(qx, np.maximum(qy, qz)), 0) - r

def cyl_z(px, py, pz, r, h):
    dx = np.sqrt(px * px + py * py) - r
    dz = np.abs(pz) - h
    return np.minimum(np.maximum(dx, dz), 0) + np.sqrt(np.maximum(dx, 0) ** 2 + np.maximum(dz, 0) ** 2)

def cyl_y(px, py, pz, r, h):
    dx = np.sqrt(px * px + pz * pz) - r
    dy = np.abs(py) - h
    return np.minimum(np.maximum(dx, dy), 0) + np.sqrt(np.maximum(dx, 0) ** 2 + np.maximum(dy, 0) ** 2)

def capsule(px, py, pz, a, b, r):
    bax, bay, baz = b[0] - a[0], b[1] - a[1], b[2] - a[2]
    pax, pay, paz = px - a[0], py - a[1], pz - a[2]
    denom = bax * bax + bay * bay + baz * baz + 1e-9
    h = np.clip((pax * bax + pay * bay + paz * baz) / denom, 0, 1)
    return length3(pax - bax * h, pay - bay * h, paz - baz * h) - r

def smin(a, b, k):
    h = np.clip(0.5 + 0.5 * (b - a) / k, 0, 1)
    return b * (1 - h) + a * h - k * h * (1 - h)

KEY = np.array([-0.55, 0.78, 0.55], f32); KEY /= np.linalg.norm(KEY)
FILL = np.array([0.75, 0.18, 0.50], f32); FILL /= np.linalg.norm(FILL)
RIM = np.array([0.28, 0.55, -0.80], f32); RIM /= np.linalg.norm(RIM)

def env(dx, dy, dz):
    sky = 0.20 + 0.80 * np.clip((dy + 0.25) / 1.0, 0, 1) ** 1.5
    box = np.exp(-((dx + 0.45) ** 2 * 7 + (dy - 0.70) ** 2 * 7 + (dz - 0.55) ** 2 * 4)) * 2.2
    strip = np.exp(-((dx - 0.85) ** 2 * 20 + (dy - 0.10) ** 2 * 3)) * 0.85
    return sky + box + strip

FRONT = 0.36
SX, SY = -0.02, 0.30              # Center screen bay
SCREEN_HALF = (0.86, 0.53)        # Generous 16:10-ish display window
R_BULGE = 5.5                     # Gentle cartoony CRT/OLED glass curve

KX, KY = -0.08, -0.66
KB_HALF = (1.09, 0.34)

KNOB_BANK = (-1.42, 0.56)         # Top-left Bank knob
KNOB_VIEW = (-1.42, 0.08)         # Mid-left View knob
DPAD_POS  = (-1.46, -0.58)        # Lower-left D-pad dish

KNOB_HERO = (1.39, 0.42)          # Top-right Hero Master Encoder
BTN_PIN   = (1.21, -0.10)         # Right pill button: PIN
BTN_RUN   = (1.57, -0.10)         # Right pill button: RUN
METER_X   = 1.15                  # Vertical LED activity meter beside speaker
SPEAKER_X = 1.49                  # Lower-right 5-slot Valen TV speaker grille
SPEAKER_Y = -0.64
LED_POS   = (-1.04, 0.90)         # Power indicator LED next to nameplate

def chassis_parts(px, py, pz):
    """Materials:
      1 = tintable Valen molded plastic shell
      2 = deep obsidian dark plastic (recesses, screen bezel, dishes, nameplate, keybed tray)
      3 = curved display glass (rendered to separate synth_glass.webp!)
      4 = warm cream accents (not on static chassis — live sprites!)
      5 = polished chrome (screen trim ring, top rear jacks, corner feet, strap lugs)
      6 = glowing tinted LED lamp
    """
    front_shell = round_box(px, py, pz, 1.84, 1.12, FRONT, 0.22)
    rear_wedge = round_box(px, py + 0.08, pz + 0.32, 1.72, 1.00, 0.28, 0.26)
    body = smin(front_shell, rear_wedge, 0.18)

    scr_recess = round_box(px - SX, py - SY, pz - FRONT, SCREEN_HALF[0] + 0.09, SCREEN_HALF[1] + 0.08, 0.09, 0.14)
    body = np.maximum(body, -scr_recess)

    kb_recess = round_box(px - KX, py - KY, pz - FRONT, KB_HALF[0] + 0.05, KB_HALF[1] + 0.04, 0.11, 0.10)
    body = np.maximum(body, -kb_recess)

    d_bank = cyl_z(px - KNOB_BANK[0], py - KNOB_BANK[1], pz - FRONT, 0.21, 0.035) - 0.015
    d_view = cyl_z(px - KNOB_VIEW[0], py - KNOB_VIEW[1], pz - FRONT, 0.19, 0.035) - 0.015
    d_dpad = cyl_z(px - DPAD_POS[0],  py - DPAD_POS[1],  pz - FRONT, 0.26, 0.045) - 0.020
    d_hero = cyl_z(px - KNOB_HERO[0], py - KNOB_HERO[1], pz - FRONT, 0.29, 0.045) - 0.020
    d_btns = round_box(px - 1.39, py - BTN_PIN[1], pz - FRONT, 0.36, 0.12, 0.04, 0.06)
    body = np.maximum(body, -np.minimum(np.minimum(d_bank, d_view), np.minimum(d_dpad, np.minimum(d_hero, d_btns))))

    gy = py - SPEAKER_Y
    idx = np.clip(np.round(gy / 0.088), -2, 2)
    qy = gy - idx * 0.088
    slots = round_box(px - SPEAKER_X, qy, pz - FRONT, 0.19, 0.016, 0.045, 0.010)
    body = np.maximum(body, -slots)

    meter_recess = round_box(px - METER_X, py - SPEAKER_Y, pz - FRONT, 0.040, 0.21, 0.038, 0.018)
    body = np.maximum(body, -meter_recess)

    tape_recess = round_box(px - KX, py + 1.045, pz - FRONT, 1.12, 0.036, 0.016, 0.014)
    body = np.maximum(body, -tape_recess)

    plastic = body

    scr_bezel = round_box(px - SX, py - SY, pz - (FRONT - 0.075), SCREEN_HALF[0] + 0.08, SCREEN_HALF[1] + 0.07, 0.06, 0.13)
    kb_tray = round_box(px - KX, py - KY, pz - (FRONT - 0.095), KB_HALF[0] + 0.045, KB_HALF[1] + 0.035, 0.06, 0.09)
    btn_floor = round_box(px - 1.39, py - BTN_PIN[1], pz - (FRONT - 0.038), 0.35, 0.11, 0.025, 0.055)
    meter_floor = round_box(px - METER_X, py - SPEAKER_Y, pz - (FRONT - 0.036), 0.038, 0.205, 0.020, 0.016)
    speaker_back = round_box(px - SPEAKER_X, py - SPEAKER_Y, pz - (FRONT - 0.045), 0.20, 0.21, 0.025, 0.02)
    nameplate = round_box(px - SX, py - 0.96, pz - FRONT, 0.34, 0.055, 0.016, 0.025)
    dark = np.minimum(scr_bezel, kb_tray)
    dark = np.minimum(dark, np.minimum(btn_floor, np.minimum(meter_floor, np.minimum(speaker_back, nameplate))))

    zc = (FRONT - 0.025) - R_BULGE
    tube = np.maximum(
        round_box(px - SX, py - SY, pz - (FRONT - 0.09), SCREEN_HALF[0], SCREEN_HALF[1], 0.14, 0.10),
        length3(px - SX, py - SY, pz - zc) - R_BULGE
    )

    cream = np.full_like(px, 1e6)

    trim_outer = round_box(px - SX, py - SY, pz - (FRONT + 0.014), SCREEN_HALF[0] + 0.118, SCREEN_HALF[1] + 0.108, 0.028, 0.155)
    trim_inner = round_box(px - SX, py - SY, pz - (FRONT + 0.014), SCREEN_HALF[0] + 0.080, SCREEN_HALF[1] + 0.070, 0.20, 0.130)
    trim = np.maximum(trim_outer, -trim_inner)

    ring_hero = np.maximum(
        cyl_z(px - KNOB_HERO[0], py - KNOB_HERO[1], pz - FRONT, 0.31, 0.018) - 0.008,
        -cyl_z(px - KNOB_HERO[0], py - KNOB_HERO[1], pz - FRONT, 0.285, 0.10)
    )
    feet = np.minimum(
        round_box(px - 1.38, py + 1.15, pz - 0.02, 0.18, 0.085, 0.26, 0.045),
        round_box(px + 1.38, py + 1.15, pz - 0.02, 0.18, 0.085, 0.26, 0.045)
    )
    jack1 = cyl_y(px + 1.32, py - 1.14, pz + 0.05, 0.068, 0.055) - 0.012
    jack2 = cyl_y(px + 1.12, py - 1.14, pz + 0.05, 0.068, 0.055) - 0.012
    ant_a = (1.35, 1.08, -0.05)
    ant_b = (1.55, 1.36, -0.14)
    ant_rod = capsule(px, py, pz, ant_a, ant_b, 0.016)
    ant_base = cyl_y(px - 1.35, py - 1.11, pz + 0.05, 0.075, 0.045) - 0.012
    ant_tip = length3(px - ant_b[0], py - ant_b[1], pz - ant_b[2]) - 0.048
    plastic = np.minimum(plastic, ant_tip)  # Tinted Valen plastic ball tip just like the TV!!

    chrome = np.minimum(np.minimum(trim, ring_hero), np.minimum(feet, np.minimum(np.minimum(jack1, jack2), np.minimum(ant_rod, ant_base))))

    lamp = length3(px - LED_POS[0], py - LED_POS[1], pz - FRONT) - 0.028

    return [plastic, dark, tube, cream, chrome, lamp]

CAM_DIST = 10.6
CAM_Y = 0.72       # Subtle elevated studio angle so plump 3D top shoulder & recesses shine!
LOOK_Y = 0.06
HALF_H = 1.46      # Comfortable framing margin around [-1.18, +1.36]

def make_camera(cam_dist=CAM_DIST, cam_y=CAM_Y, look_y=LOOK_Y, half_h=HALF_H):
    eye = np.array([0.0, cam_y, cam_dist], f32)
    target = np.array([0.0, look_y, 0.0], f32)
    fwd = target - eye; fwd /= np.linalg.norm(fwd)
    right = np.cross(fwd, [0, 1, 0]).astype(f32); right /= np.linalg.norm(right)
    up = np.cross(right, fwd).astype(f32)
    focal = np.linalg.norm(target - eye) / half_h
    return eye, fwd, right, up, focal

def project_pt(pt, w, h, cam_params=None):
    eye, fwd, right, up, focal = make_camera() if cam_params is None else cam_params
    p = np.array(pt, f32) - eye
    cz = float(p @ fwd)
    u = float((p @ right) / cz * focal)
    v = float((p @ up) / cz * focal)
    aspect = w / h
    return (round((u / aspect + 1.0) * 0.5 * w, 2), round((1.0 - (v + 1.0) * 0.5) * h, 2))

def raymarch_scene(parts_fn, w_out, h_out, ss, cam_params, start_t, max_t, include_glass=False):
    w, h = w_out * ss, h_out * ss
    eye, fwd, right, up, focal = cam_params
    js, is_ = np.meshgrid(np.arange(h, dtype=f32), np.arange(w, dtype=f32), indexing="ij")
    u = ((is_ + 0.5) / w * 2 - 1) * (w / h)
    v = 1 - (js + 0.5) / h * 2
    dx = fwd[0] * focal + right[0] * u + up[0] * v
    dy = fwd[1] * focal + right[1] * u + up[1] * v
    dz = fwd[2] * focal + right[2] * u + up[2] * v
    n = np.sqrt(dx * dx + dy * dy + dz * dz)
    dx /= n; dy /= n; dz /= n
    ox = np.full_like(dx, eye[0])
    oy = np.full_like(dx, eye[1])
    oz = np.full_like(dx, eye[2])

    def scene_d(px, py, pz):
        ds = parts_fn(px, py, pz)
        out = ds[0]
        for x in ds[1:]:
            out = np.minimum(out, x)
        return out

    def scene_mat(px, py, pz):
        ds = np.stack(parts_fn(px, py, pz))
        return np.argmin(ds, axis=0) + 1

    t = np.full(dx.shape, start_t, f32)
    alive = np.ones(dx.shape, bool)
    hit = np.zeros(dx.shape, bool)
    for _ in range(130):
        idx = np.nonzero(alive)
        if idx[0].size == 0:
            break
        px = ox[idx] + dx[idx] * t[idx]
        py = oy[idx] + dy[idx] * t[idx]
        pz = oz[idx] + dz[idx] * t[idx]
        d = scene_d(px, py, pz)
        t[idx] += d * 0.9
        done = d < 0.0014
        far = t[idx] > max_t
        hit[idx[0][done], idx[1][done]] = True
        stop = done | far
        alive[idx[0][stop], idx[1][stop]] = False

    body = np.zeros((h, w, 2), f32)
    detail = np.zeros((h, w, 4), f32)
    glass = np.zeros((h, w, 4), f32) if include_glass else None

    hi = np.nonzero(hit)
    if hi[0].size > 0:
        px = ox[hi] + dx[hi] * t[hi]
        py = oy[hi] + dy[hi] * t[hi]
        pz = oz[hi] + dz[hi] * t[hi]
        rdx, rdy, rdz = dx[hi], dy[hi], dz[hi]

        e = 0.0015
        nx = ny = nz = 0
        for a, b, c in ((1, -1, -1), (-1, -1, 1), (-1, 1, -1), (1, 1, 1)):
            s = scene_d(px + a * e, py + b * e, pz + c * e)
            nx = nx + a * s; ny = ny + b * s; nz = nz + c * s
        nl = np.sqrt(nx * nx + ny * ny + nz * nz) + 1e-9
        nx /= nl; ny /= nl; nz /= nl
        mat = scene_mat(px, py, pz)

        ao = np.zeros_like(px)
        for i, hh in enumerate((0.02, 0.06, 0.12, 0.20, 0.30)):
            ao += (hh - scene_d(px + nx * hh, py + ny * hh, pz + nz * hh)) * (0.75 ** i)
        ao = np.clip(1.0 - 2.1 * ao, 0.0, 1.0)

        sh = np.ones_like(px)
        st = np.full_like(px, 0.02)
        sx, sy, sz = px + nx * 0.004, py + ny * 0.004, pz + nz * 0.004
        for _ in range(36):
            d = scene_d(sx + KEY[0] * st, sy + KEY[1] * st, sz + KEY[2] * st)
            sh = np.minimum(sh, np.clip(9.0 * d / st, 0.0, 1.0))
            st += np.clip(d, 0.01, 0.15)
        sh = np.clip(sh, 0.0, 1.0)

        vx, vy, vz = -rdx, -rdy, -rdz
        ndv = np.clip(nx * vx + ny * vy + nz * vz, 0.0, 1.0)

        def lam(L):
            return np.clip(nx * L[0] + ny * L[1] + nz * L[2], 0.0, 1.0)

        def spec(L, power):
            hx, hy, hz = L[0] + vx, L[1] + vy, L[2] + vz
            hn = np.sqrt(hx * hx + hy * hy + hz * hz) + 1e-9
            return np.clip((nx * hx + ny * hy + nz * hz) / hn, 0.0, 1.0) ** power

        rx = rdx - 2 * (rdx * nx + rdy * ny + rdz * nz) * nx
        ry = rdy - 2 * (rdx * nx + rdy * ny + rdz * nz) * ny
        rz = rdz - 2 * (rdx * nx + rdy * ny + rdz * nz) * nz
        envr = env(rx, ry, rz)
        fres = 0.04 + 0.96 * (1.0 - ndv) ** 5

        diffuse = 0.32 * ao + 0.85 * lam(KEY) * sh + 0.30 * lam(FILL) * (0.5 + 0.5 * ao) + 0.30 * lam(RIM)
        gloss = (0.95 * spec(KEY, 110) * sh + 0.25 * spec(FILL, 60) + 0.30 * spec(RIM, 50)) + fres * envr * 0.72 * (0.35 + 0.65 * ao)

        lum = np.zeros_like(px)
        drgb = np.zeros((px.size, 3), f32)
        da = np.zeros_like(px)
        grgb = np.zeros((px.size, 3), f32) if include_glass else None
        ga_glass = np.zeros_like(px) if include_glass else None

        m = mat == 1  # Tintable Valen molded plastic
        if np.any(m):
            lum[m] = np.clip(diffuse[m] * 0.96, 0.0, 1.0)
            g = np.clip(gloss[m] * 0.92, 0.0, 1.0)
            drgb[m] = g[:, None]
            da[m] = g

        m = mat == 6  # Lit tinted LED lamp
        if np.any(m):
            lum[m] = 1.0
            drgb[m] = 0.48
            da[m] = 0.48

        m = mat == 2  # Deep obsidian dark plastic
        if np.any(m):
            c = 0.058 * diffuse[m] + 0.55 * gloss[m] * 0.55
            drgb[m] = np.clip(c, 0.0, 1.0)[:, None] * np.array([1.0, 0.97, 1.02], f32)
            da[m] = 1.0

        m = mat == 4  # Warm cream tactile plastic (knobs & white keys)
        if np.any(m):
            c = 0.86 * diffuse[m] + 0.72 * gloss[m]
            drgb[m] = np.clip(c[:, None] * np.array([1.0, 0.955, 0.89], f32), 0.0, 1.0)
            da[m] = 1.0

        m = mat == 5  # Bright polished chrome
        if np.any(m):
            c = 0.08 + 0.85 * envr[m] * (0.5 + 0.5 * ao[m]) + 0.80 * spec(KEY, 120)[m] * sh[m]
            drgb[m] = np.clip(c, 0.0, 1.0)[:, None] * np.array([0.95, 0.97, 1.0], f32)
            da[m] = 1.0

        m = mat == 3  # Curved display glass -> separate overlay layer so live QML sits beneath it!
        if np.any(m) and include_glass:
            lx = px[m] - SX
            ly = py[m] - SY
            edge = np.clip(np.maximum(np.abs(lx) / SCREEN_HALF[0], np.abs(ly) / SCREEN_HALF[1]), 0.0, 1.0)
            dark_rim = np.clip((edge - 0.62) / 0.38, 0.0, 1.0) ** 1.8 * 0.52 + (1.0 - ao[m]) * 0.32
            refl = np.clip(fres[m] * envr[m] * 0.28 + 0.52 * spec(KEY, 160)[m] * sh[m] + 0.025, 0.0, 0.42)
            a_g = np.clip(dark_rim + refl, 0.0, 0.72)
            grgb[m] = refl[:, None]
            ga_glass[m] = a_g

        body[hi[0], hi[1], 0] = lum
        body[hi[0], hi[1], 1] = np.where((mat == 1) | (mat == 6), 1.0, 0.0)
        detail[hi[0], hi[1], :3] = drgb
        detail[hi[0], hi[1], 3] = da
        if include_glass:
            glass[hi[0], hi[1], :3] = grgb
            glass[hi[0], hi[1], 3] = ga_glass

    def down(img):
        return img.reshape(h_out, ss, w_out, ss, img.shape[2]).mean(axis=(1, 3))

    return down(body), down(detail), (down(glass) if include_glass else None)

def save_rgba(arr, path):
    im = Image.fromarray((np.clip(arr, 0.0, 1.0) * 255).astype(np.uint8), "RGBA")
    im.save(path, quality=92, alpha_quality=96, method=6)

def unpack_body(body):
    b = np.zeros((body.shape[0], body.shape[1], 4), f32)
    a = body[..., 1]
    lumv = np.where(a > 1e-4, body[..., 0] / np.maximum(a, 1e-4), 0.0)
    b[..., 0] = b[..., 1] = b[..., 2] = np.clip(lumv, 0.0, 1.0)
    b[..., 3] = a
    return b

def unpack_detail(detail):
    d = np.zeros((detail.shape[0], detail.shape[1], 4), f32)
    da = detail[..., 3]
    d[..., :3] = np.where(da[..., None] > 1e-4, detail[..., :3] / np.maximum(da[..., None], 1e-4), 0.0)
    d[..., 3] = da
    return d

def part_knob_small(px, py, pz):
    a = np.arctan2(py, px)
    knurl = cyl_z(px, py, pz - 0.14, 0.72 + 0.032 * np.sin(a * 22), 0.24) - 0.06
    cap = cyl_z(px, py, pz - 0.34, 0.60, 0.08) - 0.05
    cream = smin(knurl, cap, 0.08)
    skirt = cyl_z(px, py, pz + 0.06, 0.84, 0.14) - 0.04
    far = np.full_like(px, 1e6)
    return [far, skirt, far, cream, far, far]

def part_knob_hero(px, py, pz):
    a = np.arctan2(py, px)
    knurl = cyl_z(px, py, pz - 0.12, 0.76 + 0.028 * np.sin(a * 28), 0.26) - 0.06
    rim = cyl_z(px, py, pz - 0.32, 0.68, 0.08) - 0.05
    cream = smin(knurl, rim, 0.07)
    cap_cut = cyl_z(px, py, pz - 0.42, 0.44, 0.08) - 0.03
    cream = np.maximum(cream, -cap_cut)
    chrome_cyl = cyl_z(px, py, pz - 0.33, 0.41, 0.08) - 0.04
    chrome_dome = length3(px, py, (pz - 0.18) * 1.15) - 0.44
    chrome = np.maximum(chrome_cyl, chrome_dome)
    skirt = cyl_z(px, py, pz + 0.08, 0.86, 0.12) - 0.04
    far = np.full_like(px, 1e6)
    return [far, skirt, far, cream, chrome, far]

def part_dpad(px, py, pz):
    h_arm = round_box(px, py, pz - 0.14, 0.82, 0.27, 0.16, 0.09)
    v_arm = round_box(px, py, pz - 0.14, 0.27, 0.82, 0.16, 0.09)
    cross = smin(h_arm, v_arm, 0.06)
    dimple = length3(px, py, pz - 0.46) - 0.23
    dark = np.maximum(cross, -dimple)
    far = np.full_like(px, 1e6)
    return [far, dark, far, far, far, far]

def part_white_key(pressed):
    def fn(px, py, pz):
        z_shift = 0.04 if pressed else 0.20
        taper = np.clip((pz - (z_shift - 0.16)) / 0.36, 0.0, 1.0) * 0.025
        cream = round_box(px, py, pz - z_shift, 0.43 - taper, 0.90 - taper * 0.7, 0.19, 0.115)
        far = np.full_like(px, 1e6)
        return [far, far, far, cream, far, far]
    return fn

def part_black_key(pressed):
    def fn(px, py, pz):
        z_shift = 0.06 if pressed else 0.24
        taper = np.clip((pz - (z_shift - 0.18)) / 0.36, 0.0, 1.0) * 0.04
        dark = round_box(px, py, pz - z_shift, 0.34 - taper, 0.84 - taper * 0.8, 0.20, 0.095)
        far = np.full_like(px, 1e6)
        return [far, dark, far, far, far, far]
    return fn

def part_pill_btn(is_tinted):
    def fn(px, py, pz):
        pill = round_box(px, py, pz - 0.14, 0.78, 0.38, 0.16, 0.14)
        far = np.full_like(px, 1e6)
        if is_tinted:
            return [pill, far, far, far, far, far]
        return [far, far, far, pill, far, far]
    return fn

def render_job(job):
    name = job["name"]
    if name == "chassis":
        cam = make_camera()
        b, d, g = raymarch_scene(chassis_parts, W, H, SS, cam, start_t=7.5, max_t=15.0, include_glass=True)
        save_rgba(unpack_body(b), os.path.join(OUT, "synth_body.webp"))
        save_rgba(unpack_detail(d), os.path.join(OUT, "synth_detail.webp"))
        save_rgba(unpack_detail(g), os.path.join(OUT, "synth_glass.webp"))
        return name

    w, h = job["w"], job["h"]
    cam = make_camera(cam_dist=6.4, cam_y=job.get("cam_y", 0.55), look_y=0.0, half_h=job.get("half_h", 1.06))
    fn_map = {
        "knob_small": part_knob_small,
        "knob_hero": part_knob_hero,
        "dpad_dark": part_dpad,
        "key_white_up": part_white_key(False),
        "key_white_down": part_white_key(True),
        "key_black_up": part_black_key(False),
        "key_black_down": part_black_key(True),
        "btn_cream": part_pill_btn(False),
        "btn_primary": part_pill_btn(True),
    }
    b, d, _ = raymarch_scene(fn_map[name], w, h, 2, cam, start_t=4.2, max_t=9.5, include_glass=False)
    if name == "btn_primary":
        save_rgba(unpack_body(b), os.path.join(OUT, "btn_body.webp"))
        save_rgba(unpack_detail(d), os.path.join(OUT, "btn_body_gloss.webp"))
    else:
        save_rgba(unpack_detail(d), os.path.join(OUT, f"{name}.webp"))
    return name

def export_layout():
    cam = make_camera()
    zq = FRONT - 0.03
    scr_tl = project_pt((SX - SCREEN_HALF[0], SY + SCREEN_HALF[1], zq), W, H, cam)
    scr_br = project_pt((SX + SCREEN_HALF[0], SY - SCREEN_HALF[1], zq), W, H, cam)

    kb_tl = project_pt((KX - KB_HALF[0], KY + KB_HALF[1], FRONT), W, H, cam)
    kb_br = project_pt((KX + KB_HALF[0], KY - KB_HALF[1], FRONT), W, H, cam)

    tape_tl = project_pt((KX - 1.10, -1.01, FRONT), W, H, cam)
    tape_br = project_pt((KX + 1.10, -1.08, FRONT), W, H, cam)

    meter_tl = project_pt((METER_X - 0.034, SPEAKER_Y + 0.195, FRONT), W, H, cam)
    meter_br = project_pt((METER_X + 0.034, SPEAKER_Y - 0.195, FRONT), W, H, cam)

    layout = {
        "w": W,
        "h": H,
        "screen": {
            "x": round(scr_tl[0], 1),
            "y": round(scr_tl[1], 1),
            "w": round(scr_br[0] - scr_tl[0], 1),
            "h": round(scr_br[1] - scr_tl[1], 1),
        },
        "keybed": {
            "x": round(kb_tl[0], 1),
            "y": round(kb_tl[1], 1),
            "w": round(kb_br[0] - kb_tl[0], 1),
            "h": round(kb_br[1] - kb_tl[1], 1),
        },
        "knobBank": {"cx": project_pt((KNOB_BANK[0], KNOB_BANK[1], FRONT), W, H, cam)[0],
                     "cy": project_pt((KNOB_BANK[0], KNOB_BANK[1], FRONT), W, H, cam)[1]},
        "knobView": {"cx": project_pt((KNOB_VIEW[0], KNOB_VIEW[1], FRONT), W, H, cam)[0],
                     "cy": project_pt((KNOB_VIEW[0], KNOB_VIEW[1], FRONT), W, H, cam)[1]},
        "dpad":     {"cx": project_pt((DPAD_POS[0], DPAD_POS[1], FRONT), W, H, cam)[0],
                     "cy": project_pt((DPAD_POS[0], DPAD_POS[1], FRONT), W, H, cam)[1]},
        "knobHero": {"cx": project_pt((KNOB_HERO[0], KNOB_HERO[1], FRONT), W, H, cam)[0],
                     "cy": project_pt((KNOB_HERO[0], KNOB_HERO[1], FRONT), W, H, cam)[1]},
        "btnPin":   {"cx": project_pt((BTN_PIN[0], BTN_PIN[1], FRONT), W, H, cam)[0],
                     "cy": project_pt((BTN_PIN[0], BTN_PIN[1], FRONT), W, H, cam)[1]},
        "btnRun":   {"cx": project_pt((BTN_RUN[0], BTN_RUN[1], FRONT), W, H, cam)[0],
                     "cy": project_pt((BTN_RUN[0], BTN_RUN[1], FRONT), W, H, cam)[1]},
        "nameplate": {"cx": project_pt((SX, 0.96, FRONT), W, H, cam)[0],
                      "cy": project_pt((SX, 0.96, FRONT), W, H, cam)[1]},
        "led":      {"cx": project_pt((LED_POS[0], LED_POS[1], FRONT), W, H, cam)[0],
                     "cy": project_pt((LED_POS[0], LED_POS[1], FRONT), W, H, cam)[1]},
        "meter": {
            "x": round(meter_tl[0], 1),
            "y": round(meter_tl[1], 1),
            "w": round(meter_br[0] - meter_tl[0], 1),
            "h": round(meter_br[1] - meter_tl[1], 1),
        },
        "tape": {
            "x": round(tape_tl[0], 1),
            "y": round(tape_tl[1], 1),
            "w": round(tape_br[0] - tape_tl[0], 1),
            "h": round(tape_br[1] - tape_tl[1], 1),
        },
    }
    with open(os.path.join(OUT, "layout.json"), "w") as f:
        json.dump(layout, f, indent=2)
    return layout

if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    jobs = [
        {"name": "chassis"},
        {"name": "knob_small", "w": 112, "h": 112, "cam_y": 0.45, "half_h": 1.02},
        {"name": "knob_hero",  "w": 152, "h": 152, "cam_y": 0.45, "half_h": 1.02},
        {"name": "dpad_dark",  "w": 136, "h": 136, "cam_y": 0.42, "half_h": 1.02},
        {"name": "key_white_up",   "w": 84, "h": 176, "cam_y": 0.52, "half_h": 1.06},
        {"name": "key_white_down", "w": 84, "h": 176, "cam_y": 0.52, "half_h": 1.06},
        {"name": "key_black_up",   "w": 60, "h": 124, "cam_y": 0.55, "half_h": 1.04},
        {"name": "key_black_down", "w": 60, "h": 124, "cam_y": 0.55, "half_h": 1.04},
        {"name": "btn_cream",      "w": 108, "h": 62, "cam_y": 0.45, "half_h": 0.58},
        {"name": "btn_primary",    "w": 108, "h": 62, "cam_y": 0.45, "half_h": 0.58},
    ]
    with Pool(min(10, os.cpu_count() or 4)) as pool:
        done = pool.map(render_job, jobs)
    layout = export_layout()
    print("Rendered:", ", ".join(done))
    print("Layout:", json.dumps(layout, indent=2))
