#!/usr/bin/env python3
"""iRiS's palette solver: a port of inir-accel's washi.rs, version 36, standard library only.

The same request gives the same JSON as upstream's program, names and order included, so read it beside
washi.rs when upstream moves. tests/washi_pairs.json holds answers that program gave.
"""
from __future__ import annotations

from bisect import bisect_right
from functools import lru_cache
import json
import math
import os
import struct
from typing import NamedTuple

from . import core

VERSION = 36


# ------------------------------------------------------------------ colour

# A colour is gamma sRGB (r, g, b) in 0..1; LCH is OKLCH (lightness, chroma, hue in degrees).
class LCH(NamedTuple):
    l: float = 0.0
    c: float = 0.0
    h: float = 0.0


def clamp_f(v, lo, hi):
    return max(lo, min(hi, v))


def cbrt(x):
    """Go's cbrt, not libm's: a grey's hue is this rounding noise."""
    if x == 0.0 or not math.isfinite(x):
        return x
    bits = lambda f: struct.unpack("<Q", struct.pack("<d", f))[0]
    real = lambda n: struct.unpack("<d", struct.pack("<Q", n))[0]
    sign, x = x < 0.0, abs(x)
    t = real(bits(x) // 3 + (715094163 << 32))
    if x < 2.22507385850720138309e-308:
        t = float(1 << 54) * x
        t = real(bits(t) // 3 + (696219795 << 32))
    r = t * t / x
    s = 5.42857142857142815906e-01 + r * t
    t *= 3.57142857142857150787e-01 + 1.60714285714285720630e+00 / (
        s + 1.41428571428571436819e+00 + -7.05306122448979611050e-01 / s)
    t = real((bits(t) & (0xFFFFFFFFC << 28)) + (1 << 30))
    s = t * t
    r = x / s
    w = t + t
    r = (r - t) / (w + r)
    t = t + t * r
    return -t if sign else t


# Go's sin, cos and atan2, not libm's: a paper's chroma can sit exactly on a threshold, one rounding away.
_SIN = (1.58962301576546568060e-10, -2.50507477628578072866e-8, 2.75573136213857245213e-6,
        -1.98412698295895385996e-4, 8.33333333332211858878e-3, -1.66666666666666307295e-1)
_COS = (-1.13585365213876817300e-11, 2.08757008419747316778e-9, -2.75573141792967388112e-7,
        2.48015872888517045348e-5, -1.38888888888730564116e-3, 4.16666666666665929218e-2)


def _octant(x):
    j = int(x * 1.2732395447351628)  # 4/pi
    y = float(j)
    if j & 1:
        j += 1
        y += 1.0
    z = ((x - y * 7.85398125648498535156e-1) - y * 3.77489470793079817668e-8) - y * 2.69515142907905952645e-15
    return j & 7, z


def _poly(k, zz):
    return (((((k[0] * zz) + k[1]) * zz + k[2]) * zz + k[3]) * zz + k[4]) * zz + k[5]


@lru_cache(maxsize=None)
def cos(x):
    x = abs(x)
    j, z = _octant(x)
    sign = False
    if j > 3:
        j -= 4
        sign = not sign
    if j > 1:
        sign = not sign
    zz = z * z
    y = z + z * zz * _poly(_SIN, zz) if j in (1, 2) else 1.0 - 0.5 * zz + zz * zz * _poly(_COS, zz)
    return -y if sign else y


@lru_cache(maxsize=None)
def sin(x):
    if x == 0.0:
        return x
    sign = x < 0.0
    j, z = _octant(abs(x))
    if j > 3:
        sign = not sign
        j -= 4
    zz = z * z
    y = 1.0 - 0.5 * zz + zz * zz * _poly(_COS, zz) if j in (1, 2) else z + z * zz * _poly(_SIN, zz)
    return -y if sign else y


def _xatan(x):
    z = x * x
    z = z * ((((-8.750608600031904122785e-01 * z + -1.615753718733365076637e+01) * z
               + -7.500855792314704667340e+01) * z + -1.228866684490136173410e+02) * z
             + -6.485021904942025371773e+01) / (
        ((((z + 2.485846490142306297962e+01) * z + 1.650270098316988542046e+02) * z
          + 4.328810604912902668951e+02) * z + 4.853903996359136964868e+02) * z + 1.945506571482613964425e+02)
    return x * z + x


def _satan(x):
    more = 6.123233995736765886130e-17
    if x <= 0.66:
        return _xatan(x)
    if x > 2.41421356237309504880:
        return math.pi / 2.0 - _xatan(1.0 / x) + more
    return math.pi / 4.0 + _xatan((x - 1.0) / (x + 1.0)) + 0.5 * more


def atan2(y, x):
    if y == 0.0:
        return math.copysign(0.0 if x >= 0.0 and math.copysign(1.0, x) > 0.0 else math.pi, y)
    if x == 0.0:
        return math.copysign(math.pi / 2.0, y)
    q = y / x
    q = _satan(q) if q > 0.0 else -_satan(-q) if q < 0.0 else q
    if x < 0.0:
        return q + math.pi if q <= 0.0 else q - math.pi
    return q


# Go's exp has a fused path where the CPU has one; Python has math.fma from 3.13, older ones take the plain path.
_fma = getattr(math, "fma", lambda a, b, c: a * b + c)


def _log(x):
    """Go's log_amd64.s, for a positive x."""
    f1, k = math.frexp(x)
    if f1 <= 7.07106781186547524401e-01:
        f1, k = f1 * 2.0, k - 1
    f = f1 - 1.0
    s = f / (2.0 + f)
    s2 = s * s
    s4 = s2 * s2
    r = (s2 * (((1.479819860511658591e-01 * s4 + 1.818357216161805012e-01) * s4 + 2.857142874366239149e-01) * s4
               + 6.666666666666735130e-01)
         + s4 * ((1.531383769920937332e-01 * s4 + 2.222219843214978396e-01) * s4 + 3.999999999940941908e-01))
    hfsq = 0.5 * f * f
    return k * 6.93147180369123816490e-01 - ((hfsq - (s * (hfsq + r) + 1.90821492927058770002e-10 * k)) - f)


def _exp(x):
    """Go's exp_amd64.s, for the small x a power of a colour gives."""
    k = round(1.4426950408889634073599246810018920 * x)
    x = _fma(-k, 0.69314718055966295651160180568695068359375, x)
    x = _fma(-k, 0.28235290563031577122588448175013436025525412068e-12, x)
    x *= 0.0625
    p = 2.4801587301587301587e-5
    for c in (1.9841269841269841270e-4, 1.3888888888888888889e-3, 8.3333333333333333333e-3,
              4.1666666666666666667e-2, 1.6666666666666666667e-1, 0.5, 1.0):
        p = _fma(p, x, c)
    x *= p
    for _ in range(3):
        x *= x + 2.0
    x = _fma(x, x + 2.0, 1.0)
    return math.ldexp(x, k)


@lru_cache(maxsize=None)
def to_linear(v):
    """sRGB to linear light: v / 12.92, or Go's pow((v + 0.055) / 1.055, 2.4)."""
    if v <= 0.04045:
        return v / 12.92
    x = (v + 0.055) / 1.055
    x1, xe = math.frexp(x)
    square, se = x1 * x1, 2 * xe
    if square < 0.5:
        square, se = square * 2.0, se - 1
    return math.ldexp(_exp((2.4 - 2.0) * _log(x)) * square, se)


# Where linear light crosses into each next 8-bit level, and the gamut's edges with washi's 1e-4 slack:
# with these a candidate colour costs no power function.
LEVELS = [to_linear((k + 0.5) / 255) for k in range(255)]
GAMUT_LO = -1e-4 / 12.92
GAMUT_HI = to_linear(1.0 + 1e-4)


def linear_of(l, c, cos_h, sin_h):
    a, b = c * cos_h, c * sin_h
    x = l + 0.3963377774 * a + 0.2158037573 * b
    y = l - 0.1055613458 * a - 0.0638541728 * b
    z = l - 0.0894841775 * a - 1.2914855480 * b
    x, y, z = x * x * x, y * y * y, z * z * z
    return (4.0767416621 * x - 3.3077115913 * y + 0.2309699292 * z,
            -1.2684380046 * x + 2.6097574011 * y - 0.3413193965 * z,
            -0.0041960863 * x - 0.7034186147 * y + 1.7076147010 * z)


def in_gamut(v):
    return (GAMUT_LO <= v[0] <= GAMUT_HI and GAMUT_LO <= v[1] <= GAMUT_HI
            and GAMUT_LO <= v[2] <= GAMUT_HI)


def quantize(v):
    return (bisect_right(LEVELS, v[0]) / 255, bisect_right(LEVELS, v[1]) / 255,
            bisect_right(LEVELS, v[2]) / 255)


def turn(h):
    r = h * math.pi / 180.0
    return cos(r), sin(r)


# (l, h) -> the most chroma sRGB holds there.
_most = {}


def max_chroma(l, h, enough=math.inf):
    """washi's bisection. It stops early once the answer is known to be `enough` or more."""
    found = _most.get((l, h))
    if found is not None:
        return found
    cos_h, sin_h = turn(h)
    lo, hi = 0.0, 0.4
    for _ in range(24):
        mid = (lo + hi) / 2.0
        if in_gamut(linear_of(l, mid, cos_h, sin_h)):
            lo = mid
            if lo >= enough:
                return lo
        else:
            hi = mid
    _most[(l, h)] = lo
    return lo


def rgb(c):
    """LCH into sRGB by giving up chroma, never lightness or hue."""
    l = clamp_f(c.l, 0.0, 1.0)
    cos_h, sin_h = turn(c.h)
    v = linear_of(l, c.c, cos_h, sin_h)
    if not in_gamut(v):
        v = linear_of(l, max_chroma(l, c.h), cos_h, sin_h)
    return quantize(v)


def at_most(l, c, h):
    """LCH{l, min(c, max_chroma), h}.rgb(), the colour solve() tries."""
    return rgb(LCH(l, min(c, max_chroma(l, h, c)), h))


def clamp_rgb(c):
    """Also quantizes to 8 bits: a contrast is solved on the colour that will be written."""
    return tuple(math.floor(clamp_f(v, 0.0, 1.0) * 255.0 + 0.5) / 255 for v in c)


def hexof(c):
    return "#%02x%02x%02x" % tuple(int(clamp_f(v, 0.0, 1.0) * 255.0 + 0.5) for v in c)


def parse_hex(s):
    t = s.strip()
    t = t[1:] if t.startswith("#") else t
    if len(t) == 8:
        t = t[2:]  # #AARRGGBB as Qt prints it
    if len(t) != 6 or any(ch not in "0123456789abcdefABCDEF" for ch in t):
        return None
    v = int(t, 16)
    return ((v >> 16) & 0xff) / 255, ((v >> 8) & 0xff) / 255, (v & 0xff) / 255


@lru_cache(maxsize=None)
def lch_of(c):
    r, g, b = to_linear(c[0]), to_linear(c[1]), to_linear(c[2])
    l = cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b)
    m = cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b)
    s = cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b)
    ll = 0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s
    a = 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s
    bb = 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s
    h = atan2(bb, a) * 180.0 / math.pi
    if h < 0.0:
        h += 360.0
    return LCH(ll, hypot(a, bb), h)


