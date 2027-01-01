// SPDX-License-Identifier: GPL-3.0-only
// Screen-door darkening: a solid colour drawn only on the Bayer cells below
// `coverage`, the way a PS1 faked transparency. No alpha blending.
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float coverage;
    float pixel;
    vec2 size;
    vec4 color;
};

float bayer(vec2 p) {
    int x = int(mod(p.x, 4.0)), y = int(mod(p.y, 4.0));
    float m[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
    return (m[x + y * 4] + 0.5) / 16.0;
}

void main() {
    vec2 b = floor(qt_TexCoord0 * size / pixel);
    fragColor = bayer(b) < coverage ? vec4(color.rgb, 1.0) * qt_Opacity : vec4(0.0);
}
