#version 440
// One dot for each cell of the grid: whether anything is drawn in it.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 many;      // cells across and down
    vec2 cell;      // one of them, as a share of the source
    vec2 origin;    // where the first one starts
};
layout(binding = 1) uniform sampler2D source;

void main() {
    vec2 from = origin + floor(qt_TexCoord0 * many) * cell;
    float most = 0.0;
    for (int y = 0; y < 10; y++)
        for (int x = 0; x < 4; x++)
            most = max(most, texture(source, from + cell * (vec2(x, y) + 0.5) / vec2(4.0, 10.0)).a);
    fragColor = vec4(step(0.06, most));
}
