#version 440
#extension GL_GOOGLE_include_directive : require
// A profile frame from the frame workshop (Settings → Identity): it grows
// outward from the banner's edge and from the portrait's, in one pass.
// style 0 gilt (engraved gold), 1 frost (crystals), 2 ember (flames),
// 3 aurora (ribbons), 4 orbit (rings, ticks and beads), 5 blades (metal
// plates), 6 resonance (a comb that follows the sound), 7 engraved (lines cut
// with the graver and marked corners, a sun for its stone).
// Output is premultiplied.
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
    vec2 size;
    vec4 box;       // the banner: x, y, w, h
    vec3 face;      // the portrait: middle, radius
    float cutBox;   // 0 arch, 1 round, 2 cut corners, 3 gate, 4 shield, 5 plate, 6 card
    float cutFace;  // 0 circle, 1 diamond, 2 hexagon, 3 rounded square
    float style;
    float t;
    float wide;     // 0..1, how strong the lines are
    float reach;    // px it may grow outward
    float glow;     // 0..1
    float gems;     // 0..1
    float bass;
    float beat;     // 0..1 as it runs, below 0 none
    float act;
    float seed;
    vec4 l0; vec4 l1; vec4 l2; vec4 l3;
    vec4 deep;
    vec4 light;
};

const float PI = 3.14159265;

float hash1(float n) { return fract(sin(n * 127.1 + seed * 31.7 + 3.7) * 43758.5453); }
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
float pick(vec4 v, float i) { return dot(v, step(abs(vec4(0.0, 1.0, 2.0, 3.0) - i), vec4(0.5))); }
float band(float i) { return pick(l0, i) + pick(l1, i - 4.0) + pick(l2, i - 8.0) + pick(l3, i - 12.0); }

#include "frameshapes.glsl"
#include "engrave.glsl"
// Px along the banner's edge, from the top's middle down either side.
float bannerRun(vec2 px) {
    if (cutBox > 5.5) {
        // Lying down: along the top, a side, and back under it.
        vec2 b = box.zw * 0.5, p = px - box.xy - b;
        if (abs(p.x) - b.x > abs(p.y) - b.y)
            return b.x + clamp(p.y + b.y, 0.0, box.w);
        return p.y < 0.0 ? min(abs(p.x), b.x) : b.x + box.w + max(0.0, b.x - abs(p.x));
    }
    float r = box.z * 0.5;
    vec2 p = px - vec2(box.x + r, box.y + r);
    if (p.y < 0.0)
        return atan(abs(p.x), -p.y) * r;
    return r * PI * 0.5 + p.y + max(0.0, r - abs(p.x)) * step(box.w - r - 14.0, p.y);
}

void over(inout vec4 o, vec3 c, float a) { a = clamp(a, 0.0, 1.0); o = vec4(c * a, a) + o * (1.0 - a); }
void add(inout vec4 o, vec3 c, float a) { a = max(a, 0.0); o.rgb += c * a; o.a = max(o.a, clamp(a * 0.7, 0.0, 1.0)); }
float line(float d, float at, float w) { return clamp(w * 0.5 + 0.5 - abs(d - at), 0.0, 1.0); }

