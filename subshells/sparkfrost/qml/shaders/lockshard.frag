#version 440
#extension GL_GOOGLE_include_directive : require
// One splinter of the lock screen: its piece of the picture, with light in
// its edges and a gleam as it turns. Output is premultiplied.

layout(location = 0) in vec2 place;
layout(location = 1) in vec2 state;
layout(location = 0) out vec4 fragColor;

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
    vec4 shift;     // shift.glsl
};
#include "shift.glsl"

// A cell's own point; the pane breaks along the lines halfway between them.
float hash21(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}
vec2 seedOf(vec2 i) { return (i + 0.5 + 0.40 * (vec2(hash21(i + 3.1), hash21(i + 17.7)) * 2.0 - 1.0)) * cell; }
// When a place starts to fly: the blow runs outward.
float startOf(vec2 s) { return 0.34 + length((s - hit) / unit) * 0.34; }
layout(binding = 1) uniform sampler2D source;

void main() {
    vec2 mine = seedOf(id);
    float d0 = length(place - mine), rim = 1e5, pair = 0.0;
    vec2 side = vec2(0.0);
    // The nearest ones first: most of the quad is outside the piece, and that
    // is known after them.
    for (int n = 0; n < 24; n++) {
        {
            if (n == 8 && rim < -2.0) {
                fragColor = vec4(0.0);
                return;
            }
            int m = n < 4 ? n : n + 1;
            int row = m / 3, x = m - row * 3 - 1, y = row - 1;
            if (n > 7) {
                // The ring round those, a side at a time.
                int s = (n - 8) / 4, k = n - 8 - s * 4 - 2;
                x = s == 0 ? k : s == 1 ? 2 : s == 2 ? -k : -2;
                y = s == 0 ? -2 : s == 1 ? k : s == 2 ? 2 : -k;
            }
            vec2 o = seedOf(id + vec2(float(x), float(y)));
            vec2 n = normalize(o - mine);
            float d = dot(0.5 * (mine + o) - place, n);
            if (d < rim) { rim = d; side = n; pair = hash21(id + id + vec2(float(x), float(y)) + 5.0); }
        }
    }
    float loose = clamp((at - startOf(mine)) * 5.0, 0.0, 1.0);
    // Over the seams while it is whole, so that none shows.
    float in_ = clamp(rim + mix(1.6, 0.5, loose), 0.0, 1.0);
    if (in_ <= 0.0 || place.x < 0.0 || place.y < 0.0 || place.x > full.x || place.y > full.y) {
        fragColor = vec4(0.0);
        return;
    }
    // The cracks run out ahead of the flight, thinner the farther.
    float reach = length((place - hit) / unit);
    float ran = at * 3.4 - reach, cracked = smoothstep(0.0, 0.10, ran);
    // The broken side of the pane: a slope that bends what is behind it, wide
    // on some sides, a hair on others, bright only where it faces the light.
    float slope = unit * (0.0025 + 0.0105 * pair * pair) * (0.75 + 0.5 * hash21(floor(place / (unit * 0.021)) + id));
    slope = mix(slope, unit * (0.0025 + 0.0105 * pair * pair), 0.8);
    float bevel = smoothstep(slope + 0.8, slope - 0.8, rim) * cracked;
    float deep_ = clamp(1.0 - rim / slope, 0.0, 1.0);
    vec2 bend = -side * (0.010 + 0.022 * deep_) * unit * bevel;
    vec3 c = vec3(texture(source, (place + bend * 1.12) / full).r, texture(source, (place + bend) / full).g, texture(source, (place + bend * 0.86) / full).b);
    vec3 ice = mix(accent.rgb, vec3(0.88, 0.97, 1.0), 0.6);
    // Ice stays ice under a warm accent.
    ice = mix(ice, vec3(0.72, 0.91, 1.0), 0.85 * step(accent.b, accent.r));
    ice = shifted(ice, shift);
    if (cracked > 0.0) {
        float lit = 0.5 + 0.5 * dot(side, normalize(vec2(-0.55, -0.83)));
        c = mix(c, c * 0.72 + ice * (0.04 + 0.62 * lit * lit), bevel);
        c += ice * bevel * exp(-abs(rim - slope) * 1.1) * (0.10 + 0.55 * lit);
        c += vec3(1.0) * cracked * exp(-rim * 1.6) * (0.30 + 0.65 * pair);
        c += ice * cracked * exp(-rim * 0.10) * 0.07 * (1.0 + loose);
        // White heat at the head of the crack.
        c += ice * cracked * exp(-rim * 0.35) * exp(-max(0.0, ran) * 5.0) * 1.1;
        // Hairs that branch off inside the pieces, denser toward the blow.
        vec2 g = place / unit * 13.0 + id * 1.7;
        vec2 gi = floor(g);
        float d1 = 9.0, d2 = 9.0, pick = 0.0;
        for (int y = -1; y <= 1; y++)
            for (int x = -1; x <= 1; x++) {
                vec2 n = gi + vec2(float(x), float(y));
                float d = length(n + 0.1 + 0.8 * vec2(hash21(n + 2.0), hash21(n + 29.0)) - g);
                if (d < d1) { d2 = d1; d1 = d; pick = hash21(n + 61.0); } else d2 = min(d2, d);
            }
        float hair = exp(-(d2 - d1) * unit / 13.0 * 0.85) * step(0.40 + 0.75 * reach, pick);
        c += ice * hair * cracked * 0.34;
        // Bruised white where it was struck.
        c += ice * exp(-reach * 9.0) * cracked * 0.35 * hash21(floor(place / 2.0));
    }
    // A bevel, and the gleam of a turning pane.
    float gleam = pow(max(0.0, 1.0 - abs(state.x - 0.35 + (place.x - mine.x + place.y - mine.y) / unit) * 2.2), 3.0);
    c = c * (1.0 + 0.7 * state.x * loose) + ice * gleam * 0.55 * loose;
    float a = in_ * (1.0 - state.y);
    fragColor = vec4(c, 1.0) * a * qt_Opacity;
}
