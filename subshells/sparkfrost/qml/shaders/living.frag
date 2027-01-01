#version 440
#extension GL_GOOGLE_include_directive : require
// The living frames of the frame workshop (Settings → Identity): a fine line
// round the picture, and one thing on it that is alive. Each moves as nothing
// else does.
// style 8 sakura   a bare branch; spring goes round it, blossom by blossom
//       9 wave     two waves climb the sides and break under the sun
//      10 moon     the moon goes round through its phases and wakes the stars
//      11 dragon   one dragon after its pearl
//      12 kintsugi black lacquer that cracks, and gold that runs in and mends it
//      13 storm    a tube of glass with lightning in it
// The pieces are modelled and lit from five sides (tools/art/frames_living.py).
// Output is premultiplied.
#ifndef SQ_
#define SQ_
float sq(float x) { return x * x; }
#endif

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;
    vec4 box;       // the banner: x, y, w, h
    vec3 face;      // the portrait: middle, radius
    float cutBox;
    float cutFace;
    float style;
    float t;
    float wide;     // 0..1, how heavy the line is
    float reach;    // px it may grow outward
    float glow;     // 0..1
    float gems;     // 0..1, how much there is of what lives on it
    float bass;
    float beat;
    float act;
    vec4 l0; vec4 l1; vec4 l2; vec4 l3;
    vec4 deep;
    vec4 light;
};
layout(binding = 1) uniform sampler2D art;

const float PI = 3.14159265;
const vec2 SHEET = vec2(160.0, 88.0);
vec2 lamp;
float texels, fine, k;
vec3 one, two;      // the frame's two colours

float hash1(float p) { p = fract(p * 0.1031); p *= p + 33.33; return fract(p * (p + p)); }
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
#include "frameshapes.glsl"
#include "framerun.glsl"

void over(inout vec4 o, vec4 c) { o = c + o * (1.0 - c.a); }
void add(inout vec4 o, vec3 c, float a) { a = max(a, 0.0); o.rgb += c * a; o.a = max(o.a, clamp(a * 0.7, 0.0, 1.0)); }
float soft(float d) { return clamp(0.5 - d / fine, 0.0, 1.0); }
vec3 metal(vec3 c, float x) {
    vec3 m = mix(c * c * 0.10, c * 0.55, smoothstep(0.0, 0.35, x));
    m = mix(m, c, smoothstep(0.25, 0.65, x));
    return mix(m, mix(c, vec3(1.0), 0.8), smoothstep(0.66, 1.05, x));
}
// A round wire of half width w, v px beside its middle; N is the way out.
void wire(inout vec4 o, vec3 c, float v, float w, vec2 N, float shine) {
    float q = clamp(v / w, -1.0, 1.0), up = sqrt(1.0 - q * q);
    float x = max(0.0, dot(N, lamp) * q * 0.75 + up * 0.55) + 0.30 * pow(max(0.0, dot(normalize(vec3(N * q, up)), normalize(vec3(lamp, 1.1)))), 30.0) + shine;
    float a = soft(abs(v) - w);
    over(o, vec4(metal(c, x) * a, a));
}
// A modelled piece at q of the sheet, its own right along A, its up along U;
// s px for each of its units. tone: as of the frames' sheet.
vec4 piece3(vec2 q, vec4 cell, float s, vec2 A, vec2 U, float gain) {
    if (q.x < cell.x || q.y < cell.y || q.x > cell.z || q.y > cell.w)
        return vec4(0.0);
    vec2 uv = vec2(q.x / SHEET.x, (SHEET.y - q.y) / (SHEET.y * 3.0));
    float lod = max(0.0, log2(5.0 * fine / max(s, 0.02)) - 0.5);
    vec3 a = textureLod(art, uv, lod).rgb, b = textureLod(art, uv + vec2(0.0, 1.0 / 3.0), lod).rgb, c = textureLod(art, uv + vec2(0.0, 2.0 / 3.0), lod).rgb;
    float al = smoothstep(0.08, 0.92, b.b);
    if (al < 0.004)
        return vec4(0.0);
    vec3 P = a * a, Q = b * b;
    float key = max(dot(A, lamp), 0.0) * P.r + max(-dot(A, lamp), 0.0) * P.g + max(dot(U, lamp), 0.0) * P.b + max(-dot(U, lamp), 0.0) * Q.r;
    float x = (0.16 * Q.g + 0.95 * key + 0.10 * (P.r + P.g + P.b + Q.r)) * gain / max(al, 0.2);
    float white = smoothstep(0.35, 0.65, c.r / max(al, 0.2)), own = smoothstep(0.35, 0.65, c.g / max(al, 0.2));
    vec3 tone = mix(mix(one, two, own), vec3(0.97, 0.97, 0.95), white);
    x *= 1.0 + 0.7 * own;
    vec3 m = mix(tone * tone * 0.10 + tone * 0.02, tone * 0.72, smoothstep(0.02, 0.42, x));
    m = mix(m, tone, smoothstep(0.34, 0.80, x));
    m = mix(m, mix(tone, vec3(1.0), 0.70), smoothstep(0.86, 1.45, x));
    return vec4(min(m, vec3(1.0)) * al, al);
}
// How far apart two places on a ring of length R are, the short way, with sign.
float apart(float a, float R) { return a - R * floor(a / R + 0.5); }

