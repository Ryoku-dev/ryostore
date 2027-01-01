#version 440
#extension GL_GOOGLE_include_directive : require
// The dock's plate, cut by the same hand as the bar (barengrave.frag,
// frostbar.frag), the same picture on any edge of the screen: a sea in lines,
// the season's bough in from both corners, snow along the foot in winter; in
// the editions of ice icicles under the rim and crystals by the threads. The
// light stands behind the program under the pointer, else the one in front,
// and glides to the next: a red sun in the Ryoku edition, else a curtain of
// aurora. Left and right are one another's mirror. Premultiplied.
#ifndef SQ_
#define SQ_
float sq(float x) { return x * x; }
#endif

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;      // px on the screen
    float side;     // 0 bottom, 1 top, 2 left, 3 right
    float cut;      // px off the two corners away from the edge
    float t;
    float sun;      // px along the plate
    float lit;      // 0..1 how much of it there is
    float at;       // the pointer, px along the plate
    float hot;      // 0..1
    float bone;     // 1 the Ryoku edition
    float day;      // 1 the light mode
    float grain;
    float knot;     // px from an end to the thread before the programs
    float lamps;    // the string of lights of a feast, 0..1
    vec4 season;    // spring, summer, autumn, winter, 0..1
    vec4 ice;       // icicles, crystals, 0..1
    vec4 tint;
    vec4 tintTop;
    vec4 hair;
    vec4 rim;
    vec4 ink;
    vec4 fire;      // the light
    vec4 leaf_;     // blossom, berries
    vec4 warm;      // the maple
    vec4 dye;       // the wallpaper's colour on the bough, a its share
    vec4 seats;     // the programs: the first, one place, how many, an icon's px
};

#include "engrave.glsl"
#include "flora.glsl"

const vec3 WHITE = vec3(0.96, 0.985, 1.0);
// Screen px to one of the picture's: every edge is as fine as the screen.
float fine = 1.0;
float cov(float d) { return clamp(0.5 - d * fine, 0.0, 1.0); }
float lines(float q, float pitch, float bright) {
    float d = abs(fract(q / pitch) - 0.5) * pitch, w = clamp(bright, 0.0, 1.0) * pitch * 0.5;
    return clamp((w - d) * fine + 0.5, 0.0, 1.0) * smoothstep(0.02, 0.14, bright);
}
// Where the light is, seen from the bough: -1..1 along, and how strong there.
vec2 lamp = vec2(0.0);
float stick(vec2 p, vec2 a, vec2 b, float ra, float rb) {
    vec2 q = p - a, d = b - a;
    float k = clamp(dot(q, d) / dot(d, d), 0.0, 1.0);
    return length(q - d * k) - mix(ra, rb, k);
}
// As over the bar (barengrave.frag).
vec3 dyed(vec3 c) {
    if (dye.a < 0.01) return c;
    float hi = max(c.r, max(c.g, c.b)), lo = min(c.r, min(c.g, c.b));
    float sat = hi > 0.01 ? (hi - lo) / hi : 0.0;
    // Deepened: palettes are pale, and pale over red is mud.
    vec3 w = max(dye.rgb - 0.55 * min(dye.r, min(dye.g, dye.b)), vec3(0.0));
    w /= max(0.1, max(w.r, max(w.g, w.b)));
    return mix(c, w * hi, dye.a * mix(0.16, 0.86, smoothstep(0.12, 0.6, sat)));
}
// How high the bough runs at x.
float bough(float x) { return 5.6 + 1.1 * sin(x * 0.085) + 0.0011 * x * x; }

