#version 440
// The light a Waffle surface holds: it enters at one corner, airbrushed from the accent into its second hue, and where
// it thins it leaves as points on a lattice. One static pass; grain keeps wide fields of it from banding.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec4 box;    // px size, strength, seed
    vec4 radii;  // top left, top right, bottom right, bottom left
    vec4 from;   // where it enters (0..1 of the box), its reach in px, the points' pitch in px
    vec4 near_;  // rgb, a = the points' own strength
    vec4 far_;   // rgb, a = how much longer it runs across than down
} u;

float hash(vec2 p) {
    vec3 q = fract(vec3(p.xyx) * 0.1031);
    q += dot(q, q.yzx + 33.33);
    return fract((q.x + q.y) * q.z);
}
float noise(vec2 p) {
    vec2 i = floor(p), f = fract(p);
    f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
    return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + 1.0), f.x), f.y);
}
float light(vec2 px) {
    vec2 d = (px - u.from.xy * u.box.xy) / vec2(u.from.z * u.far_.a, u.from.z);
    float drift = noise(px / (u.from.z * 0.55) + u.box.w * 17.0) - 0.5;
    float r = length(d) + drift * 0.42;
    return exp(-max(r, 0.0) * max(r, 0.0) * 2.4);
}

void main() {
    vec2 px = qt_TexCoord0 * u.box.xy;
    float l = light(px);
    vec3 hue = mix(u.far_.rgb, u.near_.rgb, smoothstep(0.12, 0.8, l));
    float alpha = l * u.box.z;

    if (u.near_.a > 0.0 && l > 0.1 && l < 0.9) {
        float pitch = u.from.w;
        vec2 cell = floor(px / pitch), at = (cell + 0.5) * pitch;
        float here = light(at), a = hash(cell + u.box.w * 13.0), b = hash(cell + 19.7);
        float band = smoothstep(0.16, 0.4, here) * (1.0 - smoothstep(0.45, 0.8, here));
        float keep = smoothstep(a, a + 0.2, band * 0.8);
        float r = pitch * (0.1 + 0.16 * b) * keep;
        alpha += (1.0 - smoothstep(r - 0.55, r + 0.55, length(px - at))) * keep * u.near_.a * u.box.z;
    }
    alpha = clamp(alpha + (hash(floor(px) + 3.1) - 0.5) * 0.022 * smoothstep(0.0, 0.06, alpha), 0.0, 1.0);

    vec2 p = px - u.box.xy * 0.5;
    float radius = p.y < 0.0 ? (p.x < 0.0 ? u.radii.x : u.radii.y) : (p.x < 0.0 ? u.radii.w : u.radii.z);
    vec2 q = abs(p) - u.box.xy * 0.5 + radius;
    float edge = min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - radius;
    fragColor = vec4(hue, 1.0) * alpha * clamp(0.5 - edge, 0.0, 1.0) * u.qt_Opacity;
}