// ── One of them along one outline. px: where; u: along the whole of it, v: out
// from it, R: how long it is; T, N: which way along and out are there.
// chief: the banner's, rather than the portrait's.

void sakura(inout vec4 o, vec2 px, float u, float v, float R, vec2 T, vec2 N, bool chief, float h) {
    // The branch: never of one thickness, and not quite straight.
    float w = h * (1.25 + 0.55 * noise(vec2(u * 0.045, 2.0)) + 0.30 * noise(vec2(u * 0.17, 8.0)));
    float bend = 1.6 * h * (noise(vec2(u * 0.022, 5.0)) - 0.5) + 1.2 * h;
    float grain = 0.22 * (noise(vec2(u * 0.25, v * 1.6)) - 0.5);
    wire(o, two * 0.62, v - bend, w, N, grain);
    float n = max(3.0, floor(R / ((chief ? 30.0 : 27.0) * h))), pitch = R / n;
    // Two pools of blossoms on every outline are enough: none is next to another.
    for (int i = -1; i <= 1; i++) {
        float id = mod(floor(u / pitch) + float(i), n), r1 = hash1(id + 3.0), r2 = hash1(id + 17.0);
        float mid = (id + 0.5 + 0.34 * (r1 - 0.5)) * pitch, du = apart(u - mid, R);
        // Its own spring: bud, bloom, and the wind that takes it.
        float year = fract(0.20 + t / 34.0 - abs(apart(mid, R)) / R * 0.34 + 0.05 * r2 + (chief ? 0.0 : 0.30));
        float open_ = smoothstep(0.02, 0.14, year), gone = smoothstep(0.80, 0.95, year);
        float big = h * mix(5.0, 10.5, r2 * r2) * (chief ? 1.0 : 0.72);
        vec2 q = vec2(du, v - bend - h * (2.2 + 2.4 * r1));
        float r = length(q);
        // The bud, before and after.
        float bud = h * 1.5 * (1.0 - smoothstep(0.0, 0.10, open_)) * smoothstep(0.0, 0.02, year);
        if (bud > 0.05 && r < bud + 1.0) {
            vec2 s = (q.x * T + q.y * N) / bud;
            float l = 0.55 + 0.5 * dot(s, lamp), a = soft(r - bud);
            over(o, vec4(mix(one * 0.55, mix(one, vec3(1.0), 0.3), l) * a, a));
        }
        float s = big * (0.25 + 0.75 * open_) / 19.2;
        if (open_ > 0.02 && gone < 1.0 && r < big * 1.15) {
            // It opens turning, and sways a little when the wind is up.
            float an = r1 * 6.28 + (1.0 - open_) * 1.3 + 0.07 * sin(t * 1.3 + id * 2.0);
            vec2 w2 = q.x * T + q.y * N;
            vec2 A = vec2(cos(an), sin(an)), U = vec2(A.y, -A.x);
            vec2 at = vec2(dot(w2, A), dot(w2, U)) / s;
            vec4 c = piece3(at + vec2(22.0, 34.0), vec4(1.5, 13.8, 42.5, 54.5), s, A, U, 1.0);
            // Deeper in the middle, as they are; petal after petal goes.
            float pet = floor(fract(atan(at.x, at.y) / 6.2832 + 0.1) * 5.0);
            float keep = 1.0 - smoothstep(pet * 0.17, pet * 0.17 + 0.2, gone);
            c.rgb = mix(c.rgb, c.rgb * mix(vec3(1.0), one, 1.1), 0.75 * (1.0 - smoothstep(0.8, 10.4, length(at))));
            over(o, c * keep * min(1.0, open_ * 6.0));
        }
    }
}
// The petals the wind has taken: each turns in the air, now broad, now thin.
void petals(inout vec4 o, vec2 px, float d, float h) {
    if (d < 1.0 || d > reach + 22.0)
        return;
    float edge = smoothstep(1.0, 6.0, d) * (1.0 - smoothstep(reach * 0.7, reach + 22.0, d));
    float gust = smoothstep(0.45, 0.8, noise(vec2(t * 0.13, 1.0)));
    for (int i = 0; i < 2; i++) {
        float f = float(i);
        vec2 room = vec2(46.0, 52.0);
        vec2 g = (px + vec2(-t * (7.0 + 3.0 * f) - 34.0 * noise(vec2(t * 0.13, 1.0)) + 9.0 * sin(t * 0.6 + px.y * 0.02 + f * 2.0), -t * (10.0 + 5.0 * f)) + f * 23.7) / room, id = floor(g) + f * 31.0;
        float r = hash2(id), a = t * (0.7 + r) + r * 40.0;
        vec2 q = (fract(g) - 0.3 - 0.4 * vec2(hash2(id + 3.1), hash2(id + 8.7))) * room;
        q = vec2(q.x * cos(a) + q.y * sin(a), q.y * cos(a) - q.x * sin(a)) / h;
        float thin = 0.35 + 0.65 * abs(sin(t * (0.9 + r) + r * 20.0));
        float c = (1.0 - smoothstep(0.74, 1.0, length(vec2(q.x / 2.9, q.y / (2.2 * thin) - 0.25 * sq(q.x / 2.9))))) * step(r, 0.30 + 0.30 * gust) * edge;
        over(o, vec4(mix(one, vec3(1.0), 0.15 + 0.40 * thin) * (0.70 + 0.30 * thin) * c, c));
    }
}

