#version 440
#extension GL_GOOGLE_include_directive : require
// The light that opens a broken lock screen: a star flares where it was
// struck, then two walls of sound part from the middle and carry the stars
// away to both sides. Output is premultiplied, mostly light.

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;
    vec2 hit;
    float unit;
    float at;       // seconds since the strike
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

void main() {
    vec2 q = (qt_TexCoord0 * size - hit) / unit;
    vec2 s = vec2(abs(q.x), q.y);
    float side = 0.5 * size.x / unit;
    vec3 ice = mix(accent.rgb, vec3(0.86, 0.96, 1.0), 0.5), ac = accent.rgb;
    // Ice stays ice under a warm accent.
    ice = mix(ice, vec3(0.72, 0.91, 1.0), 0.85 * step(accent.b, accent.r));
    vec3 c = vec3(0.0);

    // ── The strike: a four pointed star, a ring, fine rays
    float r = length(q);
    float f = smoothstep(0.0, 0.10, at) * (1.0 - smoothstep(0.22, 0.75, at));
    if (f > 0.0) {
        float len = 0.10 + 0.55 * smoothstep(0.0, 0.35, at);
        float star = exp(-abs(q.y) * 260.0 / (1.0 + 2.0 * f)) * exp(-s.x / len * 3.0) + exp(-s.x * 260.0 / (1.0 + 2.0 * f)) * exp(-abs(q.y) / len * 4.2);
        c += mix(ice, vec3(1.0), 0.6) * star * f * 1.2;
        c += ice * exp(-r * 13.0) * f * 0.9;
        float a = atan(q.y, q.x);
        float ray = pow(hash21(vec2(floor(a * 30.0), 3.0)), 6.0);
        c += ac * ray * exp(-r * 5.0) * f * 0.8;
    }
    float w = max(0.0, at - 0.10);
    c += ice * exp(-abs(r - w * 1.9) * 90.0) * exp(-w * 3.4) * 0.8 * step(0.001, w);

    // ── The walls: strands of sound standing on end, going outward
    float e = clamp((at - 0.42) / 1.25, 0.0, 1.0);
    if (e > 0.0 && e < 1.0) {
        float go = e * e * (3.0 - 2.0 * e);
        float front = go * (side + 0.30) - 0.02;
        float live = smoothstep(0.0, 0.10, e) * (1.0 - smoothstep(0.80, 1.0, e));
        float tall = 1.0 - 0.25 * smoothstep(0.2, 0.75, abs(q.y));
        for (int n = 0; n < 6; n++) {
            float k = float(n);
            float x = front - 0.030 * k * (1.0 + 2.0 * go) + sin(q.y * (6.0 + 1.6 * k) + at * (3.2 + 0.5 * k) + k * 1.3) * (0.014 + 0.011 * k) * (0.6 + go);
            float d = abs(s.x - x) * unit;
            c += mix(ice, ac, k / 6.0) * (clamp(1.4 - d, 0.0, 1.0) * (0.85 - 0.11 * k) + exp(-d * 0.11) * 0.10) * live * tall;
        }
        // Needles lying on the first strand, long where the sound swells.
        float cell = 0.026, id = floor(q.y / cell), h = hash21(vec2(id, 8.0));
        float x = front + sin(q.y * 6.0 + at * 3.2) * 0.014 * (0.6 + go);
        float lng = 0.015 + 0.085 * h * h * (0.6 + 0.4 * sin(at * 9.0 + id));
        float thin = max(0.0, 1.0 - abs(s.x - x) / lng);
        c += mix(ice, gold.rgb, step(0.84, h)) * clamp(1.0 + (0.0022 * thin - abs(q.y - (id + 0.5) * cell)) * unit, 0.0, 1.0) * step(0.001, thin) * live;
        // The air behind them clears; a veil of light trails the wall.
        float behind = front - s.x;
        c += ac * smoothstep(-0.02, 0.02, behind) * exp(-max(behind, 0.0) * 7.0) * 0.13 * live;
        // Stars swept along, each at its own pace.
        for (int n = 0; n < 2; n++) {
            float k = float(n);
            vec2 g = vec2(s.x - front * (0.90 - 0.22 * k), q.y + 0.03 * k) / (0.105 - 0.03 * k);
            vec2 i = floor(g);
            float hh = hash21(i + 5.0 + 40.0 * k);
            if (hh < 0.55 && i.x > -6.0 && i.x < 2.0) {
                vec2 d = abs(g - i - 0.25 - 0.5 * vec2(hash21(i + 1.0), hash21(i + 2.0))) * (0.105 - 0.03 * k) * unit;
                float big = 1.0 + 3.0 * hh;
                float st = exp(-dot(d, d) / (big * 1.6)) + exp(-d.x * 1.3) * exp(-d.y / (3.0 * big)) + exp(-d.y * 1.3) * exp(-d.x / (3.0 * big));
                c += mix(ice, gold.rgb, step(0.40, hh)) * st * (0.6 + 0.4 * sin(at * 14.0 + hh * 60.0)) * live * smoothstep(-6.0, -2.0, i.x);
            }
        }
    }
    float a = clamp(max(c.r, max(c.g, c.b)), 0.0, 1.0);
    fragColor = vec4(min(c, vec3(1.0)), a * 0.55) * qt_Opacity;
    fragColor.rgb = shifted(fragColor.rgb, shift);
}
