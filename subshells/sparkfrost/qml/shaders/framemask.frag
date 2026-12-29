#version 440
#extension GL_GOOGLE_include_directive : require
// The banner's or the portrait's shape in white, for its mask
// (FrameShape.qml). Output is premultiplied.

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;
    float portrait;
    float cut;
    float edge;     // 1: only a thin line along it
};

#include "frameshapes.glsl"

void main() {
    vec2 px = qt_TexCoord0 * size;
    float d = portrait > 0.5 ? faceAt(px, vec3(size * 0.5, size.x * 0.5), cut) : bannerAt(px, vec4(0.0, 0.0, size), cut);
    float a = clamp(0.5 - d, 0.0, 1.0);
    fragColor = vec4(mix(a, a * clamp(d + 1.7, 0.0, 1.0), edge)) * qt_Opacity;
}