void wave(inout vec4 o, vec2 px, float s, float side, float v, float L, vec2 T, vec2 N, bool chief, float h) {
    // One tide: up the sides, together at the top, and back down as foam.
    float tide = fract(t / 12.0), climb = smoothstep(0.0, 0.66, tide), at = mix(L * 0.80, 17.0 * h, climb * climb * (3.0 - 2.0 * climb) * 0.35 + climb * 0.65);
    float rise = chief ? smoothstep(0.02, 0.22, tide) * (1.0 - smoothstep(0.66, 0.76, tide)) : 0.0;
    float burst = chief ? smoothstep(0.64, 0.68, tide) * (1.0 - smoothstep(0.68, 0.98, tide)) : 0.0;
    // Water on the line: three sheets of it, deep to clear.
    float swell = rise * 5.0 * exp(-sq((s - at - 16.0 * h) / (26.0 * h))) + burst * 5.0 * exp(-sq(s / (34.0 * h)));
    for (int i = 0; i < 3; i++) {
        float f = float(i), run = t * (1.1 + 0.35 * f);
        float top = h * (4.6 - 1.35 * f + swell * (1.0 - 0.22 * f) + (1.3 - 0.3 * f) * sin(s / h * (0.060 + 0.021 * f) + run + f * 2.1) + 0.45 * sin(s / h * 0.143 + run * 1.5 + f * 4.0));
        float a = soft(v - top) * soft(-v - 1.2 * h), up = clamp((top - v) / (top + 1.2 * h), 0.0, 1.0);
        vec3 c = mix(one * (0.50 + 0.30 * f), one * one * (0.16 + 0.12 * f), smoothstep(0.0, 0.9, up));
        // Light walks in it.
        float web = abs(noise(vec2(s / h * 0.16 + run * 0.35, v / h * 0.3 + f * 7.0)) - 0.5);
        c += one * 0.30 * (1.0 - smoothstep(0.0, 0.07, web)) * (1.0 - up);
        a *= 0.80 + 0.10 * f;
        over(o, vec4(min(c, vec3(1.0)) * a, a));
        // Its edge is foam.
        float fo = (1.0 - smoothstep(0.1 * h, 0.75 * h, abs(v - top + 0.35 * h))) * (0.30 + 0.70 * smoothstep(0.35, 0.65, noise(vec2(s / h * 0.35 + run, f * 3.0))));
        over(o, vec4(vec3(0.96, 0.99, 1.0) * fo, fo) * (0.55 + 0.15 * (1.0 - f)) * (f < 0.5 ? 1.0 : 0.45));
    }
    wire(o, one * 0.75, v + 1.0 * h, 0.9 * h, N, 0.0);
    if (!chief || gems <= 0.0)
        return;
    // The sun it breaks under.
    vec2 m = vec2(s * side, v);
    float lift = (7.5 + 4.5 * smoothstep(0.50, 0.70, tide) * (1.0 - smoothstep(0.90, 1.0, tide))) * h, R = 8.6 * h;
    float r = length(vec2(s, v - lift)), sun = soft(r - R) * soft(1.5 * h - v);
    vec4 back = vec4(0.0);
    add(back, two, exp(-max(r - R, 0.0) / (5.0 * h)) * 0.45 * (0.4 + glow) * soft(-v));
    vec3 sc = mix(two * 0.80, mix(two, vec3(1.0, 0.86, 0.66), 0.55), clamp(0.5 + 0.5 * dot(vec2(m.x * T.x * side, 0.0) + (v - lift) * N, lamp) / R, 0.0, 1.0));
    over(back, vec4(sc * sun, sun));
    // It stands behind the water.
    o = o + back * (1.0 - o.a);
    // The two waves: each its own way up.
    if (rise > 0.01) {
        float big = h * (0.42 + 0.22 * climb) * (0.3 + 0.7 * rise);
        vec2 q = vec2(at - s + 12.0 * big, v - 1.0 * h) / big;
        vec2 A = -T * side, U = N;
        q += vec2(76.0, 8.0);
        // Its neighbour on the sheet is a flower.
        if (q.x > 43.0 || q.y < 12.5)
            over(o, piece3(q, vec4(25.0, 4.0, 108.0, 54.0), big, A, U, 1.05) * min(1.0, rise * 3.0));
    }
    // And what is thrown up where they meet.
    if (burst > 0.0) {
        float age = clamp((tide - 0.65) / 0.30, 0.0, 1.0) * 3.6;
        for (int i = 0; i < 22; i++) {
            float f = float(i), a = (hash1(f + 2.0) - 0.5) * 2.1, sp = (15.0 + 24.0 * hash1(f + 9.0)) * h;
            vec2 p = vec2(sin(a) * sp * age, 5.0 * h + cos(a) * sp * age - 15.0 * h * age * age);
            p.x = abs(p.x);
            float c = (1.0 - smoothstep(0.5, 1.0, length(vec2(s, v) - p) / (h * (0.45 + 0.9 * hash1(f + 5.0))))) * step(0.0, v) * (1.0 - smoothstep(0.7, 1.0, age / 3.6));
            over(o, vec4(vec3(0.95, 0.99, 1.0) * c, c));
        }
    }
}

