/* SPDX-License-Identifier: GPL-3.0-only */
#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 uSize;
    float uProgress;
    float uLead;
    float uSeed;
    vec4 uPaintColor;
    float uWaveAmp;
    float uDripMax;
};

layout(binding = 1) uniform sampler2D source;

float hash1(float n) {
    return fract(sin(n * 127.1 + uSeed * 311.7) * 43758.5453123);
}

float waveY(float x, float w, float baseY, float phase, float amp) {
    float nx = x / max(w, 1.0);
    return baseY
        + sin(nx * 9.0 + phase) * amp
        + sin(nx * 23.0 + phase * 2.0) * (amp * 0.35);
}

float capsuleSdf(vec2 p, vec2 a, vec2 b, float r) {
    vec2 pa = p - a;
    vec2 ba = b - a;
    float h = clamp(dot(pa, ba) / max(dot(ba, ba), 0.0001), 0.0, 1.0);
    return length(pa - ba * h) - r;
}

void main() {
    vec2 size = max(uSize, vec2(1.0));
    vec2 p = qt_TexCoord0 * size;

    float travel = size.y + uDripMax + uWaveAmp * 3.0;
    float fillBase = -uWaveAmp * 2.0 + travel * uProgress;
    float leadBase = -uWaveAmp * 2.0 + travel * uLead;
    float phase = uSeed * 1.3;

    float fillY = waveY(p.x, size.x, fillBase, phase, uWaveAmp);
    float dPage = p.y - fillY;
    float pageAlpha = 1.0 - smoothstep(-0.75, 0.75, dPage);

    float leadY = waveY(p.x, size.x, leadBase, phase, uWaveAmp);
    float dPaint = p.y - leadY;

    float dripGrow = clamp(uLead * 1.8, 0.0, 1.0);
    for (int i = 0; i < 11; ++i) {
        float fi = float(i);
        float slot = (fi + 0.5) / 11.0;
        float dx = clamp(slot + (hash1(fi * 3.1 + 1.0) - 0.5) * 0.068, 0.02, 0.98) * size.x;
        float dw = mix(10.0, 30.0, hash1(fi * 5.7 + 2.0));
        float lenFrac = mix(0.24, 1.0, pow(hash1(fi * 9.3 + 4.0), 0.85));
        float run = uDripMax * lenFrac * dripGrow;
        if (run > 1.0) {
            float topY = leadBase - uWaveAmp * 1.4;
            float botY = leadBase + run;
            float r = dw * 0.5;
            float dd = capsuleSdf(p, vec2(dx, topY + r), vec2(dx, max(topY + r, botY - r)), r);
            dPaint = min(dPaint, dd);
        }
    }
    float paintAlpha = 1.0 - smoothstep(-0.75, 0.75, dPaint);

    float speck = fract(sin(dot(floor(p), vec2(12.9898, 78.233))) * 43758.5453);
    vec3 paintRgb = clamp(uPaintColor.rgb + (speck - 0.5) * 0.028, 0.0, 1.0);

    vec4 src = texture(source, qt_TexCoord0);
    float aOver = src.a * pageAlpha;
    vec3 outRgb = src.rgb * pageAlpha + paintRgb * (paintAlpha * (1.0 - aOver));
    float outA = aOver + paintAlpha * (1.0 - aOver);

    fragColor = vec4(outRgb, outA) * qt_Opacity;
}
