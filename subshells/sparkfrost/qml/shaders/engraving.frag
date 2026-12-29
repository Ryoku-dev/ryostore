#version 440
#extension GL_GOOGLE_include_directive : require
// A living picture as an engraving (the Ryoku edition's banner). Fine level
// lines run across the plate; light lifts them, so they climb over every
// bright shape like contours over a hill, and thickens them; the dark is left
// bare. A box with marked corners goes about it and shows the true colours
// underneath, with a few points found and joined inside it, while the plate
// around it breaks into signs, as if it were being read. Opening, the lines
// are cut from the light outward. Output is premultiplied.

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;
    vec4 lens;      // the box: x, y, w, h in px
    float amount;   // 0..1, how much light the lines carry
    float t;
    float cut;      // 0..1, how much of the plate has been cut
    float leg;      // which place the box is at
    vec4 ink;
    vec4 accent;
};
layout(binding = 1) uniform sampler2D source;

#include "engrave.glsl"

// The picture drifts a little under the lines.
vec2 at(vec2 px) {
    vec2 uv = px / size;
    vec2 d = 0.018 * vec2(sin(t * 0.21), cos(t * 0.17));
    return clamp((uv - 0.5) / 1.05 + 0.5 + d, 0.0, 1.0);
}
float lum(vec2 px) {
    return dot(texture(source, at(px)).rgb, vec3(0.30, 0.59, 0.11));
}
// The same, blurred: a smaller copy of the picture (the layer has mipmaps).
float soft(vec2 px, float level) {
    vec2 r = vec2(1.0, 0.0);
    float s = 0.0;
    for (int i = 0; i < 4; i++) {
        vec2 o = (i < 2 ? r.xy : r.yx) * (i == 0 || i == 2 ? 1.0 : -1.0) * exp2(level) * 0.6;
        s += dot(texture(source, at(px + o), level).rgb, vec3(0.30, 0.59, 0.11));
    }
    return s * 0.25;
}
float seg(vec2 p, vec2 a, vec2 b) {
    vec2 u = p - a, v = b - a;
    return length(u - v * clamp(dot(u, v) / max(dot(v, v), 0.001), 0.0, 1.0));
}
// One of + = - : and a dot, in a cell of 7 px (p from its middle).
float sign7(vec2 p, float k) {
    vec2 a = abs(p);
    float h = step(a.x, 2.5) * step(a.y, 0.5), v = step(a.y, 2.5) * step(a.x, 0.5);
    if (k < 0.34) return max(h, v);
    if (k < 0.56) return step(a.x, 2.0) * step(abs(a.y - 1.5), 0.5);
    if (k < 0.74) return h;
    if (k < 0.88) return step(a.x, 0.5) * step(abs(a.y - 1.5), 0.5);
    return step(max(a.x, a.y), 0.5);
}

void main() {
    vec2 px = qt_TexCoord0 * size;
    // The shape of the ground, and what lies on it.
    float hill = soft(px, 2.6), wide = soft(px, 4.0);
    float v = lum(px);
    // What stands out from its surroundings is cut deeper; a plain bright sky
    // keeps some dark between its lines.
    v = clamp(v + (v - wide) * 0.9 - 0.10 * smoothstep(0.45, 0.9, wide), 0.0, 1.0);
    v = pow(smoothstep(0.03, 1.02, v * mix(0.8, 1.6, amount)), 0.85);

    // Lines, lifted by the light and swaying a little.
    float sway = 0.8 * sin(px.x * 0.05 + t * 0.55 + px.y * 0.025) + 0.5 * sin(px.x * 0.021 - t * 0.33);
    float q = px.y + hill * 20.0 + sway;
    const float pitch = 3.2;
    float row = floor(q / pitch);
    // In the half dark a line is broken where the hand pressed less.
    float press = eNoise(vec2(px.x * 0.11 + row * 3.7, row * 1.31));
    float w = v * (0.80 + 0.35 * press) * smoothstep(0.0, 0.10, v - 0.13 * (1.0 - press));
    float d = abs(fract(q / pitch) - 0.5) * pitch;
    // A wide bright place still shows its lines; what shines out of the dark
    // around it closes.
    float width = min(w * 1.05, mix(0.84, 1.25, smoothstep(0.12, 0.34, v - wide))) * pitch * 0.5;
    float line = clamp(width - d + 0.5, 0.0, 1.0) * smoothstep(0.02, 0.10, w);
    // Dust left on the plate.
    vec2 g = floor(px / 2.0);
    line = max(line, step(0.9965, eHash(g + 17.0)) * (0.35 + 0.35 * sin(t * 1.3 + eHash(g) * 40.0)));
    // Cut from the light outward.
    float late = 0.75 * (1.0 - hill) + 0.25 * eHash(vec2(row, floor(px.x / 9.0)));
    line *= smoothstep(late - 0.02, late + 0.10, cut * 1.15);
    vec3 col = mix(vec3(0.0), ink.rgb, line);

    // The signs around the box.
    vec2 mid = lens.xy + lens.zw * 0.5, b = abs(px - mid) - lens.zw * 0.5;
    float out_ = max(b.x, b.y), away = length(max(b, 0.0));
    vec2 c7 = floor((px - lens.xy) / 7.0);
    float when = floor(t * 1.6 + eHash(c7 + 3.1) * 5.0);
    float turned = step(eHash(c7 + when * 0.73), 0.42 * exp(-away / 13.0)) * step(0.5, out_) * step(0.98, cut);
    float mark = sign7(floor(px - lens.xy - c7 * 7.0) - 3.0, eHash(c7 * 1.7 + when * 0.31));
    col = mix(col, ink.rgb * mark, turned);

    if (out_ < 0.5 && lens.z > 1.0) {
        vec3 real = texture(source, at(px)).rgb;
        // Points found on it, joined in the order they were found.
        vec2 last = vec2(0.0);
        float net = 0.0;
        for (int i = 0; i < 5; i++) {
            float n = float(i) + leg * 7.0;
            vec2 p = lens.xy + 5.0 + (lens.zw - 10.0) * vec2(eHash(vec2(n, 1.7)), eHash(vec2(n, 9.2)));
            vec2 a = abs(px - floor(p) - 0.5);
            net = max(net, step(min(a.x, a.y), 0.4) * step(max(a.x, a.y), 2.6) * 0.95);
            if (i > 0)
                net = max(net, clamp(0.9 - seg(px, last, p), 0.0, 1.0) * 0.32);
            last = p;
        }
        col = mix(real, ink.rgb, net);
        // Hairline and corners.
        float edge = step(-1.0, out_);
        float corner = step(-2.0, out_) * step(-8.0, min(b.x, b.y));
        col = mix(col, ink.rgb, max(edge * 0.6, corner));
    }
    fragColor = vec4(col, 1.0) * qt_Opacity;
}
