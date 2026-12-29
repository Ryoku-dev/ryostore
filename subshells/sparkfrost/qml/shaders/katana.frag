#version 440
#extension GL_GOOGLE_include_directive : require
// A katana and its scabbard, painted once, large, and kept as a picture for
// lockslash.frag to swing. Upper half: the sword, pommel at the left, point
// at the right, edge down. Lower half: the scabbard, lying the same way.
// Lengths are shares of the sword's. Premultiplied.
#ifndef SQ_
#define SQ_
// pow() of a negative number is undefined, and some cards take that at its word.
float sq(float x) { return x * x; }
float qu(float x) { x *= x; return x * x; }
#endif

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;      // px of the whole picture; its width is one sword
    vec4 accent;
    vec4 gold;
    vec4 shift;     // shift.glsl
};
#include "shift.glsl"

float hash21(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}
float noise(vec2 p) {
    vec2 i = floor(p), f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), u.x),
               mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), u.x), u.y);
}
float fbm(vec2 p) {
    float v = 0.0, a = 0.5;
    for (int i = 0; i < 5; i++) { v += a * noise(p); p = p * 2.03 + 5.7; a *= 0.5; }
    return v;
}
float e;    // a pixel
float cov(float d) { return clamp(0.5 - d / e, 0.0, 1.0); }
vec4 over(vec4 o, vec3 c, float a) { return vec4(c * a, a) + o * (1.0 - a); }
float box(vec2 p, vec2 b, float r) { vec2 d = abs(p) - b + r; return length(max(d, vec2(0.0))) + min(max(d.x, d.y), 0.0) - r; }
// Light on a rod: h -1 (top) .. 1 (foot).
float rod(float h) { return 0.16 + 0.95 * pow(max(0.0, 1.0 - abs(h + 0.42) * 1.25), 1.6) + 0.18 * sq(max(0.0, 1.0 - abs(h - 0.78) * 4.0)); }

// The curve of the sword: how far its middle lies under the straight. The
// edge is on the outer side of it, so the point rises.
float sori(float x) { return 0.010 - 0.105 * (x - 0.42) * (x - 0.42) * (x > 0.42 ? 1.0 : 0.65); }

vec3 goldOf(float l, vec2 p) { return mix(vec3(0.20, 0.12, 0.035), mix(gold.rgb, vec3(1.0, 0.84, 0.50), 0.55), clamp(l, 0.0, 1.0)) + vec3(1.0, 0.92, 0.70) * smoothstep(0.95, 1.5, l) + 0.06 * (noise(p * 900.0) - 0.5); }

