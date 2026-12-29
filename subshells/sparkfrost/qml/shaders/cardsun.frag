#version 440
#extension GL_GOOGLE_include_directive : require
// The sun behind the picked program in the launcher: it comes up in the
// middle over a sea cut in lines, its bars drifting down it, rays turning
// round it and rings of light going out along the lines. Without `disc` (the
// ice editions) a great star of ice comes up out of moving clouds instead.
// Premultiplied.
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
    float radius;
    float rise;     // 0 under the sea, 1 up
    float disc;
    float sea;      // 0..1
    float t;
    float bass;     // 0..1
    vec4 paper;
    vec4 ink;
    vec4 fire;
};

#include "engrave.glsl"

// A four-pointed star, its arms `arm` long: below 0 inside, about in px.
float spark(vec2 p, vec2 arm, float thin) {
    vec2 q = abs(p) / arm;
    float f = pow(q.x, thin) + pow(q.y, thin);
    return (f - 1.0) * min(arm.x, arm.y) * 0.55;
}
// One bank of clouds, its tops at `top`: round heads that swell and shrink,
// going out from the middle to both sides.
float bank(vec2 q, float top, float cell, float way, float seed) {
    float x = q.x - way, i = floor(x / cell), d = q.y < top + cell * 0.45 ? 1e3 : -(q.y - top - cell * 0.45);
    for (int n = -1; n <= 1; n++) {
        float k = i + float(n), a = eHash(vec2(k, seed)), b = eHash(vec2(k, seed + 7.0));
        vec2 c = vec2((k + 0.5 + 0.4 * (a - 0.5)) * cell, top + cell * (0.36 + 0.24 * b));
        float e = length(q - vec2(way, 0.0) - c) - cell * (0.36 + 0.24 * a + 0.025 * sin(t * 0.9 + b * 20.0));
        float m = clamp(0.5 + 0.5 * (d - e) / 5.0, 0.0, 1.0);
        d = mix(d, e, m) - 5.0 * m * (1.0 - m);
    }
    return d;
}
vec4 iceStar(vec2 px) {
    vec2 c = vec2(size.x * 0.5, size.y * 0.5 + (1.0 - rise) * size.y * 0.6), p = px - c;
    float H = size.y * 0.5, r = length(p), beat = 1.0 + 0.03 * sin(t * 1.1) + 0.07 * bass;
    vec3 white = vec3(0.94, 0.985, 1.0);
    vec4 o = vec4(0.0);
    float ends = smoothstep(size.x * 0.5, size.x * 0.40, abs(p.x));
    // Its light in the air: a halo, and a long gleam either way.
    o.rgb += fire.rgb * (0.30 + 0.05 * sin(t * 0.9) + 0.2 * bass) * exp(-r / (H * 0.62)) * rise;
    o.rgb += mix(fire.rgb, white, 0.5) * 0.45 * exp(-abs(p.y) / 1.6) * exp(-abs(p.x) / (H * 1.5)) * ends * rise;
    // A ring of frost round it, two small stars riding it.
    float ringR = H * 0.86, a = atan(p.y, p.x);
    float ring = clamp(1.0 - abs(r - ringR), 0.0, 1.0) * (0.22 + 0.20 * step(0.5, fract((a + t * 0.04) / 6.28319 * 48.0)));
    o += vec4(ink.rgb, 1.0) * ring * rise * (1.0 - o.a);
    for (int n = 0; n < 2; n++) {
        float w = t * 0.35 + 3.14159 * float(n);
        float m = clamp(0.5 - spark(p - ringR * vec2(cos(w), sin(w)), vec2(6.5), 0.62), 0.0, 1.0);
        o = vec4(white * m, m) + o * (1.0 - m);
    }
    // The lesser star turned halfway, behind; then the great one. Each arm
    // has a lit and a shaded side, and a glint runs out along it.
    for (int n = 0; n < 2; n++) {
        float f = float(n), s = n == 0 ? 0.785398 : 0.0;
        vec2 q = vec2(cos(s) * p.x + sin(s) * p.y, cos(s) * p.y - sin(s) * p.x);
        vec2 arm = (n == 0 ? vec2(H * 0.98) : vec2(min(H * 1.9, size.x * 0.25), H * 0.98)) * beat;
        float d = spark(q, arm, n == 0 ? 0.60 : 0.58), in_ = clamp(0.5 - d, 0.0, 1.0) * rise;
        float side = step(0.0, q.x * q.y), along = max(abs(q.x) / arm.x, abs(q.y) / arm.y);
        float vein = exp(-min(abs(q.x), abs(q.y)) / 0.9);
        float cut_ = step(0.5, fract(along * 9.0 + min(abs(q.x), abs(q.y)) * 0.12));
        vec3 col = mix(mix(paper.rgb, fire.rgb, 0.62), mix(fire.rgb, white, 0.66), side);
        col = mix(col, white, 0.16 * cut_ + 0.55 * vein);
        col += white * 0.55 * exp(-sq((along - fract(t * 0.18 + 0.5 * f) * 1.5) * 7.0));
        col += white * 0.5 * clamp(1.4 - abs(d + 1.0), 0.0, 1.0);
        col = min(col, vec3(1.0)) * (n == 0 ? 0.72 : 1.0);
        o.rgb += fire.rgb * 0.18 * exp(-max(d, 0.0) / 5.0) * step(0.0, d) * rise;
        o = vec4(col * in_, in_) + o * (1.0 - in_);
    }
    // Frost glinting in the air.
    vec2 g = vec2(31.0, 23.0), q = vec2(abs(p.x), px.y), id = floor(q / g), e = abs(q - (id + 0.25 + 0.5 * vec2(eHash(id + 3.0), eHash(id + 9.0))) * g);
    float tw = pow(max(0.0, sin(t * (0.5 + eHash(id + 13.0)) + 40.0 * eHash(id + 17.0))), 10.0) * step(eHash(id + 21.0), 0.6);
    float glint = tw * clamp(1.2 - min(e.x, e.y) * 1.5, 0.0, 1.0) * clamp(1.0 - max(e.x, e.y) / 4.5, 0.0, 1.0) * ends;
    o = vec4(white * glint, glint) + o * (1.0 - glint);
    // What is under the clouds does not show.
    o *= mix(1.0, smoothstep(size.y * 0.96, size.y * 0.84, px.y), sea);
    // The clouds, three banks one before the other, lit from the star.
    if (sea > 0.01) for (int n = 0; n < 3; n++) {
        float f = float(n), cell = 27.0 + 7.0 * f, ax = abs(p.x);
        float low = size.y * (0.70 + 0.085 * f) + 6.0 * smoothstep(0.0, size.x * 0.5, ax);
        float d = bank(vec2(ax, px.y), low, cell, t * (2.2 + 1.6 * f), 3.0 + 11.0 * f);
        float in_ = clamp(0.5 - d, 0.0, 1.0) * ends * sea;
        float near = exp(-ax / (H * 1.15)) * rise * (1.0 + 0.5 * bass), deep = max(-d, 0.0);
        float hatch = burin(deep + 0.6, 3.4, 0.62 * exp(-deep / 9.0));
        vec3 col = mix(paper.rgb, ink.rgb, 0.10 + 0.05 * f + 0.20 * exp(-deep / 7.0) + 0.16 * hatch);
        col = mix(col, fire.rgb, near * (0.16 + 0.42 * exp(-deep / 6.0)));
        col = mix(col, white, clamp(1.5 - abs(d + 1.0), 0.0, 1.0) * (0.34 + 0.55 * near));
        in_ *= mix(1.0, 0.0, smoothstep(size.y * 0.90, size.y, px.y));
        o = vec4(col * in_, in_) + o * (1.0 - in_);
    }
    return o;
}