// The bough of the season, e from the corner in units of K px.
vec4 branch(vec4 under, vec2 e, float K) {
    vec4 o = vec4(0.0);
    e.y -= 0.6 * clamp(e.x / 78.0, 0.0, 1.0) * sin(t * 0.9 + e.x * 0.03);
    float by = bough(e.x);
    float d = max(abs(e.y - by) - mix(1.9, 0.45, clamp(e.x / 78.0, 0.0, 1.0)), e.x - 79.0);
    d = min(d, stick(e, vec2(4.0, 6.0), vec2(11.0, 15.0), 0.9, 0.35));
    d = min(d, stick(e, vec2(11.0, 15.0), vec2(9.5, 23.0), 0.4, 0.25));
    d = min(d, stick(e, vec2(58.0, 8.5), vec2(68.0, 19.0), 0.8, 0.35));
    d = min(d, stick(e, vec2(40.0, 7.0), vec2(50.0, 2.6), 0.7, 0.3));
    o = over(o, tint.rgb, clamp(2.2 - d * K, 0.0, 1.0) * 0.8);
    // Bark: lit along its back, dark underneath, rough across.
    float girth = mix(1.9, 0.45, clamp(e.x / 78.0, 0.0, 1.0)), back = clamp((by - e.y) / girth, -1.0, 1.0);
    float bark = (0.62 + 0.30 * back) * (0.80 + 0.35 * eNoise(vec2(e.x * 0.9, e.y * 2.6)));
    o = over(o, mix(ink.rgb * bark, fire.rgb, 0.45 * lamp.y * smoothstep(20.0, 78.0, e.x)), cov(d * K));
    if (season.w > 0.01) {
        // Snow in cushions that sag between the knots.
        float a1 = fract(e.x / 11.0) * 2.0 - 1.0, a2 = fract(e.x / 6.5 + 0.37) * 2.0 - 1.0;
        float pile = max((1.8 + 1.8 * eHash(vec2(floor(e.x / 11.0), 721.0))) * sqrt(max(0.0, 1.0 - a1 * a1)), (1.2 + 1.4 * eHash(vec2(floor(e.x / 6.5 + 0.37), 727.0))) * sqrt(max(0.0, 1.0 - a2 * a2)));
        pile = (pile + 0.8) * season.w * (1.0 - smoothstep(60.0, 79.0, e.x));
        float sn = max(max(by - 0.5 - pile - e.y, e.y - by - 0.4), e.x - 78.0);
        float lee = clamp((e.y - by + 0.5 + pile) / max(pile, 0.5), 0.0, 1.0);
        o = over(o, vec3(0.97) * (1.0 - 0.32 * lee * lee), cov(sn * K));
        // Red berries under a cap of their own.
        for (int n = 0; n < 2; n++) {
            vec2 c = n == 0 ? vec2(9.5, 24.5) : vec2(69.0, 20.5), g = e - c;
            if (dot(g, g) > 60.0) continue;
            for (int k = 0; k < 5; k++) {
                float f = float(k), a = f * 2.4 + float(n);
                vec2 q = g - vec2(cos(a), sin(a) * 0.9) * 1.5 * sqrt(f);
                float b = length(q) - 1.5 * season.w;
                o = over(o, tint.rgb, clamp(1.3 - b * K, 0.0, 1.0) * 0.7 * season.w);
                o = over(o, leaf_.rgb * (0.95 - 0.26 * clamp(q.y, -1.0, 1.5)), cov(b * K));
            }
            g.y += 2.5;
            o = over(o, vec3(0.96), cov(max(length(g * vec2(0.55, 1.0)) - 1.7 * season.w, g.y - 0.6) * K));
        }
    }
    if (season.x + season.y + season.z > 0.01) for (int n = 0; n < 8; n++) {
        float f = float(n), r = eHash(vec2(f, 601.0));
        vec2 c = n < 4 ? (n == 0 ? vec2(6.0, 8.0) : (n == 1 ? vec2(10.0, 23.0) : (n == 2 ? vec2(22.0, 5.0) : vec2(35.0, 9.0))))
            : (n < 6 ? (n == 4 ? vec2(51.0, 4.5) : vec2(60.0, 10.0)) : (n == 6 ? vec2(69.0, 20.0) : vec2(79.0, 12.0)));
        vec2 g = e - c;
        if (dot(g, g) > 190.0) continue;
        float tilt = (r - 0.5) * 2.4 + 0.12 * sin(t * (0.9 + r) + r * 9.0);
        vec2 fall = turn(vec2(0.9, 1.7), tilt), sky = turn(normalize(vec2(-0.5 + 1.2 * lamp.x * lamp.y, -0.85)), tilt);
        g = turn(g, tilt);
        if (season.x > 0.01) {
            // Five petals, each laid over the next: deep at the heart, pale at
            // the rim, the ones towards the light the brightest.
            float z = (4.3 + 1.9 * r) * season.x, b = blossom(g, z) * K, u = clamp(length(g) / z, 0.0, 1.0);
            o = over(o, tint.rgb * 0.5, 0.75 * exp(-max(blossom(g - fall, z), 0.0) * 0.9) * season.x);
            float a = atan(g.x, -g.y) * 0.7957747, m = fract(a + 0.5) - 0.5;
            float face = 0.5 + 0.5 * dot(g / max(length(g), 0.01), sky), fold = (1.0 - smoothstep(0.24, 0.50, m)) * (0.86 + 0.14 * smoothstep(0.0, 0.16, abs(m)));
            vec3 pale = mix(ink.rgb, vec3(1.0), 0.70), c = mix(leaf_.rgb * 0.80, mix(leaf_.rgb, pale, 0.72), smoothstep(0.12, 0.95, u));
            c *= mix(0.68, 1.0, fold) * (0.86 + 0.26 * face);
            c = mix(c, fire.rgb, 0.40 * lamp.y * smoothstep(0.4, 1.0, face) * smoothstep(0.4, 1.0, u));
            o = over(o, c, cov(b) * season.x);
            // Its heart, and the stamens standing round it.
            float n5 = fract(a * 1.6) - 0.5, st = length(vec2(n5 * 0.785 * length(g), length(g) - z * 0.36));
            o = over(o, leaf_.rgb * 0.52, cov((length(g) - z * 0.15) * K) * season.x);
            o = over(o, mix(vec3(1.0, 0.90, 0.62), pale, 0.3), cov((st - 0.30) * K) * 0.9 * season.x);
        }
        if (season.y > 0.01) for (int k = 0; k < 2; k++) {
            vec2 q = turn(g, k == 0 ? 0.9 : -0.7) - vec2(0.0, 4.4);
            float z = (4.6 + 1.6 * r) * season.y, l = leaf(q, z) * K;
            o = over(o, tint.rgb * 0.5, clamp(1.9 - l * 0.7, 0.0, 1.0) * 0.6 * season.y);
            // Folded along the middle, one half in the light.
            float rib = smoothstep(0.55, 0.75, fract((q.y - abs(q.x) * 0.8) * 0.62)), mid_ = cov((abs(q.x) - 0.16) * K);
            vec3 c = mix(tint.rgb, ink.rgb, 0.46 + 0.36 * smoothstep(-0.25, 0.25, q.x) - 0.13 * rib + 0.10 * clamp(-q.y / z, -1.0, 1.0));
            o = over(o, mix(mix(c, ink.rgb, 0.7 * mid_), fire.rgb, 0.25 * lamp.y), cov(l) * season.y);
        }
        if (season.z > 0.01) {
            float z = (5.8 + 2.4 * r) * season.z, b = maple(g, z) * K;
            o = over(o, tint.rgb * 0.5, 0.75 * exp(-max(maple(g - fall, z), 0.0) * 0.9) * season.z);
            // Each lobe folded along its vein, the tips turned to the light.
            float m = fract(atan(g.x, -g.y) * 0.7957747 + 0.5) - 0.5, face = 0.5 + 0.5 * dot(g / max(length(g), 0.01), sky);
            vec3 c = warm.rgb * (0.66 + 0.40 * r) * mix(0.80, 1.12, smoothstep(-0.05, 0.05, m)) * (0.78 + 0.34 * face);
            c = mix(c, warm.rgb + vec3(0.30, 0.22, 0.10), 0.55 * smoothstep(0.35, 1.0, length(g) / z) * face);
            o = over(o, c * (1.0 - 0.38 * veins(g)), cov(b) * season.z);
        }
    }
    o.rgb = o.a > 0.003 ? dyed(o.rgb / o.a) * o.a : o.rgb;
    o += under * (1.0 - o.a);
    if (lamps > 0.01) {
        // Lights along it, each in its turn.
        float i = floor(e.x / 9.0), z = fract(e.x / 9.0) * 2.0 - 1.0, in_ = step(-1.0, e.x) * step(e.x, 72.0) * lamps;
        o = over(o, mix(tint.rgb, ink.rgb, 0.55), clamp(0.9 - abs(e.y - by - 1.2 - 2.6 * (1.0 - z * z)) * K, 0.0, 1.0) * in_);
        vec2 b = vec2(e.x - (i + 0.5) * 9.0, e.y - bough((i + 0.5) * 9.0) - 5.6);
        float hue = i - 4.0 * floor(i / 4.0);
        vec3 c = hue < 0.5 ? vec3(1.0, 0.30, 0.24) : (hue < 1.5 ? vec3(1.0, 0.80, 0.34) : (hue < 2.5 ? vec3(0.36, 0.88, 0.50) : vec3(0.42, 0.72, 1.0)));
        float glow = 0.5 + 0.5 * sin(t * 1.4 + hue * 1.5708), bd = length(b * vec2(1.25, 0.9)) - 1.5;
        o = over(o, c, 0.5 * glow * exp(-max(bd, 0.0) / 2.6) * in_);
        o = over(o, mix(c * 0.55, mix(c, vec3(1.0), 0.35), glow), cov(bd * K) * in_);
    }
    return o;
}
// Icicles under the rim, `cell` px apart.
vec4 icicles(vec4 o, vec2 p, float cell, float most, float seed, vec3 cold, float a) {
    float i = floor(p.x / cell), r = eHash(vec2(i, seed)), r2 = eHash(vec2(i, seed + 4.0));
    float len = most * (0.25 + 0.75 * r * r), dx = p.x - (i + 0.5 + 0.3 * (r2 - 0.5)) * cell, u = clamp(p.y / len, 0.0, 1.0);
    float w = cell * (0.13 + 0.05 * r2) * (0.10 + 0.90 * pow(1.0 - u, 0.85)) + 1.6 * exp(-p.y / 1.5);
    float in_ = cov(max(abs(dx) - w, p.y - len)), s = clamp(dx / max(w, 0.4), -1.0, 1.0);
    if (in_ <= 0.0) return o;
    vec3 c = mix(cold * 0.62, tint.rgb, 0.7 * (1.0 - s * s)) + cold * 0.30 * smoothstep(0.25, 0.95, s);
    c = mix(c, WHITE, 0.9 * exp(-sq((s + 0.52) * 3.4)));
    c = mix(c, WHITE, 0.45 * u * u + 0.7 * exp(-sq((u - fract(t * 0.09 + r * 5.0) * 4.0) * 5.0)));
    return over(o, c, in_ * a * step(0.14, r2));
}
// A crystal: p from the middle of its foot, y up.
vec4 crystal(vec4 o, vec2 p, float w, float h, float lean, vec3 cold, float a) {
    p.x -= p.y * lean;
    float roof = h - abs(p.x - w * 0.3) / w * 0.34 * h, d = max(abs(p.x) - w, max(p.y - roof, -p.y)), in_ = cov(d);
    o = over(o, tint.rgb * 0.5, clamp(1.9 - d, 0.0, 1.0) * (1.0 - in_) * 0.6 * a * step(-1.0, p.y));
    // Three faces and a cut top; the light behind goes through the thin ones.
    float r1 = -w * 0.34, r2 = w * 0.42, v = clamp(p.y / h, 0.0, 1.0);
    if (in_ <= 0.0) return o;
    float lit_ = mix(mix(0.40, 0.88, smoothstep(r1 - 0.3, r1 + 0.3, p.x)), 0.20, smoothstep(r2 - 0.3, r2 + 0.3, p.x));
    float top = smoothstep(-0.4, 0.4, p.y - roof + h * 0.20 - abs(p.x - r1) * 0.5);
    vec3 c = mix(tint.rgb, cold, lit_ * (0.42 + 0.58 * v));
    c += cold * 0.30 * exp(-sq((v - 0.35 - 0.25 * p.x / w) * 5.0)) * lit_;       // a flaw inside
    c = mix(c, mix(cold, WHITE, 0.55), 0.62 * top);
    c = mix(c, mix(fire.rgb, WHITE, 0.25), (0.20 + 0.35 * v) * lamp.y * lit_);
    c = mix(c, WHITE, clamp(0.75 * cov(abs(p.x - r1) - 0.22) + 0.35 * cov(abs(p.x - r2) - 0.15) + 0.65 * cov(abs(d + 0.45) - 0.3) * step(p.x, r2) + 0.55 * (1.0 - smoothstep(0.0, 3.0, p.y)), 0.0, 1.0));
    return over(o, c, in_ * a);
}

