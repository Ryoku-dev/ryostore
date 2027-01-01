#version 440
#extension GL_GOOGLE_include_directive : require
// The sound as a scene, in five themes, over a line:
//   0 ice     crystals grow from the line and shine on the beat
//   1 aurora  ribbons of light that swell with their part of the sound
//   2 ember   a gold comb with flames on its teeth, and sparks
//   3 astral  metal stars strung on a thread the sound bends
//   4 print   a sea cut in copper, the sun over it (the Ryoku edition's)
// The bass sits at one end (or the middle); every beat runs out from it as
// a wave of light. Without sound it breathes low. Output is premultiplied.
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
    vec2 size;      // px
    float cy;       // the line, px from the top
    float up;       // px of room above it
    float down;     // px of room under it
    float t;
    float theme;
    float side;     // where the bass is: 0 left, 1 right, 2 the middle
    float act;      // 0 at rest .. 1 with sound
    float bass;
    float beat;     // how far the last beat has run, 0..1; below 0, none
    float glow;     // the beat's strength
    float fade;     // px each end fades over
    vec4 l0; vec4 l1; vec4 l2; vec4 l3;   // sixteen bands, 0..1
    vec4 p0; vec4 p1; vec4 p2; vec4 p3;   // their falling peaks
    vec4 accent;
    vec4 gold;
    vec4 tint;      // a colour of your own, a its share
    float cold;     // the frost outside, 0..1: the ice grows without sound
    vec4 shift;     // shift.glsl
    vec4 ink;       // the print's lines
    vec4 paper;     // and its ground
    float day;      // 1: on a light ground
};
#include "daylight.glsl"
#include "shift.glsl"

float hash1(float n) { return fract(sin(n * 127.1 + 3.7) * 43758.5453); }
float hash2(vec2 p) {
    vec3 q = fract(vec3(p.xyx) * 0.1031);
    q += dot(q, q.yzx + 33.33);
    return fract((q.x + q.y) * q.z);
}
float noise(vec2 p) {
    vec2 i = floor(p), f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash2(i), hash2(i + vec2(1.0, 0.0)), u.x),
               mix(hash2(i + vec2(0.0, 1.0)), hash2(i + vec2(1.0, 1.0)), u.x), u.y);
}
// One band by number, without indexing a uniform (GLES 2 may refuse that).
float pick(vec4 v, float i) { return dot(v, step(abs(vec4(0.0, 1.0, 2.0, 3.0) - i), vec4(0.5))); }
float band(float i) { return pick(l0, i) + pick(l1, i - 4.0) + pick(l2, i - 8.0) + pick(l3, i - 12.0); }
float peak(float i) { return pick(p0, i) + pick(p1, i - 4.0) + pick(p2, i - 8.0) + pick(p3, i - 12.0); }
float along(float x) {
    float s = clamp(x / size.x, 0.0, 1.0);
    return side < 0.5 ? s : (side < 1.5 ? 1.0 - s : abs(s * 2.0 - 1.0));
}
// The sound at u (0 bass .. 1 air); at rest, a slow swell.
float level(float u) {
    float f = clamp(u, 0.0, 1.0) * 15.0, i = floor(f), k = f - i;
    k = k * k * (3.0 - 2.0 * k);
    float v = mix(band(i), band(min(15.0, i + 1.0)), k);
    float rest = 0.10 + 0.07 * sin(u * 9.0 - t * 0.9) * sin(u * 4.0 + t * 0.37);
    return max(v * act, rest * (1.0 - 0.6 * act));
}
// The beat's light as it passes u.
float passing(float u) {
    if (beat < 0.0) return 0.0;
    float d = u - beat * 1.25;
    return glow * exp(-d * d * (d > 0.0 ? 700.0 : 60.0)) * (1.0 - beat) * min(1.0, beat * 11.0);
}
void over(inout vec4 o, vec3 c, float a) {
    a = clamp(a, 0.0, 1.0);
    o = vec4(c * a, a) + o * (1.0 - a);
}
void add(inout vec4 o, vec3 c, float a) {
    o.rgb += c * a;
    o.a = max(o.a, clamp(a * 0.6, 0.0, 1.0));
}