// The frame at d px from an edge, s px along it, side -1 or 1; far is how
// much room it has, sd tells the two edges apart.
void frame(inout vec4 o, float d, float s, float side, float far, float sd) {
    if (d < -3.0 || d > far + 8.0)
        return;
    vec3 white = mix(light.rgb, vec3(1.0), 0.6);
    float w = 0.8 + 2.4 * wide;
    float rim = line(d, 0.0, w);
    float soft = d > 0.0 ? exp(-d / (2.0 + 5.0 * glow)) : exp(d * 1.2);
    float wave = beat < 0.0 ? 0.0 : (1.0 - beat) * min(1.0, beat * 11.0) * act * exp(-sq((d - beat * far) / 2.5));
    add(o, light.rgb, soft * glow * (style > 6.5 ? 0.35 : 1.0) * (0.22 + 0.25 * bass * act + 0.06 * sin(t * 1.6 + s * 0.03)));
    // A light that runs down both sides.
    float run = mod(t * 34.0 + sd * 90.0, 520.0) - s;
    float comet = run > 0.0 ? exp(-run / 42.0) : exp(run * 0.7);

    if (style < 0.5) {
        // Engraved: a bright bevel, beads in a channel, a thin outer line.
        float g = far * 0.30;
        float shade = 0.5 + 0.5 * sin(s * 0.05 + 1.2 + sd) ;
        vec3 metal = mix(deep.rgb, light.rgb, 0.35 + 0.65 * shade);
        over(o, metal * 0.42, clamp(d + 0.5, 0.0, 1.0) * clamp(g - d + 0.5, 0.0, 1.0));
        over(o, mix(metal, white, comet), max(rim, line(d, g, 1.0 + wide)));
        float c = abs(mod(s, 9.0) - 4.5);
        float bead = clamp(2.3 - length(vec2(c, d - g * 0.5)), 0.0, 1.0);
        over(o, mix(light.rgb, white, 0.3 + 0.7 * comet), bead * step(3.4, g));
        over(o, light.rgb, line(d, far * 0.62, 1.0) * 0.45);
        float c2 = abs(mod(s, 45.0) - 22.5);
        over(o, light.rgb, clamp(far * 0.16 - c2 * 0.5 - abs(d - far * 0.62), 0.0, 1.0) * 0.9);
    } else if (style < 1.5) {
        over(o, mix(light.rgb, white, 0.15 + 0.85 * comet), rim);
        // Crystals, each cell its own height and lean.
        float pitch = 7.0;
        for (int j = -1; j <= 1; j++) {
            float c = floor(s / pitch) + float(j);
            float h1 = hash1(c + sd * 57.0 + side * 11.0), h2 = hash1(c * 1.7 + 9.0 + sd * 13.0);
            float hgt = far * (0.22 + 0.78 * h1 * h1) * (0.86 + 0.10 * sin(t * 0.8 + h2 * 6.28) + 0.16 * bass * act);
            float x = s - (c + 0.5) * pitch - (h2 - 0.5) * 0.7 * d;
            float k = d / max(1.0, hgt);
            float hw = pitch * (0.34 + 0.26 * h2) * (k < 0.25 ? mix(0.7, 1.0, k * 4.0) : max(0.0, (1.0 - k) / 0.75));
            float cov = clamp(hw - abs(x) + 0.5, 0.0, 1.0) * clamp(d + 0.5, 0.0, 1.0) * step(k, 1.0);
            float gleam = fract(t * 0.16 + h1 * 5.0) * 3.0 - 0.6;
            float f = (x < 0.0 ? 0.70 : 0.32) + 0.25 * k + 0.7 * exp(-sq((k - gleam) * 4.0)) + comet * 0.6;
            over(o, mix(mix(deep.rgb, light.rgb, min(1.0, f * 1.6)), white, clamp(f - 0.55, 0.0, 1.0)), cov * 0.90);
            add(o, white, exp(-length(vec2(x, d - hgt))) * 0.35 * h1);
        }
    } else if (style < 2.5) {
        float up = clamp(d / far, 0.0, 1.5);
        float n = noise(vec2(s * 0.09 * 1.0 + sd * 20.0, d * 0.13 - t * 2.2)) * 0.6 + noise(vec2(s * 0.22, d * 0.24 - t * 3.7 + 9.0)) * 0.4;
        float fl = smoothstep(0.0, 0.40, n - 0.16 - 0.66 * up + 0.14 * bass * act) * smoothstep(-2.0, 1.0, d);
        add(o, mix(deep.rgb * 1.3, mix(light.rgb, white, fl * fl * 0.35), fl), fl * 0.75);
        over(o, mix(light.rgb, white, 0.08 + 0.92 * comet), rim);
        vec2 g = vec2(s / 15.0, (d - t * 13.0) / 12.0), id = floor(g);
        if (hash2(id + sd * 7.0) < 0.30) {
            vec2 q = (fract(g) - 0.5) * vec2(15.0, 12.0);
            add(o, white, exp(-dot(q, q) / 0.8) * step(0.0, d) * smoothstep(far, far * 0.3, d));
        }
    } else if (style < 3.5) {
        vec3 other = mix(deep.rgb * 1.6, light.gbr, 0.35);
        over(o, mix(light.rgb, white, 0.08 + 0.92 * comet), rim * 0.9);
        for (int i = 0; i < 4; i++) {
            float f = float(i);
            float at = far * (0.30 + 0.13 * f) * (1.0 + (0.62 + 0.4 * bass * act) * sin(s * (0.040 + 0.009 * f) - t * (0.7 + 0.22 * f) + f * 1.7 + sd * 2.0));
            float e = abs(d - at);
            add(o, mix(light.rgb, other, f / 3.0), (clamp(1.3 - e, 0.0, 1.0) * 0.8 + exp(-e * 0.5) * 0.20) * step(-1.0, d));
        }
        float veil = noise(vec2(s * 0.035 - t * 0.3, t * 0.2));
        add(o, mix(light.rgb, other, veil), veil * veil * exp(-max(d, 0.0) / (far * 0.45)) * 0.6 * step(0.0, d));
    } else if (style < 4.5) {
        over(o, light.rgb, rim);
        float turn = s / 120.0 * 6.28;
        float a1 = smoothstep(-0.25, 0.1, sin(turn + t * 0.5 * side));
        float a2 = smoothstep(0.0, 0.3, sin(turn * 0.63 - t * 0.33 * side + 1.0));
        over(o, light.rgb, line(d, far * 0.30, 0.6 + wide) * (0.22 + 0.70 * a1));
        over(o, white, line(d, far * 0.74, 0.5 + wide) * (0.12 + 0.60 * a2));
        float tick = clamp(1.1 - abs(mod(s, 6.0) - 3.0), 0.0, 1.0), big = step(mod(floor(s / 6.0), 5.0), 0.5);
        over(o, mix(light.rgb, white, comet), tick * clamp(d - far * 0.38, 0.0, 1.0) * clamp(far * (0.50 + 0.12 * big) - d, 0.0, 1.0) * (0.40 + 0.45 * big + 0.6 * comet));
        // Beads that ride the rings.
        for (int i = 0; i < 2; i++) {
            float f = float(i);
            float at = mod(t * (11.0 + 7.0 * f) * (f < 0.5 ? 1.0 : -1.0) + f * 160.0 + side * 60.0, 430.0);
            vec2 q = vec2(s - at, d - far * (f < 0.5 ? 0.30 : 0.74));
            float r = length(q);
            over(o, white, clamp(2.6 - r, 0.0, 1.0));
            add(o, light.rgb, exp(-r * r / 14.0) * 0.8);
            add(o, white, exp(-abs(q.x) / 3.5 - q.y * q.y / 0.6) * 0.6);
        }
    } else if (style < 5.5) {
        // Overlapping plates, swept back along the edge.
        float pitch = 23.0;
        for (int j = 1; j >= 0; j--) {
            float c = floor(s / pitch) - float(j);
            float h = hash1(c + sd * 31.0);
            float x = s - c * pitch, len = pitch * 1.75;
            float k = x / len;
            float hgt = far * (0.45 + 0.45 * h) * (k < 0.72 ? pow(max(k, 0.0) / 0.72, 0.8) : max(0.0, (1.0 - k) / 0.28));
            float cov = clamp(hgt - d + 0.5, 0.0, 1.0) * clamp(d + 0.5, 0.0, 1.0) * step(0.0, k) * step(k, 1.0);
            float m = 0.20 + 0.55 * k + 0.25 * step(d, hgt * 0.45);
            float gleam = fract(t * 0.13 + h) * 4.0 - 1.0;
            m += 0.7 * exp(-sq((k - gleam) * 5.0)) + 0.5 * comet;
            over(o, mix(deep.rgb * 0.6, mix(light.rgb, white, 0.4), clamp(m, 0.0, 1.0)), cov * 0.96);
            over(o, white, line(d, hgt, 1.0) * step(0.02, k) * step(k, 0.98) * step(0.5, d) * 0.75);
        }
        over(o, mix(light.rgb, white, comet), rim);
    } else if (style > 6.5) {
        // Lines cut along the edge, wider where the light falls.
        float n = eNoise(vec2(s * 0.030 + sd * 9.0, t * 0.25 + side * 3.0));
        float bright = 0.12 + 0.42 * n * n + 0.45 * comet + 0.35 * wave + 0.25 * bass * act;
        float q = d + 1.3 * sin(s * 0.055 + t * 0.6 + sd) * smoothstep(0.0, 5.0, d) * smoothstep(far, far * 0.6, d);
        float room = smoothstep(-0.5, 0.5, d) * smoothstep(far * 0.80 + 0.5, far * 0.80 - 0.5, d);
        over(o, vec3(0.012), room * 0.92);
        over(o, mix(deep.rgb, light.rgb, 0.62 + 0.38 * comet), burin(q, 3.0, bright * (1.0 - 0.35 * d / far)) * room);
        // Short cuts across them, in bunches.
        float hatch = burin(s + d * 0.9, 3.4, 0.42) * smoothstep(0.58, 0.72, eNoise(vec2(s * 0.045 + 5.0, sd * 4.0)));
        over(o, light.rgb, hatch * room * 0.55);
        over(o, light.rgb, max(rim, line(d, far * 0.80, 1.0)));
    } else {
        over(o, mix(light.rgb, white, 0.4 + 0.6 * comet), rim);
        float pitch = 5.0, c = floor(s / pitch);
        float i = mod(c, 30.0);
        i = i > 15.0 ? 30.0 - i : i;
        float rest = 0.14 + 0.10 * sin(c * 0.55 - t * 1.3) * sin(c * 0.21 + t * 0.6);
        float l = max(rest, band(min(15.0, i)) * act);
        float x = abs(s - (c + 0.5) * pitch);
        float top = far * 0.18 + far * 0.80 * l;
        float bar = clamp(0.9 + wide - x, 0.0, 1.0) * clamp(d - far * 0.14, 0.0, 1.0) * clamp(top - d + 0.5, 0.0, 1.0);
        over(o, mix(light.rgb, white, d / far), bar);
        add(o, light.rgb, bar * 0.3 + exp(-sq(d - top) / 2.0 - x * x / 3.0) * 0.45 * l);
    }
    add(o, white, wave * 0.8);
    add(o, white, comet * line(d, 0.0, 1.0) * 0.6);
}

