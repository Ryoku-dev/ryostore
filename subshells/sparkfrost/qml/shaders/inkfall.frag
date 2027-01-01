#version 440
#extension GL_GOOGLE_include_directive : require
// The launcher's way in: ink runs down from the bar, pools, and spreads into
// the plate; in the ice editions an icicle grows down and freezes outward
// into it. That is `way` 0; the others: 1 a curtain down from the whole width
// of the bar, 2 two runs that close in from both sides, 3 strokes of a brush
// (sheets of ice) one under another, 4 drops that burst and join. Each is the
// same left and right. The season is thrown up where it lands. p goes 0..1 opening and
// back again closing. Output is premultiplied.

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;
    vec4 plate;     // x, y, width, height
    vec2 from;      // where it leaves the bar
    float p;
    float ice;
    float seed;
    float way;
    vec4 season;
    vec4 paper;
    vec4 ink;
    vec4 accent;
    vec4 fire;
    vec4 shift;     // shift.glsl
};
#include "shift.glsl"

#include "engrave.glsl"
#include "flora.glsl"

float smin(float a, float b, float k) { float h = clamp(0.5 + 0.5 * (b - a) / k, 0.0, 1.0); return mix(b, a, h) - k * h * (1.0 - h); }
float ease(float x) { x = clamp(x, 0.0, 1.0); return 1.0 - pow(1.0 - x, 3.0); }
// Noise with straight slopes, for broken ice.
float facet(vec2 q) {
    vec2 i = floor(q), f = fract(q);
    return mix(mix(eHash(i), eHash(i + vec2(1.0, 0.0)), f.x), mix(eHash(i + vec2(0.0, 1.0)), eHash(i + vec2(1.0, 1.0)), f.x), f.y);
}
float rough(vec2 q) { return ice > 0.5 ? facet(q * 1.5) * 0.65 + facet(q * 3.7) * 0.35 : eNoise(q) * 0.7 + eNoise(q * 2.6) * 0.3; }

