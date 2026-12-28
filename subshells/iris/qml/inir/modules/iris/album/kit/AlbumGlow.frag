#version 440
// The light of a page: two of its hues as wide soft lamps over a ground that keeps its black. Each falls off as light does,
// long and without an edge, and a dither under one level keeps the ramp free of bands.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float strength;
    vec4 lead;
    vec4 second;
    // xy: where the lamp hangs, zw: how far it reaches, all in the box's own height so it stays round.
    vec4 lamp;
    vec4 lamp2;
    // xy: the box in pixels.
    vec4 box;
} u;

float ign(vec2 p) { return fract(52.9829189 * fract(dot(p, vec2(0.06711056, 0.00583715)))); }
float fall(vec2 p, vec4 l) {
    float d = length((p - l.xy) / max(l.zw, vec2(1e-3)));
    float t = clamp(1.0 - d, 0.0, 1.0);
    return t * t * (3.0 - 2.0 * t) * (0.55 + 0.45 * t);
}
void main() {
    vec2 p = qt_TexCoord0 * vec2(u.box.x / max(1.0, u.box.y), 1.0);
    float a = fall(p, u.lamp) * u.strength * u.lead.a;
    float b = fall(p, u.lamp2) * u.strength * u.second.a * 0.8;
    vec3 c = u.second.rgb * b;
    float cover = b;
    c = c * (1.0 - a) + u.lead.rgb * a;
    cover = cover * (1.0 - a) + a;
    float n = (ign(floor(qt_TexCoord0 * u.box.xy)) - 0.5) / 255.0 * step(1e-4, cover);
    fragColor = max(vec4(c, cover) * u.qt_Opacity + vec4(n), vec4(0.0));
}