void main() {
    vec2 px = qt_TexCoord0 * size;
    if (disc < 0.5) {
        fragColor = iceStar(px) * qt_Opacity;
        return;
    }
    float R = radius * (1.0 + 0.012 * sin(t * 1.1) + 0.03 * bass);
    vec2 c = vec2(size.x * 0.5, size.y * 0.5 + (1.0 - rise) * size.y * 0.55);
    vec2 p = px - c;
    float r = length(p), d = r - R, shore = size.y * 0.80;
    float ax = abs(p.x), ends = smoothstep(size.x * 0.5, size.x * 0.36, ax);
    vec4 o = vec4(0.0);

    // The glow, breathing, and rings going out from the rim.
    float glow = exp(-max(d, 0.0) / (R * (0.34 + 0.05 * sin(t * 0.9) + 0.12 * bass)));
    o.rgb += fire.rgb * glow * step(0.0, d) * 0.24 * rise;
    // Rays: long and short in turn, the two sets turning against each other.
    float a = atan(p.x, -p.y);
    for (int n = 0; n < 2; n++) {
        float f = float(n), count = 24.0 + 12.0 * f, turn_ = a + t * (n == 0 ? 0.05 : -0.035);
        float cell = fract(turn_ / 6.28319 * count) - 0.5, id = mod(floor(turn_ / 6.28319 * count), count);
        float reach = R * (0.16 + 0.20 * mod(id, 2.0) + 0.10 * sin(t * (0.8 + 0.5 * f) + id * 2.4) + 0.22 * bass);
        float off = abs(cell) * 6.28319 / count * r;
        float ray = clamp(1.0 - off * (1.1 + 0.5 * f), 0.0, 1.0) * smoothstep(R + 4.0, R + 6.0, r) * smoothstep(R + 6.0 + reach, R + 4.0 + reach * 0.5, r);
        ray *= step(px.y, shore) * rise * (0.75 - 0.3 * f);
        o = vec4(mix(fire.rgb, ink.rgb, 0.35 * f) * ray, ray) + o * (1.0 - ray);
    }

    // The sea, the same left and right, brightest under the sun.
    if (sea > 0.01) {
        float k = clamp((px.y - shore) / (size.y - shore), 0.0, 1.0);
        float wave = 1.6 * sin(ax * 0.052 - t * 1.0 + k * 5.0) + 1.0 * sin(ax * 0.12 + t * 0.7) + 3.0 * bass * sin(ax * 0.08 - t * 4.0);
        float at = px.y - shore - wave * (0.35 + 0.65 * k);
        float road = exp(-sq(ax / (R * (0.75 + 0.9 * k)))) * (0.6 + 0.4 * sin(at * 1.3 + ax * 0.09 - t * 2.0));
        float under = step(0.0, at) * ends * sea;
        o *= 1.0 - under * 0.9;
        float lines = burin(at + 1.5, 3.2, 0.20 + 0.16 * eNoise(vec2(ax * 0.03 - t * 0.2, at * 0.2)) + 0.5 * road * rise) * under;
        vec3 col = mix(ink.rgb * 0.75, fire.rgb, clamp(road * rise * 1.2, 0.0, 1.0));
        lines *= 0.45 + 0.5 * road;
        o = vec4(col * lines, lines) + o * (1.0 - lines);
        // Rings of light running along the water, out both ways.
        float ring = exp(-sq((ax - fract(t * 0.16) * size.x * 0.52) / 16.0)) * (1.0 - fract(t * 0.16));
        o.rgb += fire.rgb * ring * under * clamp(1.4 - abs(at - 1.5), 0.0, 1.0) * 0.8;
    }

    // The disc, its bars drifting down it, wider toward the foot.
    {
        float h = p.y / R, n = 4.5, g = (h + 1.0) * n - t * 0.22;
        float open = 0.04 + 0.42 * smoothstep(-0.25, 1.0, h);
        float slat = clamp((abs(fract(g) - 0.5) * 2.0 - open) * R / n * 0.5 + 0.5, 0.0, 1.0);
        slat = mix(1.0, slat, smoothstep(-0.35, 0.0, h));
        float in_ = clamp(0.5 - d, 0.0, 1.0) * slat * (px.y > shore ? mix(1.0, 0.0, sea) : 1.0);
        // Light slides over it, and its rim is hotter.
        float sheen = exp(-sq((p.x * 0.8 + p.y * 0.6) / R - 2.6 * sin(t * 0.33)) * 7.0);
        vec3 col = fire.rgb * (0.94 + 0.18 * (0.5 - 0.5 * h) + 0.22 * sheen + 0.16 * smoothstep(-0.18, 0.0, d / R) + 0.2 * bass);
        o = vec4(min(col, vec3(1.0)) * in_, in_) + o * (1.0 - in_);
    }
    fragColor = o * qt_Opacity;
}
