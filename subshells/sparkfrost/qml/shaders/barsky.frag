#version 440
#extension GL_GOOGLE_include_directive : require
// The bar's ground: the dark that deepens toward the screen's edge with a
// thin night sky in it, a scale of ticks along the very edge with a glint
// that wanders over it, and in the open stretches either side of the clock
// a bundle of threads that part and meet, with lights that run out from the
// clock. style 1 is the band: a full plate with a double rule under it.

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;
    float lineY;
    float t;
    float style;    // 0 line, 1 band, 2 shards (threads only)
    vec2 gapL;      // x from, to
    vec2 gapR;
    float inkTop;   // how dark, at the edge
    float inkMid;
    float stars;    // 0..1.5
    float threads;  // 0..1.5
    float bass;
    float beat;     // 0..1 as it runs, below 0 none
    vec4 ink;
    vec4 accent;
    vec4 gold;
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
float starsAt(vec2 p, float cell, float keep, float cross_) {
    vec2 g = p / cell, id = floor(g);
    float h = hash2(id);
    if (h > keep) return 0.0;
    vec2 q = (fract(g) - vec2(0.25 + 0.5 * hash2(id + 7.0), 0.25 + 0.5 * hash2(id + 13.0))) * cell;
    float tw = 0.55 + 0.45 * sin(t * (0.6 + 2.0 * hash2(id + 2.0)) + h * 80.0);
    float v = exp(-dot(q, q) / 0.6);
    v += cross_ * 0.7 * (exp(-abs(q.x) / (1.5 + 2.5 * tw) - q.y * q.y / 0.35) + exp(-abs(q.y) / (1.5 + 3.0 * tw) - q.x * q.x / 0.35));
    return v * tw;
}
// Threads across one open stretch; `from` is the clock's end.
vec3 strands(vec2 p, vec2 gap, float from) {
    float w = gap.y - gap.x;
    if (w < 24.0 || p.x < gap.x || p.x > gap.y) return vec3(0.0);
    float s = (p.x - gap.x) / w;
    if (from > 0.5) s = 1.0 - s;            // 0 at the clock
    float env = pow(max(0.0, sin(3.14159265 * s)), 0.6);
    float y = p.y - lineY;
    vec3 col = vec3(0.0);
    float amp = min(9.0, min(lineY - 4.0, size.y - lineY - 6.0));
    for (int i = 0; i < 6; i++) {
        float f = float(i);
        float yy = amp * env * (0.25 + 0.16 * f) * sin(s * (w / 95.0) * (0.8 + 0.12 * f) + f * 1.3 - t * (0.16 + 0.05 * f)) * (1.0 + 0.4 * bass);
        if (i == 0) yy = 0.0;
        float d = abs(y - yy);
        col += mix(vec3(0.70, 0.80, 0.92), accent.rgb, f * 0.12) * clamp(1.0 - d, 0.0, 1.0) * (i == 0 ? 0.34 : 0.13);
    }
    // Lights leave the clock, each with a tail.
    for (int i = 0; i < 2; i++) {
        float at = fract(t * 0.085 + float(i) * 0.5 + from * 0.23) * 1.2;
        float b = (at - s) * w;
        float tail = b > 0.0 ? exp(-b / 46.0) : exp(b * 1.2);
        col += gold.rgb * tail * exp(-y * y / 1.6) * 0.85;
        col += vec3(1.0, 0.98, 0.9) * exp(-(b * b + y * y * 1.6) / 5.0) * 0.9;
        col += vec3(1.0, 0.95, 0.8) * exp(-abs(y) / 3.6 - b * b / 0.7) * 0.6;
    }
    if (beat >= 0.0) {
        float b = (beat * 1.1 - s) * w;
        col += accent.rgb * exp(-b * b / 260.0) * exp(-abs(y) / 5.0) * (1.0 - beat) * 0.9;
    }
    // Beads stand where the threads begin and end.
    vec2 e = vec2(min(p.x - gap.x, gap.y - p.x) - 3.0, y);
    col += vec3(0.8, 0.87, 0.95) * clamp(2.6 - abs(e.x) - abs(e.y), 0.0, 1.0) * 0.6;
    return col;
}

