/* SPDX-License-Identifier: GPL-3.0-only */
#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec4 tintColor;
};

layout(binding = 1) uniform sampler2D source;

void main()
{
    vec4 tex = texture(source, qt_TexCoord0);

    vec3 modRgb = tex.rgb * tintColor.rgb;
    fragColor = vec4(modRgb, tex.a) * qt_Opacity;
}
