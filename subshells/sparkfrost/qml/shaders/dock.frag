#version 440
#extension GL_GOOGLE_include_directive : require
// The dock's plate, the same picture on any edge of the screen. The light
// stands behind the program in front and glides to the next one: in the
// Ryoku edition a red sun over a sea cut in lines, else a curtain of aurora
// in a slab of ice with snow along its foot. Premultiplied.
#ifndef SQ_
#define SQ_
float sq(float x) { return x * x; }
#endif

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;      // px on the screen
    float side;     // 0 bottom, 1 top, 2 left, 3 right
    float cut;      // px off the two corners away from the edge
    float t;
    float sun;      // px along the plate
    float lit;      // 0..1 how much of it there is
    float at;       // the pointer, px along the plate
    float hot;      // 0..1
    float bone;     // 1 the Ryoku edition
    float day;      // 1 the light mode
    float grain;
    vec4 tint;
    vec4 tintTop;
    vec4 hair;
    vec4 rim;
    vec4 ink;
    vec4 fire;
};

#include "engrave.glsl"

vec4 over(vec4 dst, vec3 c, float a) {
    a = clamp(a, 0.0, 1.0);
    return vec4(c * a, a) + dst * (1.0 - a);
}
// How far to the nearest crack in the ice, px.
float crack(vec2 p, float cell) {
    vec2 i = floor(p / cell), f = p / cell - i;
    float a = 8.0, b = 8.0;
    for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) {
        vec2 g = vec2(float(x), float(y)), h = vec2(eHash(i + g), eHash(i + g + 31.0));
        float d = length(g + h - f);
        if (d < a) { b = a; a = d; } else if (d < b) b = d;
    }
    return (b - a) * cell * 0.5;
}