// A faceted stone in a bright setting.
void gem(inout vec4 o, vec2 q, float r) {
    vec2 a = abs(q) / vec2(r * 0.72, r);
    float d = (a.x + a.y - 1.0) * r * 0.58;
    vec3 white = mix(light.rgb, vec3(1.0), 0.7);
    float f = (q.x < 0.0 ? 0.65 : 0.35) + (q.y < 0.0 ? 0.25 : 0.0);
    f += 0.6 * exp(-sq((q.x + q.y) / r - (fract(t * 0.2) * 6.0 - 2.0)) * 6.0);
    add(o, light.rgb, exp(-max(d, 0.0) / 3.0) * 0.55 * gems);
    over(o, deep.rgb * 0.5, clamp(2.4 - d, 0.0, 1.0) * gems);
    over(o, light.rgb, clamp(1.2 - abs(d - 1.4), 0.0, 1.0) * gems);
    over(o, mix(deep.rgb, white, clamp(f, 0.0, 1.0)), clamp(0.5 - d, 0.0, 1.0) * gems);
    add(o, white, (exp(-abs(q.x) / (r * 0.7) - q.y * q.y / 0.7) + exp(-abs(q.y) / (r * 0.9) - q.x * q.x / 0.7)) * (0.35 + 0.25 * sin(t * 2.0)) * gems);
}

