/* SPDX-License-Identifier: GPL-3.0-only */
#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 uSize;
    vec4 uFloor;
    vec4 uPoolHigh;
    vec4 uPoolMid;
    vec4 uPoolLow;
    vec4 uBg;
    vec4 uPrevFloor;
    vec4 uPrevHigh;
    vec4 uPrevMid;
    vec4 uPrevLow;
    vec2 uOrigin;
    float uTime;
    float uPour;
    float uLight;
    float uFade;
    float uStrength;
    float uPourSeed;
};

float hash12(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}

vec3 evalWash(vec2 p, vec2 size, float reach, float turn, vec3 flr, vec3 c0, vec3 c1, vec3 c2) {
    vec2 c0Pos = size * vec2(0.18 + 0.05 * sin(turn * 1.0 + 0.0), 0.18 + 0.05 * cos(turn * 2.0 + 0.0));
    vec2 c1Pos = size * vec2(0.84 + 0.05 * sin(turn * 2.0 + 1.7), 0.36 + 0.05 * cos(turn * 3.0 + 1.0));
    vec2 c2Pos = size * vec2(0.46 + 0.05 * sin(turn * 3.0 + 3.4), 0.82 + 0.05 * cos(turn * 4.0 + 2.0));

    float d0 = clamp(length(p - c0Pos) / (reach * 0.74), 0.0, 1.0);
    float d1 = clamp(length(p - c1Pos) / (reach * 0.62), 0.0, 1.0);
    float d2 = clamp(length(p - c2Pos) / (reach * 0.66), 0.0, 1.0);

    float a0 = pow(1.0 - d0, 2.1) * 0.82 * uStrength;
    float a1 = pow(1.0 - d1, 2.2) * 0.72 * uStrength;
    float a2 = pow(1.0 - d2, 2.3) * 0.64 * uStrength;

    vec3 col = flr;
    col = mix(col, c0, a0);
    col = mix(col, c1, a1);
    col = mix(col, c2, a2);
    return col;
}

float splashDist(vec2 p, vec2 originPx, float maxR, float progress, float seed, bool withRuns) {
    vec2 delta = p - originPx;
    float r = length(delta);
    float ang = atan(delta.y, delta.x);
    float wobble = 0.035 * sin(ang * 5.0 + seed * 1.7)
                 + 0.022 * cos(ang * 9.0 - seed * 2.3);
    float runBoost = 0.0;
    if (withRuns) {
        for (int i = 0; i < 7; ++i) {
            float fi = float(i);
            float ra = -3.14159 + fract(sin(fi * 12.9898 + seed * 78.233) * 43758.5453) * 6.28318;
            float diff = atan(sin(ang - ra), cos(ang - ra));
            float width = 0.14 + 0.08 * fract(sin(fi * 45.164 + seed) * 19384.1);
            float lobe = exp(-(diff * diff) / (width * width));
            runBoost += lobe * (0.08 + 0.07 * fract(sin(fi * 91.7 + seed * 3.1) * 9182.3));
        }
    }
    float targetR = maxR * clamp(progress, 0.0, 1.25) * (1.0 + wobble + runBoost * sin(clamp(progress, 0.0, 1.0) * 3.14159));
    return r - targetR;
}

void main() {
    vec2 size = max(uSize, vec2(1.0));
    vec2 p = qt_TexCoord0 * size;
    float reach = max(size.x, size.y);
    float turn = uTime * (6.2831853 / 96.0);

    vec3 nextCol = evalWash(p, size, reach, turn, uFloor.rgb, uPoolHigh.rgb, uPoolMid.rgb, uPoolLow.rgb);
    vec3 col = nextCol;

    if (uPour < 0.999) {
        vec3 prevCol = evalWash(p, size, reach, turn, uPrevFloor.rgb, uPrevHigh.rgb, uPrevMid.rgb, uPrevLow.rgb);
        vec2 originPx = uOrigin * size;
        float maxR = length(size) * 1.15;
        float dLead = splashDist(p, originPx, maxR, min(uPour + 0.03, 1.05), uPourSeed, true);
        float dFill = splashDist(p, originPx, maxR, uPour, uPourSeed, false);

        float leadMask = 1.0 - smoothstep(-2.0, 2.0, dLead);
        float fillMask = 1.0 - smoothstep(-2.0, 2.0, dFill);

        vec3 paintBand = mix(prevCol, uPoolHigh.rgb, 0.92 * uStrength);
        col = mix(prevCol, paintBand, leadMask);
        col = mix(col, nextCol, fillMask);
    }

    col = mix(col, uBg.rgb, clamp((1.0 - uLight) * 0.85, 0.0, 0.85));

    float v = qt_TexCoord0.y;
    float veilAlpha = 0.0;
    if (v < 0.45) {
        veilAlpha = (v / 0.45) * 0.22;
    } else if (v < 0.80) {
        veilAlpha = mix(0.22, 0.78, (v - 0.45) / 0.35);
    } else {
        veilAlpha = mix(0.78, 1.0, (v - 0.80) / 0.20);
    }
    col = mix(col, uBg.rgb, clamp(veilAlpha * uFade, 0.0, 1.0));

    float dither = (hash12(gl_FragCoord.xy) - 0.5) / 255.0;
    col = clamp(col + vec3(dither), 0.0, 1.0);

    fragColor = vec4(col * qt_Opacity, qt_Opacity);
}
