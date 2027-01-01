// SPDX-License-Identifier: GPL-3.0-only
// Bayer dither dissolve: reveals the source block by block in ordered-dither
// order instead of fading alpha. progress 0 = hidden, 1 = fully shown.
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float progress;
    float pixel;
    vec2 size;
    vec2 origin;      // uv where the reveal starts
    float sweep;      // 0 = pure dither, 1 = radial sweep from origin
};
layout(binding = 1) uniform sampler2D source;

float bayer(vec2 p) {
    int x = int(mod(p.x, 4.0));
    int y = int(mod(p.y, 4.0));
    float m[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0,
                            3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
    return (m[x + y * 4] + 0.5) / 16.0;
}

void main() {
    vec2 b = floor(qt_TexCoord0 * size / pixel);
    float d = length((qt_TexCoord0 - origin) * vec2(size.x / size.y, 1.0)) / 1.5;
    float threshold = mix(bayer(b), clamp(d * 0.7 + bayer(b) * 0.3, 0.0, 1.0), sweep);
    vec4 c = texture(source, qt_TexCoord0);
    fragColor = (progress >= 1.0 || threshold < progress) ? c * qt_Opacity : vec4(0.0);
}