def hypot(p, q):
    """Go's: max * sqrt(1 + (min/max)^2)."""
    p, q = abs(p), abs(q)
    hi, lo = (p, q) if p >= q else (q, p)
    if hi == 0.0:
        return 0.0
    r = lo / hi
    return hi * math.sqrt(r * r + 1.0)


@lru_cache(maxsize=None)
def luminance(c):
    return 0.2126 * to_linear(c[0]) + 0.7152 * to_linear(c[1]) + 0.0722 * to_linear(c[2])


def contrast(a, b):
    x, y = luminance(a), luminance(b)
    if x < y:
        x, y = y, x
    return (x + 0.05) / (y + 0.05)


def hsl(h, s, l):
    h = math.fmod(math.fmod(h, 360.0) + 360.0, 360.0) / 360.0
    q = l + s - l * s
    if l < 0.5:
        q = l * (1.0 + s)
    p = 2.0 * l - q

    def f(t):
        t = math.fmod(t + 1.0, 1.0)
        if t < 1.0 / 6.0:
            return p + (q - p) * 6.0 * t
        if t < 0.5:
            return q
        if t < 2.0 / 3.0:
            return p + (q - p) * (2.0 / 3.0 - t) * 6.0
        return p

    return f(h + 1.0 / 3.0), f(h), f(h - 1.0 / 3.0)


def hue_toward(h, target, limit):
    """Turns h toward target by half the distance, at most limit degrees (Material's harmonize)."""
    d = math.fmod(target - h + 540.0, 360.0) - 180.0
    step = min(abs(d) * 0.5, limit)
    if d < 0.0:
        step = -step
    return math.fmod(h + step + 360.0, 360.0)


def hue_distance(a, b):
    d = abs(math.fmod(a - b + 360.0, 360.0))
    return min(d, 360.0 - d)


def seed_lch(text):
    c = parse_hex(text)
    return None if c is None else lch_of(c)


def hex_lch(text):
    return seed_lch(text) or LCH()