void main() {
    // Along the plate, and away from its outer rim towards the screen's edge.
    vec2 uv = qt_TexCoord0, p, s;
    fine = clamp(1.0 / max(fwidth(uv.y) * size.y, 0.05), 0.5, 4.0);
    if (side < 1.5) {
        s = size;
        p = vec2(uv.x, side < 0.5 ? uv.y : 1.0 - uv.y) * s;
    } else {
        s = size.yx;
        p = vec2(uv.y, side < 2.5 ? 1.0 - uv.x : uv.x) * s;
    }
    float ax = abs(p.x - s.x * 0.5), end = s.x * 0.5 - ax, D = s.y;
    float d = max(max(-end, -p.y), p.y - D);
    d = max(d, (cut - (end + p.y)) * 0.70710678);
    d = max(d, (cut * 0.45 - (end + D - p.y)) * 0.70710678);
    float fill = cov(d);
    if (fill <= 0.0) {
        fragColor = vec4(0.0);
        return;
    }
    float deep = max(-d, 0.0);
    vec4 o = mix(tintTop, tint, smoothstep(0.0, 0.6, p.y / D));
    o.rgb = clamp(o.rgb + (eHash(floor(p)) - 0.5) * grain * 0.10 * o.a, 0.0, o.a);
    float K = D / 66.0, sx = p.x - sun, low = smoothstep(0.0, D, p.y);
    lamp = vec2(sign(p.x - s.x * 0.5) * -clamp((sun - p.x) / (D * 1.5), -1.0, 1.0), lit * exp(-abs(sx) / (D * 0.9)));
    // Where a program stands: the sea is still and dark about it.
    float seat = clamp(floor((p.x - seats.x) / seats.y), 0.0, max(seats.z - 1.0, 0.0)), half_ = seats.w * 0.5;
    vec2 icon = vec2(p.x - seats.x - (seat + 0.5) * seats.y, p.y - D * 0.5 + 3.0), off = max(abs(icon) - half_ + 5.0, 0.0);
    float stand = step(0.5, seats.z) * exp(-dot(off, off) / 70.0), foot = step(0.5, seats.z) * exp(-sq(icon.x / (half_ * 0.80)) - sq((icon.y - half_ - 1.5) / 3.2));

    // The sea, as in the bar: slow swells, a line as wide as the place is
    // bright. The light opens it and draws rings in it.
    float R = D * 0.45;
    vec2 q = vec2(sx, p.y - D * 0.5);
    float e = length(q) - R, h = q.y / R;
    // Mirrored, and rounded in the middle, where the halves meet.
    float mx = sqrt(ax * ax + 900.0);
    float swell = 2.2 * sin(mx * 0.030 - t * 0.40) + 1.3 * sin(mx * 0.071 + t * 0.55 + p.y * 0.05) + 2.4 * (eNoise(vec2(mx * 0.034 - t * 0.12, p.y * 0.05)) - 0.5);
    float y = p.y + swell * (0.4 + 0.6 * low);
    float near = lit * exp(-max(e, 0.0) / (R * 0.62));
    float road = lit * low * exp(-sq(sx / (R * 1.1)));
    float touch = hot * exp(-sq((p.x - at) / 60.0));
    float wide = 0.13 + 0.20 * low + 0.20 * eNoise(vec2(mx * 0.02 + t * 0.05, y * 0.09)) + 0.26 * near + 0.20 * road + 0.14 * touch;
    wide *= 1.0 - 0.55 * stand * (1.0 - near);
    wide *= 1.0 - (bone > 0.5 ? 0.62 : 0.0) * near * smoothstep(1.0, 6.0, e) * smoothstep(-0.2, 1.0, sin(e * 0.55 - t * 1.3));
    float line = lines(y, 3.0, wide) * smoothstep(1.0, 3.0, deep);
    vec3 glow = bone > 0.5 ? fire.rgb : mix(fire.rgb, WHITE, 0.35);
    if (bone > 0.5) {
        o.rgb += fire.rgb * lit * 0.26 * exp(-max(e, 0.0) / (R * 0.5)) * step(0.0, e) * o.a;
        o = over(o, mix(ink.rgb, fire.rgb, clamp(near * 0.95 + road * 0.5, 0.0, 1.0)), line * (0.36 + 0.44 * near));
        // The sun, its bars drifting down it, wider towards the foot.
        float open = 0.06 + 0.36 * clamp(h * 0.5 + 0.5, 0.0, 1.0), n = 3.5;
        float slat = clamp((abs(fract((h + 1.0) * n - t * 0.12) - 0.5) * 2.0 - open) * R / n * 0.5 * fine + 0.5, 0.0, 1.0);
        o = over(o, min(fire.rgb * (1.0 + 0.18 * (0.5 - 0.5 * h)), vec3(1.0)), cov(e) * slat * lit * 0.95);
    } else {
        float by = exp(-sq(sx / (D * 0.80))) * lit;
        o = over(o, mix(ink.rgb, glow, clamp(by + road * 0.4, 0.0, 1.0)), line * (0.34 + 0.22 * by));
        // The aurora: two curtains hung in folds, each a bright hem with rays
        // going up from it, seen through one another.
        if (by > 0.004) for (int n = 0; n < 2; n++) {
            float f = float(n), x = sx * (1.0 - 0.18 * f) + 7.0 * sin(sx * 0.035 + t * (0.31 - 0.5 * f) + f * 2.0);
            float hem = D * (0.86 - 0.20 * f) + 5.0 * sin(sx * 0.055 - t * 0.35 + f * 2.6) + 3.0 * sin(sx * 0.13 + t * 0.5 + f), up = (hem - p.y) / (D * (0.95 - 0.2 * f));
            float ray = 0.30 + 0.70 * eNoise(vec2(x * 0.20 + f * 31.0, t * 0.35)) * (0.55 + 0.9 * eNoise(vec2(x * 0.62 + f * 17.0, t * 0.6)));
            float veil = smoothstep(-0.035, 0.03, up) * exp(-max(up, 0.0) * (1.9 - 0.8 * ray)) * ray, seam = exp(-sq((hem - p.y - 1.0) / 1.5));
            vec3 c = mix(mix(glow, WHITE, 0.45 * seam), mix(fire.rgb, vec3(0.62, 0.50, 1.0), 0.65), smoothstep(0.10, 0.85, up));
            if (day > 0.5) c = mix(c, fire.rgb, 0.6);
            o = over(o, c, clamp(veil * 0.95 + seam * 0.50 * ray, 0.0, 1.0) * by * (0.92 - 0.30 * f));
        }
    }

    // Its shadow on the water, a bright thread where it touches.
    o.rgb *= 1.0 - mix(0.72, 0.26, day) * foot * (1.0 - near);
    o = over(o, mix(ink.rgb, glow, near), 0.40 * exp(-sq(icon.x / (half_ * 0.62))) * cov(abs(icon.y - half_ - 4.2) - 0.35) * step(0.5, seats.z) * (1.0 - season.w));
    // The plate has a thickness: a lit lip along the top, a dark one below.
    o.rgb += mix(ink.rgb, glow, clamp(near * 2.0, 0.0, 1.0)) * (0.16 + 0.30 * near) * exp(-max(deep - 1.6, 0.0) * 0.55) * (1.0 - smoothstep(0.0, D * 0.5, p.y)) * o.a * (1.0 - 0.6 * day);
    o.rgb *= 1.0 - mix(0.45, 0.14, day) * exp(-deep * 0.35) * smoothstep(D * 0.6, D, p.y);

    // The foot: drifts in winter, high in the corners and low under the
    // programs, where the lights of their windows are.
    vec3 cold = mix(ink.rgb, vec3(0.56, 0.79, 0.97), 0.24);
    if (season.w > 0.01 && p.y > D - 17.0 * K) for (int n = 0; n < 2; n++) {
        float f = float(n), x = ax + f * 137.0;
        float hill = (n == 0 ? 2.6 + 5.0 * eNoise(vec2(x / 41.0, 311.0)) : 0.6 + 5.0 * eNoise(vec2(x / 30.0, 313.0))) + eNoise(vec2(x / 11.0, 317.0 + f));
        hill *= K * mix(0.40, 1.15, (1.0 - smoothstep(14.0, knot + 34.0, end))) * season.w;
        float down = p.y - (D - 1.0 - hill), shade = lines(down - 1.0, 2.6, clamp(0.96 - down * (n == 0 ? 0.11 : 0.065), 0.25, 1.0));
        vec3 snow = mix(mix(tint.rgb, ink.rgb, 0.12), n == 0 ? ink.rgb * 0.86 : vec3(0.95), max(shade, clamp(2.6 - down, 0.0, 1.0)));
        o = over(o, tint.rgb, clamp(down + 1.8, 0.0, 1.0) * 0.6);
        o = over(o, mix(snow, snow * glow, 0.55 * clamp(road, 0.0, 1.0)), clamp(down + 0.5, 0.0, 1.0));
    }
    if (ice.y > 0.01 && end < knot + 24.0) {
        // Crystals about the foot of the thread.
        vec2 c = vec2(end - knot, D - 1.0 - p.y) / K;
        o = crystal(o, c - vec2(-7.0, 0.0), 1.9, 9.0, -0.30, cold, ice.y);
        o = crystal(o, c - vec2(7.0, 0.0), 1.9, 9.0, 0.30, cold, ice.y);
        o = crystal(o, c - vec2(-3.4, 0.0), 2.4, 14.5, -0.14, cold, ice.y);
        o = crystal(o, c - vec2(3.6, 0.0), 2.3, 12.5, 0.15, cold, ice.y);
    }
    if (ice.x > 0.01 && p.y < 15.0 * K) {
        // Under the rim: short over the programs, longer towards the ends.
        float most = mix(4.5, 11.0, (1.0 - smoothstep(20.0, knot + 50.0, end))) * K;
        o = icicles(o, vec2(end + 3.0, p.y - 0.5), 7.0, most * 0.7, 3.0, cold * 0.7, 0.8 * ice.x);
        o = icicles(o, vec2(end, p.y - 0.5), 13.0, most, 23.0, cold, ice.x);
    }
    if (dot(season, vec4(1.0)) > 0.01 && end < 96.0 * K && p.y < 36.0 * K) o = branch(o, vec2(end, p.y) / K, K);
    // Now and then something glints.
    vec2 cell = vec2(27.0, 15.0), id = floor(p / cell);
    if (eHash(id + 21.0) < 0.4) {
        vec2 z = abs(p - (id + 0.25 + 0.5 * vec2(eHash(id + 3.0), eHash(id + 9.0))) * cell);
        float tw = pow(max(0.0, sin(t * (0.4 + eHash(id + 13.0)) + 40.0 * eHash(id + 17.0))), 14.0);
        o = over(o, vec3(1.0), tw * clamp(1.2 - min(z.x, z.y) * 1.5, 0.0, 1.0) * clamp(1.0 - max(z.x, z.y) / 3.6, 0.0, 1.0) * 0.8 * (1.0 - day));
    }

    // The outline; over the light it is lit.
    float edge = cov(abs(d + 0.8) - 0.6), top = 1.0 - smoothstep(0.0, cut + 6.0, p.y);
    float gleam = exp(-abs(sx) / (D * 0.75)) * lit;
    o = over(o, hair.rgb / max(hair.a, 0.01), edge * hair.a * (0.55 + 0.35 * top));
    o = over(o, bone > 0.5 ? fire.rgb : mix(fire.rgb, vec3(1.0), 0.45 * (1.0 - day)), edge * top * gleam);
    // Two short strokes by the cuts, as on the plates' corners.
    float mark = cov(abs(d + 1.2) - 1.1) * step(p.y, cut + 7.0) * step(end, cut + 13.0);
    o = over(o, bone > 0.5 ? fire.rgb : ink.rgb, mark * 0.9);
    fragColor = o * fill * qt_Opacity;
}