void moon(inout vec4 o, vec2 px, float u, float v, float R, vec2 T, vec2 N, bool chief, float h) {
    // Two threads of silver, and the hours between them.
    wire(o, one, v - 0.9 * h, 1.05 * h, N, 0.1);
    wire(o, one * 0.9, v - 5.4 * h, 0.42 * h, N, 0.0);
    float n = floor(R / (7.0 * h)), g = R / n, id = floor(u / g), x = (fract(u / g) - 0.5) * g;
    float tick = mod(id, 6.0) < 0.5 ? 1.0 : 0.0;
    wire(o, two, length(vec2(x, v - 3.1 * h)) - 0.01, h * mix(0.34, 0.80, tick), N, 0.15);
    float way = mod(t * (chief ? 20.0 : 9.0) + (chief ? 0.0 : R * 0.3), R), du = apart(u - way, R);
    // The stars on its road wake as it comes and fade long after.
    float near = du > 0.0 ? exp(-du / (26.0 * h)) : exp(du / (110.0 * h));
    float cell = 15.0 * h, c0 = floor(u / cell);
    float lit = chief ? 1.0 : 0.6;
    vec2 last = vec2(0.0);
    for (int i = -1; i <= 2; i++) {
        float c = c0 + float(i);
        float m = mod(c, floor(R / cell));
        vec2 p = vec2((c + 0.25 + 0.5 * hash1(m + 1.0)) * cell, h * (9.5 + 9.5 * hash1(m + 7.0)) * (chief ? 1.0 : 0.8));
        vec2 q = vec2(u, v) - p;
        float tw = 0.7 + 0.3 * sin(t * (1.0 + hash1(m)) + m * 9.0), e = (0.30 + 1.05 * near) * tw * lit, z = h * (0.55 + 0.75 * hash1(m + 4.0));
        add(o, mix(two, vec3(1.0), 0.55), e * (exp(-dot(q, q) / (0.35 * z * z)) + 0.55 * exp(-abs(q.x) / z - q.y * q.y / (0.10 * z * z)) + 0.55 * exp(-abs(q.y) / z - q.x * q.x / (0.10 * z * z))));
        // A line from one to the next, while it is near: a figure, for a moment.
        if (i > -1 && hash1(m + 11.0) < 0.72) {
            vec2 a = vec2(u, v) - last, b = p - last;
            float f = clamp(dot(a, b) / dot(b, b), 0.0, 1.0);
            add(o, one, (1.0 - smoothstep(0.2, 0.9, length(a - b * f) / (0.55 * h))) * near * 0.55 * lit * smoothstep(0.0, 0.12, f) * (1.0 - smoothstep(0.88, 1.0, f)));
        }
        last = p;
    }
    // The moon itself.
    float r0 = h * (chief ? 9.0 : 4.6);
    vec2 w = (du * T + (v - 3.1 * h) * N) / r0;
    float r = length(w);
    // Full at the top, new at the foot.
    float ph = way / R * 2.0 * PI;
    vec3 L = normalize(vec3(sin(ph), -0.16, cos(ph) + 0.12));
    add(o, mix(one, vec3(1.0), 0.4), exp(-max(r - 1.0, 0.0) * 2.1) * step(0.98, r) * (0.10 + 0.45 * max(0.0, 0.5 + 0.5 * cos(ph))) * (0.4 + glow));
    if (r < 1.06) {
        vec3 n3 = vec3(w, sqrt(max(0.0, 1.0 - r * r)));
        vec2 uv = vec2((133.0 + w.x * 22.6) / SHEET.x, (SHEET.y - 27.5 + w.y * 22.6) / (SHEET.y * 3.0) + 1.0 / 3.0);
        float lod = max(0.0, log2(5.0 * fine * 22.6 / r0) - 0.6), al = textureLod(art, uv, lod).g;
        float day = smoothstep(-0.03, 0.30, dot(n3, L));
        vec3 c = mix(vec3(1.0, 0.98, 0.93), one, 0.16) * (al * 1.18) * day + one * 0.10 * al + one * 0.05;
        float a = soft((r - 1.0) * r0);
        over(o, vec4(min(c, vec3(1.0)) * a, a));
    }
}

