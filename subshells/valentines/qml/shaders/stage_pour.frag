/* SPDX-License-Identifier: GPL-3.0-only */
#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 uSize;
    vec4 uCardRect;
    float uRadius;
    float uProgress;
    float uSeed;
    float uFromBottom;
    float uFinalW;
    float uDripMax;
    vec4 uPrimary;
};

float hash1(float n) {
    return fract(sin(n * 127.1 + uSeed * 311.7) * 43758.5453123);
}

float sdRoundBox(vec2 p, vec2 b, float r) {
    float rr = min(r, min(b.x, b.y));
    vec2 d = abs(p) - (b - vec2(rr));
    return length(max(d, 0.0)) + min(max(d.x, d.y), 0.0) - rr;
}

float capsuleSdf(vec2 p, vec2 a, vec2 b, float r) {
    vec2 pa = p - a;
    vec2 ba = b - a;
    float h = clamp(dot(pa, ba) / max(dot(ba, ba), 0.0001), 0.0, 1.0);
    return length(pa - ba * h) - r;
}

float wave(float x, float w, float phase, float amp) {
    float nx = x / max(w, 1.0);
    return sin(nx * 8.5 + phase) * amp + sin(nx * 21.0 + phase * 1.9) * (amp * 0.36);
}

void main() {
    float p = clamp(uProgress, 0.0, 1.0);
    if (p <= 0.001 || p >= 0.999) {
        fragColor = vec4(0.0);
        return;
    }

    vec2 px = qt_TexCoord0 * max(uSize, vec2(1.0));
    vec2 cSize = max(uCardRect.zw, vec2(4.0));
    vec2 cp = px - uCardRect.xy;

    float t = uFromBottom > 0.5 ? (cSize.y - cp.y) : cp.y;
    vec2 q = vec2(cp.x, t);

    float phase = uSeed * 1.3;
    float life = 1.0 - smoothstep(0.80, 1.0, p);
    float grow = smoothstep(0.0, 0.16, p);
    float amp = mix(3.0, 8.0, grow) * (1.0 - smoothstep(0.72, 1.0, p));
    float w0 = wave(cp.x, cSize.x, phase, amp);

    float bandH = mix(6.0, 26.0, grow) * (1.0 - smoothstep(0.55, 0.98, p));
    float edge = cSize.y + w0 * 0.55;
    float inBand = smoothstep(-0.9, 0.9, t - (edge - bandH)) * (1.0 - smoothstep(-0.9, 0.9, t - edge));
    float dCard = sdRoundBox(cp - cSize * 0.5, cSize * 0.5, uRadius);
    float insideCard = 1.0 - smoothstep(-0.9, 0.9, dCard);
    float ribbon = inBand * insideCard;

    float dripGrow = clamp(p * 1.7, 0.0, 1.0);
    float fall = pow(smoothstep(0.60, 1.0, p), 2.0) * 46.0;
    float dd = 1e5;
    float span = uFinalW * 0.86;
    for (int i = 0; i < 9; ++i) {
        float fi = float(i);
        float slot = (fi + 0.5) / 9.0;
        float rel = (slot - 0.5 + (hash1(fi * 3.7 + 1.0) - 0.5) * 0.07) * span;
        float dx = cSize.x * 0.5 + rel;
        float dw = mix(9.0, 22.0, hash1(fi * 5.9 + 2.0));
        float room = cSize.x * 0.5 - (uRadius * 0.7 + dw * 0.5 + 6.0);
        if (abs(rel) < room) {
            float lenFrac = mix(0.30, 1.0, pow(hash1(fi * 9.1 + 4.0), 0.85));
            float run = uDripMax * lenFrac * dripGrow;
            float t0 = cSize.y - bandH * 0.5 + wave(dx, cSize.x, phase, amp) * 0.55;
            float t1 = cSize.y + run + fall;
            float r = dw * 0.5;
            if (t1 - t0 > r * 2.0) {
                dd = min(dd, capsuleSdf(q, vec2(dx, t0 + r), vec2(dx, t1 - r), r));
            }
        }
    }
    float drips = 1.0 - smoothstep(-0.9, 0.9, dd);

    float a = max(ribbon, drips) * life;

    float speck = fract(sin(dot(floor(px), vec2(12.9898, 78.233))) * 43758.5453);
    vec3 rgb = clamp(uPrimary.rgb + (speck - 0.5) * 0.026, 0.0, 1.0);

    fragColor = vec4(rgb * a, a) * qt_Opacity;
}
