#version 440
// The static of a set between two channels: every cell noise at 1, and fewer of them as the picture comes in.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float amount;
    float time;
    vec2 box;
    vec2 cell;
    vec4 back;
    vec4 ink;
};
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void main() {
    vec2 at = floor(qt_TexCoord0 * box / cell);
    float beat = floor(time * 24.0);
    float n = hash(at + beat * vec2(1.7, 3.1));
    // A band of stronger noise rolls down.
    float band = smoothstep(0.16, 0.0, abs(fract(qt_TexCoord0.y - time * 1.3) - 0.5) - 0.06);
    float left = hash(at * 1.37 + 7.0) + band * 0.25 * amount;
    float on = step(1.0 - amount * 1.02, left);
    vec3 c = mix(back.rgb, ink.rgb, n * n * (0.55 + band * 0.35));
    fragColor = vec4(c, 1.0) * on * qt_Opacity;
}