float box(vec2 q, vec2 c, vec2 hs) { q = abs(q - c) - hs; return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0); }
// How the plate comes in ways 1 to 4: a distance, as way 0 finds it.
float other(vec2 px) {
    vec2 mid = plate.xy + plate.zw * 0.5, hs = plate.zw * 0.5;
    float ax = abs(px.x - mid.x), foot = plate.y + plate.w;
    float whole = box(px, mid, hs), d = 1e3;
    float broken = rough(vec2(ax, px.y) * 0.021 + seed) - 0.5;
    if (way < 1.5) {
        // Every column at its own pace, in drips; the last of it lets go.
        float u = ax / hs.x, cell = ice > 0.5 ? 34.0 : 46.0, c = ax / cell + seed, i = floor(c);
        float pace = mix(eHash(vec2(i, 3.0)), eHash(vec2(i + 1.0, 3.0)), ice > 0.5 ? step(0.5, fract(c)) : smoothstep(0.2, 0.8, fract(c)));
        float tip = ice > 0.5 ? 1.0 - abs(fract(c + 0.5) - 0.5) * 2.0 : 0.5 + 0.5 * cos(6.2832 * c);
        float go = clamp((p - 0.02 - 0.12 * pace - 0.10 * u) / 0.52, 0.0, 1.0);
        float front = from.y + (foot + 90.0 - from.y) * go * go * (1.6 - 0.6 * go) - (1.0 - tip) * 80.0 * min(1.0, go * 3.0);
        float top = mix(from.y, plate.y, smoothstep(0.42, 0.68, p)) - 20.0 * (1.0 - smoothstep(0.60, 0.70, p)) * broken;
        d = max(max(px.y - front, top - px.y), ax - hs.x + 22.0 * (1.0 - smoothstep(0.5, 0.68, p)) * (broken + 0.5));
        return max(d, px.y - foot);
    }
    if (way < 2.5) {
        // Down at either side, then in to the middle.
        float x0 = hs.x * 0.80, fall = clamp(p / 0.30, 0.0, 1.0), gone = smoothstep(0.44, 0.66, p);
        float head = mix(from.y, foot - 40.0, ice > 0.5 ? ease(fall) : fall * fall * (1.4 - 0.4 * fall));
        float down = px.y - from.y, sway = (rough(vec2(2.0, px.y * 0.016 - p * 2.0) + seed) - 0.5) * (ice > 0.5 ? 8.0 : 22.0);
        float thick = (5.0 + 16.0 * exp(-max(down, 0.0) / 16.0) + 7.0 * broken) * (1.0 - gone) - 2.0 * gone;
        d = max(abs(ax - x0 - sway) - thick, max(-down, px.y - head));
        d = smin(d, length((vec2(ax - x0 - sway, px.y - head)) * vec2(1.0, ice > 0.5 ? 0.5 : 0.8)) - 15.0 * smoothstep(0.02, 0.15, p) * (1.0 - gone), 14.0);
        float in_ = ease((p - 0.24) / 0.44);
        if (in_ > 0.0) {
            float a = mix(x0 - 6.0, -30.0, in_) + 46.0 * broken * (1.0 - smoothstep(0.7, 1.0, in_)) + 26.0 * sin(px.y * 0.02 + seed) * (1.0 - in_);
            float b = mix(x0 + 6.0, hs.x, ease((p - 0.24) / 0.30));
            float tall = hs.y * ease((p - 0.20) / 0.34);
            d = smin(d, max(max(a - ax, ax - b), abs(px.y - mid.y) - tall + 16.0 * broken * (1.0 - in_)), 14.0 * (1.0 - gone) + 1.0);
        }
        return d;
    }
    if (way < 3.5) {
        // Six strokes, each out from the middle as the last is under way.
        float n = 6.0, h = plate.w / n, i = clamp(floor((px.y - plate.y) / h), 0.0, n - 1.0);
        for (float j = -1.0; j < 1.5; j += 1.0) {
            float k = i + j;
            if (k < 0.0 || k > n - 1.0) continue;
            float go = ease((p - 0.10 - 0.062 * k) / 0.30);
            if (go <= 0.0) continue;
            float hair = ice > 0.5 ? facet(vec2(px.y * 0.16, k + seed) * 1.0) : eNoise(vec2(px.y * 0.55, k * 9.0 + seed));
            float run = hs.x * go * (1.0 - 0.22 * (1.0 - go)) - hair * 90.0 * (1.0 - smoothstep(0.75, 1.0, go)) + 90.0 * smoothstep(0.75, 1.0, go);
            float bow = (ice > 0.5 ? 0.10 * (ax - 90.0) : 9.0 * sin(ax * 0.011 + k * 2.0)) * (1.0 - smoothstep(0.52, 0.68, p));
            float th = h * (0.40 + 0.14 * smoothstep(0.4, 1.0, go) + 0.10 * (eNoise(vec2(ax * 0.02, k + seed)) - 0.5));
            d = min(d, max(ax - run, abs(px.y - plate.y - (k + 0.5) * h - bow) - th));
        }
        // What the brush was dipped in: a run from the bar to the first.
        float gone = smoothstep(0.26, 0.46, p), down = px.y - from.y;
        float thick = (4.0 + 18.0 * exp(-max(down, 0.0) / 15.0)) * (1.0 - gone) - 2.0 * gone;
        return smin(max(d, whole), max(ax - thick, max(-down, px.y - mix(from.y, plate.y + 40.0, clamp(p / 0.16, 0.0, 1.0)))), 12.0);
    }
    // Drops, the middle one first, then two by two.
    float fell = 1e3;
    for (int n = 0; n < 5; n++) {
        float f = float(n), a = eHash(vec2(f, seed)), start = 0.055 * f;
        vec2 at = vec2(n == 0 ? 0.0 : hs.x * (0.22 + 0.19 * f), plate.y + plate.w * (n == 0 ? 0.42 : 0.18 + 0.66 * fract(a + 0.37 * f)));
        float fall = clamp((p - start) / 0.24, 0.0, 1.0), y0 = from.y - 10.0;
        vec2 q = vec2(ax - at.x, px.y - mix(y0, at.y, fall * fall));
        float r = 8.0 + 5.0 * a, stretch = 1.0 - 0.45 * fall;
        float drop = (ice > 0.5 ? (abs(q.x) * 1.6 + abs(q.y) * 0.6) - r : length(q * vec2(1.25, stretch)) - r) + (px.y < from.y ? 9.0 : 0.0);
        float burst = ease((p - start - 0.23) / 0.46);
        if (fall < 1.0) fell = min(fell, drop);
        if (burst > 0.0) {
            vec2 w = vec2(ax - at.x, px.y - at.y);
            float an = atan(w.y, w.x), rad = burst * hs.x * 0.62;
            // Fingers thrown out by a drop; six arms of frost.
            float arm = ice > 0.5 ? pow(abs(cos(an * 3.0 + a)), 3.0) : 0.5 + 0.5 * sin(an * 11.0 + a * 30.0) * eNoise(vec2(an * 3.0, f));
            d = smin(d, length(w) - rad * (0.80 + 0.34 * arm * (1.0 - burst * 0.6)) - 60.0 * broken * burst * (1.0 - burst), 22.0);
        }
    }
    return min(max(d, whole), fell);
}

