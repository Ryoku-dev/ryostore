#version 440
#extension GL_GOOGLE_include_directive : require
// A slider as an energy channel, standing (a band of the equalizer) or
// lying (every horizontal slider): a pointed channel with a scale of teeth on
// both sides, light that flows from zero to the value and ends in a flare,
// and behind it the band's own sound, rising and falling.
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
    float pad;      // px above and below the scale
    float value;    // 0..1 up the scale
    float zero;
    float sound;    // 0..1
    float hot;
    float live;     // 0 switched off .. 1
    float seed;
    float t;
    float lying;    // 1: runs left to right
    vec4 tone;
    vec4 gold;
    vec4 line;
    float day;      // 1: on a light ground
};
#include "daylight.glsl"

float hash(float n) { return fract(sin(n * 127.1 + seed * 311.7) * 43758.5453); }
void over(inout vec4 o, vec3 c, float a) { a = clamp(a, 0.0, 1.0); o = vec4(c * a, a) + o * (1.0 - a); }

void main() {
    vec2 p = qt_TexCoord0 * size, box = size;
    if (lying > 0.5) {
        p = vec2(p.y, size.x - p.x);
        box = size.yx;
    }
    float H = box.y - 2.0 * pad, x = p.x - box.x * 0.5;
    float s = 1.0 - (p.y - pad) / H;                    // 0 foot .. 1 head
    float y = p.y - pad;
    vec4 o = vec4(0.0);
    float in_ = clamp(y + 0.5, 0.0, 1.0) * clamp(H - y + 0.5, 0.0, 1.0);

    // The sound behind.
    float su = s / max(0.02, sound);
    over(o, tone.rgb, in_ * live * step(s, sound) * exp(-x * x / 60.0) * (0.10 + 0.22 * su * su));
    over(o, mix(tone.rgb, vec3(1.0), 0.4), live * exp(-sq((s - sound) * H) / 1.2) * exp(-x * x / 40.0) * 0.7 * step(0.01, sound));

    // The channel: two lines that meet in a point at each end.
    float ends = min(y, H - y);
    float half_ = 3.4 * clamp(ends / 7.0, 0.0, 1.0);
    over(o, vec3(0.02, 0.03, 0.05), clamp(half_ - abs(x) + 0.5, 0.0, 1.0) * in_ * 0.75);
    over(o, line.rgb, clamp(1.0 - abs(abs(x) - half_), 0.0, 1.0) * in_ * (0.34 + 0.35 * hot));

    // What is set, from zero.
    float lo = min(zero, value), hi = max(zero, value);
    float set_ = clamp((s - lo) * H + 0.5, 0.0, 1.0) * clamp((hi - s) * H + 0.5, 0.0, 1.0);
    float dir = value >= zero ? 1.0 : -1.0;
    float way = clamp((s - zero) / (abs(value - zero) + 1e-3) * dir, 0.0, 1.0);
    vec3 c = mix(gold.rgb, tone.rgb, dir < 0.0 ? 0.75 : 0.12);
    float fl = 0.5 + 0.5 * sin(s * 40.0 - dir * t * 4.5 + seed * 20.0) * sin(s * 17.0 - dir * t * 2.3);
    float fill = clamp(2.2 - abs(x), 0.0, 1.0) * set_;
    over(o, (c * (0.45 + 0.55 * way) + vec3(0.45) * fl * way) * mix(0.45, 1.0, live), fill);
    over(o, c, set_ * exp(-abs(x) / 4.0) * 0.30 * way * live);

    // Teeth, every half decibel's worth of room; the sixth are long.
    float N = 24.0, k = floor(s * N + 0.5);
    float ty = abs(s * N - k) * H / N;
    float lng = mod(k, 6.0) < 0.5 ? 1.0 : 0.0;
    float len = 2.2 + 2.6 * lng;
    float on = step(lo * N - 0.1, k) * step(k, hi * N + 0.1) * step(0.004, hi - lo);
    float jig = on * live * 1.8 * (0.5 + 0.5 * sin(t * 5.0 + k * 1.7));
    float tooth = clamp(1.0 - ty, 0.0, 1.0) * clamp(abs(x) - 5.0, 0.0, 1.0) * clamp(5.0 + len + jig - abs(x) + 0.5, 0.0, 1.0) * clamp(H + 1.0 - abs(y * 2.0 - H) * 0.5 - H * 0.5 + 0.5, 0.0, 1.0);
    over(o, mix(line.rgb, mix(c, vec3(1.0), 0.25), on), tooth * mix(0.26 + 0.2 * hot, 0.95, on) * mix(0.6, 1.0, live));
    // Zero.
    over(o, gold.rgb, clamp(1.0 - abs((s - zero) * H), 0.0, 1.0) * clamp(9.0 - abs(x), 0.0, 1.0) * 0.75);

    // The head: a flare, and a ring whose arcs turn.
    vec2 q = vec2(x, (s - value) * H);
    float r = length(q), an = atan(q.y, q.x);
    float R = 8.0 + 1.5 * hot;
    float ring = clamp(1.0 - abs(r - R), 0.0, 1.0) * smoothstep(-0.2, 0.3, sin(an * 2.0 + t * (0.7 + 1.6 * hot) + seed * 9.0));
    over(o, mix(c, vec3(1.0, 0.98, 0.86), 0.5), ring * (0.35 + 0.6 * hot) * mix(0.4, 1.0, live));
    float fla = exp(-abs(q.x) / (5.0 + 2.5 * hot) - q.y * q.y / 0.8) * (0.75 + 0.25 * sin(t * 3.0 + seed * 7.0));
    over(o, vec3(1.0, 0.97, 0.85), fla * live * 0.9);

    // Sparks leave the head.
    for (int i = 0; i < 4; i++) {
        float f = float(i), life = fract(t * (0.4 + 0.3 * hash(f)) + hash(f + 5.0));
        vec2 e = q - vec2((hash(f + 9.0) - 0.5) * 20.0 * life, dir * life * 24.0);
        over(o, mix(c, vec3(1.0), 0.6), exp(-dot(e, e) / 0.7) * sin(life * 3.1416) * live * step(0.02, abs(value - zero)));
    }
    fragColor = o * qt_Opacity;
    if (day > 0.5)
        fragColor = inkOf(fragColor / max(qt_Opacity, 0.001), 1.0) * qt_Opacity;
}
