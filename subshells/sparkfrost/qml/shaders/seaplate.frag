#version 440
#extension GL_GOOGLE_include_directive : require
// The player in the Ryoku edition: a piece of the dock's own plate (dock.frag),
// cut by the same hand. The song is the sun: it goes along the horizon from
// one end to the other; the horizon itself swings with the sound and the sea
// under it runs in rings, the bass nearest the sun. At both ends a tree of
// light stands on the water (tools/art/tree.py), thrown there like a hologram:
// lines climb it, its colours part, and the sound runs from the trunk, the
// bass, out to the blossom, the treble. Premultiplied.
#ifndef SQ_
#define SQ_
float sq(float x) { return x * x; }
#endif

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;
    float t;
    float sun;      // px along the plate
    float lit;      // 0..1: there is a song
    float hot;      // the pointer on the horizon, 0..1
    float has;      // there is a cover, 0..1
    float beat;     // the bass, 0..1
    float day;
    float grain;
    float lamps;
    vec4 frame;     // the cover: x, y, side in px, its corners' cut
    vec4 tree;      // of the left one: middle, foot, side in px; how far it is lit
    vec4 line_;     // the horizon: y, from, to
    vec4 l0;
    vec4 l1;
    vec4 l2;
    vec4 l3;
    vec4 season;
    vec4 tint;
    vec4 hair;
    vec4 ink;
    vec4 fire;
    vec4 leaf_;
    vec4 warm;
    vec4 dye;
};
layout(binding = 1) uniform sampler2D pic;
layout(binding = 2) uniform sampler2D grown;

#include "engrave.glsl"

float cov(float d) { return clamp(0.5 - d, 0.0, 1.0); }
vec4 over(vec4 o, vec3 c, float a) { return vec4(c * a + o.rgb * (1.0 - a), a + o.a * (1.0 - a)); }
float band(float i) {
    int n = int(clamp(i, 0.0, 15.0));
    vec4 v = n < 4 ? l0 : n < 8 ? l1 : n < 12 ? l2 : l3;
    // Old drivers take no number that is not written here.
    int m = n - 4 * (n / 4);
    return m < 1 ? v.x : m < 2 ? v.y : m < 3 ? v.z : v.w;
}
// A box with its corners cut, negative inside.
float box(vec2 p, vec2 half_, float cut) {
    vec2 q = abs(p) - half_;
    return max(max(q.x, q.y), (q.x + q.y + cut) * 0.70710678);
}

// How far p is from the cover.
float f_(vec2 p) { return box(p - frame.xy - frame.z * 0.5, vec2(frame.z * 0.5), frame.w); }
float level(float x) { return mix(band(floor(x)), band(floor(x) + 1.0), fract(x)); }
// A tree at q (0..1, foot below): the light in it, and in w how solid it is.
float fine = 1.0;   // screen px to one of the plate's
vec4 stand(vec2 q, float flip, float soft, vec3 low, vec3 high) {
    // The picture slips: a slice of it jumps aside on the beat.
    float cut = floor(q.y * 23.0), when = floor(t * 7.0);
    q.x += (eHash(vec2(cut, when + flip * 7.0)) - 0.5) * 0.10 * smoothstep(0.55, 1.0, beat) * step(0.82, eHash(vec2(cut + 3.0, when)));
    q.x += (1.0 - q.y) * 0.012 * sin(t * 0.7 + 3.0 * q.y + flip * 2.0);
    if (q.x <= 0.0 || q.x >= 1.0 || q.y <= 0.0 || q.y >= 1.0) return vec4(0.0);
    float split = 0.005 + 0.013 * beat;
    soft += max(0.0, log2(512.0 / (tree.z * fine)) - 0.35);
    vec3 a = textureLod(grown, q - vec2(split, 0.0), soft).rgb, m = textureLod(grown, q, soft).rgb, b = textureLod(grown, q + vec2(split, 0.0), soft).rgb;
    float sap = m.b, sound = level(clamp(sap, 0.0, 1.0) * 13.0);
    // A front of light climbs with every beat and all the time a slow one.
    float front = exp(-sq((sap - fract(t * 0.16 + flip * 0.5)) / 0.06));
    float power = 0.42 + 1.25 * sound + 0.55 * front;
    float bare = clamp(1.0 - 0.72 * season.w, 0.0, 1.0);
    vec3 wood = vec3(a.r, m.r, b.r), leaf = vec3(a.g, m.g, b.g) * bare;
    // Hollow, as light is: brightest at its rim, the wood seen through it.
    float thick = textureLod(grown, q, 4.2).g, rim = 1.0 - smoothstep(0.10, 0.55, thick);
    leaf *= leaf * (0.34 + 0.95 * rim);
    vec3 c = mix(low, vec3(1.0, 0.86, 0.76), 0.25) * wood * (0.50 + 0.55 * power) + high * leaf * power * 0.95;
    c += (high * 0.5 + 0.5) * m.g * pow(max(0.0, sin(t * 1.7 + 60.0 * eHash(floor(q * 44.0)))), 24.0) * exp(-14.0 * dot(fract(q * 44.0) - 0.5, fract(q * 44.0) - 0.5)) * 1.8 * (1.0 - day);
    // Lamps in it on the feasts that have them.
    vec2 cell = floor(q * 15.0); float h = eHash(cell + 5.0);
    c += lamps * step(0.72, h) * step(0.05, sap) * exp(-24.0 * dot(fract(q * 15.0) - 0.5, fract(q * 15.0) - 0.5)) * (0.5 + 0.5 * cos(6.2832 * (h * 7.0 + vec3(0.0, 0.33, 0.67)))) * (0.5 + 0.8 * sound);
    return vec4(c, clamp(max(m.r, m.g * bare * (0.45 + 0.55 * rim)), 0.0, 1.0) * (0.55 + 0.45 * min(power, 1.0)));
}

