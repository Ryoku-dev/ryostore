#version 440
#extension GL_GOOGLE_include_directive : require
// One seal of the power menu. kind 0: a six sided crystal, cut like a gem,
// that grows points when it is picked. kind 1: a circle drawn by one stroke of
// the brush, with a red sun rising in it. Both are the same left and right.
// Drawn only while the menu is open.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;
    float rad;      // the seal's own radius, px
    float kind;
    float come;     // 0..1, how much of it is there
    float lit;      // 0..1, picked
    float arm;      // 0..1, asked once: the ring closes
    float t;
    float seed;
    vec4 accent;
    vec4 metal;
    vec4 shift;     // shift.glsl
};
#include "shift.glsl"

const float PI = 3.14159265;
float hash1(vec2 p) {
    vec3 q = fract(vec3(p.xyx) * 0.1031);
    q += dot(q, q.yzx + 33.33);
    return fract((q.x + q.y) * q.z);
}
float noise(vec2 p) {
    vec2 i = floor(p), f = fract(p), u = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash1(i), hash1(i + vec2(1.0, 0.0)), u.x),
               mix(hash1(i + vec2(0.0, 1.0)), hash1(i + vec2(1.0, 1.0)), u.x), u.y);
}
float veins(vec2 p) { return 1.0 - abs(2.0 * noise(p) - 1.0); }
void over(inout vec4 c, vec3 rgb, float a) {
    a = clamp(a, 0.0, 1.0);
    c = vec4(rgb * a, a) + c * (1.0 - a);
}
void add(inout vec4 c, vec3 rgb, float a) {
    c.rgb += rgb * a;
    c.a = max(c.a, clamp(a, 0.0, 1.0) * 0.6);
}

// A point of crystal along +x: from x0, len long, w wide; .x the distance
// inside (px), .y which face, .z how far along.
vec3 point(vec2 p, float x0, float len, float w) {
    float u = (p.x - x0) / max(len, 0.01);
    float half1 = w * min(smoothstep(-0.02, 0.28, u) * 1.0, (1.0 - u) / 0.72);
    return vec3(half1 - abs(p.y), sign(p.y), u);
}

