#version 440
// One pane's ground and its drawn line, on the character grid: the line runs through the middle of the border cells, as
// box-drawing characters do, and opens where a title sits. Everything is in device pixels, so lines stay crisp.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float kind;      // 0 none, 1 light, 2 heavy, 3 double, 4 dashed, 5 ascii, 6 block
    float weight;    // a light line's width
    float radius;    // of the line's corners
    vec2 box;
    vec2 cell;
    vec4 gapTop;     // two openings along the top line: from, to, from, to
    vec4 gapBottom;
    vec4 lineColor;
    vec4 ground;
    vec4 levelColor;
    float level;     // 0..1 colours that much of the bottom line, below 0 none
    float ticks;     // 1 closes each opening with an upright, as a tab does
};

float rounded(vec2 p, vec2 half_, float r) {
    vec2 q = abs(p) - half_ + r;
    return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r;
}
bool within(float x, vec4 gap) { return (x > gap.x && x < gap.y) || (x > gap.z && x < gap.w); }
float upright(vec2 p, float x, float y, float w) {
    float at = floor(x - w * 0.5 + 0.5);
    return (x > 0.0 && p.x > at && p.x < at + w && abs(p.y - y) < cell.y * 0.3) ? 1.0 : 0.0;
}

void main() {
    // The nudge keeps every row its own when the pane stands on half a pixel.
    vec2 p = floor(qt_TexCoord0 * box + 0.01) + 0.5;
    vec2 c = box * 0.5;
    vec2 inset = floor(cell * 0.5);
    float w = max(1.0, floor(weight + 0.5));
    if (kind > 1.5 && kind < 2.5) w = max(2.0, w * 2.0 + floor(weight * 0.5));
    vec2 half_ = c - inset - w * 0.5;
    float r = min(radius, min(half_.x, half_.y));
    float d = rounded(p - c, half_, r);

    float ink = 0.0;
    if (kind > 5.5) {
        // Half a cell of solid colour round the pane.
        vec2 q = min(p, box - p);
        ink = (q.x < inset.x || q.y < inset.x) ? 1.0 : 0.0;
    } else if (kind > 2.5 && kind < 3.5) {
        float off = w + max(1.0, floor(w * 0.5 + 0.5));
        ink = max(clamp(w * 0.5 - abs(d - off) + 0.5, 0.0, 1.0), clamp(w * 0.5 - abs(d + off) + 0.5, 0.0, 1.0));
    } else if (kind > 0.5) {
        ink = clamp(w * 0.5 - abs(d) + 0.5, 0.0, 1.0);
    }

    vec2 edge = min(p, box - p);
    bool horizontal = abs(p.y - c.y) - half_.y > abs(p.x - c.x) - half_.x;
    float corner = (abs(p.x - c.x) > half_.x - cell.x * 0.75 && abs(p.y - c.y) > half_.y - cell.x * 0.75) ? 1.0 : 0.0;
    if (kind > 3.5 && kind < 4.5 && corner < 0.5) {
        float along = horizontal ? p.x : p.y;
        ink *= step(fract(along / (cell.x * 0.75)), 0.55);
    }
    if (kind > 4.5 && kind < 5.5) {
        // Dashes and bars with air between the characters, a plus on each corner.
        vec2 at = mod(p, cell);
        if (horizontal) ink *= step(cell.x * 0.14, at.x) * step(at.x, cell.x * 0.86);
        else ink *= step(cell.y * 0.12, at.y) * step(at.y, cell.y * 0.88);
        vec2 q = abs(abs(p - c) - half_);
        if (q.x < cell.x * 0.75 && q.y < cell.y * 0.55) {
            float arm = cell.x * 0.36;
            ink = ((q.x < w * 0.5 && q.y < arm) || (q.y < w * 0.5 && q.x < arm)) ? 1.0 : 0.0;
        }
    }

    vec4 tone = lineColor;
    float band = cell.y;     // the whole row the words stand on, for a line drawn twice
    if (p.y < band && within(p.x, gapTop)) ink = 0.0;
    if (box.y - p.y < band) {
        if (within(p.x, gapBottom)) ink = 0.0;
        else if (level >= 0.0 && horizontal) tone = p.x < level * box.x ? levelColor : lineColor;
    }
    if (ticks > 0.5 && kind > 0.5 && kind < 4.5) {
        float y0 = inset.y + w * 0.5;
        float y1 = box.y - y0;
        ink = max(ink, max(max(upright(p, gapTop.x, y0, w), upright(p, gapTop.y, y0, w)), max(upright(p, gapTop.z, y0, w), upright(p, gapTop.w, y0, w))));
        ink = max(ink, max(max(upright(p, gapBottom.x, y1, w), upright(p, gapBottom.y, y1, w)), max(upright(p, gapBottom.z, y1, w), upright(p, gapBottom.w, y1, w))));
    }

    // The ground is cells, so its corners are square whatever the line does.
    // Qt hands colours over already multiplied by their alpha.
    vec4 over = tone * ink;
    fragColor = (over + ground * (1.0 - over.a)) * qt_Opacity;
}