void main() {
    vec2 px = qt_TexCoord0 * size;
    float db = bannerAt(px, box, cutBox), df = faceAt(px, face, cutFace);
    vec4 o = vec4(0.0);
    float side = px.x < box.x + box.z * 0.5 ? -1.0 : 1.0;
    float small = min(reach, 6.0 + reach * 0.30);
    frame(o, db, bannerRun(px), side, reach, 0.0);
    vec2 mid = box.xy + vec2(box.z * 0.5, 0.0);
    if (gems > 0.0 && style > 6.5) {
        // Marked corners outside, and Hyperion's sun over the top.
        vec2 c = abs(px - box.xy - box.zw * 0.5) - box.zw * 0.5 - reach;
        float m = max(c.x, c.y);
        over(o, light.rgb, step(-1.0, m) * step(m, 1.0) * step(-15.0, min(c.x, c.y)) * gems);
        float r = 8.0 + reach * 0.26;
        vec2 p = px - mid + vec2(0.0, reach * 0.36);
        // Round a card the sun stands across from the portrait.
        if (cutBox > 5.5) {
            p = px - mid - vec2(0.0, face.y > box.y + box.w * 0.5 ? -reach * 0.40 : box.w + reach * 0.40);
            r = 7.0;
        }
        over(o, vec3(0.012), clamp(r + 2.5 - length(p), 0.0, 1.0) * gems);
        add(o, light.rgb, exp(-max(length(p) - r, 0.0) / 4.0) * 0.18 * glow * gems);
        over(o, vec3(0.886, 0.204, 0.165), sunDisc(p, r) * gems);
    } else if (gems > 0.0) {
        float g = 7.0 + reach * 0.16;
        if (cutBox < 5.5)
            gem(o, px - mid, g);
        vec2 c = px - vec2(mid.x, box.y + box.w * (cutBox > 5.5 ? 0.5 : cutBox > 3.5 ? 0.42 : 0.56));
        gem(o, vec2(abs(c.x) - box.z * 0.5, c.y), g * 0.62);
    }
    // The portrait's own, over the banner's: what lies under it goes.
    o *= clamp(df - small * 0.35, 0.0, 1.0);
    vec2 q = px - face.xy;
    float s = (atan(q.x, -q.y) / PI) * PI * face.z;
    frame(o, df, abs(s), q.x < 0.0 ? -1.0 : 1.0, small, 1.0);
    if (df < 0.0)
        o *= clamp(df + 2.5, 0.0, 1.0);
    fragColor = o * qt_Opacity;
}
