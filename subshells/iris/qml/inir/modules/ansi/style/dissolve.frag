#version 440
// Whatever it covers comes cell by cell, each at its own moment; a cell about to turn is a solid block of ink.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float progress;  // 0 nothing yet, 1 all of it
    float sweep;     // how much of the order runs top to bottom instead of at random
    vec2 box;
    vec2 cell;
    vec4 ink;
};
layout(binding = 1) uniform sampler2D source;
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void main() {
    vec4 tex = texture(source, qt_TexCoord0);
    vec2 px = qt_TexCoord0 * box;
    vec2 at = floor(px / cell);
    float turn = mix(hash(at), at.y * cell.y / box.y, sweep) * 0.86;
    float t = progress - turn;
    vec4 block = vec4(ink.rgb, 1.0) * tex.a * 0.9;
    vec2 in_ = px - at * cell;
    float tall = step(cell.y * 0.18, in_.y) * step(in_.y, cell.y * 0.82);
    fragColor = (t <= 0.0 ? vec4(0.0) : t < 0.14 ? mix(tex * 0.25, block, tall * (1.0 - t / 0.14)) : tex) * qt_Opacity;
}