vec4 ice(vec2 p) {
    vec4 c = vec4(0.0);
    vec3 cold = shifted(vec3(0.62, 0.90, 1.0), shift), dark = shifted(vec3(0.035, 0.085, 0.125), shift);
    float r = length(p), R = rad * mix(0.55, 1.0, come);
    // Sixfold: points stand at the corners, and smaller ones between.
    float a = atan(p.x, -p.y), six = PI / 3.0;
    float k = floor(a / six + 0.5), b = a - k * six;
    vec2 f = r * vec2(cos(b), sin(b));
    float grow = come * come * (0.30 + 0.62 * lit + 0.22 * arm);
    // A halo behind it.
    add(c, mix(cold, accent.rgb, 0.45), (0.10 + 0.30 * lit) * exp(-max(r - R, 0.0) / (rad * 0.34)) * come * smoothstep(size.x * 0.5, size.x * 0.36, r));
    for (int n = 2; n >= 0; n--) {
        float side = n == 0 ? 0.0 : (n == 1 ? 0.19 : 0.36);
        vec2 g = vec2(f.x, abs(f.y));
        // Mirrored inside the sixth, leaning out.
        float s = sin(side), o = cos(side);
        g = vec2(g.x * o + g.y * s, g.y * o - g.x * s);
        float len = rad * grow * (n == 0 ? 1.0 : (n == 1 ? 0.62 : 0.40));
        vec3 q = point(g, R * (0.90 - 0.05 * float(n)), len, rad * (n == 0 ? 0.105 : 0.075));
        float m = smoothstep(-0.7, 0.7, q.x);
        float face = 0.5 + 0.5 * sin(k * 1.9 + q.y * 1.2 + 0.6);
        vec3 body = mix(dark * 2.2, cold, 0.20 + 0.45 * face) * (0.55 + 0.6 * q.z);
        over(c, body, m * 0.86);
        add(c, cold, m * exp(-abs(q.x - 0.9) / 0.8) * (0.35 + 0.35 * lit));
        add(c, vec3(1.0), m * exp(-abs(g.y) / 0.7) * 0.30);
    }
    // The hexagon, a corner up.
    vec2 h = abs(p);
    float d = R - max(h.x, h.x * 0.5 + h.y * 0.8660254);
    float m = smoothstep(-0.7, 0.7, d);
    float bev = rad * 0.17;
    // Which of the six faces of the cut, and how it stands to the light.
    float fa = floor(a / six), turn = (fa + 0.5) * six;
    float face = 0.5 + 0.5 * cos(turn + 0.75);
    float frost = veins(p / rad * 2.3 + seed * 9.0) * 0.6 + veins(p / rad * 5.1 + seed * 5.0) * 0.4;
    vec3 table = mix(dark, cold * 0.42, 0.16 + 0.20 * pow(frost, 4.0) + 0.18 * (0.5 - 0.5 * p.y / R));
    table += mix(cold, accent.rgb, 0.6) * lit * (0.10 + 0.34 * exp(-r / (rad * 0.42)));
    table += cold * pow(frost, 14.0) * (0.18 + 0.30 * lit);
    vec3 rim = mix(dark * 1.7, cold * 0.86, 0.10 + 0.72 * face * face) + cold * 0.10 * noise(p * 0.35);
    float in1 = smoothstep(bev - 0.7, bev + 0.7, d);
    over(c, mix(rim, table, in1), m * mix(0.95, 0.90, in1));
    // Edges of the cut: outside, inside, and where two faces meet.
    float meet = abs(fract(a / six) - 0.5) - 0.5;
    add(c, cold, m * exp(-abs(d - 0.8) / 0.7) * (0.55 + 0.45 * lit));
    add(c, cold, exp(-abs(d - bev) / 0.6) * (0.30 + 0.35 * lit) * m);
    add(c, cold, exp(-abs(meet * six * r) / 0.6) * (1.0 - in1) * m * 0.5);
    // A light that passes over, from both sides to the middle.
    float pass = fract(t * 0.11 + seed) * 3.2 - 1.0, g = abs(p.x) / R + p.y / R * 0.45;
    add(c, vec3(1.0), m * exp(-abs(g - (1.4 - pass)) / 0.05) * (0.10 + 0.16 * lit));
    // Asked once: a ring of sixty lights closes from the top, both ways.
    if (arm > 0.001) {
        float ring = rad * 1.50, w = abs(r - ring), at = abs(a) / PI;
        float tick = smoothstep(0.30, 0.16, abs(fract(a / (PI / 30.0) + 0.5) - 0.5));
        float on = smoothstep(arm + 0.01, arm - 0.01, at * 1.02);
        add(c, metal.rgb, exp(-w / 0.9) * 0.22 * smoothstep(0.0, 0.1, arm));
        add(c, metal.rgb, smoothstep(4.6, 3.6, w) * tick * on * 0.95);
        add(c, metal.rgb, exp(-abs(at - arm) * 26.0) * exp(-w / 5.0) * 0.7 * step(arm, 0.995));
    }
    return c;
}