void main() {
    fine = 1.0 / max(fwidth(qt_TexCoord0.y) * size.y, 0.2);
    vec2 p = qt_TexCoord0 * size, mid = size * 0.5;
    float cut = 15.0, d = box(p - mid, mid, cut), fill = cov(d);
    if (fill <= 0.0) {
        fragColor = vec4(0.0);
        return;
    }
    float deep = max(-d, 0.0), H = line_.x, R = 25.0;
    vec4 o = tint;
    o.rgb = clamp(o.rgb + (eHash(floor(p)) - 0.5) * grain * 0.10 * o.a, 0.0, o.a);

    // ── The sea: a line as wide as the place is bright; under the horizon it
    // is water, over it no more than the air.
    vec2 q = vec2(p.x - sun, p.y - H);
    float e = length(q) - R, h = q.y / R, low = smoothstep(-2.0, 10.0, q.y), down = clamp(q.y / (size.y - H), 0.0, 1.0);
    float far = abs(q.x) / 25.0, i = floor(far);
    float loud = mix(band(i), band(i + 1.0), smoothstep(0.0, 1.0, far - i)) * (1.0 - smoothstep(9.0, 17.0, far));
    float swell = 2.2 * sin(p.x * 0.030 - t * 0.40) + 1.3 * sin(p.x * 0.071 + t * 0.55 + p.y * 0.05) + 2.4 * (eNoise(vec2(p.x * 0.034 - t * 0.12, p.y * 0.05)) - 0.5);
    float wave = loud * low * exp(-sq((down - 0.30) / 0.42)) * (5.5 * sin(p.x * 0.155 + t * 1.1) + 4.0 * sin(p.x * 0.083 - t * 0.7));
    float y = p.y + swell * (0.35 + 0.65 * low) + wave;
    float near = lit * exp(-max(e, 0.0) / (R * 0.62));
    float road = lit * low * exp(-sq(q.x / (R * (0.75 + 1.1 * down))));
    float wide = 0.07 + 0.17 * low + 0.17 * eNoise(vec2(p.x * 0.02 + t * 0.05, y * 0.09)) * (0.4 + 0.6 * low) + 0.24 * near + 0.24 * road + 0.30 * loud * low;
    wide *= 1.0 - 0.7 * near * smoothstep(1.0, 5.0, e) * smoothstep(0.55, 1.0, sin(e * 0.72 - t * 1.3));
    // Calm where the buttons lie on it.
    float calm = smoothstep(12.0, 30.0, q.y) * smoothstep(line_.y - 34.0, line_.y + 6.0, p.x) * (1.0 - smoothstep(line_.z - 4.0, line_.z + 30.0, p.x));
    wide *= 1.0 - 0.45 * calm;
    float line = burin(y, 3.0, wide) * smoothstep(1.0, 3.0, deep);
    o.rgb += fire.rgb * lit * (0.24 + 0.20 * beat) * exp(-max(e, 0.0) / (R * (0.55 + 0.35 * beat))) * step(0.0, e) * o.a;
    float red = clamp(near * 0.95 + road * 0.75 + loud * low * 0.55, 0.0, 1.0);
    o = over(o, mix(ink.rgb, fire.rgb, red), line * (0.17 + 0.10 * low + 0.46 * max(near, road * 0.75) + 0.26 * loud * low) * (1.0 - 0.58 * calm));

    // ── The trees and what the water keeps of them
    float flip = step(mid.x, p.x);
    vec2 w = vec2((flip > 0.5 ? size.x - p.x : p.x) - tree.x, p.y - tree.y);
    vec2 g_ = vec2(w.x / tree.z + 0.5, 1.0 + w.y / tree.z);
    vec3 high = season.x * mix(vec3(1.0, 0.52, 0.62), dye.rgb, dye.a * 0.7) + season.y * mix(vec3(1.0, 0.70, 0.34), dye.rgb, dye.a * 0.7) + season.z * mix(vec3(1.0, 0.34, 0.12), dye.rgb, dye.a * 0.6) + season.w * mix(vec3(0.92, 0.95, 1.0), dye.rgb, dye.a * 0.35);
    if (dot(season, vec4(1.0)) < 0.01) high = mix(warm.rgb, dye.rgb, dye.a);
    high *= 1.12 / max(max(high.r, max(high.g, high.b)), 0.3);
    vec3 low_ = mix(fire.rgb, high, 0.30);
    float scan = 0.66 + 0.34 * sin(p.y * 2.0944 - t * 3.0), sweep = exp(-sq((fract(g_.y + t * 0.09) - 0.5) / 0.035));
    if (abs(w.x) < tree.z * 0.62 && f_(p) > 0.0) {
        vec4 v = w.y < 0.0 ? stand(g_, flip, 0.0, low_, high) : vec4(0.0);
        vec4 halo = w.y < 0.0 ? textureLod(grown, clamp(g_, 0.0, 1.0), 4.5) * smoothstep(-0.14, 0.04, g_.y) * (1.0 - smoothstep(0.48, 0.62, abs(g_.x - 0.5))) : vec4(0.0);
        vec3 lit_ = v.rgb * (scan + 0.9 * sweep) * tree.w;
        lit_ += (low_ * halo.r + high * halo.g) * (0.10 + 0.34 * beat) * tree.w * (1.0 - day);
        // The beam it stands in, a ring of light where it touches the water.
        float cone = (1.0 - smoothstep(0.86, 1.0, abs(w.x) / (tree.z * (0.14 + 0.36 * clamp(-w.y / tree.z, 0.0, 1.0)))));
        lit_ += low_ * cone * step(w.y, 0.0) * exp(w.y / (tree.z * 0.30)) * (0.10 + 0.16 * beat) * tree.w * scan;
        float ring = length(vec2(w.x, w.y * 3.4)), wide_ = tree.z * (0.17 + 0.05 * beat);
        lit_ += fire.rgb * clamp(1.5 - abs(ring - wide_) * 0.7, 0.0, 1.0) * 0.8 * tree.w + fire.rgb * clamp(1.3 - abs(ring - wide_ * 1.7 - 3.0 * sin(t)) * 0.6, 0.0, 1.0) * 0.28 * tree.w;
        if (w.y > 0.0) {
            vec2 u = vec2(g_.x + 0.020 * sin(p.y * 0.8 - t * 2.0) * (0.4 + 2.0 * beat), 1.0 - w.y / (tree.z * 0.62));
            vec4 k = stand(u, flip, 1.6, low_, high);
            lit_ += k.rgb * 1.15 * tree.w * (0.35 + 0.65 * burin(y, 3.0, 0.5)) * exp(-w.y / (tree.z * 0.34));
        }
        vec3 night = o.rgb + lit_ * o.a * (1.0 - o.rgb);
        vec3 paper = o.rgb * (1.0 - clamp(1.0 - mix(low_, high, 0.35) * 0.72, 0.0, 1.0) * clamp(max(v.a, dot(lit_, vec3(0.4))), 0.0, 1.0) * (0.75 + 0.25 * scan));
        o.rgb = clamp(mix(night, paper, day), 0.0, o.a);
    }

    // ── The horizon: what has been played is lit. It swings with the sound,
    // still at its ends and under the sun.
    float pin = smoothstep(line_.y, line_.y + 34.0, p.x) * (1.0 - smoothstep(line_.z - 34.0, line_.z, p.x)) * smoothstep(R - 4.0, R + 16.0, abs(q.x));
    float swing = pin * (loud * 9.0 * sin(p.x * 0.21 - sign(q.x) * t * 5.0) + beat * 3.0 * sin(p.x * 0.43 - sign(q.x) * t * 7.0));
    float slope = 1.0 + abs(swing) * 0.05;
    q.y = (q.y - swing) / slope;
    float on = step(line_.y, p.x) * step(p.x, line_.z);
    float hz = clamp(1.0 - abs(q.y), 0.0, 1.0) * on;
    o = over(o, ink.rgb, hz * 0.42);
    o = over(o, fire.rgb, clamp(1.45 - abs(q.y), 0.0, 1.0) * on * step(p.x, sun) * lit * (0.55 + 0.45 * smoothstep(line_.y, sun + 1.0, p.x)));
    o.rgb += fire.rgb * exp(-abs(q.y) * 0.28) * on * step(p.x, sun) * lit * (0.05 + 0.40 * loud) * (1.0 - o.rgb) * o.a;
    q.y = p.y - H;
    for (int k = 0; k < 2; k++) {               // a cut stone at both ends, as on the bar's threads
        vec2 g = abs(p - vec2(k == 0 ? line_.y : line_.z, H));
        o = over(o, k == 0 && lit > 0.5 ? fire.rgb : ink.rgb, cov(g.x + g.y - 3.2) * 0.95);
    }
    // The sun, its bars drifting down it, wider towards the foot.
    float open = 0.06 + 0.36 * clamp(h * 0.5 + 0.5, 0.0, 1.0), n = 3.5, r = R + 1.6 * beat + 1.5 * hot;
    float slat = clamp((abs(fract((h + 1.0) * n - t * 0.12) - 0.5) * 2.0 - open) * R / n * 0.5 + 0.5, 0.0, 1.0);
    o = over(o, tint.rgb, cov(length(q) - r) * lit * 0.80);
    o = over(o, min(fire.rgb * (1.0 + 0.18 * (0.5 - 0.5 * h)), vec3(1.0)), cov(length(q) - r) * slat * lit * 0.97);

    // ── The cover
    vec2 c = p - frame.xy - frame.z * 0.5;
    float f = box(c, vec2(frame.z * 0.5), frame.w);
    o = over(o, tint.rgb * 0.4, 0.55 * exp(-max(f, 0.0) * 0.22) * step(0.0, f));
    vec4 a = texture(pic, clamp((p - frame.xy) / frame.z, 0.0, 1.0));
    vec3 bare = mix(tint.rgb / max(tint.a, 0.01), ink.rgb, burin(p.y + 1.6 * sin(p.x * 0.06 + p.y), 4.0, 0.12 + 0.18 * smoothstep(-20.0, 60.0, c.y)) * 0.45);
    o = over(o, mix(bare, a.rgb + bare * (1.0 - a.a), has), cov(f));
    o = over(o, hair.rgb / max(hair.a, 0.01), clamp(1.4 - abs(f - 4.0), 0.0, 1.0) * max(hair.a, 0.35));
    vec2 k = frame.z * 0.5 - abs(c);
    o = over(o, fire.rgb, clamp(1.9 - abs(f - 4.0), 0.0, 1.0) * step(k.x, frame.w + 7.0) * step(k.y, frame.w + 7.0) * 0.9);

    // The outline, lit where the sun is, two short strokes by every cut.
    float edge = clamp(1.4 - abs(d + 0.9), 0.0, 1.0), gleam = exp(-abs(q.x) / 80.0) * lit;
    o = over(o, hair.rgb / max(hair.a, 0.01), edge * hair.a * 0.8);
    o = over(o, fire.rgb, edge * gleam * (0.55 + 0.45 * beat));
    vec2 z = mid - abs(p - mid);
    o = over(o, fire.rgb, clamp(1.9 - abs(d + 1.1), 0.0, 1.0) * step(z.x, cut + 12.0) * step(z.y, cut + 8.0) * 0.9);
    fragColor = o * fill * qt_Opacity;
}
