#version 440
// What the source draws, over a ground that is there only for the cells in `held`.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 many;
    vec2 cell;
    vec2 origin;
    vec4 ground;
    float rim;      // columns of a frame at each side
};
layout(binding = 1) uniform sampler2D source;
layout(binding = 2) uniform sampler2D held;

float at(vec2 cellAt) {
    if (cellAt.x < 0.0 || cellAt.x >= many.x) return 0.0;
    return texture(held, (cellAt + 0.5) / many).a;
}
// A word, not the line of the frame: a gap up to that line stays open.
float word(vec2 cellAt) { return cellAt.x < rim || cellAt.x >= many.x - rim ? 0.0 : at(cellAt); }
void main() {
    vec2 here = floor((qt_TexCoord0 - origin) / cell);
    float on = at(here);
    // One cell of air at each side, and no holes: a short gap between two words belongs to the line.
    float before = 0.0;
    float after = 0.0;
    for (int i = 1; i <= 10; i++) {
        before = max(before, word(here - vec2(i, 0.0)));
        after = max(after, word(here + vec2(i, 0.0)));
        if (i == 1) on = max(on, max(at(here - vec2(1.0, 0.0)), at(here + vec2(1.0, 0.0))));
    }
    on = step(0.5, max(on, before * after));
    vec4 over = texture(source, qt_TexCoord0);
    fragColor = (over + ground * on * (1.0 - over.a)) * qt_Opacity;
}
