#version 440
#extension GL_GOOGLE_include_directive : require
// The equalizer's response, alive: under it the sound itself as fine
// columns that take the curve's shape, over it echo strands that swing with
// the music, light that flows along the line and beats that run through it.
// The curve comes as 48 heights (0 top .. 1 foot) across the box.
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
    float t;
    float live;     // 0 switched off .. 1
    float act;
    float bass;
    float beat;
    float glow;
    vec4 l0; vec4 l1; vec4 l2; vec4 l3;
    vec4 c0; vec4 c1; vec4 c2; vec4 c3; vec4 c4; vec4 c5;
    vec4 c6; vec4 c7; vec4 c8; vec4 c9; vec4 c10; vec4 c11;
    vec4 accent;
    vec4 gold;
    vec4 shift;     // shift.glsl
    float day;      // 1: on a light ground
};
#include "daylight.glsl"
#include "shift.glsl"

float pick(vec4 v, float i) { return dot(v, step(abs(vec4(0.0, 1.0, 2.0, 3.0) - i), vec4(0.5))); }
float at(float i) {
    i = clamp(i, 0.0, 47.0);
    return pick(c0, i) + pick(c1, i - 4.0) + pick(c2, i - 8.0) + pick(c3, i - 12.0) + pick(c4, i - 16.0) + pick(c5, i - 20.0)
         + pick(c6, i - 24.0) + pick(c7, i - 28.0) + pick(c8, i - 32.0) + pick(c9, i - 36.0) + pick(c10, i - 40.0) + pick(c11, i - 44.0);
}
float band(float i) { i = clamp(i, 0.0, 15.0); return pick(l0, i) + pick(l1, i - 4.0) + pick(l2, i - 8.0) + pick(l3, i - 12.0); }
float level(float u) {
    float f = clamp(u, 0.0, 1.0) * 15.0, i = floor(f), k = f - i;
    return mix(band(i), band(i + 1.0), k * k * (3.0 - 2.0 * k));
}
void over(inout vec4 o, vec3 c, float a) { a = clamp(a, 0.0, 1.0); o = vec4(c * a, a) + o * (1.0 - a); }
void add(inout vec4 o, vec3 c, float a) { o.rgb += c * a; o.a = max(o.a, clamp(a * 0.6, 0.0, 1.0)); }