def colour_families(colours):
    """The wallpaper's colour families: up to three, weighed by chroma and not by area."""
    every = [c for c in map(seed_lch, colours) if c is not None]
    weight = [0.0] * 24
    members = [[] for _ in range(24)]
    for c in every:
        if c.c < 0.04 or c.l < 0.18 or c.l > 0.96:
            continue
        k = int((c.h % 360.0) / 15.0) % 24
        weight[k] += math.pow(c.c, 1.5)
        members[k].append(c)
    if not every or sum(map(len, members)) < 0.04 * len(every):
        return []
    band = [weight[(k + 23) % 24] * 0.5 + weight[k] + weight[(k + 1) % 24] * 0.5 for k in range(24)]
    picked = []
    for k in sorted(range(24), key=lambda i: -band[i]):
        if band[k] <= 0.0 or len(picked) == 3:
            break
        apart = all(min(abs(k - f), 24 - abs(k - f)) >= 3 for f in picked)
        if apart and (not picked or band[k] >= 0.2 * band[picked[0]]):
            picked.append(k)
    out = []
    for k in picked:
        m = members[(k + 23) % 24] + members[k] + members[(k + 1) % 24]
        x = y = total = 0.0
        for c in m:
            x += c.c * math.cos(math.radians(c.h))
            y += c.c * math.sin(math.radians(c.h))
            total += c.l
        cs = sorted(c.c for c in m)
        out.append(LCH(total / len(m), cs[min(len(cs) * 3 // 4, len(cs) - 1)],
                       math.degrees(math.atan2(y, x)) % 360.0))
    return out


def away(c, from_hue):
    """A hue turned to sit 40 degrees from another, on the side it leans to."""
    lean = math.fmod(c.h - from_hue + 540.0, 360.0) - 180.0
    return c._replace(h=math.fmod(from_hue + (-40.0 if lean < 0.0 else 40.0) + 360.0, 360.0))


# ------------------------------------------------------------------ the request

SEEDS = ("wallpaper", "primary", "secondary", "tertiary", "background")
STRINGS = ("language", "variant", "material", "inkStyle", "darkStyle", "accent", "highlight")
NUMBERS = ("accentHue", "highlightHue", "vibrance")

# A fresh install's request, as upstream's --default writes it.
DEFAULT_RAW = ('{"language":"iris","material":"wallpaper","accent":"blue","accentHue":212,"highlight":"orange",'
               '"highlightHue":32,"vibrance":0.85,"tune":{"light":{"tone":-8,"colour":null,"widgets":null,'
               '"warmth":38}},"seeds":{"wallpaper":"","primary":"","secondary":"","tertiary":"","background":""}}')


class BadRequest(ValueError):
    pass


def _typed(value, kind, name):
    """The field's value, None for null (left as it was), or the refusal Go would give."""
    if value is None:
        return None
    if kind is float:
        if isinstance(value, (int, float)) and not isinstance(value, bool) and math.isfinite(value):
            return float(value)
    elif isinstance(value, kind):
        return value
    raise BadRequest(f"json: cannot unmarshal {name}")


def decode_request(raw):
    """A request laid over the defaults, as Go's json.Unmarshal did."""
    req = dict.fromkeys(STRINGS, "")
    req.update(language="iris", material="wallpaper", accent="blue", accentHue=212.0, highlight="orange",
               highlightHue=32.0, vibrance=0.85, pureBlackApps=False, glass=False,
               tune={"light": {"tone": -8.0, "warmth": 38.0}}, seeds=dict.fromkeys(SEEDS, ""))
    req["seeds"]["colours"] = None

    def refuse(_):
        raise BadRequest("invalid number")

    try:
        data = json.loads(raw, parse_constant=refuse)
    except RecursionError:
        raise BadRequest("exceeded max depth") from None
    if data is None:
        return req
    data = _typed(data, dict, "request")

    def take(source, target, names, kind):
        for name in names:
            value = _typed(source.get(name), kind, name)
            if value is not None:
                target[name] = value

    take(data, req, STRINGS, str)
    take(data, req, NUMBERS, float)
    take(data, req, ("pureBlackApps", "glass"), bool)
    if "tune" in data:
        tune = _typed(data["tune"], dict, "tune")
        if tune is None:
            req["tune"] = {}
        else:
            for name, fields in tune.items():
                entry = {"tone": 0.0}
                take(_typed(fields, dict, "tune") or {}, entry, ("tone", "colour", "widgets", "warmth"), float)
                req["tune"][name] = entry
    seeds = _typed(data.get("seeds"), dict, "seeds")
    if seeds is not None:
        take(seeds, req["seeds"], SEEDS, str)
        colours = _typed(seeds.get("colours"), list, "seeds.colours")
        if colours is not None:
            req["seeds"]["colours"] = [c for c in colours if isinstance(c, str)]
    return req


def tune_of(req, name):
    return req["tune"].get(name) or {"tone": 0.0}


def warm_neutrals_wanted():
    """INIR_ACCEL_WARM_NEUTRALS over $XDG_CONFIG_HOME/inir-accel/options.json; absent, off."""
    value = os.environ.get("INIR_ACCEL_WARM_NEUTRALS")
    if value is not None:
        return value.strip() in ("1", "true", "on", "yes")
    try:
        with open(os.path.join(core.config_dir(), "inir-accel", "options.json"), encoding="utf-8") as handle:
            return json.load(handle).get("warmNeutrals") is True
    except (OSError, ValueError, AttributeError):
        return False


# ------------------------------------------------------------------ the languages

# The contrasts every role is held to, in every language.
READ_INK = 7.0
READ_SECONDARY = 4.5
READ_TERTIARY = 3.0
READ_MARK = 3.0
READ_TEXT = 4.5
READ_OVER_GLASS = 3.0
READ_WASH = 3.5
READ_SHAPE = 3.0
READ_PIGMENT = 1.5
READ_ON = 4.5

SUMI_HUE = 80.0
IRIS_HUE = 286.0
AIRISU_HUE = 85.0
MATERIAL_HUE = 250.0
WHITE = (1.0, 1.0, 1.0)


class Spec(NamedTuple):
    """One scheme: its papers and the band every colour on them is solved in."""
    name: str = ""
    dark: bool = False
    paper_l: float = 0.0
    paper_c: float = 0.0
    steps: tuple = (0.0, 0.0)
    ink_l: float = 0.0
    accent_l: float = 0.0
    accent_c: tuple = (0.0, 0.0)
    mark_l: float = 0.0
    mark_c: float = 0.0
    widgets: float = 0.0
    materials: dict = {}


class Language(NamedTuple):
    id: str  # "washi", "iris", "airisu" or "material:<variant>"
    family: str
    schemes: list
    identity: list
    identity_pull: float
    identity_hex: list
    neutral_hue: float
    on_colour: tuple
    dark_on: tuple
    tonal_on: bool
    fill_from: tuple
    fill_c: tuple
    accent_seeds: dict
    highlight_seeds: dict
    whole: bool = False
    pigments: bool = False
    fixed_ink: bool = False
    wheel: tuple = ()
    danger_seed: str = ""
    variant: dict = {}


NAMES = ("black", "graphite", "midnight", "wallpaper", "theme")
ACCENT_SEEDS = {"blue": "#0a60d1", "mint": "#0f8f66", "rose": "#c2274f", "lilac": "#6b47c9"}
HIGHLIGHT_SEEDS = {"orange": "#ff9f0a", "yellow": "#ffd60a", "red": "#ff453a", "pink": "#ff375f",
                   "green": "#30d158"}
# name, hue, lightness and chroma offsets
IDENTITY_SEEDS = [
    ("blue", 255.0, 0.0, 0.0), ("sky", 232.0, 0.05, -0.02), ("teal", 200.0, 0.0, -0.02),
    ("green", 148.0, 0.0, 0.0), ("yellow", 84.0, 0.04, 0.01), ("orange", 58.0, 0.0, 0.0),
    ("red", 27.0, 0.0, 0.02), ("pink", 2.0, 0.0, 0.0), ("indigo", 278.0, -0.03, 0.0),
    ("purple", 308.0, 0.0, 0.0), ("lavender", 295.0, 0.06, -0.05), ("gray", -1.0, 0.0, 0.0),
]
IDENTITY_NAMES = [row[0] for row in IDENTITY_SEEDS]
IRIS_IDENTITY_HEX = list(zip(IDENTITY_NAMES, (
    "#0a84ff #64d2ff #30b0c7 #34c759 #e0a800 #ff9f0a #ff453a #ff375f #5e5ce6 #bf5af2 #b4a0ff #8e8e93").split()))
AIRISU_IDENTITY_HEX = list(zip(IDENTITY_NAMES, (
    "#4c6cb3 #a0d8ef #00a3af #68be8d #f8b500 #ee7800 #e5341b #eebbcb #165e83 #7058a3 #bbbcde #949495").split()))
AIRISU_ACCENT_SEEDS = {"design": "#e5341b", "blue": "#4c6cb3", "mint": "#00a3af", "rose": "#d0576b",
                       "lilac": "#a59aca", "green": "#b9d08b"}
AIRISU_HIGHLIGHT_SEEDS = {"design": "#f8b500", "orange": "#ee7800", "yellow": "#f8b500", "red": "#e5341b",
                          "pink": "#eebbcb", "green": "#b9d08b"}
# Every hue as a traditional pigment.
AIRISU_WHEEL = ("#d0576b #e5341b #ee7800 #f8b500 #d7cf3a #b9d08b #68be8d #00a3af #2a83a2 #4c6cb3 "
                "#7058a3 #e95295").split()


def schemes_of(rows):
    """(paper_l, paper_c, steps, ink_l, accent_l, accent_c, mark_l, mark_c, widgets, materials) for each scheme."""
    return [Spec(name, name == "dark", *row[:-1], dict(zip(NAMES, row[-1])))
            for name, row in zip(("dark", "ink", "light"), rows)]


def washi_language():
    """washi is the shell's own language: paper and sumi, pigments instead of light."""
    return Language(
        "washi", "washi",
        schemes_of([
            (0.18, 0.03, (0.055, 0.11), 0.94, 0.72, (0.13, 0.18), 0.74, 0.15, 1.0,
             (LCH(0.0, 0.0, 0.0), LCH(0.215, 0.011, 72.0), LCH(0.19, 0.028, 258.0))),
            (0.9, 0.035, (-0.035, -0.07), 0.25, 0.56, (0.11, 0.16), 0.62, 0.16, 1.0,
             (LCH(0.905, 0.018, 88.0), LCH(0.865, 0.03, 72.0), LCH(0.89, 0.014, 232.0))),
            (0.965, 0.025, (-0.03, -0.06), 0.21, 0.6, (0.12, 0.17), 0.65, 0.17, 1.1,
             (LCH(0.975, 0.011, 88.0), LCH(0.935, 0.007, 85.0), LCH(0.95, 0.014, 240.0))),
        ]),
        IDENTITY_SEEDS, 12.0, [], SUMI_HUE, rgb(LCH(0.975, 0.011, 88.0)), (0.2, 0.03), False,
        (0.66, 0.52), (0.12, 0.18), ACCENT_SEEDS, HIGHLIGHT_SEEDS)


def iris_language():
    return Language(
        "iris", "iris",
        schemes_of([
            (0.19, 0.045, (0.035, 0.1), 0.97, 0.82, (0.06, 0.1), 0.76, 0.16, 1.0,
             (LCH(0.0, 0.0, 0.0), LCH(0.192, 0.004, IRIS_HUE), LCH(0.161, 0.022, 271.0))),
            (0.85, 0.04, (-0.044, -0.081), 0.26, 0.48, (0.06, 0.1), 0.58, 0.14, 1.0,
             (LCH(0.88, 0.018, 89.0), LCH(0.827, 0.02, 91.0), LCH(0.843, 0.009, 248.0))),
            (0.95, 0.03, (-0.037, -0.077), 0.23, 0.51, (0.09, 0.13), 0.62, 0.17, 1.0,
             (LCH(1.0, 0.0, IRIS_HUE), LCH(0.935, 0.007, IRIS_HUE), LCH(0.938, 0.018, 258.0))),
        ]),
        IDENTITY_SEEDS, 0.0, IRIS_IDENTITY_HEX, IRIS_HUE, WHITE, (0.23, 0.004), False,
        (0.7, 0.56), (0.1, 0.16), ACCENT_SEEDS, HIGHLIGHT_SEEDS)


def airisu_language():
    paper = hex_lch("#e9e6df")
    return Language(
        "airisu", "airisu",
        schemes_of([
            (0.165, 0.022, (0.058, 0.139), paper.l, 0.62, (0.14, 0.22), 0.74, 0.15, 1.0,
             (hex_lch("#0b0b0c"), hex_lch("#18181b"), LCH(0.165, 0.024, 262.0))),
            (0.91, 0.02, (-0.04, -0.09), hex_lch("#141414").l, 0.56, (0.13, 0.2), 0.6, 0.14, 1.0,
             (paper, LCH(0.87, 0.012, AIRISU_HUE), LCH(0.9, 0.016, 250.0))),
            (0.962, 0.012, (-0.035, -0.08), 0.17, 0.58, (0.13, 0.2), 0.64, 0.15, 1.1,
             (LCH(0.97, 0.006, AIRISU_HUE), LCH(0.935, 0.005, AIRISU_HUE), LCH(0.955, 0.012, 250.0))),
        ]),
        IDENTITY_SEEDS, 0.0, AIRISU_IDENTITY_HEX, AIRISU_HUE, rgb(paper), (0.14, 0.002), False,
        (0.6, 0.56), (0.09, 0.24), AIRISU_ACCENT_SEEDS, AIRISU_HIGHLIGHT_SEEDS,
        whole=True, pigments=True, fixed_ink=True,
        wheel=tuple(sorted(map(hex_lch, AIRISU_WHEEL), key=lambda c: c.h)), danger_seed="#f8b500")


# neutral_c, accent_c, accent_l, container_l, container_c, mark_c
VARIANTS = {name: dict(zip(("neutral_c", "accent_c", "accent_l", "container_l", "container_c", "mark_c"), row))
            for name, row in (
                ("tonalSpot", ((0.012, 0.01), (0.05, 0.085), (0.83, 0.48), (0.44, 0.87), 0.075, 0.1)),
                ("vibrant", ((0.06, 0.03), (0.1, 0.18), (0.77, 0.48), (0.75, 0.76), 0.17, 0.14)),
                ("expressive", ((0.03, 0.016), (0.07, 0.13), (0.86, 0.49), (0.82, 0.83), 0.11, 0.12)),
                ("fidelity", ((0.015, 0.012), (0.02, 0.2), (0.83, 0.45), (0.55, 0.55), 0.2, 0.12)),
                ("monochrome", ((0.0, 0.0), (0.0, 0.0), (0.99, 0.02), (0.87, 0.35), 0.0, 0.07)))}


def material_language(name):
    v = VARIANTS[name]
    schemes = [Spec(scheme, dark, paper_l, v["neutral_c"][0 if dark else 1], steps, ink_l,
                    v["accent_l"][0 if dark else 1], v["accent_c"], mark_l, v["mark_c"], 1.0,
                    dict.fromkeys(NAMES[:3], LCH()))
               for scheme, dark, paper_l, ink_l, mark_l, steps in (
                   ("dark", True, 0.165, 0.924, 0.8, (0.05, 0.104)),
                   ("ink", False, 0.915, 0.3, 0.55, (-0.035, -0.07)),
                   ("light", False, 0.982, 0.317, 0.55, (-0.033, -0.067)))]
    fill_c = (0.0, 0.0) if name == "monochrome" else (max(0.02, v["accent_c"][0]), max(0.02, v["accent_c"][1]))
    return Language(f"material:{name}", "material", schemes, IDENTITY_SEEDS, 15.0, [], MATERIAL_HUE, WHITE,
                    (0.37, 0.06), True, v["accent_l"], fill_c, ACCENT_SEEDS, HIGHLIGHT_SEEDS, variant=v)


@lru_cache(maxsize=None)
def language(key):
    if key == "washi":
        return washi_language()
    if key == "iris":
        return iris_language()
    if key == "airisu":
        return airisu_language()
    return material_language(key.removeprefix("material:"))


def language_of(req):
    """An unknown or empty language is washi; Material without a known variant is Tonal spot."""
    if req["language"] == "material":
        return language("material:" + (req["variant"] if req["variant"] in VARIANTS else "tonalSpot"))
    key = req["language"]
    known = key in ("washi", "iris", "airisu") or (key.startswith("material:") and key[9:] in VARIANTS)
    return language(key if known else "washi")


def spec_of(lang, name):
    return next((s for s in lang.schemes if s.name == name), lang.schemes[0])


# ------------------------------------------------------------------ paper

def tone_paper(s, p, tone, night_floor=0.0):
    """Tone lifts or dims the paper, never past where it stops being one."""
    if s.dark:
        return p._replace(l=clamp_f(p.l + tone / 100.0 * 0.4, night_floor, 0.3))
    floor = {"ink": 0.83, "light": 0.89}.get(s.name, 0.0)
    return p._replace(l=clamp_f(p.l + tone / 100.0 * 0.3, floor, 1.0))


def washi_paper(s, name, seeds, tone):
    def from_seed(text):
        c = seed_lch(text)
        if c is None or c.c < 0.02:
            return None
        return LCH(s.paper_l, min(s.paper_c, c.c * 0.3), c.h)

    p = s.materials.get(name)
    if name == "wallpaper":
        p = from_seed(seeds["wallpaper"]) or from_seed(seeds["primary"])
    elif name == "theme":
        # A theme's own background when it is of this scheme's polarity, kept a paper (or a night).
        bg = seed_lch(seeds["background"])
        if bg and ((s.dark and bg.l < 0.36) or (not s.dark and bg.l > 0.8)):
            if s.dark:
                p = LCH(bg.l, min(bg.c, 0.05), bg.h)
            elif s.name == "ink":
                p = LCH(clamp_f(bg.l, 0.86, 0.92), min(bg.c, 0.04), bg.h)
            else:
                p = LCH(max(bg.l, 0.93), min(bg.c, 0.03), bg.h)
        else:
            p = from_seed(seeds["primary"])
    if p is None:
        p = s.materials.get("graphite", LCH())
    return tone_paper(s, p, tone)


def airisu_paper(s, name, seeds, tone):
    """A material as lacquer: the wallpaper and the theme only lend their hue."""
    p = s.materials.get(name)
    order = {"wallpaper": ("wallpaper", "primary"), "theme": ("background", "primary")}.get(name, ())
    for key in order:
        c = seed_lch(seeds[key])
        if c and c.c >= 0.02:
            p = LCH(s.paper_l, min(s.paper_c, c.c * 0.3), c.h)
            break
    if p is None:
        p = s.materials.get("black", LCH())
    return tone_paper(s, p, tone, 0.1)


def material_paper(s, name, seeds, tone):
    h = MATERIAL_HUE
    for text in (seeds["wallpaper"], seeds["primary"]):
        c = seed_lch(text)
        if c and c.c >= 0.02:
            h = c.h
            break
    p = wallpaper = LCH(s.paper_l, s.paper_c, h)
    if name == "black":
        # Black stays black at night; by day it is Material's brightest surface.
        p = LCH(0.0, s.paper_c, h) if s.dark else LCH(s.paper_l, s.paper_c * 0.6, h)
    elif name == "graphite":
        p = LCH(s.paper_l if s.dark else s.paper_l - 0.033, s.paper_c * 0.35, h)
    elif name == "midnight":
        p = LCH(0.187, 0.03, 262.0) if s.dark else LCH(s.paper_l - 0.012, 0.016, 245.0)
    elif name == "theme":
        bg = seed_lch(seeds["background"])
        if bg and ((s.dark and bg.l < 0.36) or (not s.dark and bg.l > 0.8)):
            p = LCH(bg.l if s.dark else max(bg.l, s.paper_l - 0.05), min(bg.c, 0.06), bg.h)
        else:
            p = wallpaper
    return tone_paper(s, p, tone)


def lang_paper(lang, s, name, seeds, tone):
    if lang.family == "washi":
        return washi_paper(s, name, seeds, tone)
    if lang.family == "iris":
        p = washi_paper(s, name, seeds, tone)
        if name == "wallpaper":
            # A seed's material keeps more of its colour than washi's fibre.
            c = seed_lch(seeds["wallpaper"])
            if c and c.c >= 0.02:
                p = p._replace(c=min(s.paper_c, c.c * 0.45))
        return p
    if lang.family == "airisu":
        return airisu_paper(s, name, seeds, tone)
    return material_paper(s, name, seeds, tone)


def ramp_of(lang, s, p):
    """(surface, high, highest) as LCH."""
    def step(i):
        if lang.family == "washi":
            if s.dark and p.l < 0.05:
                return LCH((0.235, 0.305)[i], 0.006, SUMI_HUE)  # black has no hue to keep
            return LCH(clamp_f(p.l + s.steps[i], 0.0, 1.0), p.c * 1.1, p.h)
        if lang.family == "iris":
            if s.dark and p.l < 0.05:
                return LCH((0.227, 0.294)[i], 0.004, IRIS_HUE)
            if not s.dark and p.l > 0.995:
                return LCH((0.963, 0.923)[i], 0.007, IRIS_HUE)
            return LCH(clamp_f(p.l + s.steps[i], 0.0, 1.0), p.c, p.h)
        if lang.family == "airisu":
            return LCH(clamp_f(p.l + s.steps[i], 0.0, 1.0), min(0.032, max(p.c, 0.003) * (1.3, 1.8)[i]), p.h)
        c = min(0.09, max(p.c, s.paper_c * 0.35) * 1.2)
        if s.dark and p.l < 0.05:
            return LCH((0.214, 0.269)[i], c, p.h)
        return LCH(clamp_f(p.l + s.steps[i], 0.0, 1.0), c, p.h)

    return p, step(0), step(1)


def container_of(lang, s, pc, al):
    if lang.family == "washi":
        if s.dark:
            return LCH(max(0.32, pc.l + 0.16), min(0.05, al.c * 0.45), al.h)
        return LCH(pc.l - 0.075, min(0.042, al.c * 0.4), al.h)
    if lang.family == "iris":
        if s.dark:
            return LCH(max(0.3, pc.l + 0.13), min(0.07, al.c * 0.6), al.h)
        return LCH(pc.l - 0.08, min(0.06, al.c * 0.35), al.h)
    if lang.family == "airisu":
        if s.dark:
            return LCH(max(0.3, pc.l + 0.15), min(0.08, al.c * 0.45), al.h)
        return LCH(pc.l - 0.08, min(0.06, al.c * 0.35), al.h)
    v = lang.variant
    l = max(v["container_l"][0], pc.l + 0.16)
    if not s.dark:
        l = min(v["container_l"][1], pc.l - 0.075)
    return LCH(l, min(v["container_c"], max(al.c, v["accent_c"][0])), al.h)


def ink_chroma(lang, s, pc):
    if lang.family == "washi":
        return min(0.012, pc.c * 0.3 + 0.008) if s.dark else min(0.014, pc.c * 0.8 + 0.004)
    if lang.family == "iris":
        return 0.012 if s.name == "ink" else 0.003
    if lang.family == "airisu":
        return 0.009 if s.dark else 0.004
    return min(0.04, 0.008 + pc.c * 0.45)


# name: (tone, warmth) of the papers Settings offers in each scheme
PAPER_LEVELS = {
    "light": {"bright": (6.0, 0.0), "soft": (-8.0, 38.0), "calm": (-18.0, 55.0)},
    "ink": {"shironeri": (14.0, 30.0), "kinari": (0.0, 50.0), "torinoko": (-10.0, 68.0), "sumi": (-24.0, 52.0)},
    "dark": {"kuro": (40.0, 42.0), "sumi": (50.0, 62.0), "usuzumi": (68.0, 50.0)},
}
OWN_WARMTH = {"light": 20.0, "ink": 50.0, "dark": 20.0}
FIBRE_C = {"light": 0.045, "ink": 0.05, "dark": 0.024}


def warm(s, p, warmth):
    """Moves a paper along the warmth scale, hue and chroma mixed as a vector (OKLab a, b)."""
    own = OWN_WARMTH.get(s.name)
    if own is None:
        return p
    w = clamp_f(warmth, 0.0, 100.0)
    cos_h, sin_h = turn(p.h)
    a, b = p.c * cos_h, p.c * sin_h
    if w < own:
        k = 1.0 - (own - w) / own
        a *= k
        b *= k
    else:
        k = (w - own) / (100.0 - own)
        sumi = float.fromhex("0x1.657184ae74487p+0")  # 4*pi/9 as Go's compiler folds it
        a += (FIBRE_C[s.name] * cos(sumi) - a) * k
        b += (FIBRE_C[s.name] * sin(sumi) - b) * k
    c = hypot(a, b)
    h = p.h
    if c > 1e-6:
        h = math.fmod(atan2(b, a) * 180.0 / math.pi + 360.0, 360.0)
    return LCH(p.l, c, h)


def warmth_of(name, tune):
    found = tune.get("warmth")
    return OWN_WARMTH.get(name, 0.0) if found is None else found


# ------------------------------------------------------------------ the solver

def solve(dark, h, c, start, ok):
    """Moves a colour's lightness from where it is preferred, away from the paper, until every check holds."""
    step = 1.0 if dark else -1.0
    # Coarse steps to the first tone that reads, then back in fine steps to the first one past it.
    l = clamp_f(start, 0.0, 1.0)
    while 0.0 < l < 1.0 and not ok(at_most(l, c, h)):
        l += step * 0.02
    l = clamp_f(l, 0.0, 1.0)
    found = at_most(l, c, h)
    if not ok(found):
        return found
    for _ in range(10):
        back = l - step * 0.002
        if (step < 0.0 and back > start) or (step > 0.0 and back < start):
            break
        nearer = at_most(back, c, h)
        if not ok(nearer):
            break
        l, found = back, nearer
    return found


def reads_on(minimum, grounds):
    lums = [luminance(g) + 0.05 for g in grounds]

    def ok(c):
        y = luminance(c) + 0.05
        for x in lums:
            if (x / y if x >= y else y / x) < minimum:
                return False
        return True

    return ok


def over(top, under, alpha):
    return tuple(t * alpha + u * (1.0 - alpha) for t, u in zip(top, under))


def glass_grounds(paper, ink):
    """What a paper body becomes as glass: the frost 0.1 (gamma) under the paper, and a group on that."""
    frost = clamp_rgb(tuple(max(0.0, v - 0.1) for v in paper))
    return [frost, clamp_rgb(over(ink, frost, 0.1))]


def hardest(dark, grounds):
    """The darkest ground on paper, the brightest at night."""
    best = grounds[0]
    for g in grounds[1:]:
        if dark == (luminance(g) > luminance(best)):
            best = g
    return best


def pigment_of(wheel, seed):
    """A seed on the wheel: its hue, and the lightness and chroma of the stops on either side."""
    for i, a in enumerate(wheel):
        b = wheel[(i + 1) % len(wheel)]
        span = math.fmod(b.h - a.h + 360.0, 360.0)
        at = math.fmod(seed.h - a.h + 360.0, 360.0)
        if at > span:
            continue
        if at < 4.0:
            return a
        if span - at < 4.0:
            return b
        t = at / span
        t = t * t * (3.0 - 2.0 * t)
        l = a.l + (b.l - a.l) * t
        return LCH(l, min(a.c + (b.c - a.c) * t, max_chroma(l, seed.h)), seed.h)
    return seed


PAPER_FILL_C = 0.12
APPS_ALERT_C = (0.11, 0.12)
APPS_PAPER_FROM_L = 0.62
APPS_NIGHT_L = 0.18
APPS_NIGHT_STEP = 1.45


class Solver:
    def __init__(self, lang, s, req, ramp, colour, warm_on, families):
        self.lang, self.s, self.req, self.ramp = lang, s, req, ramp
        self.grounds = [rgb(c) for c in ramp]
        self.papers = list(self.grounds)
        self.colour = colour
        self.warm_on = warm_on
        # The wallpaper's colour families, from a request that sent its colours; None keeps the Go solve.
        self.families = families

    def solve(self, h, c, start, ok):
        return solve(self.s.dark, h, c, start, ok)

    def accent(self, seed):
        # A wallpaper with no colour gives a grey, never lifted to the language's least accent chroma.
        if seed.c < 0.03 and self.families is not None:
            c = seed.c * self.colour
        else:
            c = clamp_f(seed.c, *self.s.accent_c) * self.colour
        dark = self.s.dark
        far = hardest(dark, self.papers)
        on_colour = self.lang.on_colour
        on_papers, on_glass = reads_on(READ_TEXT, self.papers), reads_on(READ_OVER_GLASS, self.grounds)

        def check(x):
            return (on_papers(x) and on_glass(x) and (dark or contrast(x, on_colour) >= READ_ON)
                    and contrast(x, over(x, far, 0.15)) >= READ_WASH)

        if self.lang.wheel:
            # A pigment set as type starts from itself, with its own chroma.
            return self.solve(seed.h, min(seed.c, self.s.accent_c[1]) * self.colour, seed.l, check)
        return self.solve(seed.h, c, self.s.accent_l, check)

    def fill(self, seed, need):
        c = clamp_f(seed.c, *self.lang.fill_c) * max(0.6, self.colour)
        on_colour = self.lang.on_colour
        dark = self.s.dark
        if self.lang.pigments:
            dark_on = rgb(LCH(self.lang.dark_on[0], self.lang.dark_on[1], seed.h))
            shape = reads_on(READ_SHAPE if dark else READ_PIGMENT, self.papers)
            return self.solve(seed.h, c, seed.l, lambda x: shape(x) and (
                contrast(x, on_colour) >= READ_ON or contrast(x, dark_on) >= READ_ON))
        if not dark:
            c = min(c, PAPER_FILL_C)
        reads = reads_on(need, self.papers)
        return self.solve(seed.h, c, self.lang.fill_from[0 if dark else 1],
                          lambda x: reads(x) and (dark or contrast(x, on_colour) >= READ_ON))

    def mark(self, h, c, dl):
        start = self.s.mark_l + dl
        if self.s.dark and 85.0 <= h <= 125.0:
            # Yellow is only yellow when light.
            start = max(start, 0.86)
        return self.solve(h, c, start, reads_on(READ_MARK, self.grounds))

    def highlight(self, seed):
        if seed.c < 0.03 and self.families is not None:
            return self.mark(seed.h, seed.c * self.colour, 0.0)
        c = clamp_f(seed.c, self.s.mark_c * 0.7, self.s.mark_c * 1.15) * self.colour
        if self.lang.pigments:
            return self.solve(seed.h, max(c, min(seed.c, self.s.mark_c * 1.4) * self.colour), seed.l,
                              reads_on(READ_MARK, self.grounds))
        return self.mark(seed.h, c, 0.0)

    def on_container(self, cont, h, c):
        dark = lch_of(cont).l < 0.6
        far = hardest(self.s.dark, self.grounds)
        both = dark == self.s.dark
        return solve(dark, h, c, 0.9 if dark else 0.32,
                     lambda x: contrast(x, cont) >= READ_ON and (not both or contrast(x, far) >= READ_ON))

    def on_fill(self, fill, need):
        fl = lch_of(fill)
        light = self.lang.on_colour
        dark = rgb(LCH(self.lang.dark_on[0], self.lang.dark_on[1], fl.h))
        if self.lang.tonal_on:
            dark = solve(False, fl.h, min(self.lang.dark_on[1], fl.c), self.lang.dark_on[0],
                         lambda x: contrast(x, fill) >= need)
        if not self.s.dark and contrast(light, fill) >= need:
            return light
        return dark if contrast(dark, fill) >= contrast(light, fill) else light

    def seed_of(self, choice, hue, table, fallback):
        def pick(*texts):
            for text in texts:
                c = seed_lch(text)
                if c and c.c >= 0.03:
                    return self.on_wheel(c)
            return None

        if "design" in table and self.lang.wheel:
            # A source with no hue to give (a grey wallpaper) leaves the Design's own colour.
            fallback = "design"
        seeds = self.req["seeds"]
        found = None
        if choice == "custom":
            return self.on_wheel(lch_of(hsl(hue, 0.7, 0.5)))
        if choice == "wallpaper":
            if self.families is None:
                found = pick(seeds["wallpaper"], seeds["primary"])
            elif self.families:
                return self.on_wheel(self.families[0])
            elif not self.lang.wheel:
                return self.grey()
        elif choice == "theme":
            found = pick(seeds["primary"])
        elif (choice == "wallpaperHighlight" and self.families is None) or choice == "themeHighlight":
            c = pick(seeds["tertiary"]) if choice == "themeHighlight" else pick(
                seeds["secondary"], seeds["wallpaper"], seeds["primary"])
            if c:
                found = self.on_wheel(LCH(c.l, max(c.c, 0.12), c.h))
        if found:
            return found
        return hex_lch(table[choice] if choice in table else table.get(fallback, ""))

    def on_wheel(self, c):
        return pigment_of(self.lang.wheel, c) if self.lang.wheel else c

    def grey(self):
        """What a wallpaper with no colour gives: its own faint cast, or the language's neutral."""
        c = seed_lch(self.req["seeds"]["wallpaper"])
        if c and c.c >= 0.008:
            return LCH(c.l, min(c.c, 0.02), c.h)
        return LCH(0.5, 0.0, self.lang.neutral_hue)

    def wallpaper_highlight(self, al):
        """The first colour family 30 degrees or more from the accent, else the first turned 40 away, else grey."""
        f = self.families
        if f is None:
            return None
        for c in f:
            if al.c < 0.03 or hue_distance(c.h, al.h) >= 30.0:
                return self.on_wheel(c)
        if f:
            return self.on_wheel(away(f[0], al.h))
        return None if self.lang.wheel else self.grey()

    def apart(self, c, al):
        """A highlight from the colour theme stays 30 degrees or more from the accent."""
        if self.families is not None and c.c >= 0.03 and al.c >= 0.03 and hue_distance(c.h, al.h) < 30.0:
            return self.on_wheel(away(c, al.h))
        return c

    def warm_factor(self):
        """With warm neutrals on, how far they lean; None leaves Go's neutrals."""
        if not self.warm_on:
            return None
        wf = (clamp_f(warmth_of(self.s.name, tune_of(self.req, self.s.name)), 0.0, 100.0) / 100.0
              * clamp_f(self.colour, 0.0, 1.0))
        return wf if wf > 0.01 else None

    def apps(self, p, accent, highlight, danger, cont):
        """The same palette in Material's role names, for the app themes."""
        s, req = self.s, self.req
        dark = s.dark
        pc = self.ramp[0]
        if pc.c < 0.004:
            pc = pc._replace(h=self.lang.neutral_hue)
        sign = 1.0 if dark else -1.0
        # The solved shell paper, except Black in the dark scheme: opaque windows need the night floor for depth.
        base = lch_of(parse_hex(p["surface"]))
        night = (dark and s.name == "dark" and req["material"] == "black" and not req["pureBlackApps"]
                 and base.l < APPS_NIGHT_L)
        if night:
            base = LCH(APPS_NIGHT_L, max(pc.c, 0.004), pc.h)
            seed = seed_lch(req["seeds"]["wallpaper"])
            if req["glass"] and seed and seed.c >= 0.02:
                frost = paper_of(self.lang, s, "wallpaper", req)
                base = base._replace(h=frost.h, c=max(base.c, min(frost.c, 0.008)))
        paper = hexof(rgb(base)) if night else p["surface"]

        def at(d, c_scale):
            d = d * APPS_NIGHT_STEP if dark else d
            l = clamp_f(base.l + sign * d, 0.0, 1.0)
            return hexof(rgb(LCH(l, min(max_chroma(l, base.h), base.c * c_scale), base.h)))

        al, hl, dl = lch_of(accent), lch_of(highlight), lch_of(danger)
        deepest = parse_hex(at(0.105, 1.15))
        grounds = [deepest] + self.grounds
        accent_from = s.accent_l
        text_grounds = grounds
        if not dark:
            # A window on paper has its own planes: its colours read on those.
            text_grounds = [parse_hex(at(-0.012, 0.8)), parse_hex(at(0.0, 1.0)), parse_hex(at(0.04, 1.05))]
            accent_from = max(accent_from, APPS_PAPER_FROM_L)
        app_ramp = [deepest] + text_grounds

        def reads(need, x):
            if dark:
                return reads_on(need, grounds)(x)
            return reads_on(need, text_grounds)(x) and contrast(x, deepest) >= min(need, READ_SHAPE)

        sec = self.solve(al.h, min(0.06, al.c * 0.4), accent_from, reads_on(READ_TEXT, app_ramp))
        cont_l = lch_of(cont).l
        sec_cont = rgb(LCH(cont_l, min(0.035, al.c * 0.25), al.h))
        ter = self.solve(hl.h, min(hl.c, 0.11 if dark else 0.09), accent_from, reads_on(READ_TEXT, app_ramp))
        ter_cont = rgb(LCH(cont_l, min(0.07, hl.c * 0.45), hl.h))
        err_cont = rgb(LCH(cont_l, min(0.08, dl.c * 0.45), dl.h))

        def on_c(fill, h, c):
            side = lch_of(fill).l < 0.6
            return hexof(solve(side, h, c, 0.9 if side else 0.3, lambda x: contrast(x, fill) >= READ_ON))

        on_colour = self.lang.on_colour

        def app_fill(text, need, paper_c, night_c):
            l = lch_of(parse_hex(text))
            start = l.l if dark else max(l.l, APPS_PAPER_FROM_L)
            return self.solve(l.h, min(l.c, night_c if dark else paper_c), start,
                              lambda x: reads(need, x) and (dark or contrast(x, on_colour) >= READ_ON))

        planes = [parse_hex(t) for t in (paper, at(0.02, 1.0), at(0.04, 1.05), at(0.065, 1.1), at(0.09, 1.15))]
        resolved = parse_hex(p["accent"])
        readable = reads_on(READ_TEXT, planes)
        primary = resolved if readable(resolved) else self.solve(al.h, al.c, al.l, readable)
        error_fill = app_fill(p["dangerFill"], READ_SHAPE, *APPS_ALERT_C)
        error_text = app_fill(p["danger"], READ_TEXT, *APPS_ALERT_C)
        tl = lch_of(parse_hex(p["text"]))
        wf = self.warm_factor()
        if wf is not None and self.lang.family != "airisu":
            var_h = hue_toward(pc.h, SUMI_HUE, 45.0 * wf)
            var_c = min((pc.c * 1.4 + 0.018 * wf) * max(self.colour, 0.6), 0.028)
            out_c = min((pc.c * 1.2 + 0.014 * wf) * max(self.colour, 0.6), 0.022)
            var_from, out_from = 0.64, 0.42
        else:
            var_h = pc.h
            var_c = out_c = min(0.02, pc.c * 1.5 + 0.006)
            var_from, out_from = 0.62, 0.4
        variant = self.solve(var_h, var_c, pc.l + (tl.l - pc.l) * var_from, reads_on(READ_SECONDARY, grounds))
        outline = self.solve(var_h, out_c, pc.l + (tl.l - pc.l) * out_from, reads_on(READ_TERTIARY, grounds))
        on_surface = hexof(self.solve(tl.h, tl.c, tl.l, reads_on(READ_INK, grounds)))
        inverse = rgb(LCH(0.93, 0.008, pc.h) if dark else LCH(0.27, 0.012, pc.h))
        inverse_primary = self.solve(al.h, al.c, 0.5 if dark else 0.8,
                                     lambda x: contrast(x, inverse) >= READ_TEXT)

        def on(fill):
            return hexof(self.on_fill(fill, READ_ON))

        # Dim is darker and Bright lighter in both polarities (at moves toward the ink: darker on paper).
        return {
            "background": paper,
            "surface": paper,
            "surfaceDim": at(-0.03 * sign, 1.0),
            "surfaceBright": at(0.035 * sign, 1.0),
            "surfaceContainerLowest": at(-0.012, 0.8),
            "surfaceContainerLow": at(0.02, 1.0),
            "surfaceContainer": at(0.04, 1.05),
            "surfaceContainerHigh": at(0.065, 1.1),
            "surfaceContainerHighest": at(0.09, 1.15),
            "surfaceVariant": at(0.065, 1.2),
            "onBackground": on_surface,
            "onSurface": on_surface,
            "onSurfaceVariant": hexof(variant),
            "outline": hexof(outline),
            "outlineVariant": at(0.16, 1.2),
            "inverseSurface": hexof(inverse),
            "inverseOnSurface": at(0.0, 1.0),
            "primary": hexof(primary),
            "onPrimary": on(primary),
            "primaryContainer": p["accentContainer"],
            "onPrimaryContainer": p["onAccentContainer"],
            "inversePrimary": hexof(inverse_primary),
            "surfaceTint": hexof(primary),
            "secondary": hexof(sec),
            "onSecondary": on(sec),
            "secondaryContainer": hexof(sec_cont),
            "onSecondaryContainer": on_c(sec_cont, al.h, 0.05),
            "tertiary": hexof(ter),
            "onTertiary": on(ter),
            "tertiaryContainer": hexof(ter_cont),
            "onTertiaryContainer": on_c(ter_cont, hl.h, 0.1),
            "error": hexof(error_text),
            "onError": on(error_text),
            "errorFill": hexof(error_fill),
            "onErrorFill": on(error_fill),
            "errorContainer": hexof(err_cont),
            "onErrorContainer": on_c(err_cont, dl.h, 0.12),
            "success": p["success"],
            "shadow": "#000000",
            "scrim": "#000000",
        }


def scheme_language(req, name):
    """The language one scheme is solved in: Ink is washi's paper unless the person lets it follow the style."""
    lang = language_of(req)
    if lang.whole:
        return lang
    if (name == "ink" and req["inkStyle"] != "style") or (name == "dark" and req["darkStyle"] == "ink"):
        return language("washi")
    return lang


def paper_of(lang, s, material, req):
    """A material's paper in a scheme with the person's tone and warmth."""
    t = tune_of(req, s.name)
    return warm(s, lang_paper(lang, s, material, req["seeds"], t["tone"]), warmth_of(s.name, t))


def build(req, name, warm_on, families, swatch=False):
    """One scheme's complete set of roles; a swatch stops at the few a style tile shows."""
    lang = scheme_language(req, name)
    s = spec_of(lang, name)
    tune = tune_of(req, name)
    # Intensity, for a shell that sends the wallpaper's colours: soft (0.7), balanced (1) to vivid (1.3).
    intensity = 0.55 + 0.75 * clamp_f(req["vibrance"], 0.0, 1.0) if families is not None else 1.0
    colour = tune.get("colour")
    colour = (1.0 if colour is None else clamp_f(colour / 100.0, 0.0, 1.0)) * intensity
    widgets = tune.get("widgets")
    widgets = s.widgets if widgets is None else clamp_f(widgets / 100.0, 0.4, 1.6)
    material = req["material"]
    if material not in s.materials and material not in ("wallpaper", "theme"):
        material = "wallpaper"
    ramp = ramp_of(lang, s, paper_of(lang, s, material, req))
    v = Solver(lang, s, req, ramp, colour, warm_on, families)
    p = {"material": material, "surface": hexof(v.grounds[0]), "surfaceHigh": hexof(v.grounds[1]),
         "surfaceHighest": hexof(v.grounds[2])}

    # Ink: sumi in the paper's own hue (or paper white at night), READ_INK on the deepest group.
    pc = ramp[0]
    if pc.c < 0.004 or lang.fixed_ink:
        pc = pc._replace(h=lang.neutral_hue)
    ink_c = ink_chroma(lang, s, pc)
    text = v.solve(pc.h, ink_c, s.ink_l, reads_on(READ_INK, v.grounds))
    if not s.dark:
        # The group on the frost is made of the ink: solve both together until they agree.
        for _ in range(4):
            v.grounds = v.papers + glass_grounds(v.papers[0], text)
            nxt = v.solve(pc.h, ink_c, s.ink_l, reads_on(READ_INK, v.grounds))
            if nxt == text:
                break
            text = nxt
        v.grounds = v.papers + glass_grounds(v.papers[0], text)
    p["text"] = p["fillInk"] = hexof(text)

    accent_seed = v.seed_of(req["accent"] or "blue", req["accentHue"], lang.accent_seeds, "blue")
    accent = v.accent(accent_seed)
    al = lch_of(accent)
    p["accent"] = hexof(accent)

    def identity(names):
        """One band of lightness and chroma for every hue, each turned a little toward the accent."""
        out = {}
        id_c = s.mark_c * {"dark": 0.86, "ink": 0.8, "light": 0.86}.get(name, 0.0)
        for id_name, id_hex in lang.identity_hex:
            if id_name in names:
                c = hex_lch(id_hex)
                k = {"dark": 1.0, "ink": 0.75, "light": 0.9}.get(name, 0.0)
                out[id_name] = hexof(v.mark(c.h, c.c * k, c.l - s.mark_l))
        for id_name, hue, dl, dc in lang.identity:
            if id_name in out or id_name not in names:
                continue
            if hue < 0.0:
                out[id_name] = hexof(v.solve(pc.h, 0.012, s.mark_l, reads_on(READ_MARK, v.grounds)))
                continue
            h = hue_toward(hue, al.h, lang.identity_pull) if al.c >= 0.04 else hue
            out[id_name] = hexof(v.mark(h, id_c + dc, dl))
        return out

    if swatch:
        p["identity"] = identity(("blue", "green", "orange"))
        return p

    warm_quiet = None if lang.fixed_ink else v.warm_factor()

    # Warm neutrals lean to sand and start a step further from the paper.
    def quiet(need, start, warm_start, warm_c):
        if warm_quiet is None:
            h, c = pc.h, ink_c * 1.5
        else:
            h = hue_toward(pc.h, SUMI_HUE, 42.0 * warm_quiet)
            c = min(ink_c * 1.5 + warm_c * warm_quiet, 0.024)
            start = warm_start
        start = ramp[0].l + (lch_of(text).l - ramp[0].l) * start
        return hexof(v.solve(h, c, start, reads_on(need, v.grounds)))

    p["textSecondary"] = quiet(READ_SECONDARY, 0.62, 0.64, 0.014)
    p["textTertiary"] = quiet(READ_TERTIARY, 0.45, 0.46, 0.010)

    p["onAccent"] = hexof(v.on_fill(accent, READ_ON))
    cont = rgb(container_of(lang, s, pc, al))
    p["accentContainer"] = hexof(cont)
    p["onAccentContainer"] = hexof(v.on_container(cont, al.h, min(0.12, al.c)))

    choice = req["highlight"]
    seeds_of = lang.highlight_seeds
    wallpaper_hl = v.wallpaper_highlight(al) or v.seed_of("wallpaperHighlight", 0.0, seeds_of, "orange")
    theme_hl = v.apart(v.seed_of("themeHighlight", 0.0, seeds_of, "orange"), al)
    highlight = accent
    if choice == "accent":
        highlight_seed = accent_seed
    elif choice == "wallpaper":
        highlight_seed = wallpaper_hl
    elif choice == "theme":
        highlight_seed = theme_hl
    elif choice == "custom":
        highlight_seed = v.on_wheel(lch_of(hsl(req["highlightHue"], 0.92, 0.58)))
    else:
        highlight_seed = v.seed_of(choice, 0.0, seeds_of, "orange")
    if (families is None and choice == "wallpaper" and lang.family == "washi"
            and hue_distance(highlight_seed.h, al.h) < 30.0):
        # A wallpaper of one hue: the highlight takes the mineral pigment farthest from the accent.
        far = 0.0
        for h in (262.0, 160.0, 85.0):
            d = hue_distance(h, al.h)
            if d > far:
                far = d
                highlight_seed = LCH(0.72, 0.15, h)
    if choice != "accent":
        highlight = v.highlight(highlight_seed)
    p["highlight"] = hexof(highlight)
    p["onHighlight"] = hexof(v.on_fill(highlight, READ_ON))

    def status(h, c, need, carries_ink):
        reads = reads_on(need, v.grounds)
        on_colour = lang.on_colour
        return v.solve(h, c * max(0.6, colour), s.mark_l, lambda x: reads(x) and not (
            carries_ink and not s.dark and contrast(x, on_colour) < READ_ON))

    p["success"] = hexof(status(150.0, 0.13, READ_TEXT, False))
    p["warning"] = hexof(status(72.0, 0.14, READ_MARK, False))
    danger_h, danger_fill_seed = 27.0, LCH(0.55, 0.15, 33.0)
    if lang.danger_seed:
        danger_fill_seed = hex_lch(lang.danger_seed)
        danger_h = danger_fill_seed.h
    danger = status(danger_h, 0.17, READ_TEXT, True)
    p["danger"] = hexof(danger)
    p["onDanger"] = hexof(v.on_fill(danger, READ_ON))

    # Filled shapes: the same hues as pigments, each with its ink.
    seal_seed = accent_seed
    if lang.pigments and not lang.wheel:
        seal_seed = seal_seed._replace(l=min(seal_seed.l, s.accent_l))
    accent_fill = v.fill(seal_seed, READ_TEXT)
    danger_fill = v.fill(danger_fill_seed, READ_SHAPE)
    hl = lch_of(highlight)
    if choice == "accent":
        highlight_fill = accent_fill
    elif lang.pigments:
        highlight_fill = v.fill(highlight_seed, READ_SHAPE)
    else:
        highlight_fill = v.fill(LCH(0.6, max(0.1, hl.c), hl.h), READ_SHAPE)
    for key, fill in (("accentFill", accent_fill), ("dangerFill", danger_fill), ("highlightFill", highlight_fill)):
        p[key] = hexof(fill)
        p["on" + key[0].upper() + key[1:]] = hexof(v.on_fill(fill, READ_ON))

    p["identity"] = identity(IDENTITY_NAMES)

    # Data in widgets: three colours of one band, the widget colour and vibrance setting their strength.
    vib = clamp_f(req["vibrance"], 0.0, 1.0)
    k = widgets / s.widgets * (intensity if families is not None else 0.8 + 0.4 * vib)

    def data(h, c, dl):
        return v.mark(h, min(s.mark_c * 1.3, c * k), dl)

    def hue_or(text_hex, fallback):
        c = seed_lch(text_hex)
        return c.h if c and c.c >= 0.02 else fallback

    ph = hue_or(req["seeds"]["primary"], al.h)
    th = hue_or(req["seeds"]["tertiary"], math.fmod(ph + 60.0, 360.0))
    if hue_distance(th, ph) < 24.0:
        # A wallpaper of one hue: the second series takes the mineral pigment farthest from it.
        far = 0.0
        for h in (262.0, 160.0, 85.0):
            d = hue_distance(h, ph)
            if d > far:
                far, th = d, h
    sh = hue_or(req["seeds"]["secondary"], ph)
    third = data(sh, s.mark_c * 0.75, 0.0)
    if hue_distance(sh, ph) < 24.0:
        third = data(ph, s.mark_c * 0.6, 0.12 if s.dark else -0.14)

    def id_h(key):
        return lch_of(parse_hex(p["identity"].get(key, "")) or (0.0, 0.0, 0.0)).h

    lighter, other = 0.12 if s.dark else -0.16, -0.1 if s.dark else 0.1
    # From the wallpaper's colours: its own families inside the band; with none, its grey at three lightnesses.
    if families is None:
        wallpaper_data = [data(ph, s.mark_c, 0.0), data(th, s.mark_c, 0.0), third]
    elif not families:
        g = v.grey()
        wallpaper_data = [data(g.h, g.c, 0.0), data(g.h, g.c * 0.7, lighter), data(g.h, g.c * 0.5, other)]
    else:
        first = families[0]
        second = families[1] if len(families) > 1 else first._replace(h=math.fmod(first.h + 40.0, 360.0))
        last = families[2] if len(families) > 2 else first._replace(h=math.fmod(first.h + 320.0, 360.0))
        wallpaper_data = [data(x.h, clamp_f(x.c, s.mark_c * 0.6, s.mark_c * 1.15), 0.0)
                          for x in (first, second, last)]
    p["widgets"] = {
        "mono": [data(al.h, s.mark_c, 0.0), data(al.h, s.mark_c * 0.7, lighter), data(al.h, s.mark_c * 0.5, other)],
        "spectrum": [data(id_h(n), s.mark_c, 0.0) for n in ("blue", "orange", "teal")],
        "system": [data(al.h, s.mark_c, 0.0), data(hl.h, s.mark_c, 0.0), data(150.0, s.mark_c * 0.9, 0.0)],
        "wallpaper": wallpaper_data,
    }
    p["widgets"] = {key: [hexof(c) for c in row] for key, row in p["widgets"].items()}

    # Swatches for Settings: each choice as it would be solved here.
    p["materials"] = {m: hexof(rgb(paper_of(lang, s, m, req))) for m in NAMES}
    levels = PAPER_LEVELS.get(name)
    papers = {}
    for level, (tone, warmth) in (levels or {}).items():
        choice_req = dict(req, tune=dict(req["tune"]), darkStyle="ink")  # a night paper is washi's
        choice_req["tune"][name] = dict(tune, tone=tone, warmth=warmth)
        papers[level] = hexof(rgb(paper_of(scheme_language(choice_req, name), s, material, choice_req)))
    p["accents"] = {n: hexof(v.accent(hex_lch(h))) for n, h in lang.accent_seeds.items()}
    for n in ("wallpaper", "theme", "custom"):
        p["accents"][n] = hexof(v.accent(v.seed_of(n, req["accentHue"], lang.accent_seeds, "blue")))
    p["highlights"] = {"accent": p["accent"]}
    for n, h in lang.highlight_seeds.items():
        p["highlights"][n] = hexof(v.highlight(hex_lch(h)))
    p["highlights"]["wallpaper"] = hexof(v.highlight(wallpaper_hl))
    p["highlights"]["theme"] = hexof(v.highlight(theme_hl))
    p["highlights"]["custom"] = hexof(v.highlight(lch_of(hsl(req["highlightHue"], 0.92, 0.58))))
    p["apps"] = v.apps(p, accent, highlight, danger, cont)
    if papers:
        p["papers"] = papers
    return p


# ------------------------------------------------------------------ output

ROLES = ("material surface surfaceHigh surfaceHighest text textSecondary textTertiary fillInk accent onAccent "
         "accentContainer onAccentContainer highlight onHighlight success warning danger onDanger accentFill "
         "onAccentFill dangerFill onDangerFill highlightFill onHighlightFill").split()
MAPS = ("identity", "widgets", "materials", "accents", "highlights", "apps", "papers")
STYLE_IDS = ["iris", "washi"] + [f"material:{name}" for name in VARIANTS]


def ordered(s, p):
    """A palette's keys in upstream's order, its tables sorted."""
    out = {"dark": s.dark}
    out.update((role, p[role]) for role in ROLES)
    out.update((name, dict(sorted(p[name].items()))) for name in MAPS if name in p)
    return out


def solve_all(req, key, warm_on=False):
    """Every scheme of the request's style, and every style's swatch."""
    colours = req["seeds"]["colours"]
    families = None if colours is None else colour_families(colours)
    out = {"version": VERSION, "request": key}
    if families is not None:
        out["families"] = [hexof(rgb(f)) for f in families]
    lang = language_of(req)
    built = {s.name: build(req, s.name, warm_on, families) for s in lang.schemes}
    out["schemes"] = {name: ordered(spec_of(lang, name), built[name]) for name in sorted(built)}
    styles = {}
    for style in sorted(STYLE_IDS):
        # A tile shows the style itself: never Ink's washi or the ink night laid over it.
        other = dict(req, language=style, variant="", inkStyle="style", darkStyle="style")
        if style.startswith("material:"):
            other.update(language="material", variant=style[9:])
        per = {}
        for s in language_of(other).schemes:
            p = built[s.name]
            if scheme_language(other, s.name).id != scheme_language(req, s.name).id:
                p = build(other, s.name, warm_on, families, swatch=True)
            per[s.name] = {"surface": p["surface"], "high": p["surfaceHigh"], "text": p["text"],
                           "accent": p["accent"],
                           "dots": [p["identity"].get(n, "") for n in ("blue", "green", "orange")]}
        styles[style] = dict(sorted(per.items()))
    out["styles"] = styles
    return out


def encode(out):
    """JSON as Go's encoder wrote it."""
    text = json.dumps(out, ensure_ascii=False, separators=(",", ":"))
    for plain, escaped in (("<", "\\u003c"), (">", "\\u003e"), ("&", "\\u0026"),
                           ("\u2028", "\\u2028"), ("\u2029", "\\u2029")):
        text = text.replace(plain, escaped)
    return text


USAGE = "usage: shima-accel washi (--request '<json>' | --default) [--out <file>] [--warm-neutrals]"


def main(args):
    request, out, default, warm_flag = "", "", False, False
    it = iter(args)
    for arg in it:
        name, eq, value = arg.lstrip("-").partition("=")
        if not arg.startswith("-") or name not in ("request", "out", "default", "warm-neutrals"):
            return core.fail(USAGE, 2)
        if name == "default":
            default = True
        elif name == "warm-neutrals":
            warm_flag = True
        else:
            value = value if eq else next(it, None)
            if value is None:
                return core.fail(USAGE, 2)
            if name == "request":
                request = value
            else:
                out = value
    if default:
        request = DEFAULT_RAW
    if not request:
        return core.fail("shima washi: --request or --default", 2)
    try:
        req = decode_request(request)
    except ValueError as error:
        return core.fail(f"shima washi: {error}", 2)
    data = encode(solve_all(req, request, warm_flag or warm_neutrals_wanted()))
    if out:
        try:
            core.write_private(out, data.encode("utf-8", "replace"), 0o644)
        except OSError as error:
            core.fail(f"shima washi: {error.strerror or error}", 1)
    core.say(data)
    return 0
