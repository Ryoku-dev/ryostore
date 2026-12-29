// The plate and the crest of a name (tools/art/logo.py), shared by nameice and
// nameink. A plate is painted at its widest; here its two ends stand as far
// apart as the name asks, and meet softly in the middle.
layout(binding = 2) uniform sampler2D plate;
layout(binding = 3) uniform sampler2D platemask;
layout(binding = 4) uniform sampler2D crest;
layout(binding = 5) uniform sampler2D crestmask;

const float HALF = 775.0;       // the painted plate's half width

// A light that passes at `x`: what lies right of it is lit from the left.
vec2 rake(float px_, float x) {
    float d = (px_ - x) / 95.0;
    return vec2(exp(-(d - 0.9) * (d - 0.9)), exp(-(d + 0.9) * (d + 0.9)));
}
vec4 lit(vec3 c, vec3 m, vec2 l) {
    vec3 hue = mix(c / (max(c.r, max(c.g, c.b)) + 0.02), vec3(1.0), 0.45);
    return vec4(c + hue * (m.g * l.x + m.b * l.y), m.r);
}
vec4 plateOne(vec2 uv, vec2 l) { return lit(texture(plate, uv).rgb, texture(platemask, uv).rgb, l); }
vec4 plateAt(vec2 p, float w, vec2 full, vec2 l) {
    if (abs(p.y) > full.y * 0.5 - 1.0 || abs(p.x) > w + full.x * 0.5 - HALF - 1.0)
        return vec4(0.0);
    float s = smoothstep(-70.0, 70.0, p.x), y = p.y / full.y + 0.5;
    vec4 a = s < 1.0 ? plateOne(vec2((p.x + w - HALF) / full.x + 0.5, y), l) : vec4(0.0);
    vec4 b = s > 0.0 ? plateOne(vec2((p.x - w + HALF) / full.x + 0.5, y), l) : vec4(0.0);
    return mix(a, b, s);
}
// A piece of the crest's picture: its middle there, its half size, both 0..1.
vec4 crestAt(vec2 l, vec2 mid, vec2 reach, vec2 full, vec2 g) {
    vec2 u = l / full;
    if (abs(u.x) > reach.x || abs(u.y) > reach.y)
        return vec4(0.0);
    return lit(texture(crest, mid + u).rgb, texture(crestmask, mid + u).rgb, g);
}
void lay(inout vec4 o, vec4 c, float k) { o = vec4(c.rgb * k, c.a * k) + o * (1.0 - c.a * k); }
