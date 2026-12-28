#version 440
// The tube: dark lines between the rows of light, and a little less of it towards the edges.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf { mat4 qt_Matrix; float qt_Opacity; float strength; vec2 box; };
void main() {
    vec2 p = qt_TexCoord0 * box;
    float row = 0.5 - 0.5 * cos(6.2831853 * p.y / 3.0);
    vec2 q = qt_TexCoord0 - 0.5;
    float a = strength * (0.34 * row + 0.5 * dot(q, q));
    fragColor = vec4(0.0, 0.0, 0.0, a) * qt_Opacity;
}