void main() {
    vec2 p = qt_TexCoord0 * size;
    float v = p.y / size.y;
    float bandH = size.y - 4.0;
    float a;
    if (style < 0.5)
        a = v < 0.6 ? mix(inkTop, inkMid, v / 0.6) : inkMid * smoothstep(1.0, 0.6, v);
    else if (style < 1.5)
        a = inkTop * clamp(bandH - p.y + 0.5, 0.0, 1.0);
    else
        a = 0.0;
    vec3 col = ink.rgb;
    float sky = style < 0.5 ? smoothstep(1.0, 0.55, v) : (style < 1.5 ? 1.0 : 0.0);
    float n = noise(vec2(p.x / 150.0 + t * 0.015, p.y / 60.0)) * 0.6 + noise(vec2(p.x / 58.0 - t * 0.03, p.y / 26.0 + 5.0)) * 0.4;
    col += stars * smoothstep(0.45, 0.85, n) * mix(vec3(0.05, 0.08, 0.16), accent.rgb * 0.17, n) * (0.8 + 0.8 * bass);
    col *= a;
    // The bright ones only where nothing is written.
    float clear_ = max(smoothstep(gapL.x + 6.0, gapL.x + 16.0, p.x) * smoothstep(gapL.y - 6.0, gapL.y - 16.0, p.x),
                       smoothstep(gapR.x + 6.0, gapR.x + 16.0, p.x) * smoothstep(gapR.y - 6.0, gapR.y - 16.0, p.x));
    vec3 light = stars * sky * (starsAt(p + vec2(t * 0.5, 0.0), 17.0, 0.18, 0.0) * 0.34 + starsAt(p + vec2(t * 1.3, 0.0), 61.0, 0.22, 1.0) * 0.55 * clear_) * mix(vec3(0.78, 0.88, 1.0), vec3(1.0, 0.95, 0.82), 0.3);

    light += threads * (strands(p, gapL, 1.0) + strands(p, gapR, 0.0));

    if (style < 0.5) {
        // The scale on the edge, with a glint that wanders along it.
        float k = floor(p.x / 8.0), tx = abs(p.x - (k + 0.5) * 8.0);
        float lng = mod(k, 10.0) < 0.5 ? 5.0 : (mod(k, 5.0) < 0.5 ? 3.5 : 2.0);
        float gleam = p.x - size.x * (0.5 + 0.5 * sin(t * 0.11));
        light += threads * clamp(1.0 - tx, 0.0, 1.0) * clamp(lng - p.y + 0.5, 0.0, 1.0) * mix(vec3(0.7, 0.8, 0.9) * 0.22, gold.rgb, exp(-gleam * gleam / 9000.0));
    } else if (style < 1.5) {
        // The double rule, a light that crosses it, and hatching between.
        float r1 = clamp(1.0 - abs(p.y - bandH), 0.0, 1.0), r2 = clamp(1.0 - abs(p.y - bandH - 2.5), 0.0, 1.0);
        float at = fract(t * 0.045) * (size.x + 600.0) - 300.0, b = at - p.x;
        float run = b > 0.0 ? exp(-b / 150.0) : exp(b / 3.0);
        light += (r1 * 0.40 + r2 * 0.20) * vec3(0.72, 0.80, 0.90) + gold.rgb * run * (r1 + 0.5 * r2 + 0.30 * exp(-abs(p.y - bandH) / 5.0));
        a = max(a, max(r1, r2) * 0.5);
        float hx = abs(p.x - size.x * 0.5);
        float hatch = clamp(1.0 - abs(mod(p.x + p.y - t * 2.0, 6.0) - 3.0), 0.0, 1.0) * clamp(p.y - bandH + 6.0, 0.0, 1.0) * clamp(bandH - 1.0 - p.y, 0.0, 1.0);
        light += hatch * 0.22 * smoothstep(size.x * 0.13, 0.0, hx - 60.0) * mix(vec3(0.7), gold.rgb, 0.6) * threads;
    }
    float la = clamp(max(light.r, max(light.g, light.b)), 0.0, 1.0);
    fragColor = vec4(col + light, clamp(a + la * (1.0 - a), 0.0, 1.0)) * qt_Opacity;
    fragColor.rgb = shifted(fragColor.rgb, shift);
}