void ice(inout vec4 o, vec2 p) {
    float pitch = clamp(up * 0.26, 5.0, 11.0);
    float id = floor(p.x / pitch);
    float y = cy - p.y;                  // up from the line
    vec3 deep = mix(vec3(0.05, 0.12, 0.20), accent.rgb, 0.30);
    vec3 lite = mix(vec3(0.88, 0.97, 1.0), accent.rgb, 0.22);
    // Mist where they stand.
    float um = along(p.x), lm = level(um);
    add(o, accent.rgb, exp(-abs(y) / (2.0 + 5.0 * lm)) * (0.16 + 0.35 * lm + 0.5 * passing(um)) * (0.7 + 0.3 * noise(vec2(p.x * 0.05 - t * 0.4, t * 0.2))));
    for (int j = -2; j <= 2; j++) {
        float c = id + float(j);
        float h1 = hash1(c), h2 = hash1(c + 41.0);
        float bx = (c + 0.5 + (h1 - 0.5) * 0.7) * pitch;
        float u = along(bx), pass = passing(u);
        float grown = max(level(u), cold * (0.22 + 0.34 * h1));
        float hgt = (0.09 + grown * (0.55 + 0.55 * h2) + 0.10 * pass) * up;
        bool under = y < 0.0;
        float yy = under ? -y * (up / max(1.0, down)) * 0.95 : y;
        float lean = (h2 - 0.5) * 0.42 * (under ? -1.0 : 1.0);
        float dx = p.x - bx - lean * yy;
        float wide = pitch * (0.24 + 0.26 * h1) * min(1.0, 0.55 + hgt / up);
        // Widest at a third, a point at the top.
        float s = yy / max(1.0, hgt);
        float half_ = wide * (s < 0.34 ? mix(0.62, 1.0, s / 0.34) : max(0.0, (1.0 - s) / 0.66));
        float cov = clamp(half_ - abs(dx) + 0.5, 0.0, 1.0) * clamp(hgt - yy + 0.5, 0.0, 1.0);
        if (cov <= 0.0)
            continue;
        float facet = dx < half_ * (0.10 + 0.3 * (h2 - 0.5)) ? 0.62 : 0.24;
        facet += 0.35 * exp(-abs(dx - half_ * 0.1) * 1.6) + 0.25 * s;
        // A gleam climbs each crystal at its own moment.
        float gleam = fract(t * 0.19 + h1 * 7.0) * 3.4 - 0.7;
        facet += 0.7 * exp(-sq((s - gleam) * 5.0)) + 0.9 * pass;
        vec3 col = mix(deep, lite, clamp(facet, 0.0, 1.25));
        over(o, col, cov * (under ? 0.26 * (1.0 - s) : 0.88));
        if (!under)
            add(o, lite, exp(-length(vec2(dx, yy - hgt)) * 1.1) * (0.35 * act * level(u) + pass));
    }
    // In the frost icicles hang from the bar's upper edge, and rime glints.
    if (cold > 0.02) {
        float w = pitch * 1.7, k = floor(p.x / w);
        for (int j = -1; j <= 1; j++) {
            float c = k + float(j), h1 = hash1(c + 90.0), h2 = hash1(c + 170.0);
            if (h2 < 0.45 - 0.35 * cold)
                continue;
            float len = up * cold * (0.10 + 0.34 * h1 * h1);
            float dx = p.x - (c + 0.3 + 0.4 * h2) * w, s = p.y / max(1.0, len);
            float half_ = w * (0.13 + 0.14 * h1) * pow(max(0.0, 1.0 - s), 0.8);
            float cov = clamp(half_ - abs(dx) + 0.4, 0.0, 1.0) * clamp(len - p.y + 0.5, 0.0, 1.0);
            over(o, mix(deep, lite, clamp(0.35 + 0.5 * exp(-abs(dx + half_ * 0.35) * 1.8) + 0.3 * s, 0.0, 1.0)), cov * 0.8);
        }
        vec2 g = p / 7.0, id2 = floor(g);
        float h = hash2(id2 + 5.0);
        if (h < 0.10 * cold) {
            vec2 q = (fract(g) - 0.5) * 7.0;
            add(o, lite, exp(-dot(q, q) / 0.4) * pow(0.5 + 0.5 * sin(t * 1.3 + h * 900.0), 6.0));
        }
    }
    // Chips hang at the peaks and fall back.
    float c = floor(p.x / (pitch * 2.0));
    float bx = (c + 0.5) * pitch * 2.0, u = along(bx);
    float pk = peak(floor(u * 15.0 + 0.5)) * act;
    if (pk > 0.05) {
        vec2 q = vec2(p.x - bx, y - min(up - 3.0, pk * up * 1.02 + 3.0));
        float d = abs(q.x) + abs(q.y) * 0.8;
        over(o, lite, clamp(2.0 - d, 0.0, 1.0) * 0.8);
    }
}