void main() {
    vec2 p = qt_TexCoord0 * size;
    float W = size.x, H = size.y, mid = H * 0.5;
    // Height and slope here, on a smooth curve through the samples.
    float f = p.x / W * 47.0, i = floor(f), k = f - i;
    float a0 = at(i - 1.0), a1 = at(i), a2 = at(i + 1.0), a3 = at(i + 2.0);
    float m1 = (a2 - a0) * 0.5, m2 = (a3 - a1) * 0.5, k2 = k * k, k3 = k2 * k;
    float y = ((2.0 * k3 - 3.0 * k2 + 1.0) * a1 + (k3 - 2.0 * k2 + k) * m1 + (3.0 * k2 - 2.0 * k3) * a2 + (k3 - k2) * m2) * H;
    float dy = ((6.0 * k2 - 6.0 * k) * a1 + (3.0 * k2 - 4.0 * k + 1.0) * m1 + (6.0 * k - 6.0 * k2) * a2 + (3.0 * k2 - 2.0 * k) * m2) * H * 47.0 / W;
    float nrm = inversesqrt(1.0 + dy * dy);
    float d = abs(p.y - y) * nrm;
    float u = p.x / W, l = level(u) * act;
    float wave = beat < 0.0 ? 0.0 : glow * (1.0 - beat) * min(1.0, beat * 11.0) * exp(-sq((u - beat * 1.2) * 9.0));
    vec4 o = vec4(0.0);

    // A grid of small crosses, octave by octave.
    vec2 g = vec2(abs(mod(p.x, W / 10.0) - W / 20.0), abs(mod(p.y - mid + 500.0 * H / 6.0 + H / 12.0, H / 6.0) - H / 12.0));
    float cr = max(clamp(1.0 - g.x, 0.0, 1.0) * clamp(3.0 - g.y, 0.0, 1.0), clamp(1.0 - g.y, 0.0, 1.0) * clamp(3.0 - g.x, 0.0, 1.0));
    over(o, vec3(0.75, 0.82, 0.92), cr * 0.20);
    over(o, vec3(0.75, 0.82, 0.92), clamp(1.0 - g.x, 0.0, 1.0) * 0.045);

    // The sound: columns from a foot that leaves room for the words, lifted or pressed by the curve.
    float cx = floor(p.x / 4.0), mu = (cx + 0.5) * 4.0 / W;
    float gain = clamp((mid - y) / mid, -1.0, 1.0);
    float foot = H - 13.0 - p.y;
    float ch = level(mu) * act * (H - 13.0) * (0.62 + 0.34 * gain) * (0.8 + 0.2 * sin(cx * 2.4 + t * 5.0));
    float col = clamp(1.6 - abs(p.x - (cx + 0.5) * 4.0), 0.0, 1.0) * clamp(ch - foot, 0.0, 1.0) * clamp(foot + 1.0, 0.0, 1.0);
    vec3 cc = mix(accent.rgb, gold.rgb, clamp(0.5 + gain, 0.0, 1.0));
    over(o, cc, col * live * (0.16 + 0.42 * foot / max(1.0, ch)));

    // Between the curve and zero.
    float lo = min(y, mid), hi = max(y, mid);
    float in_ = clamp(p.y - lo, 0.0, 1.0) * clamp(hi - p.y, 0.0, 1.0);
    float near_ = clamp((p.y - mid) / (y - mid + (y < mid ? -0.01 : 0.01)), 0.0, 1.0);
    float hatch = 0.6 + 0.4 * clamp(1.0 - abs(mod(p.x + p.y - t * 5.0, 7.0) - 3.5), 0.0, 1.0);
    over(o, y < mid ? gold.rgb : accent.rgb, in_ * (0.05 + 0.26 * near_ * near_) * hatch * mix(0.5, 1.0, live));

    // Zero, dotted.
    over(o, gold.rgb, clamp(1.0 - abs(p.y - mid), 0.0, 1.0) * step(mod(p.x, 6.0), 3.0) * 0.45);

    // Echo strands.
    for (int j = 1; j <= 4; j++) {
        float fj = float(j), s = mod(fj, 2.0) < 0.5 ? -1.0 : 1.0;
        float off = s * (1.6 + 2.0 * fj * (0.35 + 1.7 * l)) * (0.55 + 0.45 * sin(u * (9.0 + 3.0 * fj) - t * (0.7 + 0.25 * fj) + fj));
        float e = abs(p.y - y - off) * nrm;
        add(o, mix(accent.rgb, vec3(0.85, 0.90, 1.0), 0.25 * fj), clamp(1.0 - e, 0.0, 1.0) * (0.40 - 0.07 * fj + 0.4 * l) * mix(0.25, 1.0, live));
    }

    // The line, and the light in it.
    float fl = 0.5 + 0.5 * sin(u * 26.0 - t * 2.2) * sin(u * 11.0 - t * 1.1);
    over(o, mix(gold.rgb, vec3(1.0, 0.98, 0.88), 0.55 * fl * live + wave), clamp(1.45 - d, 0.0, 1.0) * mix(0.6, 1.0, live));
    add(o, gold.rgb, exp(-d / (2.5 + 2.0 * l)) * (0.16 + 0.35 * l + 0.9 * wave) * live);
    // Two lights that travel along it.
    for (int j = 0; j < 2; j++) {
        float x = (fract(t * 0.07 + float(j) * 0.5) * 1.2 - 0.1) * W, b = x - p.x;
        add(o, vec3(1.0, 0.95, 0.78), live * (b > 0.0 ? exp(-b / 34.0) : exp(b * 0.9)) * exp(-d * d / 1.8) * 0.9);
        add(o, vec3(1.0, 0.97, 0.88), live * exp(-b * b / 1.0 - d / 4.5) * 0.7);
    }
    float e = smoothstep(0.0, 10.0, p.x) * smoothstep(0.0, 10.0, W - p.x);
    fragColor = o * e * qt_Opacity;
    fragColor.rgb = shifted(fragColor.rgb, shift);
    if (day > 0.5)
        fragColor = inkOf(fragColor / max(qt_Opacity, 0.001), 1.0) * qt_Opacity;
}
