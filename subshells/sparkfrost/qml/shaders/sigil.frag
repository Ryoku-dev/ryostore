#version 440
#extension GL_GOOGLE_include_directive : require
// A medallion behind an icon. Off: a dark lens in a hairline ring with a
// broken arc. On: a ring of gold light, a turning scale of ticks, two small
// circles riding the ring and a breath of light inside. kind 1 is a faceted
// metal star behind the lens, for the nodes of a constellation; kind 2 is
// the ring alone, round a portrait.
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
    float px;       // the item's side, px
    float radius;   // the ring's radius, px
    float t;
    float on;       // 0..1
    float hover;    // 0..1
    float kind;
    float seed;
    float bone;     // 1: the Ryoku edition's ink, no blue
    vec4 gold;
    vec4 line;
    vec4 shift;     // shift.glsl
    float day;      // 1: on a light ground
};
#include "daylight.glsl"
#include "shift.glsl"

float ringAt(float r, float at, float half_) {
    return clamp(half_ + 0.5 - abs(r - at), 0.0, 1.0);
}

void main() {
    vec2 p = (qt_TexCoord0 - 0.5) * px;
    float r = length(p);
    float a = atan(p.y, p.x);
    float R = radius;
    vec4 o = vec4(0.0);

    if (kind > 0.5 && kind < 1.5) {
        float arm = R * (2.25 + 0.15 * hover);
        vec2 q = abs(p) / vec2(arm, arm * 0.72);
        float f = pow(q.x, 0.72) + pow(q.y, 0.72);
        float cov = clamp((1.0 - f) / max(fwidth(f), 1e-4) + 0.5, 0.0, 1.0);
        float facet = (p.x * p.y > 0.0 ? 0.30 : 0.62) + (p.y < 0.0 ? 0.14 : -0.04);
        facet += 0.40 * exp(-min(abs(p.x), abs(p.y)) * 1.2);
        // A gleam that sweeps the metal now and then.
        float sw = fract(t * 0.11 + seed) * 6.0 - 1.0;
        facet += 0.7 * exp(-sq((p.x + p.y) / R - sw * 1.6 + 1.6) * 5.0);
        vec3 m = mix(mix(vec3(0.62, 0.70, 0.80), vec3(0.62, 0.59, 0.55), bone), gold.rgb, hover * 0.75) * facet;
        o = vec4(m, 1.0) * cov * (0.62 + 0.30 * hover);
    }

    // The lens.
    float lens = clamp(R + 0.5 - r, 0.0, 1.0);
    vec3 glass = mix(mix(vec3(0.030, 0.045, 0.072), vec3(0.085, 0.115, 0.165), smoothstep(-R, R, p.y)), mix(vec3(0.010), vec3(0.070, 0.065, 0.058), smoothstep(-R, R, p.y)), bone);
    glass += gold.rgb * on * (0.10 + 0.05 * sin(t * 1.9 + seed * 6.0)) * smoothstep(R, 0.0, r);
    float la = kind > 1.5 ? 0.0 : lens * (kind > 0.5 ? 0.92 : 0.80);
    o = vec4(glass, 1.0) * la + o * (1.0 - la);

    // Off: a hairline, a second one with gaps, turning under the pointer.
    float turn = t * (0.12 + 0.5 * hover) + seed * 6.28;
    float arc = smoothstep(0.15, 0.25, abs(sin((a + turn) * 1.5)));
    if (kind > 1.5 && r < R - 1.5)
        discard;
    float quiet = ringAt(r, R, 0.5) * 0.42 + ringAt(r, R + 3.5, 0.5) * arc * (0.16 + 0.5 * hover);
    quiet += ringAt(r, R - 4.0, 0.4) * 0.12;
    vec3 lc = mix(line.rgb, gold.rgb, hover * 0.8);
    float qa = quiet * (1.0 - on * 0.75);
    o = vec4(lc, 1.0) * qa + o * (1.0 - qa);

    if (on > 0.0) {
        float flick = 0.92 + 0.08 * sin(t * 3.1 + seed * 9.0);
        // The band of light, uneven round the ring as if it flowed.
        float flow = 0.72 + 0.28 * sin(a * 2.0 - t * 1.3) * sin(a * 3.0 + t * 0.7);
        float band = ringAt(r, R, 1.1);
        float glow = exp(-sq((r - R) / 3.6)) * 0.60 + exp(-sq((r - R) / 9.0)) * 0.22;
        // The scale: 36 ticks inside, every ninth long.
        float ta = (a + t * 0.16) / 6.2831853 * 36.0;
        float k = floor(ta + 0.5);
        float lng = mod(k, 9.0) < 0.5 ? 1.0 : 0.0;
        float tick = clamp(0.8 - abs(ta - k) * 6.2831853 / 36.0 * r, 0.0, 1.0);
        float len = 2.0 + 2.2 * lng;
        if (kind > 1.5)      // a portrait keeps its scale outside
            tick *= clamp(r - R - 5.0 + 0.5, 0.0, 1.0) * clamp(R + 5.0 + len - r + 0.5, 0.0, 1.0);
        else
            tick *= clamp(R - 3.0 - r + 0.5, 0.0, 1.0) * clamp(r - (R - 3.0 - len) + 0.5, 0.0, 1.0);
        // Two circles riding the ring, opposite ways.
        float ride = 0.0;
        for (int i = 0; i < 2; i++) {
            float b = i == 0 ? t * 0.42 + seed * 6.0 : -t * 0.27 + 2.4;
            vec2 c = vec2(cos(b), sin(b)) * (R + 0.5);
            float rr = i == 0 ? 3.4 : 2.4;
            float d = length(p - c);
            ride += ringAt(d, rr, 0.5) + 0.8 * exp(-d * d / 1.6);
        }
        vec3 hot = mix(gold.rgb, vec3(1.0, 0.99, 0.92), band * 0.65);
        float e = clamp((band * 0.95 * flow + glow * flow * flick + tick * 0.55 + ride * 0.8) * on, 0.0, 1.0);
        o = vec4(hot, 1.0) * e + o * (1.0 - e * 0.85);
    }
    // Fade before the item's edge so nothing is cut square.
    o *= smoothstep(px * 0.5, px * 0.5 - 3.0, r);
    fragColor = o * qt_Opacity;
    fragColor.rgb = shifted(fragColor.rgb, shift);
    if (day > 0.5)
        fragColor = inkOf(fragColor / max(qt_Opacity, 0.001), 1.0) * qt_Opacity;
}