void aurora(inout vec4 o, vec2 p) {
    float u = along(p.x), l = level(u), pass = passing(u);
    float y = cy - p.y;
    vec3 violet = vec3(0.60, 0.46, 1.0), mint = vec3(0.42, 1.0, 0.83);
    // Curtains hang over the line.
    float n = noise(vec2(p.x * 0.06 - t * 0.35, t * 0.25)) * 0.6 + noise(vec2(p.x * 0.21 + t * 0.6, 4.0)) * 0.4;
    float top = up * (0.12 + 0.95 * l) * (0.55 + 0.75 * n);
    float cur = y > 0.0 ? exp(-y / max(1.0, top * 0.55)) * smoothstep(top * 1.5, 0.0, y) : exp(y / max(1.0, down * 0.35)) * 0.6;
    vec3 hue = mix(mix(accent.rgb, violet, smoothstep(0.35, 0.9, n)), mint, smoothstep(0.7, 0.0, y / up) * 0.35);
    add(o, hue, cur * (0.16 + 0.55 * l + 0.6 * pass) * (0.45 + 0.9 * n));
    // Ribbons that cross and part.
    for (int i = 0; i < 5; i++) {
        float f = float(i);
        float amp = (0.07 + 0.80 * l) * (1.0 - 0.13 * f);
        float ph = p.x * (0.022 + 0.007 * f) - t * (0.9 + 0.33 * f) + f * 1.9;
        float w = sin(ph) * 0.62 + sin(ph * 2.3 + t * 0.7) * 0.30;
        float yy = w * amp * (w > 0.0 ? up : down) * 0.92;
        float slope = abs(cos(ph)) * amp * up * 0.03;
        float d = abs(y - yy) / (1.0 + slope);
        vec3 c = mix(mix(accent.rgb, violet, f * 0.25), vec3(1.0), 0.35 * exp(-d));
        add(o, c, (clamp(1.2 - d, 0.0, 1.0) * 0.72 + exp(-d * 0.55) * 0.16) * (1.0 - 0.14 * f) * (0.45 + 0.75 * l + pass));
    }
    // Motes drift up through it.
    vec2 g = vec2(p.x / 23.0, (p.y + t * 7.0) / 17.0);
    vec2 id = floor(g);
    float h = hash2(id);
    if (h < 0.34) {
        vec2 q = (fract(g) - vec2(0.3 + 0.4 * hash2(id + 3.0), 0.5)) * vec2(23.0, 17.0);
        add(o, mix(vec3(1.0), hue, 0.4), exp(-dot(q, q) / 0.9) * (0.25 + 0.9 * l) * (0.5 + 0.5 * sin(t * 2.0 + h * 40.0)));
    }
}

