#version 440
#extension GL_GOOGLE_include_directive : require
// The living scene behind a panel: a night sky that pales toward the foot,
// a slow nebula, stars at three depths that twinkle and follow the pointer
// a little, soft motes rising, and a constellation - faceted metal stars
// strung on a bundle of hairline orbits, with a light travelling along it -
// and a block of fine hatching in the corner. One pass, drawn dark enough
// to read text over. Output is premultiplied.
#ifndef SQ_
#define SQ_
// pow() of a negative number is undefined, and some cards take that at its word.
float sq(float x) { return x * x; }
float qu(float x) { x *= x; return x * x; }
#endif

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;      // px
    vec2 pointer;   // -1..1 from the middle
    float cut;      // px cut off the top-left and bottom-right corners
    float t;        // seconds
    float seed;     // 0..1, the panel's own sky
    float flip;     // 1 mirrors the constellation
    float grown;    // 0..1, how much of the constellation has been drawn
    float stars;    // 0..1 strengths
    float orbits;
    float haze;
    float bass;     // 0..1
    vec4 accent;
    vec4 gold;
    vec4 shift;     // shift.glsl
    float day;      // 1: on a light ground
    vec4 wash;      // what the user added to the ground (Theme.wash)
};
#include "shift.glsl"

float hash21(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}
float noise(vec2 p) {
    vec2 i = floor(p), f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), u.x),
               mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), u.x), u.y);
}
float fbm(vec2 p) {
    float v = 0.0, a = 0.5;
    for (int i = 0; i < 4; i++) {
        v += a * noise(p);
        p = p * 2.03 + vec2(17.1, 9.2);
        a *= 0.5;
    }
    return v;
}

// One depth of stars: a star in some cells, a cross of light on the big ones.
float starLayer(vec2 p, float cell, float keep, float big) {
    vec2 id = floor(p / cell);
    float sum = 0.0;
    for (int j = -1; j <= 1; j++)
        for (int i = -1; i <= 1; i++) {
            vec2 c = id + vec2(float(i), float(j));
            float h = hash21(c + seed * 91.0);
            if (h > keep)
                continue;
            vec2 q = p - (c + vec2(hash21(c + 3.7), hash21(c + 8.1))) * cell;
            float ph = hash21(c + 5.5) * 6.2831853;
            float tw = 0.45 + 0.55 * sin(t * (0.5 + 1.7 * hash21(c + 1.3)) + ph);
            float s = 0.5 + 0.8 * hash21(c + 2.2);
            float v = exp(-dot(q, q) / (0.9 * s));
            if (h < keep * big) {
                float l = 2.2 + 3.4 * tw;
                v += 0.75 * (exp(-abs(q.x) / l - q.y * q.y / 0.35) + exp(-abs(q.y) / (l * 1.5) - q.x * q.x / 0.35));
            }
            sum += v * (0.25 + 0.75 * tw);
        }
    return sum;
}

// A faceted metal star with concave sides: rgb light, a coverage.
vec4 metalStar(vec2 p, float arm, float turn, float lit) {
    float c = cos(turn), s = sin(turn);
    p = vec2(c * p.x + s * p.y, -s * p.x + c * p.y);
    vec2 a = vec2(arm, arm * 0.62);
    vec2 q = abs(p) / a;
    float f = pow(q.x, 0.62) + pow(q.y, 0.62);
    float w = max(fwidth(f), 1e-4);
    float cov = clamp((1.0 - f) / w + 0.5, 0.0, 1.0);
    // Four facets, lit from the upper left, brighter toward the ridges.
    float facet = p.x * p.y > 0.0 ? 0.34 : 0.72;
    facet += p.y < 0.0 ? 0.14 : -0.06;
    facet += 0.35 * exp(-min(abs(p.x), abs(p.y)) * 1.1);
    facet += 0.55 * lit;
    // The ring and the dark eye in the middle.
    float r = length(p);
    float eye = arm * 0.17;
    float disc = clamp(eye + 0.5 - r, 0.0, 1.0);
    float ring = clamp(1.0 - abs(r - eye - 1.6), 0.0, 1.0);
    vec3 col = mix(vec3(0.72, 0.79, 0.88), vec3(1.0, 0.97, 0.86), lit) * facet;
    col = mix(col, vec3(0.05, 0.07, 0.11), disc);
    col = mix(col, vec3(0.92, 0.95, 1.0), ring);
    cov = max(cov, max(disc, ring));
    float core = exp(-r * r / (0.05 * eye * eye + 0.8)) * (0.35 + lit);
    return vec4(col + core * vec3(1.0, 0.95, 0.75), cov);
}

