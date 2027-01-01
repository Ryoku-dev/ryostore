// Broken ice: for a shader that has engrave.glsl and cover().

float chip(float x, float k) {
    float i = floor(x), f = x - i;
    return mix(eHash(vec2(i, k)), eHash(vec2(i + 1.0, k)), f);
}
// A crack that wanders from `a` along `to`.
float crack(vec2 p, vec2 a, vec2 to, float k) {
    float len = length(to);
    vec2 d = to / len, q = p - a;
    float x = dot(q, d), y = dot(q, vec2(-d.y, d.x));
    if (x < 0.0 || x > len) return 0.0;
    y -= (chip(x / 19.0, k) - 0.5) * 15.0 * smoothstep(0.0, 20.0, x);
    return cover(abs(y) - 0.15) * (1.0 - x / len) + 0.16 * exp(-abs(y) * 0.35) * (1.0 - x / len);
}
void lay(inout vec4 o, vec3 c, float a) { o = vec4(c * a, a) + o * (1.0 - a); }