void ember(inout vec4 o, vec2 p) {
    float pitch = 5.0;
    float k = floor(p.x / pitch), bx = (k + 0.5) * pitch;
    float u = along(bx), l = level(u), pass = passing(u);
    float y = cy - p.y;
    float gap = mod(k, 11.0) < 0.5 ? 0.0 : 1.0;
    float hgt = up * (0.10 + 0.62 * l);
    vec3 hot = mix(vec3(1.0, 0.72, 0.28), gold.rgb, 0.35);
    // Teeth, brightest at the tip, and their reflection.
    float yy = y >= 0.0 ? y : -y * up / max(1.0, down) * 1.2;
    float tooth = clamp(1.4 - abs(p.x - bx), 0.0, 1.0) * clamp(hgt - yy + 0.5, 0.0, 1.0) * gap;
    vec3 tc = mix(hot * 0.62, vec3(1.0, 0.97, 0.80), smoothstep(0.2, 1.0, yy / max(1.0, hgt)));
    over(o, tc * (0.8 + 0.6 * pass), tooth * (y >= 0.0 ? 0.92 : 0.24) * (0.45 + 0.55 * act));
    // Flames lick over them.
    float cu = along(p.x), cl = level(cu);
    float n = noise(vec2(p.x * 0.085, y * 0.09 - t * 2.6)) * 0.62 + noise(vec2(p.x * 0.2 + 9.0, y * 0.19 - t * 4.1)) * 0.38;
    float fh = up * (0.16 + 0.92 * cl);
    float fl = smoothstep(0.0, 0.42, n - 0.24 - 0.62 * clamp(y / max(1.0, fh), 0.0, 1.6)) * smoothstep(-1.5, 2.0, y);
    vec3 fc = mix(vec3(1.0, 0.36, 0.10), vec3(1.0, 0.90, 0.55), fl);
    add(o, fc, fl * (0.10 + 0.62 * cl * act + 0.5 * pass));
    // The gold root under the teeth.
    float root_ = 1.4 * sin(p.x * 0.11) * sin(p.x * 0.031 + t * 0.4);
    add(o, hot, clamp(1.3 - abs(y + 1.5 + root_), 0.0, 1.0) * (0.45 + 0.6 * pass));
    add(o, hot, exp(-abs(y) / 4.0) * (0.10 + 0.25 * cl));
    // Sparks.
    for (int i = 0; i < 2; i++) {
        float f = float(i);
        vec2 g = vec2((p.x + 6.0 * sin(p.y * 0.12 + f * 3.0 + t)) / (19.0 + 8.0 * f), (p.y + t * (16.0 + 13.0 * f)) / 15.0);
        vec2 id = floor(g);
        float h = hash2(id + f * 17.0);
        if (h < 0.14 + 0.30 * act * cl) {
            vec2 q = (fract(g) - 0.5) * vec2(19.0 + 8.0 * f, 15.0);
            add(o, vec3(1.0, 0.86, 0.5), exp(-dot(q, q) / 0.8) * smoothstep(up * 1.05, 0.0, y) * step(-1.0, y));
        }
    }
}

// The astral thread: up and down from node to node.
float threadAt(float x, float phase) {
    float pitch = max(34.0, up * 1.7);
    float k = floor(x / pitch), f = x / pitch - k;
    float a = (mod(k, 2.0) < 0.5 ? 1.0 : -1.0);
    float ya = a * (0.10 + 0.86 * level(along(k * pitch))) * (a > 0.0 ? up : down);
    float yb = -a * (0.10 + 0.86 * level(along((k + 1.0) * pitch))) * (a > 0.0 ? down : up);
    return mix(ya, yb, f * f * (3.0 - 2.0 * f)) * 0.86 * phase;
}
void astral(inout vec4 o, vec2 p) {
    float u = along(p.x), l = level(u), pass = passing(u);
    float y = cy - p.y;
    vec3 steel = vec3(0.74, 0.84, 0.96);
    for (int i = 0; i < 5; i++) {
        float f = float(i);
        float ph = i == 0 ? 1.0 : cos(f * 1.15 + t * 0.10 * f);
        float yt = threadAt(p.x, ph);
        float d = abs(y - yt) / (1.0 + abs(threadAt(p.x + 1.0, ph) - yt) * 0.7);
        add(o, i == 0 ? mix(steel, gold.rgb, clamp(pass * 2.0, 0.0, 1.0)) : steel, (clamp(1.1 - d, 0.0, 1.0) + (i == 0 ? exp(-d * 0.45) * (0.10 + 0.4 * l + pass) : 0.0)) * (i == 0 ? 0.62 : 0.15));
    }
    // A light on its way along the thread.
    float at = fract(t * 0.06) * size.x;
    vec2 q = vec2(p.x - at, y - threadAt(p.x, 1.0));
    add(o, gold.rgb, exp(-abs(q.y) * 0.9) * (q.x < 0.0 ? exp(q.x / 26.0) : exp(-q.x)) * 0.8);
    // The nodes.
    float pitch = max(34.0, up * 1.7);
    float k = floor(p.x / pitch + 0.5), nx = k * pitch;
    float nl = level(along(nx)), np = passing(along(nx));
    vec2 s = vec2(p.x - nx, y - threadAt(nx, 1.0));
    float r = (3.6 + up * 0.17 + up * 0.30 * nl) * (1.0 + 0.4 * np);
    vec2 e = abs(s) / vec2(r, r * 1.15);
    float fv = pow(e.x + 1e-4, 0.62) + pow(e.y + 1e-4, 0.62);
    float cov = clamp((1.0 - fv) * r * 0.45 + 0.5, 0.0, 1.0) * step(fv, 1.2);
    float facet = (s.x * s.y > 0.0 ? 0.42 : 0.86) + (s.y > 0.0 ? 0.14 : -0.05);
    over(o, mix(steel, vec3(1.0, 0.96, 0.82), clamp(nl * act + np, 0.0, 1.0)) * facet, cov);
    float d = length(s);
    add(o, mix(steel, gold.rgb, 0.6), exp(-d * d / (r * 1.3)) * (0.5 + nl + np));
    float ring = clamp(1.0 - abs(d - r * 0.95) * 1.1, 0.0, 1.0);
    float arc = smoothstep(-0.1, 0.25, sin(atan(s.y, s.x) * 2.0 + t * (mod(k, 2.0) < 0.5 ? 0.8 : -0.6)));
    add(o, gold.rgb, ring * arc * (0.22 + 0.5 * nl));
    // Far stars.
    vec2 g = p / 13.0, id = floor(g);
    float h = hash2(id);
    if (h < 0.16) {
        vec2 z = (fract(g) - 0.5) * 13.0;
        add(o, vec3(0.85, 0.93, 1.0), exp(-dot(z, z) / 0.55) * (0.35 + 0.35 * sin(t * (1.0 + 3.0 * h) + h * 90.0)));
    }
}

