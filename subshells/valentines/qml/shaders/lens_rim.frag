/* SPDX-License-Identifier: GPL-3.0-only */
#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 uSize;
    float uRadius;
    float uDepth;
    float uBend;
    float uDisperse;
    float uVibrancy;
    vec4 uVeil;
};

layout(binding = 1) uniform sampler2D source;

float sdRoundBox(vec2 p, vec2 c, vec2 h, float r) {
    vec2 q = abs(p - c) - h + vec2(r, r);
    return length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0) - r;
}

vec3 saturateColor(vec3 rgb, float sat) {
    float luma = dot(rgb, vec3(0.2126, 0.7152, 0.0722));
    return mix(vec3(luma), rgb, sat);
}

void main() {
    vec2 size = max(uSize, vec2(1.0));
    vec2 p = qt_TexCoord0 * size;
    vec2 c = size * 0.5;
    float r = min(uRadius, min(c.x, c.y));
    vec2 h = c;

    float d = sdRoundBox(p, c, h, r);

    float mask = 1.0 - smoothstep(-1.0, 0.5, d);
    if (mask <= 0.001) {
        fragColor = vec4(0.0);
        return;
    }

    vec4 sampled;
    if (d >= 0.0 || d < -uDepth || uDepth <= 0.01) {
        sampled = texture(source, qt_TexCoord0);
    } else {
        float t = clamp(1.0 + d / uDepth, 0.0, 1.0);
        float k = t * t * t;
        vec2 g = vec2(
            sdRoundBox(p + vec2(1.0, 0.0), c, h, r) - sdRoundBox(p - vec2(1.0, 0.0), c, h, r),
            sdRoundBox(p + vec2(0.0, 1.0), c, h, r) - sdRoundBox(p - vec2(0.0, 1.0), c, h, r)
        );
        float len = length(g);
        if (len < 0.0001) {
            sampled = texture(source, qt_TexCoord0);
        } else {
            vec2 offsetPx = (g / len) * uBend * k;
            vec2 uvBase = clamp((p + offsetPx) / size, vec2(0.0), vec2(1.0));
            vec2 uvR = clamp((p + offsetPx * (1.0 + uDisperse)) / size, vec2(0.0), vec2(1.0));
            vec2 uvB = clamp((p + offsetPx * (1.0 - uDisperse)) / size, vec2(0.0), vec2(1.0));
            vec4 base = texture(source, uvBase);
            float red = texture(source, uvR).r;
            float blue = texture(source, uvB).b;
            sampled = vec4(red, base.g, blue, base.a);
        }
    }

    vec3 vivid = clamp(saturateColor(sampled.rgb, uVibrancy), 0.0, 1.0);

    vec3 outRgb = mix(vivid, uVeil.rgb, uVeil.a);
    float outAlpha = mask * qt_Opacity;
    fragColor = vec4(outRgb * outAlpha, outAlpha);
}