void main() {
    vec2 px = qt_TexCoord0 * size;
    float fall = clamp(p / 0.36, 0.0, 1.0);
    float spreadX = ease((p - 0.30) / 0.44), spreadY = ease((p - 0.36) / 0.44);
    vec2 mid = plate.xy + plate.zw * 0.5;
    float pool = plate.y + min(70.0, plate.w * 0.2);
    float head = mix(from.y, pool, ice > 0.5 ? ease(fall) : fall * fall);

    // The run from the bar: wide where it leaves, thin, and at last broken.
    float down = px.y - from.y, gone = smoothstep(0.46, 0.74, p);
    float wave = (rough(vec2(px.x * 0.004, px.y * 0.022 - p * 3.0) + seed) - 0.5);
    float thick = 4.0 + 15.0 * exp(-max(down, 0.0) / 14.0) + 5.0 * abs(wave);
    if (ice > 0.5) thick = 16.0 * (1.0 - clamp(down / max(1.0, head - from.y + 6.0), 0.0, 1.0)) + 3.0 + 3.0 * abs(wave);
    thick = thick * (1.0 - gone) - 2.0 * gone;
    float d = max(abs(px.x - from.x - wave * (ice > 0.5 ? 3.0 : 9.0)) - thick, max(-down, px.y - head));
    // Two lesser runs beside it, the same on both sides.
    float ax = abs(px.x - from.x);
    for (int n = 0; n < 3; n++) {
        float f = float(n), len = (26.0 + 30.0 * eHash(vec2(f, seed))) * sin(3.1416 * clamp(p / 0.62 - 0.08 * f, 0.0, 1.0));
        float x = abs(ax - 40.0 - 36.0 * f), u = clamp(down / max(len, 1.0), 0.0, 1.0);
        float w = ice > 0.5 ? (9.0 - 1.5 * f) * pow(1.0 - u, 0.7) - 0.5 : 1.6 + 10.0 * exp(-max(down, 0.0) / 7.0) * step(1.0, len);
        float run = max(x - w, max(-down, down - len));
        if (ice < 0.5) run = smin(run, max(length(vec2(x, (down - len) * 0.8)) - min(5.5 - f, len * 0.3), -down), 6.0);
        d = min(d, run + (len < 2.0 ? 9.0 : 0.0));
    }
    // The drop at its end, and the pool it becomes.
    d = smin(d, length((px - vec2(from.x, head)) * vec2(1.0, ice > 0.5 ? 0.45 : 0.8)) - 13.0 * smoothstep(0.02, 0.2, p) * (1.0 - gone), 14.0);
    if (p > 0.28) {
        vec2 c = vec2(mid.x, mix(pool, mid.y, spreadY)), hs = mix(vec2(8.0, 5.0), plate.zw * 0.5, vec2(spreadX, spreadY));
        vec2 q = abs(px - c) - hs;
        float box = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0);
        // Mirrored left and right, so it lands evenly.
        float edge = rough(vec2(abs(px.x - mid.x), px.y) * 0.021 + seed + vec2(p, -p));
        float amp = (ice > 0.5 ? 58.0 : 74.0) * spreadX * (1.0 - smoothstep(0.45, 1.0, spreadY));
        // Never more than the pool is deep, so it does not tear.
        amp = min(amp, 1.5 * hs.y);
        float ragged = box - (edge - 0.52) * amp;
        d = smin(d, ragged, 16.0 * (1.0 - gone) + 1.0);
        // Thrown drops (splinters of ice).
        for (int n = 0; n < 9; n++) {
            float f = float(n), a = eHash(vec2(f, seed + 5.0)), b = eHash(vec2(f, seed + 9.0));
            float go = clamp((p - 0.32 - 0.06 * b) / 0.5, 0.0, 1.0);
            vec2 at = vec2((0.16 + 0.42 * a) * plate.z * ease(go), (pool - 20.0) - plate.y + (b * 1.1 - 0.35) * plate.w * go + 130.0 * go * go - 90.0 * go);
            vec2 r = vec2(abs(px.x - mid.x), px.y - plate.y) - at;
            float rad = (3.0 + 6.0 * b) * (1.0 - go) * step(0.001, go);
            if (ice > 0.5) r = turn(r, a * 6.28 + go * 3.0) * vec2(1.9, 0.6);
            float drop = (ice > 0.5 ? abs(r.x) + abs(r.y) : length(r)) - rad;
            d = go > 0.001 && go < 1.0 ? min(d, drop) : d;
        }
    }

    if (way > 0.5) {
        d = other(px);
        // The last of it closes wherever it was still open.
        if (p > 0.6) d = min(d, box(px, mid, plate.zw * 0.5) + 60.0 * (1.0 - smoothstep(0.60, 0.72, p)));
    }

    float body = clamp(0.5 - d, 0.0, 1.0), depth = max(-d, 0.0);
    float leave = 1.0 - smoothstep(0.86, 1.0, p);
    vec3 col = paper.rgb;
    if (ice > 0.5) {
        float crack = facet(vec2(abs(px.x - mid.x), px.y) * 0.035 + seed);
        float vein = smoothstep(0.035, 0.0, abs(fract(crack * 5.0) - 0.5)) * exp(-depth / 90.0);
        vec3 cold = ink.rgb * vec3(0.62, 0.82, 1.0);
        col = mix(paper.rgb, cold, 0.10 + 0.22 * exp(-depth / 16.0) + 0.10 * crack) + cold * 0.35 * vein;
    } else {
        // Lines of the graver following its edge inward.
        col = mix(paper.rgb, ink.rgb, 0.42 * burin(depth + 3.0 * eNoise(px * 0.03), 4.0, 0.62 * exp(-depth / 30.0)));
    }
    float rim = clamp(1.0 - abs(d + 1.0), 0.0, 1.0);
    col = mix(col, ice > 0.5 ? vec3(0.95, 0.99, 1.0) : mix(ink.rgb, accent.rgb, smoothstep(0.55, 0.25, p)), rim * 0.85);
    vec4 o = vec4(col * body, body);
    // A light on the crest of the wave as it goes out.
    o.rgb += (ice > 0.5 ? ink.rgb : accent.rgb) * exp(-max(d, 0.0) / 9.0) * step(0.0, d) * 0.22 * sin(3.1416 * clamp(p, 0.0, 1.0));

    // The season, thrown up both sides and drifting down.
    float any = max(max(season.x, season.y), max(season.z, season.w));
    if (any > 0.01 && p > 0.30) for (int n = 0; n < 12; n++) {
        float f = float(n), a = eHash(vec2(f, seed + 21.0)), b = eHash(vec2(f, seed + 33.0));
        float go = clamp((p - 0.31) / 0.69, 0.0, 1.0), e = ease(go);
        vec2 at = vec2((n < 6 ? -1.0 : 1.0) * (0.12 + 0.48 * a) * plate.z * e, plate.y + 20.0 - (40.0 + 130.0 * b) * sin(2.4 * e) + 190.0 * b * go * go);
        vec2 r = vec2(px.x - mid.x, px.y) - at;
        if (length(r) > 20.0) continue;
        r = turn(r, a * 6.28 + go * (4.0 + 4.0 * b)) * vec2(1.0, 1.0 / (0.45 + 0.55 * abs(cos(go * 7.0 + a * 6.0))));
        float show = smoothstep(0.0, 0.08, go) * (1.0 - smoothstep(0.7, 1.0, go));
        o = over(o, mix(mix(ink.rgb, accent.rgb, 0.45), ink.rgb, 0.4 * b), clamp(0.5 - petal(r, 6.0), 0.0, 1.0) * season.x * show);
        o = over(o, mix(paper.rgb, ink.rgb, 0.6 + 0.2 * step(0.0, r.x)), clamp(0.5 - leaf(r, 6.5), 0.0, 1.0) * season.y * show);
        o = over(o, fire.rgb * (0.75 + 0.35 * b) * (1.0 - 0.4 * veins(r)), clamp(0.5 - maple(r, 10.0), 0.0, 1.0) * season.z * show);
        o = over(o, vec3(0.97), clamp(0.5 - (length(r) - 2.0 - 3.0 * b), 0.0, 1.0) * season.w * show);
    }
    fragColor = o * leave * qt_Opacity;
    fragColor.rgb = shifted(fragColor.rgb, shift);
}