void dragon(inout vec4 o, vec2 px, float u, float v, float R, vec2 T, vec2 N, bool chief, float h) {
    wire(o, two, v - 0.7 * h, 0.95 * h, N, 0.0);
    wire(o, two * 0.9, v + 1.5 * h, 0.35 * h, N, 0.0);
    if (!chief || gems <= 0.0) {
        // Round the portrait only its light goes.
        float du = apart(u - mod(t * 21.0, R), R);
        add(o, mix(two, vec3(1.0), 0.5), (du > 0.0 ? exp(-du / (2.0 * h)) : exp(du / (34.0 * h))) * exp(-abs(v - 0.7 * h) / (1.3 * h)) * 0.9);
        return;
    }
    // Slower as it turns, faster when it is glad.
    float way = mod(t * 24.0 + 9.0 * sin(t * 0.37), R), s = h * 1.16;
    float x = apart(u - way, R) / s + 118.0;
    // It swims: the wave grows to the tail, and the line is its water.
    float amp = mix(4.6, 0.9, smoothstep(0.0, 128.0, x)), ph = x * 0.066 + t * 2.3;
    float mid = 8.4 + amp * sin(ph), slope = amp * 0.066 * cos(ph);
    vec2 A = normalize(T + N * slope), U = normalize(N - T * slope);
    float y = (v / s - mid) * sqrt(1.0 / (1.0 + slope * slope)) ;
    vec4 cell = vec4(0.3, 57.6, 155.5, 87.2);
    // The shadow it throws on the line.
    if (x > 1.0 && x < 155.0) {
        vec2 q = vec2(x, 72.0 + y) + vec2(dot(lamp, A), dot(lamp, U)) * 2.2;
        if (q.y > 58.0 && q.y < 87.0) {
            float sh = textureLod(art, vec2(q.x / SHEET.x, (SHEET.y - q.y) / (SHEET.y * 3.0) + 1.0 / 3.0), 3.0).b;
            over(o, vec4(0.0, 0.0, 0.0, 0.5 * sh * smoothstep(0.0, 0.2, o.a)));
        }
        over(o, piece3(vec2(x, 72.0 + y), cell, s, A, U, 1.25));
        // Its eyes.
        vec2 e = vec2(x - 143.6, abs(y) - 3.1);
        add(o, mix(two, vec3(1.0), 0.45), exp(-dot(e, e) / 1.6) * 0.9 + exp(-dot(e, e) / 9.0) * 0.30);
    }
    // The pearl it never catches, and the light that one leaves behind.
    float hop = 2.2 * sin(t * 1.7) + 1.2 * sin(t * 2.9);
    vec2 p = vec2(x - 171.0 - 2.5 * sin(t * 0.8), v / s - 8.4 - hop);
    float r = length(p) / 3.3;
    add(o, mix(two, vec3(1.0), 0.45), (exp(-max(r - 1.0, 0.0) * 1.5) * 0.55 + exp(-max(r - 1.0, 0.0) * 0.45) * 0.16) * (0.5 + glow));
    if (r < 1.3) {
        vec2 w = (p.x * T + p.y * N) / 3.3;
        float nz = sqrt(max(0.0, 1.0 - r * r)), l = 0.45 + 0.55 * max(0.0, dot(vec3(w, nz), normalize(vec3(lamp, 0.9)))), a = soft((r - 1.0) * 3.3 * s);
        vec3 c = mix(mix(two, vec3(1.0), 0.72), mix(one, vec3(1.0), 0.75), 0.5 + 0.5 * sin(w.x * 3.0 + w.y * 4.0 + t)) * l + pow(max(0.0, l - 0.5) * 2.0, 8.0) * 0.5;
        over(o, vec4(min(c, vec3(1.0)) * a, a));
    }
    // Sparks from its breath now and then.
    float puff = smoothstep(0.75, 1.0, sin(t * 0.55));
    for (int i = 0; i < 6; i++) {
        float f = float(i), a = fract(t * 0.9 + f / 6.0);
        vec2 q = vec2(x - 156.0 - 17.0 * a, v / s - 8.4 - (hash1(f + floor(t * 0.9 + f / 6.0)) - 0.5) * 9.0 * a);
        add(o, mix(one, two, a), puff * (1.0 - a) * exp(-dot(q, q) / (0.5 + 3.0 * a)) * 0.9);
    }
}