void main() {
    // Along the plate, and away from its outer rim towards the screen's edge.
    vec2 uv = qt_TexCoord0, p, s;
    if (side < 1.5) {
        s = size;
        p = vec2(uv.x, side < 0.5 ? uv.y : 1.0 - uv.y) * s;
    } else {
        s = size.yx;
        p = vec2(uv.y, side < 2.5 ? 1.0 - uv.x : uv.x) * s;
    }
    float ax = abs(p.x - s.x * 0.5), end = s.x * 0.5 - ax, D = s.y;
    float d = max(max(-end, -p.y), p.y - D);
    d = max(d, (cut - (end + p.y)) * 0.70710678);
    d = max(d, (cut * 0.45 - (end + D - p.y)) * 0.70710678);
    float fill = clamp(0.5 - d, 0.0, 1.0);
    if (fill <= 0.0) {
        fragColor = vec4(0.0);
        return;
    }
    float deep = max(-d, 0.0);
    vec4 o = mix(tintTop, tint, smoothstep(0.0, 0.6, p.y / D));
    float g = (eHash(floor(p)) - 0.5) * grain * 0.10;
    o.rgb = clamp(o.rgb + g * o.a, 0.0, o.a);
    float sx = p.x - sun;

    if (bone > 0.5) {
        // The sun, its bars drifting down it, half under the sea.
        float R = D * 0.43, shore = D * 0.66;
        vec2 q = vec2(sx, p.y - D * 0.47);
        float r = length(q), e = r - R, h = q.y / R;
        o.rgb += fire.rgb * lit * 0.30 * exp(-max(e, 0.0) / (R * 0.55)) * step(0.0, e) * o.a;
        float n = 4.0, open = 0.05 + 0.40 * smoothstep(-0.2, 1.0, h);
        float slat = clamp((abs(fract((h + 1.0) * n - t * 0.16) - 0.5) * 2.0 - open) * R / n * 0.5 + 0.5, 0.0, 1.0);
        slat = mix(1.0, slat, smoothstep(-0.3, 0.05, h));
        float wave = 1.3 * sin(ax * 0.060 - t * 0.7) + 0.8 * sin(ax * 0.143 + t * 0.5);
        float under = clamp(p.y - shore - wave * 0.8 + 0.5, 0.0, 1.0);
        float disc = clamp(0.5 - e, 0.0, 1.0) * slat * lit * (1.0 - 0.80 * under);
        o = over(o, min(fire.rgb * (0.88 + 0.20 * (0.5 - 0.5 * h)), vec3(1.0)), disc * 0.94);
        // The sea, the same left and right, red on the sun's road.
        float road = exp(-sq(sx / (R * 1.35))) * lit, k = (p.y - shore) / (D - shore);
        float line = burin(p.y - shore - wave * (0.4 + 0.6 * k) + 1.0, 3.3, 0.15 + 0.17 * eNoise(vec2(ax * 0.035 - t * 0.12, p.y * 0.22)) + 0.40 * road);
        o = over(o, mix(ink.rgb, fire.rgb, clamp(road * 1.3, 0.0, 1.0)), line * under * (0.34 + 0.50 * road) * smoothstep(0.0, 26.0, end));
        // Where the pointer is, the lines catch the light.
        o.rgb += ink.rgb * line * under * hot * 0.30 * exp(-sq((p.x - at) / 60.0)) * o.a;
    } else {
        // Cracks deep in the ice, plainer towards the foot.
        float c = crack(p + vec2(0.0, 7.0), 34.0), foot = p.y / D;
        o = over(o, rim.rgb / max(rim.a, 0.01), clamp(1.0 - c, 0.0, 1.0) * (0.05 + 0.13 * foot) * (1.0 - 0.4 * day));
        o.rgb += fire.rgb * 0.05 * exp(-c / 3.0) * o.a;
        // The aurora: folds of light standing on the foot of the plate.
        float fold = 0.55 + 0.45 * eNoise(vec2(p.x * 0.085 + t * 0.22, 3.0)) + 0.35 * sin(p.x * 0.21 - t * 0.6 + 2.0 * eNoise(vec2(p.x * 0.03, t * 0.12)));
        float near = exp(-sq(sx / (D * 0.62))) * lit, stand = smoothstep(-0.05, 0.95, foot);
        vec3 light = mix(fire.rgb, vec3(0.93, 0.985, 1.0), 0.25 + 0.35 * near);
        o = over(o, light, near * fold * stand * 0.62);
        o = over(o, fire.rgb, (0.05 + 0.10 * hot * exp(-sq((p.x - at) / 70.0))) * fold * stand);
        // Snow lies along it, higher in the corners, blue in its hollows.
        float lie = 2.0 + 3.6 * eNoise(vec2(ax * 0.045, 5.0)) + 1.6 * eNoise(vec2(ax * 0.21, 9.0)) + 5.0 * exp(-end / 22.0);
        float over_ = p.y - (D - lie), snow = clamp(over_ + 0.5, 0.0, 1.0);
        vec3 white = mix(mix(vec3(0.70, 0.80, 0.90), fire.rgb, 0.45 * near), vec3(0.97, 0.99, 1.0), clamp(1.15 - over_ / 5.0, 0.0, 1.0));
        o = over(o, white, snow * (day > 0.5 ? 0.95 : 0.86));
        // Now and then something glints in it.
        vec2 cell = vec2(27.0, 15.0), id = floor(p / cell), z = abs(p - (id + 0.25 + 0.5 * vec2(eHash(id + 3.0), eHash(id + 9.0))) * cell);
        float tw = pow(max(0.0, sin(t * (0.4 + eHash(id + 13.0)) + 40.0 * eHash(id + 17.0))), 14.0) * step(eHash(id + 21.0), 0.4);
        o = over(o, vec3(1.0), tw * clamp(1.2 - min(z.x, z.y) * 1.5, 0.0, 1.0) * clamp(1.0 - max(z.x, z.y) / 3.6, 0.0, 1.0) * 0.8 * (1.0 - day));
        // Hoar along the outer rim and in the cuts.
        float hoar = eNoise(p * 0.5) * exp(-deep / (3.0 + 4.0 * eNoise(vec2(ax * 0.10, 2.0))));
        o = over(o, rim.rgb / max(rim.a, 0.01), hoar * 0.34 * (1.0 - smoothstep(0.0, D * 0.8, p.y)));
    }

    // The outline; over the light it is lit.
    float edge = clamp(1.4 - abs(d + 0.9), 0.0, 1.0), top = 1.0 - smoothstep(0.0, cut + 6.0, p.y);
    float gleam = exp(-abs(sx) / (D * 0.75)) * lit;
    o = over(o, hair.rgb / max(hair.a, 0.01), edge * hair.a * (0.55 + 0.35 * top));
    o = over(o, bone > 0.5 ? fire.rgb : mix(fire.rgb, vec3(1.0), 0.45 * (1.0 - day)), edge * top * gleam);
    // Two short strokes by the cuts, as on the plates' corners.
    float mark = clamp(1.9 - abs(d + 1.1), 0.0, 1.0) * step(p.y, cut + 7.0) * step(end, cut + 13.0);
    o = over(o, bone > 0.5 ? fire.rgb : ink.rgb, mark * 0.9);
    fragColor = o * fill * qt_Opacity;
}
