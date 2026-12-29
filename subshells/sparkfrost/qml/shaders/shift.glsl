// Turns the fixed hues of an effect to the colours chosen in Settings
// (Theme.shift): the ice's blues and greens with the aurora's violet, or the
// red of Ryoku's sun. Light and dark stay as painted, so does everything
// outside those hues: gold, bone, white. The same for any multiple of a
// colour, so it can be used on light that is added.
//   s.xy  the turn, times how strong the colours stay
//   s.z   which hues: 0 ice, 1 the sun's red, 2 a whole fire
//   s.w   0 does nothing; over 1, how far the hues close in on the chosen one:
//         sixty degrees from cyan is an aurora, sixty from orange is a salad
#ifndef SHIFT_
#define SHIFT_
vec3 shifted(vec3 c, vec4 s) {
    if (s.w < 0.01) return c;
    vec2 p = vec2((2.0 * c.r - c.g - c.b) * 0.4082483, (c.g - c.b) * 0.7071068);
    float len = length(p);
    if (len < 1e-5) return c;
    vec2 dir = s.z < 0.5 ? vec2(-0.906, -0.423) : (s.z < 1.5 ? vec2(0.996, 0.087) : vec2(0.866, 0.5));
    vec2 edge = s.z < 0.5 ? vec2(0.05, 0.40) : (s.z < 1.5 ? vec2(0.90, 0.97) : vec2(0.40, 0.75));
    float w = smoothstep(edge.x, edge.y, dot(p, dir) / len) * min(s.w, 1.0);
    vec2 n = normalize(mix(p / len, vec2(-0.966, -0.259), s.z < 0.5 ? s.w - 1.0 : 0.0) + 1e-4) * len;
    vec2 q = mix(p, vec2(n.x * s.x - n.y * s.y, n.x * s.y + n.y * s.x), w);
    float grey = (c.r + c.g + c.b) / 3.0;
    vec3 o = grey + vec3(0.8164966 * q.x, -0.4082483 * q.x + 0.7071068 * q.y, -0.4082483 * q.x - 0.7071068 * q.y);
    // As bright to the eye as it was, most of the way.
    const vec3 L = vec3(0.30, 0.59, 0.11);
    return max(o + dot(c - o, L) * 0.6, vec3(0.0));
}
#endif
