// What the seasons shed, for the bar's landscape and the launcher: distances
// to a petal, a blossom, a maple leaf and a plain leaf.

float seg(vec2 p, vec2 a, vec2 b) {
    vec2 q = p - a, d = b - a;
    return length(q - d * clamp(dot(q, d) / dot(d, d), 0.0, 1.0));
}
vec2 turn(vec2 p, float a) { float c = cos(a), s = sin(a); return vec2(c * p.x + s * p.y, c * p.y - s * p.x); }
vec4 over(vec4 o, vec3 c, float a) { return vec4(c * a, a) + o * (1.0 - a); }
// Distances to a cherry blossom, a maple leaf, a plain leaf and a petal,
// each about r px from its middle to its tip.
float blossom(vec2 p, float r) { return length(p) - r * (0.55 + 0.45 * sqrt(abs(cos(2.5 * atan(p.x, -p.y))))); }
float maple(vec2 p, float r) {
    float a = atan(p.x, -p.y), k = abs(cos(2.5 * a));
    // Five lobes, the lower ones small, each with a tooth on either flank.
    float tooth = 0.10 * pow(abs(cos(7.5 * a)), 3.0) * (1.0 - k * k);
    float d = (length(p) - r * (0.36 + 0.64 * pow(k, 1.6) + tooth) * (0.80 + 0.26 * cos(a))) * 0.8;
    return min(d, seg(p, vec2(0.0), vec2(r * 0.12, r * 0.95)) - 0.22);
}
float leaf(vec2 p, float r) { return (length(vec2(abs(p.x) + r * 0.75, p.y)) - r * 1.25) * 0.9; }
// The lines from a maple leaf's middle to its tips.
float veins(vec2 p) { return smoothstep(0.985, 1.0, abs(cos(2.5 * atan(p.x, -p.y)))) * smoothstep(0.6, 1.4, length(p)); }
float petal(vec2 p, float r) { return max(length(p * vec2(1.5, 1.0)) - r, r * 0.55 - length(p - vec2(0.0, -r * 1.15))); }
// A maple leaf in the hand: five broad lobes with teeth, and its stalk.
float acer(vec2 p, float r) {
    float a = atan(p.x, -p.y), k = abs(cos(2.5 * a));
    float tooth = 0.07 * abs(cos(12.5 * a)) * (1.0 - k * k * k);
    float d = (length(p) - r * (0.40 + 0.60 * k * (0.35 + 0.65 * k) + tooth) * (0.82 + 0.22 * cos(a))) * 0.75;
    return min(d, seg(p, vec2(0.0), vec2(r * 0.10, r * 1.05)) - 0.5);
}
