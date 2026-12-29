// The hand of the Ryoku edition: pictures cut in lines, as in a copper
// engraving. A line is as wide as the place is bright.

float eHash(vec2 p) {
    vec3 q = fract(vec3(p.xyx) * 0.1031);
    q += dot(q, q.yzx + 33.33);
    return fract((q.x + q.y) * q.z);
}
float eNoise(vec2 p) {
    vec2 i = floor(p), f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);
    return mix(mix(eHash(i), eHash(i + vec2(1.0, 0.0)), u.x),
               mix(eHash(i + vec2(0.0, 1.0)), eHash(i + vec2(1.0, 1.0)), u.x), u.y);
}
// Ink at q px across lines `pitch` px apart, for a brightness 0..1.
float burin(float q, float pitch, float bright) {
    float d = abs(fract(q / pitch) - 0.5) * pitch;
    float w = clamp(bright, 0.0, 1.0) * pitch * 0.5;
    return clamp(w - d + 0.5, 0.0, 1.0) * smoothstep(0.02, 0.14, bright);
}
// Hyperion's sun: a disc cut by the horizon's bars, wider toward its foot.
float sunDisc(vec2 p, float r) {
    float d = length(p) - r;
    float h = p.y / r;
    float n = max(2.5, min(7.0, r / 7.0)), g = (h + 1.0) * n;
    float bar = clamp((abs(fract(g) - 0.5) * 2.0 - (0.08 + 0.30 * (h * 0.5 + 0.5))) * r / n * 0.5 + 0.5, 0.0, 1.0);
    return clamp(0.5 - d, 0.0, 1.0) * bar;
}
// The moon: the disc less a bite.
float moonDisc(vec2 p, float r) {
    return clamp(0.5 - (length(p) - r), 0.0, 1.0) * clamp(length(p - vec2(r * 0.56, -r * 0.26)) - r * 0.84 + 0.5, 0.0, 1.0);
}
