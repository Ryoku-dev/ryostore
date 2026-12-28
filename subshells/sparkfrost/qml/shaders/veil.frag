#version 440
#extension GL_GOOGLE_include_directive : require
// What falls or drifts over a banner: 1 snow, 2 embers, 3 stars, 4 rain,
// 5 petals, 6 mist; and a shade round its edges. Output is premultiplied.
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
    float kind;
    float amount;   // 0..1
    float shade;    // 0..1
    float t;
    vec4 tint;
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
    vec2 v = qt_TexCoord0 * 2.0 - 1.0;
    vec4 o = vec4(0.0, 0.0, 0.0, shade * 0.85 * smoothstep(0.35, 1.45, length(v * vec2(0.9, 1.0))));
    vec3 c = vec3(0.0);
    if (kind > 0.5 && kind < 5.5) {
        for (int i = 0; i < 3; i++) {
            float f = float(i), near_ = 1.0 - f * 0.28;
            float cell = kind > 3.5 && kind < 4.5 ? 15.0 : (kind > 4.5 ? 34.0 : 24.0) * near_;
            vec2 sp = kind < 1.5 ? vec2(3.0, -13.0) : (kind < 2.5 ? vec2(-2.0, 17.0) : (kind < 3.5 ? vec2(1.2, 0.0) : (kind < 4.5 ? vec2(22.0, -190.0) : vec2(9.0, -15.0))));
            vec2 q = p + sp * t * near_ + vec2(f * 37.0, f * 71.0);
            if (kind < 2.5 || kind > 4.5)
                q.x += 5.0 * sin(p.y * 0.045 + t * 0.8 + f * 2.0);
            vec2 g = q / vec2(cell, kind > 3.5 && kind < 4.5 ? cell * 4.0 : cell);
            vec2 id = floor(g);
            float h = hash2(id + f * 19.0);
            if (h > (0.15 + 0.65 * amount) * (kind > 2.5 && kind < 3.5 ? 0.45 : 1.0))
                continue;
            vec2 e = (fract(g) - vec2(0.3 + 0.4 * hash2(id + 5.0), 0.3 + 0.4 * hash2(id + 8.0))) * vec2(cell, kind > 3.5 && kind < 4.5 ? cell * 4.0 : cell);
            float tw = 0.6 + 0.4 * sin(t * (1.5 + 2.0 * hash2(id + 2.0)) + h * 60.0);
            if (kind < 1.5)
                c += vec3(0.95, 0.98, 1.0) * exp(-dot(e, e) / (1.6 * near_)) * 0.9 * near_;
            else if (kind < 2.5)
                c += mix(vec3(1.0, 0.55, 0.22), vec3(1.0, 0.92, 0.65), tw) * (exp(-dot(e, e) / 1.0) + 0.25 * exp(-dot(e, e) / 9.0)) * tw;
            else if (kind < 3.5)
                c += mix(vec3(1.0), tint.rgb, 0.3) * tw * (exp(-dot(e, e) / 0.8) + 0.5 * exp(-abs(e.x) / 2.6 - e.y * e.y / 0.4) + 0.5 * exp(-abs(e.y) / 3.4 - e.x * e.x / 0.4));
            else if (kind < 4.5)
                c += vec3(0.75, 0.88, 1.0) * exp(-sq(e.x - e.y * 0.115) / 0.35) * smoothstep(9.0, 0.0, abs(e.y)) * 0.45 * near_;
            else {
                float a = t * (0.7 + h) + h * 40.0;
                vec2 r = vec2(cos(a) * e.x - sin(a) * e.y, sin(a) * e.x + cos(a) * e.y);
                float d = length(r * vec2(1.0, 2.2 + 1.2 * sin(a * 1.7))) - 3.4 * near_;
                c += mix(vec3(1.0, 0.72, 0.82), tint.rgb, 0.25) * clamp(0.5 - d, 0.0, 1.0) * 0.85;
            }
        }
    } else if (kind > 5.5) {
        float n = noise(vec2(p.x * 0.018 - t * 0.12, p.y * 0.034 + t * 0.03)) * 0.6 + noise(vec2(p.x * 0.05 + t * 0.2, p.y * 0.08)) * 0.4;
        c += mix(vec3(0.85, 0.93, 1.0), tint.rgb, 0.35) * smoothstep(0.30, 0.90, n) * amount * (0.25 + 0.55 * qt_TexCoord0.y);
    }
    float a = clamp(max(c.r, max(c.g, c.b)), 0.0, 1.0);
    fragColor = vec4(c + o.rgb * (1.0 - a), a + o.a * (1.0 - a)) * qt_Opacity;
    fragColor.rgb = shifted(fragColor.rgb, shift);
}