vec4 sword(vec2 q) {
    vec2 p = vec2(q.x, q.y - sori(q.x));
    vec4 o = vec4(0.0);

    // ── Blade
    {
        float x = p.x, u = (x - 0.268) / 0.732;
        float back = -0.0165 + 0.0035 * u, foot = 0.0165 - 0.0022 * u;
        float tip = clamp((x - 0.950) / 0.050, 0.0, 1.0);
        float edge = mix(foot, back, 1.0 - sqrt(max(0.0, 1.0 - tip * tip)));
        float d = max(max(back - p.y, p.y - edge), max(0.255 - x, x - 1.0));
        float h = clamp((p.y - back) / (foot - back), 0.0, 1.0);
        float he = clamp((p.y - back) / max(1e-4, edge - back), 0.0, 1.0);
        // The ridge runs to the point by a bend at the yokote.
        float ridge = mix(0.36, 0.10, tip * tip);
        // What a polished blade mirrors: long soft bands.
        float bands = 0.5 + 0.5 * sin(x * 15.0 + 1.3 * sin(x * 6.0) + h * 1.4);
        float slow = noise(vec2(x * 7.0, h * 1.2 + 4.0));
        // Upper flat: burnished, dark.
        vec3 up = mix(vec3(0.075, 0.085, 0.105), vec3(0.40, 0.44, 0.50), bands * bands * 0.75) * (0.75 + 0.5 * slow);
        up *= 0.93 + 0.12 * noise(vec2(x * 60.0, h * 700.0));
        // The groove.
        float gx = smoothstep(0.285, 0.300, x) * smoothstep(0.900, 0.880, x);
        float gh = (h - 0.195) / 0.075;
        if (abs(gh) < 1.0) {
            float hollow = gh * 0.5 + 0.5;
            up = mix(up, mix(vec3(0.030, 0.034, 0.044), vec3(0.62, 0.67, 0.74), pow(hollow, 2.2)) * (0.65 + 0.5 * bands), gx);
        }
        up += vec3(0.55, 0.60, 0.68) * exp(-sq((abs(gh) - 1.0) * 9.0)) * 0.30 * gx;
        // Lower flat: the steel's own grain, like wood.
        vec2 gr = vec2(x * 26.0, h * 9.0);
        gr += 1.3 * vec2(noise(gr * 0.7 + 3.0), noise(gr * 0.7 + 8.0));
        float grain = abs(fract(fbm(gr) * 7.0) - 0.5) * 2.0;
        vec3 low = mix(vec3(0.28, 0.31, 0.36), vec3(0.54, 0.58, 0.64), 0.55 * (1.0 - bands) + 0.45 * slow);
        low += (grain - 0.5) * 0.060;
        // The temper line: cloves in groups, with legs down to the edge and a
        // bright mist along them.
        float cl = noise(vec2(x * 24.0, 2.0)), w = x * 118.0 + 5.0 * noise(vec2(x * 17.0, 9.0));
        float line = 0.735 - 0.105 * cl * pow(abs(sin(w)), 0.75) - 0.030 * noise(vec2(x * 210.0, 5.0));
        line = mix(line, 0.80, tip);
        float below = he - line;
        vec3 hard = vec3(0.80, 0.84, 0.88) + 0.10 * (noise(vec2(x * 420.0, h * 60.0)) - 0.5);
        hard -= 0.16 * smoothstep(0.45, 0.95, noise(vec2(x * 170.0, 3.0))) * smoothstep(0.20, 0.0, below);
        vec3 steel = mix(low, hard, smoothstep(-0.018, 0.030, below));
        steel += vec3(0.90, 0.95, 1.0) * exp(-sq(below * 22.0)) * (0.30 + 0.35 * noise(vec2(x * 330.0, h * 90.0)));
        steel += vec3(0.7, 0.8, 0.95) * exp(-sq((below + 0.075) * 19.0)) * 0.10 * fbm(vec2(x * 90.0, h * 14.0));
        vec3 c = mix(up, steel, smoothstep(-0.010, 0.010, h - ridge));
        c += vec3(0.95, 0.98, 1.0) * exp(-sq((h - ridge) * 62.0)) * (0.45 + 0.5 * bands);
        // Back, and the cutting edge itself.
        c = mix(c, vec3(0.80, 0.84, 0.90) * (0.45 + 0.6 * bands), smoothstep(0.050, 0.030, h));
        c = mix(c, vec3(0.05), exp(-sq((h - 0.055) * 95.0)) * 0.55);
        c += vec3(1.0) * smoothstep(0.955, 1.0, he) * 0.55;
        // The point is polished apart from the rest.
        float yo = x - 0.950 - 0.004 * (h - 0.5);
        c = mix(c, c * 0.86 + 0.10, smoothstep(0.0, 0.002, yo) * step(ridge, h));
        c += vec3(0.95) * exp(-sq(yo * 1500.0)) * 0.55 * step(ridge, h);
        o = over(o, c, cov(d));
    }
    // ── Collar: gold foil, filed aslant
    {
        vec2 l = p - vec2(0.270, 0.0);
        float d = box(l - vec2(0.0, 0.0002), vec2(0.0150, 0.0182), 0.0014);
        float h = l.y / 0.0182;
        float file = 0.5 + 0.5 * sin((l.x * 1.0 + l.y * 0.6) * 2600.0);
        float c = rod(h) * (0.72 + 0.28 * file);
        vec3 g = goldOf(c, l);
        g = mix(g, goldOf(rod(h) * 1.15, l), step(0.0105, abs(l.x)));
        o = over(o, g, cov(d));
        o.rgb *= 1.0 - 0.5 * exp(-sq((abs(l.x) - 0.0105) * 2200.0)) * cov(d);
    }
    // ── Guard, seen a little from the front: iron, pierced, gold on the rim
    {
        vec2 l = p - vec2(0.2475, 0.0);
        for (int n = 0; n < 2; n++) {       // washers
            float s = n == 0 ? -1.0 : 1.0;
            float d = box(l - vec2(s * 0.0076, 0.0), vec2(0.0022, 0.0225), 0.002);
            o = over(o, goldOf(rod(l.y / 0.0225) * (0.8 + 0.2 * sin(l.y * 5000.0)), l), cov(d));
        }
        float th = 0.0046;
        // Its thickness, then the face.
        vec2 el = vec2(0.0125, 0.0440);
        float rim = length((l - vec2(th, 0.0)) / el), face = length(l / el);
        float dr = (rim - 1.0) * 0.0125, df = (face - 1.0) * 0.0125;
        float body = min(dr, max(max(abs(l.x - th * 0.5) - th * 0.5, 0.0), df - 0.0));
        o = over(o, mix(vec3(0.045, 0.040, 0.040), vec3(0.42, 0.37, 0.33), rod(l.y / 0.044) * 0.62) + 0.05 * (noise(l * 1500.0) - 0.5), cov(min(dr, body)));
        vec3 iron = mix(vec3(0.050, 0.046, 0.048), vec3(0.24, 0.22, 0.22), clamp(0.60 - l.y * 9.0 - l.x * 14.0, 0.0, 1.0));
        iron *= 0.78 + 0.45 * fbm(l * vec2(900.0, 420.0));
        // Pierced with a wheel of petals.
        float a = atan(l.x / el.x, l.y / el.y), pet = abs(sin(a * 4.0));
        float hole = max(0.52 - face, max(face - 0.80, 0.46 - pet));
        iron = mix(iron, vec3(0.008), smoothstep(0.02, -0.02, hole));
        iron += gold.rgb * exp(-sq(hole * 26.0)) * 0.55;
        iron = mix(iron, goldOf(1.05 - l.y * 14.0 + 0.3 * sin(a * 3.0), l), smoothstep(0.90, 0.925, face));
        o = over(o, iron, cov(df));
    }
    // ── Grip: ray skin under a silk braid
    {
        vec2 l = vec2(p.x - 0.1215, p.y);
        float half_ = 0.0190 - 0.0026 * cos(l.x * 24.0);
        float d = box(l, vec2(0.1130, half_), 0.004);
        float h = l.y / half_;
        // Skin: close grains of all sizes, pale.
        vec2 g = l * 620.0;
        vec2 gi = floor(g);
        float bead = 1.0;
        for (int y = -1; y <= 1; y++)
            for (int x = -1; x <= 1; x++) {
                vec2 n = gi + vec2(float(x), float(y));
                bead = min(bead, length(g - n - 0.5 - 0.3 * (vec2(hash21(n), hash21(n + 7.0)) - 0.5)) / (0.45 + 0.35 * hash21(n + 3.0)));
            }
        vec3 skin = mix(vec3(0.34, 0.30, 0.25), vec3(0.96, 0.92, 0.82), smoothstep(1.0, 0.1, bead)) * (0.45 + 0.75 * rod(h));
        vec3 c = skin;
        // Braid: two bands cross on every diamond; the upper one changes.
        float P = 0.0208, u = l.x / P, cell = floor(u), fu = fract(u) - 0.5;
        float dia = abs(fu) * 2.0 + abs(h) * 0.98;           // 0 in a diamond's middle .. 1 on the crossing lines
        float in_ = smoothstep(0.49, 0.45, dia);
        float shade = clamp((dia - 0.46) / 0.54, 0.0, 1.0);
        float s = sign(fu * h);
        float thr = sin((l.x * s * 0.92 - l.y * 1.05) * 5200.0);
        float twill = sin((l.x * s * 0.92 + l.y * 1.05) * 2600.0);
        float round_ = 0.35 + 0.75 * sin(clamp(shade * 1.05, 0.0, 1.0) * 2.6 + 0.25);
        vec3 silk = mix(vec3(0.020, 0.018, 0.022), vec3(0.300, 0.265, 0.290), round_ * (0.62 + 0.24 * thr + 0.14 * twill)) * (0.55 + 0.95 * rod(h));
        // The knot in the middle, over and under in turn.
        float knot = exp(-sq((abs(fu) - 0.5) * 9.0) - sq(h * 3.2));
        silk *= 1.0 + 0.55 * knot * (mod(cell, 2.0) < 0.5 ? 1.0 : -0.4);
        c = mix(silk, c * (0.40 + 0.60 * smoothstep(0.47, 0.22, dia)), in_);
        // A gold ornament under the braid.
        for (int n = 0; n < 2; n++) {
            vec2 m = l - vec2(n == 0 ? -0.036 : 0.047, n == 0 ? 0.001 : -0.001);
            float an = atan(m.y, m.x * 0.62), md = length(m * vec2(0.62, 1.0)) - 0.0062 * (0.72 + 0.28 * abs(cos(an * 2.5)));
            vec3 mg = goldOf(0.75 - m.y * 95.0 + 0.45 * sin(an * 5.0) * smoothstep(0.0, 0.006, length(m)), m);
            c = mix(c, mg, cov(md) * max(in_, 0.35 * step(dia, 0.62)));
        }
        o = over(o, c, cov(d));
        // Fittings at both ends: dark alloy with gold waves.
        for (int n = 0; n < 2; n++) {
            vec2 m = l - vec2(n == 0 ? -0.1105 : 0.1065, 0.0);
            float w = n == 0 ? 0.0100 : 0.0078;
            float dd = box(m, vec2(w, 0.0202), n == 0 ? 0.0085 : 0.0016);
            vec3 k = mix(vec3(0.018, 0.016, 0.026), vec3(0.30, 0.28, 0.36), rod(m.y / 0.0202) * 0.75);
            float wave = abs(fract(length(vec2(fract(m.x * 105.0) - 0.5, fract(m.y * 90.0 + 0.5 * mod(floor(m.x * 105.0), 2.0)))) * 2.6) - 0.5);
            k = mix(k, goldOf(rod(m.y / 0.0202), m), smoothstep(0.17, 0.09, wave) * 0.85);
            k = mix(k, goldOf(rod(m.y / 0.0202) * 1.1, m), smoothstep(w - 0.0022, w - 0.0016, abs(m.x)));
            o = over(o, k, cov(dd));
        }
    }
    return o;
}