void main() {
    vec2 p = qt_TexCoord0 * size;
    vec2 uv = qt_TexCoord0;
    float w = size.x, h = size.y;

    // The sky: near-black blue above, slate below.
    vec3 top = vec3(0.030, 0.047, 0.086);
    vec3 foot = mix(vec3(0.165, 0.215, 0.305), accent.rgb, 0.10);
    float g = smoothstep(0.1, 1.15, uv.y);
    vec3 col = mix(top, foot, g * g * 0.85 + g * 0.15);
    vec3 sky = col;

    // The nebula, drifting.
    vec2 np = p / 190.0 + seed * 40.0 + pointer * 0.03;
    float n = fbm(np + vec2(t * 0.012, -t * 0.007));
    float n2 = fbm(np * 1.9 - vec2(t * 0.017, 0.0) + n * 1.4);
    float cloud = smoothstep(0.42, 0.86, n * 0.55 + n2 * 0.55);
    col += haze * cloud * mix(vec3(0.075, 0.105, 0.19), accent.rgb * 0.17, n2) * (0.8 + 0.5 * bass);

    // Stars, fewer toward the pale foot.
    float fade = mix(1.0, 0.35, uv.y);
    float st = starLayer(p + pointer * 1.5 + vec2(t * 0.25, 0.0), 26.0, 0.30, 0.0) * 0.45
             + starLayer(p + pointer * 4.0 + vec2(t * 0.55, t * 0.1), 52.0, 0.26, 0.25) * 0.75
             + starLayer(p + pointer * 9.0 + vec2(t * 0.9, t * 0.2), 118.0, 0.30, 1.0);
    col += st * fade * stars * mix(vec3(0.74, 0.86, 1.0), vec3(1.0, 0.95, 0.82), 0.3);

    // Motes: a few soft discs rising.
    for (int i = 0; i < 7; i++) {
        float fi = float(i);
        float a = hash21(vec2(fi, seed * 57.0)), b = hash21(vec2(fi + 9.0, seed * 31.0));
        float life = fract(t * (0.018 + 0.02 * b) + a);
        vec2 m = vec2(w * fract(a * 7.3 + 0.05 * sin(t * 0.3 + fi)), h * (1.08 - 1.2 * life)) + pointer * (6.0 + 10.0 * b);
        float r = 1.4 + 4.5 * b * b;
        float d = length(p - m);
        float disc = smoothstep(r + 1.5, r - 1.0, d) * 0.6 + exp(-d * d / (r * r * 5.0)) * 0.4;
        col += stars * disc * sin(life * 3.1415927) * 0.20 * mix(gold.rgb, accent.rgb, step(0.55, a));
    }

    // The constellation: from the top edge down the side and round into the
    // foot (a quarter of a squarish oval, so it keeps to the margin and
    // leaves the words alone), as a bundle of hairlines.
    if (orbits > 0.0) {
        vec2 op = vec2(flip > 0.5 ? w - p.x : p.x, p.y) + pointer * vec2(flip > 0.5 ? 5.0 : -5.0, -5.0);
        vec2 c = vec2(0.0, -h * 0.05);
        vec2 r = vec2(w - 17.0, h * 1.05 - 21.0);
        vec2 q = (op - c) / r;
        vec2 aq = max(abs(q), vec2(1e-4));
        float l = pow(pow(aq.x, 9.0) + pow(aq.y, 9.0), 1.0 / 9.0);
        vec2 gq = pow(aq / l, vec2(8.0));
        float grad = length(gq / r);
        float d = (l - 1.0) / max(grad, 1e-6);          // px off the orbit
        float ang = atan(q.y, q.x) / 1.5707963;         // 0 top right .. 1 foot
        float drawn = smoothstep(grown * 1.15, grown * 1.15 - 0.12, ang);
        float ends = smoothstep(0.0, 0.10, ang) * smoothstep(1.05, 0.85, ang);
        float web = 0.0;
        for (int i = 0; i < 7; i++) {
            float fi = float(i);
            // The lines part and meet along the way, like drawn thread.
            float off = (fi - 2.0) * (3.0 + 5.5 * sin(ang * 3.1415927 * (0.9 + 0.13 * fi) + fi * 0.4 + t * 0.05));
            float line = clamp(1.0 - abs(d - off), 0.0, 1.0);
            web += line * (i == 2 ? 0.50 : 0.13);
        }
        // Two lights run along it, with a tail.
        float light = 0.0;
        for (int i = 0; i < 2; i++) {
            float at = fract(t * 0.045 + float(i) * 0.5 + seed) * 1.3 - 0.15;
            float back = at - ang;
            float tail = back > 0.0 ? exp(-back * 11.0) : exp(back * 160.0);
            light += tail * exp(-d * d / 2.2) + 0.9 * exp(-d * d / 14.0) * exp(-back * back * 9000.0);
        }
        float vis = drawn * ends * orbits;
        col += vis * (web * vec3(0.66, 0.76, 0.90) * 0.62 + light * mix(gold.rgb, vec3(1.0), 0.35) * (0.75 + 0.8 * bass));

        for (int i = 0; i < 4; i++) {
            float a = 0.13 + float(i) * 0.235 + 0.010 * sin(t * 0.2 + float(i) * 2.0);
            if (a > grown * 1.15)
                continue;
            float th = a * 1.5707963;
            vec2 u = vec2(cos(th), sin(th));
            u /= pow(pow(u.x, 9.0) + pow(u.y, 9.0), 1.0 / 9.0);
            vec2 s = c + r * u;
            // Its long arms lie along the orbit, clear of the words.
            vec2 nrm = pow(u, vec2(8.0)) / r;
            float turn = atan(nrm.x, -nrm.y);
            float arm = (25.0 - 2.0 * float(i)) * clamp(w / 420.0, 0.8, 1.25);
            float near = 0.0;
            for (int k = 0; k < 2; k++) {
                float at = fract(t * 0.045 + float(k) * 0.5 + seed) * 1.3 - 0.15;
                near = max(near, exp(-sq((at - a) * 16.0)));
            }
            float pop = smoothstep(a, a + 0.10, grown * 1.15);
            vec4 m = metalStar(op - s, arm * (0.6 + 0.4 * pop), turn, near);
            float dd = length(op - s);
            col += orbits * near * gold.rgb * exp(-dd * dd / (arm * arm * 0.5)) * 0.35;
            col = mix(col, m.rgb, m.a * orbits * pop * (0.34 + 0.45 * near));
        }
    }

    // Hatching in the lower right, fading in from the left.
    vec2 b = p - vec2(w - 118.0, h - 52.0);
    if (b.x > 0.0 && b.y > 0.0 && b.x < 92.0 && b.y < 22.0) {
        float line = clamp(1.0 - abs(mod(b.x + b.y - t * 1.5, 5.0) - 2.5) * 1.1, 0.0, 1.0);
        col += orbits * line * 0.10 * smoothstep(0.0, 80.0, b.x);
    }

    // The plate's own outline.
    float d1 = (cut - (p.x + p.y)) * 0.7071;
    float d2 = ((p.x + p.y) - (w + h - cut)) * 0.7071;
    float edge = max(max(d1, d2), max(max(-p.x, p.x - w), max(-p.y, p.y - h)));
    float a = clamp(-edge, 0.0, 1.0);
    fragColor = vec4(col, 1.0) * a * qt_Opacity;
    fragColor.rgb = shifted(fragColor.rgb, shift);
    if (day > 0.5) {
        // A snowfield in the morning: the same clouds, stars and orbits as a
        // cool shade on it.
        vec3 d = max(shifted(col, shift) - shifted(sky, shift), 0.0);
        float k = clamp(dot(d, vec3(0.35, 0.45, 0.20)) * 1.15, 0.0, 0.75);
        vec3 hue = d / max(max(d.r, max(d.g, d.b)), 0.001);
        vec3 snow = mix(vec3(0.972, 0.984, 0.992), vec3(0.862, 0.912, 0.945), g);
        snow = mix(snow, accent.rgb, 0.05 * g);
        snow = mix(snow, clamp(hue * hue, 0.0, 1.0) * vec3(0.24, 0.34, 0.44), k);
        fragColor = vec4(snow, 1.0) * a * qt_Opacity;
    }
    float bare = a * qt_Opacity;
    fragColor.rgb = clamp(fragColor.rgb + wash.rgb * bare, vec3(0.0), vec3(bare));
}
