#version 440
#extension GL_GOOGLE_include_directive : require
// A year of days as squares, one a day, a week a column (desktop/YearSquares).
// Ice: small cut stones that hold more light the more was done, and now and
// then one glints. Ink: stamps, denser and denser, the fullest red. `data`
// holds a day a texel: r its level, g whether there is such a day.
// Premultiplied.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;      // px
    vec2 grid;      // weeks, 7
    vec2 at;        // the day under the pointer, -1 none
    vec2 now;       // today
    float side;     // of a square, px
    float t;
    float come;     // 0..1, how far the year has been laid
    float kind;     // 0 ice, 1 ink
    float day;      // the light look
    vec4 accent;
    vec4 line;
    vec4 gold;
};
layout(binding = 1) uniform sampler2D data;
#include "engrave.glsl"

void main() {
    vec2 step_ = size / grid, px = qt_TexCoord0 * size, id = clamp(floor(px / step_), vec2(0.0), grid - 1.0);
    vec4 d = texture(data, (id + 0.5) / grid);
    float level = floor(d.r * 4.0 + 0.5) / 4.0, h = eHash(id + 3.0), h2 = eHash(id + 71.0);
    vec2 p = px - (id + 0.5) * step_;
    // The year comes in from the left, each square with a small spring.
    float late = clamp((come * 1.45 - id.x / grid.x) * 4.0 - 0.35 * h, 0.0, 1.0);
    float grow = late * (1.0 + 0.35 * sin(late * 3.14159) * (1.0 - late));
    float here = step(abs(id.x - at.x) + abs(id.y - at.y), 0.1), near = here * 1.0;
    float s = side * 0.5 * grow + near * 0.9;
    vec4 o = vec4(0.0);
    if (d.g > 0.5 && grow > 0.01) {
        float box = max(abs(p.x), abs(p.y)) - s;
        vec3 c;
        float a;
        if (kind < 0.5) {
            // Two corners cut, as on every plate of this edition.
            box = max(box, (abs(p.x + p.y) - s * 1.62) * 0.7071);
            a = clamp(0.5 - box, 0.0, 1.0);
            float facet = smoothstep(-0.7, 0.7, p.x - p.y + (h - 0.5) * 3.0), down = 0.5 - p.y / max(1.0, 2.0 * s);
            vec3 deep = mix(accent.rgb * 0.62, line.rgb, 0.0), top = mix(accent.rgb, line.rgb, 0.55);
            c = mix(deep, top, clamp(level * 0.75 + 0.34 * facet - 0.12 + 0.25 * (down - 0.5), 0.0, 1.0));
            float glint = pow(max(0.0, sin(t * (0.35 + 0.5 * h) + h2 * 40.0)), 40.0) * step(0.45, level);
            c += line.rgb * glint * (0.35 + 0.65 * facet) * (1.0 - day);
            a *= level > 0.0 ? 0.34 + 0.66 * level : 0.0;
            // An empty day is a pane of clear ice: its edge only.
            float rim = clamp(1.0 - abs(box + 0.5), 0.0, 1.0);
            o = vec4(line.rgb, 1.0) * (rim * 0.17 + clamp(0.5 - box, 0.0, 1.0) * 0.045) * (level > 0.0 ? 0.0 : 1.0);
            o = vec4(c * a, a) + o * (1.0 - a);
            o += vec4(accent.rgb, 1.0) * 0.10 * step(0.9, level) * exp(-max(box, 0.0) * 1.1) * (1.0 - day);
        } else {
            // A stamp never lies quite even.
            float rag = (eNoise(px * 0.85) - 0.5) * 0.9 * step(0.01, level);
            float cover_ = clamp(0.5 - box - rag, 0.0, 1.0);
            float ink_ = 0.30 + 0.70 * smoothstep(0.98 - level, 1.12 - level * 0.75, eNoise(px * 1.3 + 9.0) + 0.25);
            c = level > 0.9 ? accent.rgb : mix(line.rgb * 0.72, line.rgb, level);
            a = cover_ * (level > 0.0 ? ink_ * (0.24 + 0.72 * level) : 0.0);
            if (level > 0.9) a = cover_ * (0.86 + 0.14 * eNoise(px * 1.7));
            o = vec4(c * a, a);
            // An empty day: the place for a stamp, pressed in the paper.
            float rim = clamp(1.0 - abs(box + 0.5), 0.0, 1.0);
            o += vec4(line.rgb, 1.0) * (level > 0.0 ? 0.0 : rim * 0.15 + clamp(0.5 - box, 0.0, 1.0) * 0.055);
        }
        // Today and the day under the pointer wear an edge.
        float edge = clamp(1.0 - abs(box - 0.6), 0.0, 1.0);
        float today = step(abs(id.x - now.x) + abs(id.y - now.y), 0.1);
        float w = max(near, today * 0.75) * edge * late;
        o = mix(o, vec4(gold.rgb, 1.0), w);
    }
    fragColor = o * qt_Opacity;
}
