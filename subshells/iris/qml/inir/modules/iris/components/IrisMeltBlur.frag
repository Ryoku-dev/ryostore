#version 440
// A picture blurred more the further down it is: one pass over its mipmaps, a spiral of taps at the level that fits the
// radius there, so a short blur stays crisp and a long one has no steps.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float from;
    float to;
    float least;
    float most;
    vec2 size;
    vec2 texels;
};
layout(binding = 1) uniform sampler2D source;

void main() {
    float t = smoothstep(from, to, qt_TexCoord0.y);
    float radius = mix(least, most, t * t);
    vec2 reach = radius / size;
    float lod = max(0.0, log2(max(1.0, radius * texels.x / size.x * 0.42)));
    vec3 sum = vec3(0.0);
    float weight = 0.0;
    for (int i = 0; i < 24; i++) {
        float r = sqrt((float(i) + 0.5) / 24.0);
        float a = float(i) * 2.39996323;
        float w = exp(-1.8 * r * r);
        sum += w * textureLod(source, clamp(qt_TexCoord0 + r * reach * vec2(cos(a), sin(a)), 0.002, 0.998), lod).rgb;
        weight += w;
    }
    fragColor = vec4(sum / weight, 1.0) * qt_Opacity;
}
