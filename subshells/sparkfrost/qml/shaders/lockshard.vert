#version 440
// One splinter of the lock screen: where it flies once the blow reaches it.

layout(location = 0) in vec4 qt_Vertex;
layout(location = 1) in vec2 qt_MultiTexCoord0;
layout(location = 0) out vec2 place;    // px on the unbroken screen
layout(location = 1) out vec2 state;    // tilt, how far gone

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 full;      // px, the screen
    vec2 origin;    // px, where this piece's quad starts
    vec2 quad;      // px, its size
    vec2 cell;      // px, one cell of the net of cracks
    vec2 id;        // which cell
    vec2 hit;       // px, where it was struck
    float unit;
    float at;       // seconds since the strike
    vec4 accent;
};

// A cell's own point; the pane breaks along the lines halfway between them.
float hash21(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}
vec2 seedOf(vec2 i) { return (i + 0.5 + 0.40 * (vec2(hash21(i + 3.1), hash21(i + 17.7)) * 2.0 - 1.0)) * cell; }
// When a place starts to fly: the blow runs outward.
float startOf(vec2 s) { return 0.34 + length((s - hit) / unit) * 0.34; }

void main() {
    vec2 px = origin + qt_MultiTexCoord0 * quad;
    vec2 s = seedOf(id);
    float r1 = hash21(id + 41.0), r2 = hash21(id + 73.0), r3 = hash21(id + 97.0);
    float a = max(0.0, at - startOf(s));
    vec2 away = (s - hit) / unit;
    float far = length(away);
    vec2 dir = away / max(far, 0.02);
    // Slow off the pane, then out to the sides.
    float go = a * a * (1.20 + 0.70 * r1) + a * 0.12;
    vec2 d = vec2(dir.x * 1.35 + (r2 - 0.5) * 0.5, dir.y * 0.62 + (r3 - 0.5) * 0.4) * go + vec2(0.0, 0.36 * a * a);
    float ax = (r1 - 0.5) * 5.2 * a, ay = (r2 - 0.5) * 6.0 * a, az = (r3 - 0.5) * 2.4 * a;
    vec3 l = vec3((px - s) * (1.0 - 0.10 * min(a, 1.0)), 0.0);
    l = vec3(l.x, l.y * cos(ax), l.y * sin(ax));
    l = vec3(l.x * cos(ay) + l.z * sin(ay), l.y, -l.x * sin(ay) + l.z * cos(ay));
    l = vec3(l.x * cos(az) - l.y * sin(az), l.x * sin(az) + l.y * cos(az), l.z);
    float near = 1.0 / (1.0 - clamp(l.z / unit + 0.45 * a * r1, -0.6, 0.6));
    vec2 w = s + d * unit + l.xy * near;
    place = px;
    state = vec2(sin(ax) * 0.5 + sin(ay) * 0.7, smoothstep(0.42, 1.20, a));
    gl_Position = qt_Matrix * vec4(w - origin, 0.0, 1.0);
}
