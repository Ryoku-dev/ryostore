#version 440
#extension GL_GOOGLE_include_directive : require
// The clock's crescents, alive: light flows in the inner pair, a scale of
// sixty ticks stands between them and the outer pair, thirty a side, lit
// clockwise up to the minute with a bright bead at it, and an echo beyond.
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
    float cy;
    float a;        // where the tips stand, px from the middle
    float h;        // half the height
    float bulge;    // px
    float t;
    float minute;   // 0..60
    float hot;      // 0..1
    float bass;
    float beat;     // 0..1 as it runs, below 0 none
    vec4 accent;
    vec4 gold;
    vec4 shift;     // shift.glsl
    float day;      // 1: on a light ground
};
#include "daylight.glsl"
#include "shift.glsl"

// Px from a crescent with tips at at_, h_ high; y is measured down.
float crescent(vec2 p, float at_, float b, float h_) {
    float v = clamp(p.y / h_, -1.0, 1.0);
    float x = at_ + b * (1.0 - v * v);
    float g = 2.0 * b * v / h_;
    return (abs(p.x) - x) / sqrt(1.0 + g * g);
}

void main() {
    vec2 p = qt_TexCoord0 * size - vec2(size.x * 0.5, cy);
    vec3 c = vec3(0.0);
    float inH = clamp(h + 0.5 - abs(p.y), 0.0, 1.0);
    float up = (h - p.y) / (2.0 * h);                 // 0 foot .. 1 head
    float turn = p.x < 0.0 ? up * 0.5 : 1.0 - up * 0.5;   // clockwise from the foot
    float d = crescent(p, a, bulge, h);
    float taper = sqrt(max(0.0, 1.0 - sq(p.y / h)));
    float flow = 0.65 + 0.35 * sin(turn * 18.85 - t * 1.7) * sin(turn * 31.4 + t * 0.8);
    vec3 ac = mix(accent.rgb, gold.rgb, hot * 0.6);
    c += ac * inH * clamp(0.7 + 0.9 * taper - abs(d), 0.0, 1.0) * (0.75 + 0.35 * flow);
    c += ac * inH * exp(-abs(d) / (2.0 + 1.5 * hot)) * (0.20 + 0.25 * bass + 0.25 * hot) * flow;

    // The minutes.
    float side = p.x < 0.0 ? 0.0 : 1.0;
    float k = clamp(floor(up * 30.0), 0.0, 29.0);
    float n = side < 0.5 ? k : 59.0 - k;              // this tick's minute
    float five = mod(n, 5.0) < 0.5 ? 1.0 : 0.0;
    float ty = abs(up * 30.0 - k - 0.5) * 2.0 * h / 30.0;
    float tick = clamp(0.75 - ty, 0.0, 1.0) * clamp(d - 3.0, 0.0, 1.0) * clamp(5.0 + 2.0 * five - d, 0.0, 1.0) * inH;
    float on = step(n + 0.5, minute);
    c += mix(vec3(0.7, 0.8, 0.9) * 0.5, gold.rgb * (0.75 + 0.25 * flow), on) * tick * (1.05 + 0.4 * five);
    // The bead at the minute.
    float mu = minute < 30.0 ? minute / 30.0 : (60.0 - minute) / 30.0;
    float my = h - mu * 2.0 * h, mv = my / h;
    vec2 m = vec2((minute < 30.0 ? -1.0 : 1.0) * (a + bulge * (1.0 - mv * mv) + 5.0), my);
    float md = length(p - m), pul = 0.8 + 0.2 * sin(t * 2.4);
    c += vec3(1.0, 0.96, 0.8) * (exp(-md * md / 1.8) + 0.55 * pul * exp(-md * md / 14.0));
    c += vec3(1.0, 0.95, 0.8) * 0.6 * pul * exp(-abs(p.x - m.x) / 3.0 - sq(p.y - m.y) / 0.5);

    // The echo, broken, turning slowly.
    float d2 = crescent(p, a + 9.0, bulge + 4.0, h + 2.0);
    float arc = smoothstep(-0.2, 0.3, sin(turn * 25.13 + t * 0.45));
    c += accent.rgb * clamp(1.0 - abs(d2), 0.0, 1.0) * clamp(h + 2.0 - abs(p.y), 0.0, 1.0) * (0.14 + 0.36 * arc);
    if (beat >= 0.0) {
        float d3 = d - beat * 16.0;
        c += accent.rgb * exp(-d3 * d3 / 2.5) * inH * (1.0 - beat) * min(1.0, beat * 11.0) * 0.9 * step(0.0, d);
    }
    float al = clamp(max(c.r, max(c.g, c.b)), 0.0, 1.0);
    fragColor = vec4(c, al) * qt_Opacity;
    fragColor.rgb = shifted(fragColor.rgb, shift);
    if (day > 0.5)
        fragColor = inkOf(fragColor / max(qt_Opacity, 0.001), 1.0) * qt_Opacity;
}
