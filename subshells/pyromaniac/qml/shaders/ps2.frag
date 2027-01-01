// SPDX-License-Identifier: GPL-3.0-only
// PS2 post: nearest-neighbour from a low-res render, 4x4 ordered dither,
// quantise to 15-bit colour (5 bits per channel). Alpha is cut hard.
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float pixel;   // output px per source texel
    float levels;  // 32 for 15-bit
    vec2 size;     // output size in px
};
layout(binding = 1) uniform sampler2D source;

float bayer(vec2 p) {
    int x = int(mod(p.x, 4.0));
    int y = int(mod(p.y, 4.0));
    float m[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0,
                            3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
    return (m[x + y * 4] + 0.5) / 16.0 - 0.5;
}

void main() {
    vec2 b = floor(qt_TexCoord0 * size / pixel);
    vec2 uv = (b + 0.5) * pixel / size;
    vec4 c = texture(source, uv);
    if (c.a < 0.5) { fragColor = vec4(0.0); return; }
    vec3 rgb = c.rgb / max(c.a, 0.001);
    rgb = floor(rgb * (levels - 1.0) + 0.5 + bayer(b) * 0.9) / (levels - 1.0);
    fragColor = vec4(clamp(rgb, 0.0, 1.0), 1.0) * qt_Opacity;
}
