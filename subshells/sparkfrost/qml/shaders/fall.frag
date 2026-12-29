#version 440
#extension GL_GOOGLE_include_directive : require
// The windows page and its pictures come down like ink that runs, or like
// icicles that grow, and leave the same way: the top lets go and the rest
// runs off. kind 0 ice, 1 ink. Columns fall at their own pace, mirrored about
// the middle, so it stays the same left and right. Drawn only while it moves.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;      // the whole item, px
    float pad;      // room round the picture, px
    float cell;     // width of a drip, px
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
// How far down the edge has come at column x, px. Its drips hang `hang` px.
float edge(float x, float t) {
    float hang = min(cell * 2.1, size.y * 0.55), ax = abs(x - size.x * 0.5) / cell + seed * 23.0;
    float d = 0.0, most = 0.0;
    if (kind > 0.5) {
        // Drops: round tips, a slow swell between them, hairs of the brush.
        float i = floor(ax), f = fract(ax);
        for (int n = -1; n <= 1; n++) {
            float h = hash1(vec2(i + float(n), 5.0)), wide = 0.20 + 0.16 * h;
            float u = (f - 0.5 - float(n) - (h - 0.5) * 0.4) / wide;
            most = max(most, (0.35 + 0.65 * h) * sqrt(max(0.0, 1.0 - u * u)) * smoothstep(1.0, 0.55, abs(u)));
        }
        d = most * hang + (noise(vec2(ax * 0.7, 2.0)) - 0.5) * hang * 0.5 + (noise(vec2(ax * 9.0, 4.0)) - 0.5) * 3.0;
    } else {
        // Icicles: a large one in each cell and thin ones between.
        for (int n = 0; n < 3; n++) {
            float s = n == 0 ? 1.0 : (n == 1 ? 1.9 : 3.7), g = ax * s + float(n) * 7.3, i = floor(g);
            float h = hash1(vec2(i, 11.0 + float(n))), mid = 0.35 + 0.3 * hash1(vec2(i, 17.0));
            float f = fract(g), tip = f < mid ? f / mid : (1.0 - f) / (1.0 - mid);
            most = max(most, tip * (0.3 + 0.7 * h) / (0.55 * s + 0.45));
        }
        d = most * hang * 1.15;
    }
    float slow = noise(vec2(ax * 0.55, 9.0));
    float u = clamp((t - 0.24 * slow) / 0.76, 0.0, 1.0);
    u = mix(u, u * u * (3.0 - 2.0 * u), 0.7);
    return -hang * 1.4 + (size.y + hang * 1.8) * u + d * min(1.0, u * 5.0);
}
vec4 card(vec2 p) {
    vec2 uv = p / size;
    if (uv.x < 0.0 || uv.y < 0.0 || uv.x > 1.0 || uv.y > 1.0) return vec4(0.0);
    return texture(source, uv);
}

void main() {
    vec2 p = qt_TexCoord0 * size;
    vec3 cold = shifted(vec3(0.62, 0.9, 1.0), shift);
    bool away = go > 0.0;
    float y = edge(p.x, away ? go : come), d = away ? p.y - y : y - p.y;
    // Slope of the edge, so its line is as thin on the steep sides.
    float steep = clamp(abs(edge(p.x + 1.0, away ? go : come) - y), 0.0, 9.0), n = d / sqrt(1.0 + steep * steep);
    vec2 q = p;
    // What leaves is drawn down with the edge.
    if (away) q.y -= max(0.0, go * go * size.y * 0.16) * exp(-max(d, 0.0) / (size.y * 0.35));
    vec4 k = card(q);
    vec4 c = k * smoothstep(-0.6, 0.8, n);
    float in1 = step(0.0, n) * k.a;
    if (kind > 0.5) {
        // Wet ink: black at the front, a thin gloss, and the colour under it.
        float wet = exp(-max(d, 0.0) / (cell * (away ? 0.35 : 0.9))) * in1;
        c.rgb = mix(c.rgb, vec3(0.010, 0.008, 0.009) * c.a, wet * 0.94);
        c.rgb += accent.rgb * exp(-abs(n - 1.3) / 0.9) * 0.55 * in1;
        c.rgb += vec3(0.9, 0.88, 0.84) * exp(-abs(n - 5.0) / 1.2) * 0.13 * in1;
    } else {
        // Ice: bright rim, facets lit from the left, frost thinning upward.
        float near = exp(-max(d, 0.0) / (cell * (away ? 0.4 : 1.1))) * in1;
        float lit = 0.5 + 0.5 * sign(edge(p.x + 1.5, away ? go : come) - y);
        float grain = noise(p * 0.21 + seed) * 0.6 + noise(p * vec2(0.9, 0.16)) * 0.4;
        c.rgb = mix(c.rgb, cold * (0.16 + 0.22 * lit + 0.18 * grain) * k.a, near * 0.72);
        c.a = max(c.a, near * k.a);
        c.rgb += cold * exp(-abs(n - 0.9) / 0.8) * 0.8 * in1;
    }
    if (away) c *= 1.0 - smoothstep(0.8, 1.0, go);
    fragColor = c * qt_Opacity;
}