void kintsugi(inout vec4 o, vec2 px, float u, float v, float R, vec2 T, vec2 N, bool chief, float h) {
    float w = h * (chief ? 4.4 : 3.2), m = v - w * 0.62;
    if (abs(m) > w + 9.0 * h)
        return;
    // Shards: the nearest two of a loose net along the band.
    float cell = 11.0 * h, n = floor(R / cell);
    cell = R / n;
    vec2 g = vec2(u / cell, m / (w * 1.25)), b = floor(g), best = vec2(0.0);
    float d1 = 9.0, d2 = 9.0, who = 0.0;
    vec2 p1 = vec2(0.0), p2 = vec2(0.0);
    for (int i = -1; i <= 1; i++)
        for (int j = -1; j <= 1; j++) {
            vec2 c = b + vec2(float(i), float(j));
            float id = mod(c.x, n) + 57.0 * c.y;
            vec2 p = c + 0.5 + 0.84 * (vec2(hash1(id + 0.7), hash1(id + 31.3)) - 0.5) - g;
            p *= vec2(cell, w * 1.25);
            float d = dot(p, p);
            if (d < d1 * 100.0 * h * h) {
                d2 = d1; p2 = p1;
                d1 = d / (100.0 * h * h); p1 = p; who = id;
            } else if (d < d2 * 100.0 * h * h) {
                d2 = d / (100.0 * h * h); p2 = p;
            }
        }
    float seam = d2 > 8.0 ? 9.0 * h : dot(0.5 * (p1 + p2), normalize(p2 - p1 + 1e-4));
    seam += 0.30 * h * (noise(vec2(u, v) / h * 0.9) - 0.5);
    // One round: the gold sets off from the top both ways and meets itself at
    // the foot. Long before it comes round again, what it mended has cracked.
    float turn = fract(t / 24.0 + (chief ? 0.06 : 0.3)), from = abs(apart(u, R)) / (0.5 * R), lead = smoothstep(0.0, 0.40, turn) * 1.2 - 0.02;
    float past = lead - from, crack = smoothstep(0.0, 0.05, turn - 0.80 - 0.14 * hash1(who + 5.0));
    float mended = smoothstep(0.0, 0.02, past) * (1.0 - crack), raw = 1.0 - mended;
    // A shard that is loose stands a little away and catches other light.
    float tilt = (hash1(who + 2.0) - 0.5) * raw, gap = h * mix(0.42, 0.95, raw);
    float body = soft(abs(m) - w - tilt * 1.6 * h) * soft(gap - seam), band = soft(abs(m) - w);
    float q = clamp(m / w, -1.0, 1.0), up = sqrt(1.0 - q * q * 0.9);
    vec3 n3 = normalize(vec3(N * (q * 0.8 + tilt) + T * tilt * 1.2, up));
    float sh = pow(max(0.0, dot(n3, normalize(vec3(lamp, 0.95)))), 26.0), sky = 0.5 - 0.5 * dot(n3.xy, lamp);
    vec3 lac = one * (0.45 + 0.75 * (1.0 - sky)) + 0.95 * sh * mix(one, vec3(1.0), 0.8) + 0.10 * smoothstep(0.86, 1.0, abs(q));
    over(o, vec4(0.0, 0.0, 0.0, 0.45 * band * raw));
    over(o, vec4(min(lac, vec3(1.0)) * body, body));
    // The gold: molten where it is just arriving, set behind.
    float hot = exp(-abs(past) * R / ((past > 0.0 ? 44.0 : 5.0) * h)) * (1.0 - smoothstep(0.40, 0.48, turn));
    float vein = soft(seam - gap - 0.35 * h * hot) * band * mended;
    float gleam = 0.55 + 0.45 * sin(u / h * 0.25 - t * 1.4) + 0.5 * (gap - seam) / h * 0.4;
    vec3 gold = mix(metal(two, 0.35 + 0.55 * gleam), vec3(1.0, 0.95, 0.78), hot * 0.85);
    over(o, vec4(gold * vein, vein));
    add(o, mix(two, vec3(1.0), 0.25), hot * (exp(-max(seam - gap, 0.0) / (1.6 * h)) * band * 0.75 + exp(-max(abs(m) - w, 0.0) / (3.0 * h)) * 0.30 * (1.0 - band)) * (0.4 + glow));
    // A fine gold edge on both sides, only where it is whole.
    wire(o, two, abs(m) - w, 0.42 * h * mended + 0.001, N, 0.1);
    // Dust of it.
    if (chief && v > w * 1.6) {
        vec2 c = vec2(u / (9.0 * h), (v - t * 4.0) / (11.0 * h)), id = floor(c);
        vec2 z = (fract(c) - 0.3 - 0.4 * vec2(hash2(id), hash2(id + 7.0))) * 10.0 * h;
        add(o, mix(two, vec3(1.0), 0.4), exp(-dot(z, z) / (0.5 * h * h)) * (0.12 * mended + exp(-abs(past) * R / (44.0 * h))) * (1.0 - smoothstep(reach * 0.3, reach + 16.0, v)) * step(hash2(id + 3.0), 0.7));
    }
}

