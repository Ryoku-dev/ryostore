#version 440
#extension GL_GOOGLE_include_directive : require
// A timer round the bar's clock: a capsule's outline that burns down from the
// top, with a bright bead at its end and a tick for every twelfth.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;
    float share;    // what is left, 0..1
    float ink;      // 1 in the Ryoku edition
    vec4 accent;
    vec4 line;
};
void main() {
    vec2 h = size * 0.5 - 6.0, p = qt_TexCoord0 * size - size * 0.5;
    float d, s, whole;
    if (ink > 0.5) {
        // The Ryoku edition burns down the clock's square frame.
        vec2 e = abs(p) - h;
        d = max(e.x, e.y) < 0.0 ? max(e.x, e.y) : length(max(e, 0.0));
        whole = 4.0 * (h.x + h.y);
        if (e.x > e.y) s = p.x > 0.0 ? h.x + clamp(p.y, -h.y, h.y) + h.y : 3.0 * h.x + 2.0 * h.y + h.y - clamp(p.y, -h.y, h.y);
        else s = p.y < 0.0 ? clamp(p.x, -h.x, h.x) : 2.0 * h.x + 2.0 * h.y - clamp(p.x, -h.x, h.x);
    } else {
        float r = h.y, straight = max(h.x - r, 0.0);
        vec2 q = vec2(max(abs(p.x) - straight, 0.0), p.y);
        d = length(q) - r;
        // Where on the outline, clockwise from the middle of the top, px.
        float arc = 3.14159265 * r;
        whole = 4.0 * straight + 2.0 * arc;
        if (abs(p.x) <= straight) s = p.y < 0.0 ? p.x : 2.0 * straight + arc - p.x;
        else if (p.x > 0.0) s = straight + r * atan(p.x - straight, -p.y);
        else s = 3.0 * straight + arc + r * atan(-p.x - straight, p.y);
    }
    s = s < 0.0 ? s + whole : s;
    float end = share * whole;
    float lit = clamp(end - s + 0.5, 0.0, 1.0);
    float w = ink > 0.5 ? 1.0 + 0.5 * sin(s * 0.21) * sin(s * 0.083 + 1.0) : 0.9;
    float on = 1.0 - smoothstep(w - 0.5, w + 0.5, abs(d));
    vec4 c = vec4(line.rgb, 1.0) * line.a * 0.35 * (1.0 - smoothstep(0.2, 1.0, abs(d)));
    vec3 hot = mix(accent.rgb, vec3(1.0), 0.25);
    c = mix(c, vec4(hot, 1.0), on * lit);
    c += vec4(accent.rgb, 0.0) * exp(-abs(d) / 2.4) * lit * 0.32;
    float tick = abs(fract(s / whole * 12.0 + 0.5) - 0.5) * whole / 12.0;
    c += vec4(line.rgb, 1.0) * line.a * 0.8 * (1.0 - smoothstep(0.3, 1.0, tick)) * (1.0 - smoothstep(1.2, 2.0, abs(d - 3.5))) * (1.0 - c.a);
    float along = min(abs(s - end), whole - abs(s - end));
    float bead = length(vec2(along, d));
    c = mix(c, vec4(1.0), 1.0 - smoothstep(1.7, 2.6, bead));
    c += vec4(accent.rgb, 0.0) * exp(-bead / 3.2) * 0.8;
    fragColor = c * qt_Opacity;
}
