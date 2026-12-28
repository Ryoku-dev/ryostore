#version 440
#extension GL_GOOGLE_include_directive : require
// The Redare bar's glyph glow, first pass. As in the reference, a glyph
// casts a shadow (its silhouette, blurred) of rgba(255,196,110, min(1, 0.9 b))
// with a blur of (10 + 14 b) px: a Gaussian of σ = half that, here scaled to
// the bar. This pass weights each column of the glyph canvas' coverage by
// its glyph's shadow alpha and blurs it along the line with that glyph's σ;
// tacet_under.frag blurs the result down the column. A glyph under b 0.02
// casts none.

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;   // px
    float pad;   // where the track starts, px
    float span;  // the track's width, px
    float k;     // the reference's px in ours
    float count; // glyphs in the row, up to 32
    vec4 b0;     // glyph brightness, four to a vector
    vec4 b1;
    vec4 b2;
    vec4 b3;
    vec4 b4;
    vec4 b5;
    vec4 b6;
    vec4 b7;
    float day;      // 1: on a light ground
};
#include "daylight.glsl"
layout(binding = 1) uniform sampler2D src;

float bright(int i) {
    vec4 v = i < 16 ? (i < 8 ? (i < 4 ? b0 : b1) : (i < 12 ? b2 : b3)) : (i < 24 ? (i < 20 ? b4 : b5) : (i < 28 ? b6 : b7));
    int j = i - (i / 4) * 4;
    return j == 0 ? v.x : (j == 1 ? v.y : (j == 2 ? v.z : v.w));
}

int glyphAt(float x) {
    return int(clamp(floor((x - pad) / (span / count)), 0.0, count - 1.0));
}

float sigmaOf(float b) {
    return max(0.5, 0.5 * (10.0 + 14.0 * b) * k);
}

void main() {
    vec2 p = qt_TexCoord0 * size;
    float sum = 0.0;
    for (int j = -40; j <= 40; j++) {
        float fj = float(j);
        float x = p.x + fj;
        if (x < 0.0 || x > size.x)
            continue;
        float b = bright(glyphAt(x));
        if (b <= 0.02)
            continue;
        float s = sigmaOf(b);
        if (abs(fj) > 3.0 * s)
            continue;
        float c = texture(src, vec2(x / size.x, qt_TexCoord0.y)).a;
        sum += c * min(1.0, 0.9 * b) * exp(-fj * fj / (2.0 * s * s)) / (2.5066283 * s);
    }
    fragColor = vec4(sum);
    if (day > 0.5)
        fragColor = inkOf(fragColor / max(qt_Opacity, 0.001), 0.6) * qt_Opacity;
}