vec4 scabbard(vec2 q) {
    vec2 p = vec2(q.x, q.y - sori(q.x));
    vec4 o = vec4(0.0);
    vec2 l = p - vec2(0.6360, 0.0);
    float half_ = 0.0232 - 0.0022 * smoothstep(-0.36, 0.36, l.x);
    float d = box(l, vec2(0.3800, half_), 0.0060 + 0.012 * smoothstep(0.34, 0.38, l.x));
    float h = l.y / half_;
    // Black lacquer, many coats: deep, with one long hard light.
    vec3 c = vec3(0.016, 0.011, 0.012) + vec3(0.085, 0.030, 0.026) * pow(max(0.0, 1.0 - abs(h)), 0.7);
    c += vec3(0.95, 0.93, 0.92) * exp(-sq((h + 0.52) * 9.5)) * (0.55 + 0.35 * noise(vec2(l.x * 14.0, 1.0)));
    c += vec3(0.42, 0.24, 0.20) * exp(-sq((h - 0.74) * 9.0)) * 0.42;
    // Gold dust sown on it, thick toward the mouth, and maple leaves in it.
    float sown = smoothstep(0.30, -0.36, l.x) * 0.55 + 0.10;
    vec2 gi = floor(l * 1500.0);
    c = mix(c, goldOf(0.55 + 0.7 * hash21(gi + 3.0), l), step(1.0 - 0.17 * sown, hash21(gi)) * smoothstep(0.75, 0.35, length(fract(l * 1500.0) - 0.5)) * (0.45 + 0.55 * hash21(gi + 9.0)));
    for (int n = 0; n < 11; n++) {
        float f = float(n), h1 = hash21(vec2(f, 1.0)), h2 = hash21(vec2(f, 5.0));
        vec2 m = l - vec2(-0.31 + 0.061 * f + 0.022 * h1, (h2 - 0.5) * 0.026);
        float a0 = h1 * 6.28, co = cos(a0), si = sin(a0);
        m = vec2(co * m.x + si * m.y, co * m.y - si * m.x);
        float r = 0.0082 + 0.0060 * h2, a = atan(m.x, -m.y), k = abs(cos(2.5 * a));
        float dl = length(m) - r * (0.40 + 0.60 * k * (0.35 + 0.65 * k) + 0.07 * abs(cos(12.5 * a)) * (1.0 - k)) * (0.82 + 0.22 * cos(a));
        vec3 leaf_ = mix(goldOf(0.70 - m.y * 40.0, m), mix(accent.rgb, vec3(0.95, 0.30, 0.18), 0.3) * (0.75 - m.y * 26.0), step(0.52, hash21(vec2(f, 9.0))));
        leaf_ *= 1.0 - 0.45 * smoothstep(0.965, 1.0, k) * smoothstep(0.0, r * 0.4, length(m));
        c = mix(c, leaf_, cov(dl) * 0.95);
        c = mix(c, goldOf(1.0, m), exp(-sq(dl / 0.0007)) * 0.7);
    }
    // Horn at the mouth, gold at the foot.
    c = mix(c, vec3(0.05, 0.045, 0.045) + 0.42 * vec3(1.0, 0.95, 0.9) * sq(rod(h)) * 0.55, smoothstep(-0.3625, -0.3635, l.x));
    c = mix(c, goldOf(rod(h), l), exp(-sq((l.x + 0.3620) * 900.0)));
    float kj = smoothstep(0.3385, 0.3395, l.x);
    float wave = abs(fract(length(vec2(fract(l.x * 60.0) - 0.5, fract(l.y * 52.0 + 0.5 * mod(floor(l.x * 60.0), 2.0)))) * 2.6) - 0.5);
    c = mix(c, goldOf(rod(h) * (0.72 + 0.5 * smoothstep(0.2, 0.06, wave)), l), kj);
    o = over(o, c, cov(d));
    // The cord: through its knob, wound round, two ends hanging.
    vec3 red = mix(accent.rgb, vec3(0.82, 0.10, 0.09), 0.35);
    for (int n = 0; n < 6; n++) {
        vec2 m = l - vec2(-0.268 + 0.0068 * float(n), 0.0);
        m.x += m.y * 0.16;
        float dd = box(m, vec2(0.0031, half_ + 0.0016), 0.003);
        float r = m.x / 0.0031;
        o = over(o, red * (0.28 + 0.85 * (1.0 - r * r)) * (0.55 + 0.75 * rod(h)) * (0.82 + 0.26 * sin((m.y + m.x * 0.8) * 3800.0)), cov(dd));
    }
    for (int n = 0; n < 2; n++) {
        float f = float(n), len = 0.032 + 0.007 * f;
        vec2 m = l - vec2(-0.246 + 0.010 * f, half_);
        m.x += 0.0040 * sin(m.y * 95.0 + f * 1.7);
        float w = 0.0030 + 0.0026 * smoothstep(len - 0.010, len, m.y) ;
        float dd = max(abs(m.x) - w, max(-0.002 - m.y, m.y - len));
        float r = m.x / w, tassel = step(len - 0.009, m.y);
        o = over(o, red * (0.30 + 0.80 * (1.0 - r * r)) * mix(0.82 + 0.26 * sin((m.y + m.x) * 3800.0), 0.72 + 0.5 * noise(vec2(m.x * 3500.0, m.y * 60.0)), tassel), cov(dd));
    }
    {
        vec2 m = l - vec2(-0.2560, half_ - 0.001);
        o = over(o, goldOf(0.75 - m.y * 60.0, m), cov(box(m, vec2(0.0085, 0.0052), 0.004)));
    }
    return o;
}

void main() {
    e = 1.0 / size.x;
    vec2 q = vec2(qt_TexCoord0.x * 1.02 - 0.01, (qt_TexCoord0.y - 0.5) * size.y / size.x * 1.02);
    e *= 1.02;
    float h = size.y / size.x * 0.25 * 1.02;
    vec4 c = q.y < 0.0 ? sword(vec2(q.x, q.y + h)) : scabbard(vec2(q.x, q.y - h));
    fragColor = clamp(c, 0.0, 1.0) * qt_Opacity;
    fragColor.rgb = shifted(fragColor.rgb, shift);
}