// Lightning: a line that is somewhere else every few moments.
float bolt(float x, float f, float seed) {
    float a = 0.0, k1 = 1.0, w = 1.0;
    for (int i = 0; i < 4; i++) {
        a += (noise(vec2(x * f * k1, seed + float(i) * 13.0)) - 0.5) * w;
        k1 *= 2.3;
        w *= 0.52;
    }
    return a;
}
void storm(inout vec4 o, vec2 px, float u, float v, float R, vec2 T, vec2 N, bool chief, float h) {
    float w = h * (chief ? 3.7 : 2.7), m = v - w * 0.72, q = m / w;
    vec3 hot = mix(one, vec3(1.0), 0.78);
    // Where it is now: two runs of it go round, one after the other.
    float way = mod(t * 62.0, R), du = apart(u - way, R), du2 = apart(u - way - R * 0.5, R);
    float run = du > 0.0 ? exp(-du / (4.0 * h)) : exp(du / (70.0 * h)), run2 = du2 > 0.0 ? exp(-du2 / (4.0 * h)) : exp(du2 / (46.0 * h));
    float live = clamp(0.16 + run + 0.7 * run2 + 0.30 * bass * act, 0.0, 1.3);
    float beat8 = floor(t * 11.0), mixb = fract(t * 11.0);
    // Inside the glass.
    float in_ = soft(abs(m) - w);
    if (in_ > 0.0) {
        over(o, vec4(two * two * 0.16, 1.0) * in_ * 0.62);
        float smoke = noise(vec2(u / h * 0.08 - t * 0.5, m / h * 0.25 + t * 0.2)) * noise(vec2(u / h * 0.19 + t * 0.35, 4.0));
        add(o, mix(two, one, 0.5), in_ * smoke * 0.75 * (0.35 + live));
    }
    for (int i = 0; i < 2; i++) {
        float f = float(i), a = mix(bolt(u / h, 0.085 + 0.05 * f, beat8 + f * 50.0), bolt(u / h, 0.085 + 0.05 * f, beat8 + 1.0 + f * 50.0), mixb * mixb);
        float d = abs(m - a * w * 1.75);
        add(o, hot, ((1.0 - smoothstep(0.05 * h, 0.55 * h, d)) * (1.0 - 0.45 * f) + exp(-d / (1.3 * h)) * 0.42) * live * in_ * (1.0 - 0.3 * f));
    }
    // The tube: clear in the middle, bright along its two edges.
    float rim = smoothstep(0.55, 1.0, abs(q)) * in_;
    float side = 0.5 + 0.5 * dot(N * sign(q), lamp);
    over(o, vec4(mix(two, one, side) * (0.25 + 0.75 * side), 1.0) * rim * 0.55);
    float gleam = (1.0 - smoothstep(0.0, 0.16, abs(q - 0.55 * sign(dot(N, lamp))))) * in_ * (0.35 + 0.4 * abs(dot(N, lamp)));
    add(o, vec3(1.0), gleam * 0.55);
    wire(o, mix(one, vec3(1.0), 0.15), abs(m) - w, 0.38 * h, N, 0.25 * live);
    add(o, one, exp(-max(abs(m) - w, 0.0) / ((2.5 + 5.0 * glow) * h)) * (1.0 - in_) * live * 0.42);
    // Silver rings hold it.
    float n = max(4.0, 2.0 * floor(R / (150.0 * h))), pitch = R / n, x = (fract(u / pitch) - 0.5) * pitch;
    if (abs(x) < 4.2 * h) {
        float a = soft(abs(m) - w - 1.1 * h) * soft(abs(x) - 3.0 * h), g = fract(x / (1.5 * h) + 0.5) - 0.5;
        vec3 c = metal(mix(one, vec3(0.8, 0.84, 0.9), 0.7), 0.42 + 0.50 * (1.0 - q * q * 0.7) * (0.35 + side * 0.65) + 0.55 * g * dot(T, lamp) - 0.25 * smoothstep(0.35, 0.5, abs(g)));
        over(o, vec4(c * a, a));
    }
    if (!chief || gems <= 0.0)
        return;
    // Every now and then it leaps out, forks, and is gone.
    for (int i = 0; i < 2; i++) {
        float f = float(i), age = t / 2.6 + f * 0.5, no = floor(age), a = fract(age) * 2.6;
        float at = hash1(no + f * 91.0) * R, flash = smoothstep(0.0, 0.04, a) * exp(-a * 5.0) * (0.65 + 0.35 * step(0.5, fract(a * 14.0)));
        float y = (v - 1.6 * w) / (17.0 * h), xx = apart(u - at, R);
        if (flash < 0.01 || y < -0.1 || y > 1.0)
            continue;
        for (int j = 0; j < 3; j++) {
            float g = float(j), root = step(0.30 * g, y + 0.001);
            float lean = (hash1(no + g * 7.0 + f) - 0.5) * 22.0 * h, bend = bolt(y, 5.0, no * 3.0 + g * 9.0 + floor(t * 22.0) * 0.4) * 9.0 * h;
            float d = abs(xx - lean * max(0.0, y - 0.30 * g) * 1.6 - (g > 0.0 ? (hash1(no + f) - 0.5) * 22.0 * h * 0.48 * g * 0.6 : 0.0) - bend);
            add(o, hot, flash * root * (1.0 - y) * ((1.0 - smoothstep(0.0, 0.65 * h, d)) + 0.45 * exp(-d / (1.6 * h))) * (1.0 - 0.3 * g));
        }
        add(o, one, flash * exp(-(abs(xx) + max(v, 0.0)) / (13.0 * h)) * 0.55);
    }
}

