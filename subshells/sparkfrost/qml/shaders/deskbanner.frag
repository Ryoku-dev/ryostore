#version 440
#extension GL_GOOGLE_include_directive : require
// The banner of the desktop's profile, for who has no picture of their own:
// the clock's place seen wide. `day` is where the portrait stands: 1 on the
// lower edge, 0 on the upper one.
#include "deskclock.glsl"

// A gate standing in the water, `r` px high.
float gate(vec2 p, float r) {
    float ax = abs(p.x), lift = r * 0.10 * sq(ax / (r * 0.72));
    float legs = max(abs(ax - r * 0.46 - p.y * 0.05) - r * 0.058, max(-p.y - r * 0.84, p.y));
    float top = max(abs(p.y + r * 0.90 + lift) - r * 0.060, ax - r * 0.78);
    float rail = max(abs(p.y + r * 0.62) - r * 0.040, ax - r * 0.60);
    float post = max(ax - r * 0.045, abs(p.y + r * 0.76) - r * 0.12);
    return min(min(legs, top), min(rail, post));
}

void main() {
    vec2 px = qt_TexCoord0 * size, p = px - size * 0.5;
    o = vec4(0.0);
    float shore = size.y * mix(0.22, 0.16, day);
    if (ink < 0.5) {
        vec2 q = p * 0.86;
        lay(lake(q, shore * 0.86, size.y * 0.80, 1.0, vec2(8.0, 34.0), 0.0), 1.0);
    } else {
        lay(mix(deep.rgb + accent.rgb * 0.055, deep.rgb, clamp(0.5 + p.y / size.y, 0.0, 1.0)), 1.0);
        sea(p, shore, size.y * 0.40, size.x * 0.52, 1.0, 0.92);
        // The gate before the sun, and what the water keeps of it.
        vec2 g = p - vec2(0.0, shore + 5.0);
        float r = size.y * 0.46;
        lay(deep.rgb * 0.55, in_(gate(g, r)));
        vec2 m = vec2(g.x + 2.2 * sin(g.y * 0.55 - t * 0.9), -g.y * 1.5);
        lay(deep.rgb * 0.55, in_(gate(m, r)) * step(0.0, g.y) * 0.70 * exp(-g.y / (r * 0.7)));
        // Two shores that close the bay.
        float hill = shore + 1.0 - 22.0 * smoothstep(0.52, 1.0, abs(p.x) / (size.x * 0.5)) * (0.55 + 0.75 * peaks(p.x, 5.0, 44.0));
        lay(deep.rgb * 0.75 + accent.rgb * 0.05 * exp(-max(p.y - hill, 0.0) / 4.0), in_(max(hill - p.y, p.y - shore - 1.0)) * smoothstep(0.50, 0.60, abs(p.x) / (size.x * 0.5)));
    }
    falling(px, 0.9);
    fragColor = o * qt_Opacity;
}
