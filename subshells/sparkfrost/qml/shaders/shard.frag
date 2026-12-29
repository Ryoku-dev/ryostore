#version 440
#extension GL_GOOGLE_include_directive : require
// The life inside an ice shard: stars and a slow cloud deep in it, planes
// that catch the light in turn, a gleam that crosses, and a light that runs
// along its rim. kind: 0 start, 1 prism, 2 mid, 3 end (see Shard.qml).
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
    float tip;
    float cut;
    float kind;
    float seed;
    float t;
    float bass;
    vec4 accent;
    vec4 shift;     // shift.glsl
};
#include "shift.glsl"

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

void main() {
    vec2 p = qt_TexCoord0 * size;
    float w = size.x, h = size.y;
    // Distance inside the outline, px.
    float v = abs(p.y - h * 0.5) / (h * 0.5) * tip;
    float n = h * 0.5 / length(vec2(h * 0.5, tip));
    float d = min(p.y, h - p.y);
    d = min(d, kind < 0.5 ? min(p.x, (p.x + p.y - cut) * 0.7071) : (p.x - v) * n);
    if (kind < 1.5) d = min(d, (w - v - p.x) * n);
    else if (kind < 2.5) d = min(d, min(w - p.x, (w - p.x + p.y - cut) * 0.7071));
    else d = min(d, min(w - p.x, (w - p.x + h - p.y - cut) * 0.7071));
    float in_ = clamp(d, 0.0, 1.0);
    if (in_ <= 0.0) { fragColor = vec4(0.0); return; }

    vec3 c = vec3(0.0);
    float cl = noise(vec2(p.x / 60.0 + seed * 30.0 + t * 0.05, p.y / 22.0)) * 0.6 + noise(vec2(p.x / 24.0 - t * 0.09, p.y / 12.0 + seed * 9.0)) * 0.4;
    c += accent.rgb * smoothstep(0.4, 0.85, cl) * (0.16 + 0.22 * bass);
    // Slanted planes, each lit at its own moment.
    float pl = (p.x + p.y * 0.8) / 34.0 + seed * 11.0, id = floor(pl);
    float lit = 0.5 + 0.5 * sin(t * 0.55 + hash2(vec2(id, seed)) * 6.28);
    c += vec3(0.62, 0.86, 1.0) * lit * lit * 0.085 * (1.0 - fract(pl));
    c += vec3(0.8, 0.95, 1.0) * clamp(1.0 - fract(pl) * 34.0, 0.0, 1.0) * 0.12 * lit;
    // Stars.
    vec2 g = p / 12.0 + seed * 50.0, gi = floor(g);
    float sh = hash2(gi);
    if (sh < 0.2) {
        vec2 q = (fract(g) - 0.5) * 12.0;
        c += vec3(0.9, 0.97, 1.0) * exp(-dot(q, q) / 0.6) * (0.35 + 0.35 * sin(t * (1.0 + 4.0 * sh) + sh * 70.0));
    }
    // The gleam, every ten seconds or so.
    float gx = fract(t * 0.095 + seed) * 5.0 * (w + 80.0) / 1.6 - 40.0;
    float gd = p.x + p.y * 0.6 - gx;
    c += vec3(0.85, 0.97, 1.0) * (exp(-gd * gd / 160.0) * 0.17 + exp(-sq(gd + 22.0) / 10.0) * 0.10);
    // A light round the rim: along the top, back along the foot.
    float s = p.y < h * 0.5 ? p.x : 2.0 * w - p.x;
    float at = fract(t * 0.075 + seed * 0.7) * 2.0 * w, b = mod(at - s, 2.0 * w);
    float run = exp(-b / 42.0);
    c += mix(vec3(1.0), accent.rgb, 0.4) * run * (clamp(2.0 - d, 0.0, 1.0) + 0.35 * exp(-d / 3.5));
    c += vec3(0.7, 0.9, 1.0) * clamp(1.0 - abs(d - 4.0), 0.0, 1.0) * 0.10;
    float a = clamp(max(c.r, max(c.g, c.b)), 0.0, 1.0);
    fragColor = vec4(c, a * 0.6) * in_ * qt_Opacity;
    fragColor.rgb = shifted(fragColor.rgb, shift);
}