// One ridge of the print's sea, px up from the line: long swells that end in
// points, each as high as its part of the sound.
float ridge(float x, float k) {
    float l = level(along(x)), len = clamp(up * 1.25, 26.0, 84.0) * (1.0 + 0.17 * k);
    float ph = (x + 3.0 * sin(x * 0.021 + k)) / len + k * 0.37 + t * (mod(k, 2.0) < 0.5 ? 0.055 : -0.045);
    float v = 1.0 - abs(fract(ph) * 2.0 - 1.0);
    float crest = v * v * (0.45 + 0.55 * v);
    float far = 1.0 - k * 0.25;          // k 0 stands at the back
    return up * (0.17 * far + l * (0.30 + 0.50 * crest) * (0.55 + 0.45 * far) + 0.07 * crest);
}
void print(inout vec4 o, vec2 p) {
    float y = cy - p.y;
    // The sun, over the bass: cut by bars, it rises with the low sounds.
    float sx = side < 0.5 ? fade + up * 0.4 : (side < 1.5 ? size.x - fade - up * 0.4 : size.x * 0.5);
    float r = up * 0.27 * (1.0 + 0.10 * bass * act);
    vec2 s = vec2(p.x - sx, y - up * (0.40 + 0.26 * bass * act));
    float e = length(s), h = -s.y / r;
    float bars = h < -0.2 ? 1.0 : clamp((abs(fract((h + 1.0) * 3.0) - 0.5) - 0.07 - 0.09 * (h + 0.2)) * r / 3.0 + 0.5, 0.0, 1.0);
    if (y > 0.0) {
        // Rings of its light, wider at each beat.
        float ring = e / max(2.5, up * 0.085);
        float rl = clamp(1.0 - abs(fract(ring) - 0.5) * 2.0 * max(2.5, up * 0.085) * 0.5, 0.0, 1.0);
        over(o, accent.rgb, rl * step(r, e) * smoothstep(0.0, up * 0.30, p.y) * exp(-(e - r) / (r * (0.7 + 1.1 * bass * act))) * (0.22 + 0.4 * bass * act + 0.4 * glow * step(0.0, beat) * (1.0 - beat) * min(1.0, max(0.0, beat) * 11.0)));
        over(o, accent.rgb, clamp(r - e + 0.5, 0.0, 1.0) * bars * 0.96);
    }
    float pass = passing(along(p.x));
    // Four ridges, the nearest last; each hides what is behind it.
    for (int i = 0; i < 4; i++) {
        float k = float(i), top = ridge(p.x, k);
        float slope = ridge(p.x + 1.0, k) - top;
        float d = (top - y) / sqrt(1.0 + slope * slope);
        if (d < -1.0)
            continue;
        float in_ = clamp(d + 0.5, 0.0, 1.0) * clamp(y + 1.0, 0.0, 1.0);
        over(o, paper.rgb, in_ * 0.93);
        // Lines that follow the crest and thin out below it.
        float pitch = 3.4 + 0.5 * k, deep = d / pitch, n = floor(deep + 0.5);
        float w = 0.95 * exp(-n * 0.32) * (slope > 0.0 ? 0.62 : 1.0);
        float line = clamp(w + 0.35 - abs(deep - n) * pitch, 0.0, 1.0) * step(0.5, n) * step(n, 6.0);
        over(o, ink.rgb, line * in_ * (0.26 + 0.11 * k));
        float crest = clamp(1.35 - abs(d - 0.6), 0.0, 1.0) * clamp(y + 1.0, 0.0, 1.0);
        over(o, mix(ink.rgb, accent.rgb, clamp(1.6 * pass, 0.0, 1.0)), crest * clamp(0.42 + 0.15 * k + 0.5 * pass, 0.0, 1.0));
    }
    // The line, and the sea's face under it: short strokes, the sun's in red.
    over(o, ink.rgb, clamp(1.1 - abs(y), 0.0, 1.0) * 0.75);
    if (y < -1.5) {
        float row = floor((-y - 1.5) / 3.6), m = (row + 0.5) * 3.6 + 1.5;
        float dim = 1.0 - m / max(1.0, down);
        float half_ = 0.6 - abs(-y - m);
        float cut_ = noise(vec2(p.x * 0.055 + row * 17.0 + t * 0.25 * (mod(row, 2.0) < 0.5 ? 1.0 : -1.0), row));
        float on = smoothstep(0.50, 0.56, cut_ + 0.16 * level(along(p.x)));
        float red = smoothstep(r * 1.05, r * 0.85, abs(p.x - sx + 3.0 * sin(row * 2.1 + t * 1.3)));
        over(o, mix(ink.rgb, accent.rgb, red), clamp(half_ + 0.5, 0.0, 1.0) * max(on, red * 0.9) * max(0.0, dim) * 0.62);
    }
    // Spray over the crests where it is loud.
    vec2 g = vec2(p.x / 9.0, (p.y + t * 5.0) / 8.0), id = floor(g);
    float hh = hash2(id), l = level(along(p.x)), over_ = y - ridge(p.x, 0.0);
    if (hh < 0.30 * act * l && over_ > 1.0) {
        vec2 q = (fract(g) - 0.5) * vec2(9.0, 8.0);
        over(o, ink.rgb, clamp(1.3 - length(q), 0.0, 1.0) * exp(-over_ / (up * 0.16)) * 0.9);
    }
}

void main() {
    vec2 p = qt_TexCoord0 * size;
    vec4 o = vec4(0.0);
    if (theme < 0.5)
        ice(o, p);
    else if (theme < 1.5)
        aurora(o, p);
    else if (theme < 2.5)
        ember(o, p);
    else if (theme < 3.5)
        astral(o, p);
    else
        print(o, p);
    float lum = min(1.0, max(o.r, max(o.g, o.b)));
    o.rgb = mix(o.rgb, lum * mix(tint.rgb, vec3(1.0), 0.3 * qu(lum)), tint.a);
    float e = smoothstep(0.0, fade, p.x) * smoothstep(0.0, fade, size.x - p.x);
    e *= smoothstep(0.0, 2.0, p.y) * smoothstep(0.0, 2.0, size.y - p.y);
    fragColor = o * e * qt_Opacity;
    fragColor.rgb = shifted(fragColor.rgb, shift);
    if (day > 0.5 && theme < 3.5)
        fragColor = inkOf(fragColor / max(qt_Opacity, 0.001), 1.0) * qt_Opacity;
}