vec4 ink(vec2 p) {
    vec4 c = vec4(0.0);
    vec3 bone = shifted(vec3(0.90, 0.87, 0.83), shift), red = accent.rgb;
    float r = length(p), R = rad;
    float a = atan(p.x, p.y);              // 0 at the bottom, both ways
    float s = abs(a) / PI;                 // 0 bottom .. 1 top
    // Black inside, a disc of wet ink, engraved with fine circles.
    float disc = smoothstep(0.7, -0.7, r - R * 0.93 * smoothstep(0.0, 0.7, come));
    over(c, vec3(0.022, 0.019, 0.018), disc * 0.94);
    float line = smoothstep(0.55, 0.0, abs(fract(r / 4.0) - 0.5) * 4.0 - 0.15);
    add(c, bone, disc * line * 0.045 * (1.0 - lit));
    // The sun comes up as the seal is picked, cut by lines toward the sea.
    float up = lit * lit * (3.0 - 2.0 * lit), S = R * 0.70;
    vec2 q = p - vec2(0.0, (1.0 - up) * R * 0.75);
    float sun = smoothstep(0.7, -0.7, length(q) - S) * disc * smoothstep(0.0, 0.25, lit);
    float y = q.y / S, slit = 0.0;
    if (y > 0.05) {
        float n = (y - 0.05) * 7.0, w = 0.12 + 0.50 * y;
        slit = smoothstep(w * 0.5 + 0.06, w * 0.5 - 0.06, abs(fract(n) - 0.5));
    }
    vec3 hot = mix(red * 0.72, red * 1.12 + 0.03, 0.5 - 0.5 * y) * (0.94 + 0.10 * noise(p * vec2(0.05, 0.9)));
    over(c, hot, sun * (1.0 - slit * 0.92));
    add(c, red, disc * up * 0.20 * exp(-max(length(q) - S, 0.0) / (R * 0.10)) * (1.0 - sun));
    // The stroke: from the bottom both ways, meeting at the top. Full where
    // the brush lands, dry and split into hairs where it lifts.
    float w = R * (0.150 - 0.075 * s) * (0.85 + 0.3 * noise(vec2(s * 5.0, 3.0 + seed)));
    float mid = R * (1.0 + 0.020 * sin(s * 5.0 + seed));
    float e = (r - mid) / w;
    float hair = noise(vec2(e * 6.5 + 20.0, s * 3.2 + 1.0)) * 0.65 + noise(vec2(e * 15.0 + 9.0, s * 7.0)) * 0.35;
    float dry = smoothstep(0.25, 1.0, s);
    float body = smoothstep(1.0, 0.86, abs(e) + (hair - 0.5) * 0.5 * (0.4 + dry));
    body *= mix(1.0, smoothstep(0.30, 0.52, hair + 0.10), dry);
    float laid = smoothstep(come * 1.06, come * 1.06 - 0.05, s + (hair - 0.5) * 0.08);
    over(c, mix(bone * 0.80, bone, hair) * (0.86 + 0.20 * lit), body * laid);
    // Drops thrown off, the same on both sides.
    for (int n = 0; n < 5; n++) {
        float h = hash1(vec2(float(n), 3.0 + floor(seed * 40.0))), g = (0.25 + 0.62 * h) * PI;
        vec2 o = vec2(sin(g), cos(g)) * R * (1.20 + 0.16 * hash1(vec2(float(n), 8.0)));
        float dot1 = length(vec2(abs(p.x), p.y) - o) - (0.8 + 2.2 * hash1(vec2(float(n), 6.0))) * (0.5 + 0.7 * lit);
        over(c, bone, smoothstep(0.6, -0.6, dot1) * smoothstep(0.7, 1.0, come) * (0.45 + 0.5 * lit));
    }
    // Asked once: a second, red stroke closes round the first.
    if (arm > 0.001) {
        float w2 = R * 0.050 * (0.8 + 0.5 * noise(vec2(s * 6.0, 7.0))), e2 = (r - R * 1.36) / w2;
        float h2 = noise(vec2(e2 * 4.0 + 5.0, s * 5.0));
        float on = smoothstep(arm * 1.05, arm * 1.05 - 0.03, s);
        over(c, red, smoothstep(1.0, 0.7, abs(e2) + (h2 - 0.5) * 0.7) * on);
        add(c, red, exp(-abs(r - R * 1.36) / (R * 0.10)) * on * 0.22);
    }
    return c;
}

void main() {
    vec2 p = (qt_TexCoord0 - 0.5) * size;
    vec4 c = kind > 0.5 ? ink(p) : ice(p) * smoothstep(0.0, 0.25, come);
    fragColor = clamp(c, 0.0, 1.0) * qt_Opacity;
}
