#version 440
#extension GL_GOOGLE_include_directive : require
// The scene behind a panel in the Ryoku edition: night sky, a sun low over
// the sea and its road of light, all cut in lines and dark enough to read
// over. Same uniforms as scene.frag, so the two trade places. Output is
// premultiplied.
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
    vec2 pointer;
    float cut;
    float t;
    float seed;
    float flip;
    float grown;
    float stars;
    float orbits;
    float haze;
    float bass;
    vec4 accent;
    vec4 gold;
    float day;      // 1: on a light ground
    vec4 wash;      // what the user added to the ground (Theme.wash)
};

#include "engrave.glsl"

void main() {
    vec2 px = qt_TexCoord0 * size;
    // The cut corners of the plate.
    float edge = max(cut - px.x - px.y, cut - (size.x - px.x) - (size.y - px.y));
    float plate = clamp(0.5 - edge * 0.7071, 0.0, 1.0);
    vec3 ink = gold.rgb;
    vec3 col = day > 0.5 ? vec3(0.957, 0.930, 0.882) : vec3(0.010, 0.009, 0.008);
    float sea = size.y * 0.80 + pointer.y * 3.0;
    float R = clamp(min(size.x, size.y) * 0.15, 14.0, 76.0);
    float sx = size.x * (flip > 0.75 ? 0.26 : (flip > 0.25 ? 0.5 : 0.74)) - pointer.x * 7.0;
    float rise = mix(R * 1.2, -R * 0.35, grown);
    vec2 ps = px - vec2(sx, sea + rise);
    float ds = length(ps) - R;
    float light = exp(-max(ds, 0.0) / (R * 1.1));
    float open = smoothstep(1.0 - grown * 1.15, 1.15 - grown * 1.15, 1.0 - qt_TexCoord0.y);
    open = max(open, step(0.999, grown));

    float wide, q;
    float air = haze * 0.75 + 0.25;
    if (px.y < sea) {
        // Clouds: long lines bent by the wind.
        vec2 w = vec2(px.x * 0.0065 + t * 0.012, px.y * 0.020) + seed * 9.0;
        float n = eNoise(w) * 0.6 + eNoise(w * 2.3 + 4.0) * 0.4;
        q = px.y + n * 34.0 + pointer.y * 2.0;
        wide = smoothstep(0.42, 0.86, n) * 0.46 * air + light * 0.42 * orbits;
        wide *= 0.45 + 0.55 * px.y / sea;
    } else {
        float k = (px.y - sea) / max(1.0, size.y - sea);
        float wave = sin(px.x * (0.050 - 0.026 * k) + t * 0.7 + k * 9.0) * (1.0 + 3.0 * k) + sin(px.x * 0.019 - t * 0.4) * 2.4 * k;
        q = px.y + wave * (1.0 + bass);
        // The road of light under the sun.
        float road = exp(-sq((px.x - sx) / (R * (0.55 + 1.1 * k)))) * (0.55 + 0.45 * sin(q * 0.9 + px.x * 0.06 - t * 1.4));
        wide = (0.16 + 0.20 * eNoise(vec2(px.x * 0.012 + t * 0.04, q * 0.06))) * air + road * 0.55 * orbits;
        light = max(light * 0.6, road);
    }
    // Darker where the words are: the middle and the head.
    float hush = mix(1.0, 0.62, smoothstep(0.95, 0.35, length((qt_TexCoord0 - vec2(0.45, 0.42)) * vec2(1.0, 1.15))));
    float line = burin(q, 4.0, wide * open * hush);
    vec3 lit = mix(ink, accent.rgb, clamp(light * 0.8, 0.0, 1.0) * orbits);
    col = mix(col, lit, line * (0.17 + 0.20 * light * orbits) * (day > 0.5 ? 0.85 : 1.0));

    float disc = (px.y < sea ? sunDisc(ps, R) : 0.0) * orbits * smoothstep(0.0, 0.3, grown);
    col = mix(col, accent.rgb, disc * mix(0.46, 0.23, smoothstep(160.0, 320.0, size.y)));
    col = mix(col, ink, step(abs(px.y - sea), 0.5) * 0.22 * orbits);
    // Stars: small crosses of the graver.
    vec2 c = vec2(46.0, 38.0), id = floor(px / c);
    float h = eHash(id + seed * 50.0);
    if (h < 0.30 * stars && px.y < sea - 12.0) {
        vec2 e = abs(px - (id + 0.25 + 0.5 * vec2(eHash(id + 3.0), eHash(id + 7.0))) * c);
        float arm = 1.5 + 3.0 * eHash(id + 11.0);
        float cross_ = step(min(e.x, e.y), 0.5) * step(max(e.x, e.y), arm);
        col = mix(col, ink, cross_ * (0.26 + 0.24 * sin(t * (0.8 + h * 5.0) + h * 80.0)));
    }
    col = clamp(col + wash.rgb, vec3(0.0), vec3(1.0));
    fragColor = vec4(col, 1.0) * plate * qt_Opacity;
}
