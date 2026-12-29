#version 440
#extension GL_GOOGLE_include_directive : require
// An energy gauge: a pointed frame with a chevron at each end, a scale of
// small teeth in groups along the top, a fill that flows and ends in a
// flare, crystal splinters at the ends of the lit part and sparks that
// lift off it. Drawn in the middle of the item, which is taller for them.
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
    vec2 size;      // px
    float ratio;    // 0..1
    float t;
    float heat;     // 0 calm .. 1 critical: faster, wilder
    float seed;
    vec4 tone;
    vec4 line;
    float day;      // 1: on a light ground
};
#include "daylight.glsl"

float hash(float n) { return fract(sin(n * 127.1 + seed * 311.7) * 43758.5453); }
float noise(vec2 p) {
    vec2 i = floor(p), f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);
    float a = hash(i.x + i.y * 57.0), b = hash(i.x + 1.0 + i.y * 57.0);
    float c = hash(i.x + i.y * 57.0 + 57.0), d = hash(i.x + i.y * 57.0 + 58.0);
    return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}
// A long hexagon.
float hexa(vec2 p, vec2 b) {
    p = abs(p);
    return max(p.y - b.y, (p.x + p.y - b.x) * 0.7071);
}

void main() {
    vec2 p = qt_TexCoord0 * size;
    float w = size.x, cy = size.y * 0.62;
    vec2 q = vec2(p.x - w * 0.5, p.y - cy);
    float H = 3.6;
    vec4 o = vec4(0.0);

    // Frame and bed.
    float fr = hexa(q, vec2(w * 0.5 - 1.0, H + 2.6));
    float bed = clamp(-fr, 0.0, 1.0);
    o = vec4(0.022, 0.032, 0.052, 1.0) * bed * 0.78;
    float edge = clamp(1.0 - abs(fr + 0.5), 0.0, 1.0);
    o = vec4(line.rgb, 1.0) * edge * 0.50 + o * (1.0 - edge * 0.50);
    // A chevron and a dot at each end.
    float ex = w * 0.5 - abs(q.x);
    float chev = clamp(1.0 - abs(ex - abs(q.y) - 6.0) * 0.8, 0.0, 1.0) * step(abs(q.y), H);
    o = vec4(line.rgb, 1.0) * chev * 0.55 + o * (1.0 - chev * 0.55);

    // The channel the fill runs in.
    float x0 = 12.0, x1 = w - 12.0, len = max(1.0, x1 - x0);
    float head = x0 + len * clamp(ratio, 0.0, 1.0);
    float sl = 2.0;
    float inY = clamp(H - 0.9 - abs(q.y) + 0.5, 0.0, 1.0);
    float inX = clamp(p.x - x0 + abs(q.y) * 0.0, 0.0, 1.0) * clamp(head - p.x + (H - abs(q.y)) * 0.6, 0.0, 1.0);
    float sp = 1.0 + 2.2 * heat;
    float lit = inX * inY * step(0.002, ratio);
    float fl = noise(vec2(p.x * 0.045 - t * 1.1 * sp, q.y * 0.22 + 3.0)) * 0.6 + noise(vec2(p.x * 0.13 - t * 2.1 * sp, q.y * 0.4)) * 0.4;
    float along = clamp((p.x - x0) / max(1.0, head - x0), 0.0, 1.0);
    vec3 fill = tone.rgb * (0.34 + 0.50 * along) + tone.rgb * smoothstep(0.48, 0.85, fl) * 0.45;
    fill += vec3(1.0) * 0.30 * smoothstep(0.0, -H, q.y) * (0.5 + 0.5 * along);
    // A pulse of light runs to the head.
    float pu = x0 + (head - x0) * fract(t * 0.28 * sp + seed);
    fill += (vec3(1.0) * 0.5 + tone.rgb * 0.5) * exp(-sq((p.x - pu) / 15.0)) * 0.55;
    o = vec4(fill, 1.0) * lit + o * (1.0 - lit);
    // What is left: a faint thread.
    float rest = clamp(1.0 - abs(q.y), 0.0, 1.0) * step(head, p.x) * step(p.x, x1);
    o += vec4(line.rgb, 1.0) * rest * 0.20;

    // The scale above, in groups of ten.
    float pitch = 5.0;
    float ti = floor((p.x - x0) / pitch + 0.5);
    float tx = abs(p.x - x0 - ti * pitch);
    float gap = mod(ti, 10.0) < 0.5 ? 0.0 : 1.0;
    float n = noise(vec2(ti * 0.35 - t * 1.6 * sp, 9.0));
    float litT = step(p.x, head) * step(0.002, ratio);
    float th = mix(1.6, 2.2 + 3.4 * n, litT);
    float yy = cy - H - 4.6 - p.y;
    float tooth = clamp(1.15 - tx, 0.0, 1.0) * clamp(yy + 0.5, 0.0, 1.0) * clamp(th - yy + 0.5, 0.0, 1.0) * gap * step(x0 - 1.0, p.x) * step(p.x, x1 + 1.0);
    vec3 tc = mix(line.rgb, mix(tone.rgb, vec3(1.0), 0.25), litT);
    float tA = tooth * mix(0.28, 0.95, litT);
    o = vec4(tc, 1.0) * tA + o * (1.0 - tA);

    // The head: a flare and a standing splinter; a small one at the start.
    vec2 hd = p - vec2(head, cy);
    float pul = 0.8 + 0.2 * sin(t * 4.0 * sp);
    float flare = exp(-abs(hd.x) / 7.0 - hd.y * hd.y / 1.1) + exp(-abs(hd.y) / 4.6 - hd.x * hd.x / 0.9) + 0.45 * exp(-dot(hd, hd) / 26.0);
    float on = step(0.002, ratio);
    vec3 hot = mix(tone.rgb, vec3(1.0), 0.55);
    float fa = clamp(flare * pul * on, 0.0, 1.0);
    o = vec4(hot, 1.0) * fa + o * (1.0 - fa);

    // Sparks lift off the lit part.
    for (int i = 0; i < 9; i++) {
        float fi = float(i);
        float life = fract(t * (0.35 + 0.35 * hash(fi)) * sp + hash(fi + 20.0));
        float born = floor(t * (0.35 + 0.35 * hash(fi)) * sp + hash(fi + 20.0));
        float sx = mix(x0, head, pow(hash(fi * 3.1 + born), 0.5));
        vec2 s = vec2(sx + (4.0 + 7.0 * hash(fi + born)) * life, cy - 3.0 - life * (cy - 2.0));
        vec2 e = p - s;
        float sA = clamp((exp(-dot(e, e) / 0.8) + 0.35 * exp(-dot(e, e) / 4.0)) * sin(life * 3.1416) * on, 0.0, 1.0);
        o = vec4(hot, 1.0) * sA + o * (1.0 - sA);
    }
    fragColor = o * qt_Opacity;
    if (day > 0.5)
        fragColor = inkOf(fragColor / max(qt_Opacity, 0.001), 1.0) * qt_Opacity;
}
