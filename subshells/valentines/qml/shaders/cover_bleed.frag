/* SPDX-License-Identifier: GPL-3.0-only */
#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 uSize;
    float uRadius;
    float uDirection;
    float uFadeStart;
    float uFadeEnd;
    float uStrength;
    float uInset;
    float uGrain;
};

layout(binding = 1) uniform sampler2D source;

float sdRoundBox(vec2 p, vec2 b, float r) {
    float rr = min(r, min(b.x, b.y));
    vec2 d = abs(p) - (b - vec2(rr));
    return length(max(d, 0.0)) + min(max(d.x, d.y), 0.0) - rr;
}

float hash12(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}

void main() {
    vec2 size = max(uSize, vec2(1.0));
    vec2 px = qt_TexCoord0 * size;

    vec2 halfInner = max(size * 0.5 - vec2(uInset), vec2(2.0));
    float dCard = sdRoundBox(px - size * 0.5, halfInner, max(0.0, uRadius - uInset));
    float cardMask = 1.0 - smoothstep(-1.5, 0.5, dCard);
    if (cardMask <= 0.001) {
        fragColor = vec4(0.0);
        return;
    }

    float axis = 0.0;
    float wave = 0.0;
    if (uDirection < 0.5) {

        axis = qt_TexCoord0.x;
        wave = sin(qt_TexCoord0.y * 5.2 + 0.6) * 0.035;
    } else if (uDirection < 1.5) {

        axis = qt_TexCoord0.y;
        wave = sin(qt_TexCoord0.x * 5.8 + 0.9) * 0.032;
    } else {

        axis = 1.0 - qt_TexCoord0.y;
        wave = sin(qt_TexCoord0.x * 5.8 + 0.9) * 0.032;
    }

    float t = smoothstep(uFadeStart, uFadeEnd, axis + wave);
    float fade = t * t * (3.0 - 2.0 * t);

    vec4 tex = texture(source, qt_TexCoord0);
    vec3 col = tex.rgb;

    float lum = dot(col, vec3(0.2126, 0.7152, 0.0722));
    col = mix(vec3(lum), col, 1.24);
    float glare = smoothstep(0.58, 0.98, lum);
    col *= mix(0.94, 0.66, glare);

    float gn = hash12(gl_FragCoord.xy) - 0.5;
    col = clamp(col + gn * uGrain, 0.0, 1.0);

    float alpha = clamp(cardMask * fade * uStrength * tex.a, 0.0, 1.0);
    fragColor = vec4(col * alpha, alpha) * qt_Opacity;
}
