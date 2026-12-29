#version 440
#extension GL_GOOGLE_include_directive : require
// How a notification comes and goes. kind 0, ice: it freezes over from its
// icon, cell by cell, and at the end the cells break loose and fall. kind 1,
// ink: one brush stroke from the right, and a blade that cuts it in two.
// Drawn only while it moves; at rest the card is plain items.
#ifndef SQ_
#define SQ_
float sq(float x) { return x * x; }
#endif

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;      // the whole item, px
    float pad;      // room round the card, px
    float come;     // 0..1
    float go;       // 0..1
    float kind;
    float seed;
    vec4 accent;
    vec4 shift;     // shift.glsl
};
layout(binding = 1) uniform sampler2D source;
#include "shift.glsl"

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
// The cell a point is in: its heart, and how far its border is (px).
const float CELL = 34.0;
vec3 cell(vec2 p) {
    vec2 g = p / CELL + seed * 17.0, i = floor(g), best = vec2(0.0);
    float a = 9.0, b = 9.0;
    for (int y = -1; y <= 1; y++)
        for (int x = -1; x <= 1; x++) {
            vec2 c = i + vec2(float(x), float(y));
            vec2 h = c + 0.15 + 0.7 * vec2(hash1(c), hash1(c + 41.7));
            float d = length(g - h);
            if (d < a) { b = a; a = d; best = h; } else if (d < b) b = d;
        }
    return vec3((best - seed * 17.0) * CELL, (b - a) * CELL * 0.5);
}
vec4 card(vec2 p) {
    vec2 uv = p / size;
    if (uv.x < 0.0 || uv.y < 0.0 || uv.x > 1.0 || uv.y > 1.0) return vec4(0.0);
    return texture(source, uv);
}
float loose(vec2 heart, vec2 from) {
    float wait = 0.34 * length(heart - from) / size.x + 0.18 * hash1(heart);
    return clamp((go - wait) / (1.0 - 0.52), 0.0, 1.0);
}

void main() {
    vec2 p = qt_TexCoord0 * size;
    vec2 inner = size - 2.0 * pad;
    vec4 c;
    if (kind < 0.5) {
        vec2 icon = vec2(pad + 38.0, size.y * 0.5);
        if (go > 0.0) {
            // Where did what is here now come from? Follow the piece back.
            vec2 from = vec2(size.x * 0.82, size.y * 0.35), q = p;
            vec3 k = cell(q);
            float g = 0.0;
            for (int n = 0; n < 4; n++) {
                g = loose(k.xy, from);
                float h = hash1(k.xy + 3.0);
                q = p - vec2((h - 0.5) * 34.0 * g, (26.0 + 40.0 * h) * g * g - 5.0 * g * (1.0 - g));
                k = cell(q);
            }
            g = loose(k.xy, from);
            float gap = smoothstep(4.0 * g, 4.0 * g + 1.2, k.z);
            c = card(q) * gap * (1.0 - g * g);
            float crack = (1.0 - smoothstep(0.4, 1.6, k.z)) * smoothstep(0.0, 0.06, go) * (1.0 - g);
            c.rgb += shifted(vec3(0.62, 0.9, 1.0), shift) * crack * 0.7 * card(q).a;
            c.rgb += shifted(vec3(0.7, 0.93, 1.0), shift) * exp(-sq(g - 0.12) / 0.006) * step(0.001, g) * 0.22 * c.a;
        } else {
            vec3 k = cell(p);
            float far = length((k.xy - icon) / vec2(inner.x, inner.x * 0.8));
            float at = come * 1.42 - far - 0.16 * hash1(k.xy);
            float on = smoothstep(0.0, 0.13, at);
            c = card(p) * on;
            float line = 1.0 - smoothstep(0.3, 1.5, k.z);
            float cold = smoothstep(-0.02, 0.06, at) * (1.0 - smoothstep(0.08, 0.42, at));
            float a = card(p).a;
            c.rgb += shifted(vec3(0.62, 0.9, 1.0), shift) * cold * (0.16 + 0.75 * line) * a;
            c.a = max(c.a, cold * line * 0.6 * a);
        }
    } else {
        vec3 red = accent.rgb;
        if (go > 0.0) {
            vec2 mid = size * 0.5, dir = normalize(vec2(inner.x, -inner.y * 1.5)), n = vec2(-dir.y, dir.x);
            float away = smoothstep(0.22, 1.0, go), slip = away * away;
            // Each half slid along the cut and away from it.
            vec2 up = -(n * -7.0 * away) - dir * 30.0 * slip;
            vec2 lo = -(n * 7.0 * away) + dir * 30.0 * slip - vec2(0.0, 16.0 * slip);
            vec2 qa = p + up, qb = p + lo;
            float sa = dot(qa - mid, n), sb = dot(qb - mid, n);
            vec4 a = card(qa) * (1.0 - smoothstep(-0.7, 0.4, sa)), b = card(qb) * smoothstep(-0.4, 0.7, sb);
            c = a + b * (1.0 - a.a);
            // The wet edges, and the flash of the blade before them.
            float wet = min(abs(sa), abs(sb));
            c.rgb = mix(c.rgb, red * c.a, exp(-wet / 1.6) * 0.75 * smoothstep(0.16, 0.3, go));
            c *= 1.0 - smoothstep(0.45, 1.0, go);
            float s = dot(p - mid, n), l = dot(p - mid, dir) / length(inner) + 0.5;
            float tip = go / 0.2;
            float blade = exp(-abs(s) / 0.9) * smoothstep(tip - 0.75, tip, l) * (1.0 - smoothstep(tip, tip + 0.02, l));
            c += vec4(1.0, 0.97, 0.93, 1.0) * blade * (1.0 - smoothstep(0.24, 0.36, go));
        } else {
            // Bristles: some run ahead, some are dry.
            float hair = noise(vec2(p.y * 0.55, seed * 40.0)) * 0.6 + noise(vec2(p.y * 1.7, 7.0)) * 0.4;
            float edge = 1.0 - come * 1.42 + hair * 0.24 + 0.05 * noise(vec2(p.y / 26.0, 3.0));
            float at = (p.x - pad) / inner.x - edge;
            float dry = noise(vec2(p.x / 46.0, p.y * 1.1));
            float on = smoothstep(0.0, 0.03 + 0.16 * dry, at);
            vec4 k = card(p);
            float wet = on * (1.0 - smoothstep(0.02, 0.36, at));
            c = k * on;
            c.rgb = mix(c.rgb, vec3(0.012, 0.010, 0.010) * k.a, wet * 0.95);
            c.a = max(c.a, k.a * on);
            c.rgb += red * k.a * exp(-sq(at - 0.015) / 0.0004) * 0.55 * on;
        }
    }
    fragColor = c * qt_Opacity;
}
