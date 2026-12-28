#version 440
// A level drawn in cells: solid blocks, a line, dots, separate bricks or shades. Read or set by whoever holds it.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float kind;     // 1 blocks, 2 line, 3 dots, 4 bricks, 5 shades
    float value;    // 0..1
    float mark;     // a second place along it (a buffered part, a limit), below 0 none
    vec2 box;
    vec2 cell;
    vec4 on;
    vec4 end;       // the colour the filled part turns to at its far end
    vec4 off;
    vec4 warm;      // and the one it passes on the way
};

void main() {
    vec2 p = floor(qt_TexCoord0 * box + 0.01) + 0.5;
    float cells = max(1.0, floor(box.x / cell.x + 0.01));
    float at = floor(p.x / cell.x);
    float in_ = p.x - at * cell.x;
    float reach = value * cells;
    float fill = p.x / cell.x < floor(reach * 8.0 + 0.5) / 8.0 ? 1.0 : 0.0;
    float whole = at + 0.5 < reach ? 1.0 : 0.0;
    float mid = floor(box.y * 0.5);
    float along = clamp(p.x / max(1.0, box.x), 0.0, 1.0);
    vec4 lit = along < 0.5 ? mix(on, warm, along * 2.0) : mix(warm, end, along * 2.0 - 1.0);
    vec4 col = vec4(0.0);
    if (p.x > cells * cell.x) { fragColor = vec4(0.0); return; }
    if (kind < 1.5) {
        float tall = step(abs(p.y - mid), floor(box.y * 0.3));
        vec2 q = floor(p / 2.0);
        float grain = mod(q.x + q.y, 2.0) < 0.5 && mod(q.x, 2.0) < 0.5 ? 1.0 : 0.0;
        col = fill > 0.5 ? lit * tall : off * tall * mix(0.35, 1.0, grain);
    } else if (kind < 2.5) {
        float thin = step(abs(p.y - mid), max(0.5, floor(cell.y / 16.0)));
        float thick = step(abs(p.y - mid), max(1.5, floor(cell.y / 8.0)));
        col = fill > 0.5 ? lit * thick : off * thin;
    } else if (kind < 3.5) {
        float d = length(vec2(in_ - cell.x * 0.5, p.y - mid));
        float r = cell.x * 0.3;
        float solid = clamp(r - d + 0.5, 0.0, 1.0);
        float ring = solid * clamp(d - r + 1.8, 0.0, 1.0);
        col = whole > 0.5 ? lit * solid : off * ring;
    } else if (kind < 4.5) {
        float tall = step(abs(p.y - mid), floor(box.y * 0.3));
        float gap = max(1.0, floor(cell.x * 0.22));
        float brick = step(in_, cell.x - gap);
        col = (whole > 0.5 ? lit : off * 0.55) * tall * brick;
    } else {
        float tall = step(abs(p.y - mid), floor(box.y * 0.3));
        vec2 q = floor(p / 2.0);
        float far = clamp((reach - at) / max(1.0, cells * 0.35), 0.0, 1.0);
        float n = fract(52.9829189 * fract(dot(q, vec2(0.06711056, 0.00583715))));
        col = whole > 0.5 ? lit * tall * step(n, 0.35 + far) : off * tall * step(n, 0.16);
    }
    if (mark >= 0.0 && abs(p.x - mark * cells * cell.x) < 1.0 && abs(p.y - mid) < box.y * 0.38) col = lit;
    fragColor = col * qt_Opacity;
}