void live(inout vec4 o, vec2 px, float s, float side, float v, float L, vec2 T, vec2 N, bool chief, float h) {
    float R = 2.0 * L, u = side > 0.0 ? s : R - s;
    vec2 along = T * side;
    if (style < 8.5)
        sakura(o, px, u, v, R, along, N, chief, h);
    else if (style < 9.5)
        wave(o, px, s, side, v, L, T, N, chief, h);
    else if (style < 10.5)
        moon(o, px, u, v, R, along, N, chief, h);
    else if (style < 11.5)
        dragon(o, px, u, v, R, along, N, chief, h);
    else if (style < 12.5)
        kintsugi(o, px, u, v, R, along, N, chief, h);
    else
        storm(o, px, u, v, R, along, N, chief, h);
}

void main() {
    vec2 px = qt_TexCoord0 * size;
    fine = max(0.02, fwidth(px.x));
    one = light.rgb;
    two = deep.rgb;
    two *= max(1.0, 0.42 / max(0.05, max(two.r, max(two.g, two.b))));
    float sway = -2.05 + 0.35 * sin(t * 0.31);
    lamp = vec2(cos(sway), sin(sway));
    k = reach / 20.0;
    float h = k * (0.80 + 0.45 * wide);

    float db = bannerAt(px, box, cutBox), df = faceAt(px, face, cutFace);
    float side = px.x < box.x + box.z * 0.5 ? -1.0 : 1.0;
    vec2 b = box.zw * 0.5;
    bannerRun(vec2(box.x + b.x + 0.01, box.y + box.w));
    float L = runS;
    bannerRun(px);
    float s = clamp(runS, 0.0, L);
    vec2 T = runT, N = vec2(T.y, -T.x) * side;
    vec4 o = vec4(0.0);
    // The picture's edge goes under the frame.
    if (db > -12.0 && db < 1.0)
        over(o, vec4(0.0, 0.0, 0.0, 0.50 * sq(smoothstep(-11.0, 0.0, db))));
    if (db > -6.0 * h && db < reach + 24.0) {
        vec4 c = vec4(0.0);
        live(c, px, s, side, db, L, T, N, true, h);
        over(o, c * (1.0 - smoothstep(reach + 15.0, reach + 23.0, db)));
    }
    if (style < 8.5)
        petals(o, px, db, h);

    // The portrait's own, over the banner's: what lies under it goes.
    o *= clamp(df / fine + 0.5, 0.0, 1.0);
    vec2 q = px - face.xy;
    float an = atan(abs(q.x), -q.y), sd = q.x < 0.0 ? -1.0 : 1.0;
    vec2 fT = vec2(cos(an) * sd, sin(an)), fN = vec2(sin(an) * sd, -cos(an));
    if (df > 0.0 && df < 10.0)
        over(o, vec4(0.0, 0.0, 0.0, 0.50 * sq(1.0 - df / 10.0) * smoothstep(0.0, 0.3, o.a + step(db, 0.0))));
    if (df > -4.0 * h && df < 24.0 * h) {
        vec4 f = vec4(0.0);
        live(f, px, an * face.z, sd, df, PI * face.z, fT, fN, false, h * 0.85);
        over(o, f * (1.0 - smoothstep(18.0 * h, 24.0 * h, df)));
    }
    fragColor = vec4(min(o.rgb, vec3(1.0)), min(o.a, 1.0)) * qt_Opacity;
}
