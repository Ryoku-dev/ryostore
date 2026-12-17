/* SPDX-License-Identifier: GPL-3.0-only */
#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 uSize;
    float uLightStrength;
    float uDarkStrength;
};

float hash12(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}

void main() {
    vec2 cell = floor(qt_TexCoord0 * max(uSize, vec2(1.0)));
    float n = hash12(cell);

    if (n > 0.93) {
        float a = uLightStrength * qt_Opacity;
        fragColor = vec4(vec3(1.0) * a, a);
    } else if (n < 0.04) {
        float a = uDarkStrength * qt_Opacity;
        fragColor = vec4(vec3(0.0), a);
    } else {
        fragColor = vec4(0.0);
    }
}
