#version 440
// A ruler: ticks along one line, lit up to the level, and the needle where it stands. Ticks near `pointer` stand
// taller while `lift` holds it. `gap` is the room from one tick to the next.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 box;
    float level;
    float ticks;
    float gap;
    float lead;
    float pointer;
    float lift;
    float needle;
    float unit;
    float px;
    vec4 tickColor;
    vec4 fillColor;
};

float bar(vec2 p, float x, float halfWidth, float height) {
    vec2 q = abs(p - vec2(x, box.y * 0.5)) - vec2(halfWidth, height * 0.5) + halfWidth;
    float d = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - halfWidth;
    return 1.0 - smoothstep(-px * 0.5, px * 0.5, d);
}

void main() {
    vec2 p = qt_TexCoord0 * box;
    float at = lead + level * ticks * gap;
    vec4 color = vec4(0.0);

    float n = clamp(floor((p.x - lead) / gap + 0.5), 0.0, ticks);
    float x = lead + n * gap;
    bool major = mod(n, 5.0) < 0.5;
    float reach = exp(-pow((x - pointer) / (gap * 3.2), 2.0)) * lift;
    float height = box.y * min(0.94, (major ? 0.62 : 0.36) + reach * 0.4);
    float tick = bar(p, x, unit, height);
    float on = needle > 0.0 ? step(x, at - unit) : step(n / ticks, level) * step(0.0001, level);
    float clear = needle > 0.0 ? smoothstep(unit * 2.0, unit * 4.5, abs(x - at)) : 1.0;
    color = mix(tickColor, fillColor, on) * tick * clear;

    float hand = bar(p, at, unit * 1.9, box.y) * needle;
    color = mix(color, fillColor, hand);
    fragColor = color * qt_Opacity;
}
