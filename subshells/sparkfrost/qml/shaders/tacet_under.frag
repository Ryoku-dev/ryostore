#version 440
#extension GL_GOOGLE_include_directive : require
// The light under the Redare bar's glyphs, added to what is below
// (the reference's "lighter"):
//   - the glyphs' glow: tacet_glow.frag's pass blurred down the column, in
//     the shadow's warm gold, and the faint fill each glyph adds under its
//     own body (rgba(255,186,100, 0.4 b)), seen at its edges;
//   - the played line, from faint to bright with its last ~90 px hottest,
//     and its own shadow (rgba(255,200,120,0.9), blur 8 px).
// Sizes are the reference's px times k.

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;   // px
    float pad;   // where the track starts, px
    float span;  // the track's width, px
    float k;     // the reference's px in ours
    float head;  // the playhead, px from the left
    float cy;    // the line, px from the top
    float line;  // the played line's thickness, px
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
layout(binding = 1) uniform sampler2D glow;
layout(binding = 2) uniform sampler2D src;

float bright(int i) {
    vec4 v = i < 16 ? (i < 8 ? (i < 4 ? b0 : b1) : (i < 12 ? b2 : b3)) : (i < 24 ? (i < 20 ? b4 : b5) : (i < 28 ? b6 : b7));
    int j = i - (i / 4) * 4;
    return j == 0 ? v.x : (j == 1 ? v.y : (j == 2 ? v.z : v.w));
}

float sigmaOf(float b) {
    return max(0.5, 0.5 * (10.0 + 14.0 * b) * k);
}

// How much of [a, b] lies in [lo, hi].
float overlap(float a, float b, float lo, float hi) {
    return max(0.0, min(b, hi) - max(a, lo));
}

float erfApprox(float x) {
    float x2 = x * x;
    float t = x2 * (1.2732395 + 0.147 * x2) / (1.0 + 0.147 * x2);
    return sign(x) * sqrt(1.0 - exp(-t));
}

float phi(float z) {
    return 0.5 * (1.0 + erfApprox(z * 0.70710678));
}

void main() {
    vec2 p = qt_TexCoord0 * size;
    vec3 col = vec3(0.0);

    // The glow: the column's σ is the widest of the glyphs whose glow
    // reaches here, so a bright glyph's halo keeps its height over a dim
    // neighbour.
    float step = span / count;
    float g = (p.x - pad) / step - 0.5;
    int i0 = int(clamp(floor(g), 0.0, count - 1.0));
    float s = 0.0;
    for (int n = -1; n <= 2; n++) {
        int i = int(clamp(float(i0 + n), 0.0, count - 1.0));
        float b = bright(i);
        if (b <= 0.02)
            continue;
        float si = sigmaOf(b);
        float d = abs(p.x - (pad + step * (float(i) + 0.5)));
        float reach = exp(-d * d / (2.0 * si * si));
        s = max(s, mix(sigmaOf(0.0), si, reach));
    }
    if (s > 0.0) {
        float sum = 0.0;
        for (int j = -40; j <= 40; j++) {
            float fj = float(j);
            if (abs(fj) > 3.0 * s)
                continue;
            float y = p.y + fj;
            if (y < 0.0 || y > size.y)
                continue;
            sum += texture(glow, vec2(qt_TexCoord0.x, y / size.y)).r * exp(-fj * fj / (2.0 * s * s)) / (2.5066283 * s);
        }
        col += vec3(1.0, 196.0 / 255.0, 110.0 / 255.0) * sum;
    }

    // Each glyph's faint 'lighter' fill under its own body.
    int own = int(clamp(floor((p.x - pad) / step), 0.0, count - 1.0));
    float bo = bright(own);
    if (bo > 0.02)
        col += vec3(1.0, 186.0 / 255.0, 100.0 / 255.0) * min(1.0, 0.4 * bo) * texture(src, qt_TexCoord0).a;

    // The played line and its shadow.
    float len = head - pad;
    if (len > 0.0) {
        float t = clamp((p.x - pad) / len, 0.0, 1.0);
        float s1 = max(0.0, 1.0 - 90.0 * k / max(1.0, len));
        vec4 c0 = vec4(1.0, 230.0 / 255.0, 180.0 / 255.0, 0.12);
        vec4 c1 = vec4(1.0, 225.0 / 255.0, 170.0 / 255.0, 0.45);
        vec4 c2 = vec4(1.0, 248.0 / 255.0, 225.0 / 255.0, 1.0);
        vec4 c = t < s1 ? mix(c0, c1, t / max(1e-5, s1)) : mix(c1, c2, (t - s1) / max(1e-5, 1.0 - s1));
        float cx = overlap(p.x - 0.5, p.x + 0.5, pad, head);
        float cyv = overlap(p.y - 0.5, p.y + 0.5, cy - 0.5 * line, cy + 0.5 * line);
        col += c.rgb * c.a * cx * cyv;
        float sl = max(0.5, 4.0 * k);
        float bx = phi((p.x - pad) / sl) - phi((p.x - head) / sl);
        float by = phi((p.y - (cy - 0.5 * line)) / sl) - phi((p.y - (cy + 0.5 * line)) / sl);
        col += vec3(1.0, 200.0 / 255.0, 120.0 / 255.0) * 0.9 * c.a * bx * by;
    }

    // Added to the scene: alpha 0 with premultiplied blending.
    fragColor = vec4(col, 0.0) * qt_Opacity;
    if (day > 0.5)
        fragColor = inkOf(fragColor / max(qt_Opacity, 0.001), 1.0) * qt_Opacity;
}
