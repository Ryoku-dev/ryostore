#version 440
#extension GL_GOOGLE_include_directive : require
// The player in the SparkFrost edition: a record cut from ice, the cover its
// label, lying on a piece of the frozen lake that grows from the screen's
// edge. Its needle goes inward with the song; its grooves carry the sound.
// Output is premultiplied.
#include "player.glsl"

#include "ice.glsl"

const float R = 88.0;
const vec2 HOME = vec2(98.0, 100.0);

float level(float i) {
    int n = int(clamp(i, 0.0, 15.0));
    vec4 v = n < 4 ? l0 : n < 8 ? l1 : n < 12 ? l2 : l3;
    // Old drivers take no number that is not written here.
    int m = n - 4 * (n / 4);
    return m < 1 ? v.x : m < 2 ? v.y : m < 3 ? v.z : v.w;
}
float line(vec2 p, vec2 a, vec2 b) {
    vec2 e = b - a, w = p - a;
    return length(w - e * clamp(dot(w, e) / dot(e, e), 0.0, 1.0));
}

void main() {
    vec2 q = qt_TexCoord0 * size, real = q;
    if (flip > 0.5) q.x = size.x - q.x;
    vec2 k = vec2(1.0), p = q;
    float lamp = mix(0.70, 1.0, day);
    vec3 cold = mix(accent.rgb, vec3(0.55, 0.85, 0.95), 0.5);
    vec4 o = vec4(0.0);

    // It freezes from the edge of the screen inward, in long needles.
    float grown = clamp(come / 0.72, 0.0, 1.0);
    grown = 1.0 - (1.0 - grown) * (1.0 - grown);
    float needle = eNoise(vec2(p.y * 0.16, 3.0)) * 0.55 + eNoise(vec2(p.y * 0.47, 7.0)) * 0.30 + chip(p.y / 5.0, 2.0) * 0.15;
    float front = p.x - (size.x * (1.0 - grown * 1.30) + 0.30 * size.x * (1.0 - needle) * 1.0);
    float froze = clamp(front / 3.0, 0.0, 1.0);

    // The piece itself, rendered (tools/art/player.py); its shadow and its
    // thickness are the same outline, moved.
    vec2 rim = smoothstep(vec2(0.0), vec2(14.0, 12.0), q) * smoothstep(vec2(0.0), vec2(8.0, 9.0), size - q);
    o.a = 0.50 * textureLod(second, (p - vec2(1.0, 7.0)) / size, 3.6).a * froze * rim.x * rim.y;
    float under = 0.0;
    for (float i = 1.0; i < 5.5; i += 1.0) under = max(under, texture(second, (p - vec2(-0.25, 1.1) * i) / size).a);
    float grain = eNoise(vec2(p.x * 0.33, p.y * 0.07));
    lay(o, shifted(mix(vec3(0.03, 0.12, 0.17), vec3(0.30, 0.58, 0.68), grain) * lamp, shift), under * froze);
    vec4 slab = texture(second, p / size);
    if (slab.a > 0.0) {
        vec3 c = slab.rgb / max(slab.a, 0.004);
        float lum = dot(c, vec3(0.30, 0.59, 0.11)), clear = 1.0 - smoothstep(0.10, 0.34, lum);
        // The aurora seen through the ice: curtains that brighten with the
        // sound of their own place, bass to the left.
        float across = clamp((p.x - 190.0) / 300.0, 0.0, 1.0), band = across * 11.0, i = floor(band);
        float loud = mix(level(i), level(i + 1.0), smoothstep(0.0, 1.0, band - i));
        float sway = p.x + 14.0 * sin(p.y * 0.030 + turned) + 6.0 * sin(p.y * 0.071 + 2.0 - turned * 2.0);
        float rays = 0.45 + 0.55 * eNoise(vec2(sway * 0.17, p.y * 0.010)) * eNoise(vec2(sway * 0.045 + 7.0, 1.0)) * 2.2;
        float foot = 146.0 + 13.0 * sin(p.x * 0.021 + turned) + 5.0 * sin(p.x * 0.052 + 1.0 - turned);
        float h = (foot - p.y) / (62.0 + 60.0 * loud);
        float veil = smoothstep(-0.10, 0.06, h) * exp(-max(h, 0.0) * 2.1) * rays * smoothstep(176.0, 236.0, p.x) * (1.0 - smoothstep(440.0, 496.0, p.x));
        vec3 light = mix(mix(vec3(0.10, 0.80, 0.62), accent.rgb, 0.35), vec3(0.46, 0.30, 0.86), clamp(h * 0.9, 0.0, 1.0));
        if (day > 0.5) {
            // By day the same ice, milky and bright.
            c = mix(vec3(0.700, 0.810, 0.862), vec3(0.965, 0.990, 1.0), clamp(lum * 1.6 + 0.35 * eNoise(p * vec2(0.012, 0.030)), 0.0, 1.0));
            c = mix(c, vec3(0.42, 0.60, 0.68), smoothstep(0.42, 0.62, lum) * (1.0 - smoothstep(0.62, 0.8, lum)) * 0.4);
            c = mix(c, light, veil * clear * 0.16);
        } else
            c += light * veil * clear * (0.20 + 0.42 * loud);
        c += (vec3(0.5) + cold * 0.5) * exp(-front / 7.0) * (1.0 - smoothstep(0.85, 1.0, grown)) * 0.9;
        lay(o, shifted(clamp(c, 0.0, 1.0), shift), slab.a * froze);
    }

    // ── The record rolls in from the edge, over the ice, to its place.
    float way = clamp((come - 0.22) / 0.78, 0.0, 1.0);
    way = 1.0 - pow(1.0 - way, 3.0);
    float gone_ = (1.0 - way) * (size.x + R - HOME.x);
    vec2 hub = vec2(HOME.x + gone_, HOME.y), c0 = q - hub;
    float r = length(c0);
    float sh = length(c0 - vec2(-2.0, 9.0)) - R;
    o = o * (1.0 - 0.50 * exp(-max(sh, 0.0) * 0.16) * step(0.0, r - R) * rim.x) + vec4(0.0, 0.0, 0.0, 0.50 * exp(-max(sh, 0.0) * 0.16) * step(0.0, r - R) * rim.x * (1.0 - o.a));
    if (r < R + 1.5) {
        float a = turned + gone_ / R * (flip > 0.5 ? 1.0 : -1.0), cs = cos(a), sn = sin(a);
        vec2 e = real - vec2(flip > 0.5 ? size.x - hub.x : hub.x, hub.y);
        vec2 w = vec2(cs * e.x + sn * e.y, cs * e.y - sn * e.x);
        float ang = r > 0.01 ? atan(e.y, e.x) : 0.0, own = r > 0.01 ? atan(w.y, w.x) : 0.0;
        // Ice with a milky heart; the light lies on its grooves in two fans.
        float fan = pow(abs(cos(ang - 0.95)), 14.0) + 0.55 * pow(abs(cos(ang + 0.55)), 30.0);
        float x = clamp((R - 7.0 - r) / 32.0, 0.0, 1.0), ring = fract((R - r) / 2.4);
        float groove = smoothstep(0.10, 0.45, abs(ring - 0.5));
        vec3 c = mix(vec3(0.040, 0.120, 0.165), vec3(0.150, 0.330, 0.400), 0.5 * eNoise(w * 0.055 + 4.0) + 0.3 * x);
        c += vec3(0.10, 0.17, 0.20) * smoothstep(0.60, 0.95, eNoise(w * 0.11 + 20.0));
        c *= 0.70 + 0.45 * groove;
        c += vec3(0.46, 0.68, 0.76) * fan * (0.18 + 0.34 * groove);
        // Each groove its band of the sound, bass at the rim.
        float loud = level(floor(x * 15.99));
        float arc = 0.55 + 0.45 * sin(own * 3.0 + x * 9.0);
        c += cold * loud * loud * (0.55 + 0.45 * groove) * arc * step(47.5, r) * step(r, R - 6.0) * 0.95;
        // Splinters and one old crack turn with it.
        c += vec3(0.55, 0.75, 0.82) * crack(w, vec2(R - 2.0, 8.0), vec2(-38.0, 20.0), 61.0) * 0.8;
        // The bevelled rim.
        float edge = R - r + 1.1 * (chip(own * 9.0 + 40.0, 5.0) - 0.5);
        vec2 dir = e / max(r, 0.01);
        float face = dot(dir, normalize(vec2(-0.55, -0.83)));
        c = mix(c, mix(vec3(0.08, 0.22, 0.29), vec3(0.88, 0.98, 1.0), 0.5 + 0.5 * face), (1.0 - smoothstep(0.0, 5.5, edge)) * 0.80);
        // The label.
        float L = 46.0;
        if (r < L + 2.0) {
            vec4 pic = texture(first, w / (L * 2.0) + 0.5);
            vec3 bare = mix(vec3(0.06, 0.16, 0.21), vec3(0.16, 0.34, 0.41), eNoise(w * 0.12));
            vec3 lab = mix(bare, pic.rgb + bare * (1.0 - pic.a), has);
            lab = lab * (0.94 + 0.22 * fan);
            c = mix(c, lab, cover(r - L));
            c = mix(c, vec3(0.80, 0.94, 1.0), cover(abs(r - L) - 0.5) * (0.55 + 0.4 * face));
            c = mix(c, vec3(0.03, 0.07, 0.09), cover(r - 5.0));
            c = mix(c, vec3(0.86, 0.96, 1.0), cover(abs(r - 5.0) - 0.4) * 0.8);
            c = mix(c, vec3(0.92, 0.98, 1.0), cover(r - 1.8));
        }
        lay(o, shifted(clamp(c, 0.0, 1.0), shift), clamp(edge + 0.5, 0.0, 1.0));
    }

    // ── The needle: a splinter on a pin, further in as the song goes on
    float set = smoothstep(0.86, 1.0, come);
    if (set > 0.0) {
        vec2 pin = vec2(HOME.x + 88.0, 24.0);
        float to = mix(R - 6.0, 50.0, clamp(part, 0.0, 1.0)) + (1.0 - set) * 34.0;
        vec2 out_ = pin - hub;
        // The tip lies `to` from the record's middle and 92 from the pin.
        float D = length(out_), A = 92.0, u = clamp((D * D + to * to - A * A) / (2.0 * D * to), -1.0, 1.0), b = atan(out_.y, out_.x) + acos(u);
        vec2 tip = hub + to * vec2(cos(b), sin(b)), bend = mix(pin, tip, 0.74) + vec2(5.0, 3.0);
        float s1 = line(q, pin, bend) - 1.9, s2 = line(q, bend, tip) - mix(3.0, 1.0, clamp(dot(q - bend, tip - bend) / dot(tip - bend, tip - bend), 0.0, 1.0));
        vec2 z = vec2(-3.0, 6.0);
        float ds = min(line(q - z, pin, bend) - 1.9, line(q - z, bend, tip) - 1.5);
        o = vec4(o.rgb * (1.0 - 0.45 * exp(-max(ds, 0.0) * 0.6) * set), o.a);
        float arm = min(s1, s2);
        vec3 c = mix(vec3(0.42, 0.68, 0.77), vec3(0.95, 1.0, 1.0), 1.0 - smoothstep(-1.5, 1.0, arm + 0.9 * (q.x - mix(pin.x, tip.x, 0.5)) * 0.02));
        lay(o, shifted(c, shift), cover(arm) * set);
        float cap = length(q - pin) - 8.0;
        lay(o, shifted(mix(vec3(0.10, 0.27, 0.34), vec3(0.62, 0.86, 0.93), clamp(0.5 - (q.x - pin.x + q.y - pin.y) / 16.0, 0.0, 1.0)), shift), cover(cap) * set);
        lay(o, shifted(vec3(0.95, 1.0, 1.0), shift), cover(abs(cap + 1.0) - 0.4) * 0.8 * set);
        vec2 g = abs(q - tip);
        o.rgb += shifted(cold, shift) * (exp(-min(g.x, g.y) * 2.4) * exp(-max(g.x, g.y) * 0.34) + 0.35 * exp(-length(g) * 0.35)) * set * o.a;
    }
    o.rgb += (eHash(q + fract(t) * 61.0) - 0.5) / 255.0 * o.a;
    fragColor = clamp(o, 0.0, 1.0) * qt_Opacity;
}
