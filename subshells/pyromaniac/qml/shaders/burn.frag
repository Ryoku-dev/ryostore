// SPDX-License-Identifier: GPL-3.0-only
// Burn-through reveal: the source shows inside a ragged circle around
// `origin`; the circle's rim is a band of posterised pixel fire with a charred
// dither just inside it. Outside the rim nothing is drawn.
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float radius;     // px
    float band;       // fire band width, px
    float pixel;
    float time;
    vec2 size;
    vec2 origin;      // px
    vec4 c0; vec4 c1; vec4 c2; vec4 c3; vec4 c4; vec4 c5; vec4 charCol;
};
layout(binding = 1) uniform sampler2D source;

float hash(vec2 p) {
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}
float noise(vec2 p) {
    vec2 i = floor(p), f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1, 0)), u.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), u.x), u.y);
}
float bayer(vec2 p) {
    int x = int(mod(p.x, 4.0)), y = int(mod(p.y, 4.0));
    float m[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
    return (m[x + y * 4] + 0.5) / 16.0;
}

void main() {
    vec2 b = floor(qt_TexCoord0 * size / pixel);
    vec2 c = (b + 0.5) * pixel;
    vec2 d = c - origin;
    float ang = atan(d.y, d.x);
    float ragged = (noise(vec2(ang * 5.0, time * 0.6)) - 0.5) * band * 2.2
                 + (noise(vec2(ang * 17.0, 3.0)) - 0.5) * band * 0.9;
    float r = length(d) - (radius + ragged);      // < 0 inside
    if (r > band) { fragColor = vec4(0.0); return; }

    if (r < -band * 0.7) {
        fragColor = texture(source, qt_TexCoord0) * qt_Opacity;
        return;
    }
    if (r < 0.0) {
        // charred lip just inside the fire: dither the source against char
        float k = clamp(-r / (band * 0.7), 0.0, 1.0);
        fragColor = (bayer(b) < k) ? texture(source, qt_TexCoord0) * qt_Opacity : vec4(charCol.rgb, 1.0) * qt_Opacity;
        return;
    }
    // fire: hottest right at the rim, cooling outward, flickering tongues
    float n = noise(vec2(ang * 22.0, c.y * 0.05 + time * 4.0));
    float heat = 1.0 - r / band;
    heat = heat * (0.65 + 0.55 * n);
    float lv = heat * 6.0 + (bayer(b) - 0.5) * 0.9;
    if (lv < 0.6) { fragColor = vec4(0.0); return; }
    int k2 = int(clamp(floor(lv), 0.0, 5.0));
    vec4 col = k2 == 0 ? c0 : k2 == 1 ? c1 : k2 == 2 ? c2 : k2 == 3 ? c3 : k2 == 4 ? c4 : c5;
    fragColor = vec4(col.rgb, 1.0) * qt_Opacity;
}
