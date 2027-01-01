#version 440
#extension GL_GOOGLE_include_directive : require
// Your name in ice, after unlocking: a plate of black ice freezes from the
// middle out, crystals stand up behind it, a compass turns in and its star
// strikes; then the letters freeze on the plate, cut in facets, and a light
// goes over all of it. Under it a line of sound. `words` is the plain text,
// plate and crest are painted by tools/art/logo.py. Everything in px of a 1080 screen, from the middle.
// Output is premultiplied.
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
    vec2 size;
    vec2 word;      // what `words` measures
    float px;       // one screen px
    float at;       // seconds since it came
    float gone;     // 0 .. 1 as it goes
    float gap;      // half the room of the line of text under the name
    vec4 accent;
    vec4 gold;
    vec4 deep;
    vec4 shift;     // shift.glsl
};
#include "shift.glsl"
layout(binding = 1) uniform sampler2D words;
#include "plate.glsl"

const vec2 MID = vec2(0.0, 14.0);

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
float fbm(vec2 p) { return 0.55 * noise(p) + 0.28 * noise(p * 2.1 + 7.0) + 0.17 * noise(p * 4.3 + 3.0); }
float ease(float a, float b, float x) { x = clamp((x - a) / (b - a), 0.0, 1.0); return 1.0 - qu(1.0 - x); }
float cov(float d) { return clamp(0.5 - d / px, 0.0, 1.0); }
float text(vec2 p) {
    vec2 uv = (p - MID) / word + 0.5;
    return uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0 ? 0.0 : texture(words, uv).a;
}
vec2 turn(vec2 p, float a) { float c = cos(a), s = sin(a); return vec2(c * p.x + s * p.y, c * p.y - s * p.x); }

void main() {
    vec2 p = (qt_TexCoord0 - 0.5) * size;
    float half_ = word.x * 0.5;
    vec4 o = vec4(0.0);
    float in_ = ease(0.0, 0.7, at);

    float wide = max(330.0, half_ + 150.0);
    // Light passes over it twice, and once more as a glimmer.
    float run1 = mix(-wide - 260.0, wide + 260.0, (at - 0.75) / 0.85), run2 = mix(wide + 260.0, -wide - 260.0, (at - 1.75) / 1.3);
    vec2 pass = rake(p.x, run1) * 1.15 + rake(p.x, run2) * 0.75 + vec2(0.16 + 0.05 * sin(at * 1.7), 0.10 - 0.04 * sin(at * 1.3));

    // ── Night about it, so it stands off any desktop; aurora in that night
    {
        vec2 b = max(abs(p - vec2(0.0, 2.0)) - vec2(wide - 60.0, 40.0), vec2(0.0));
        float air = exp(-dot(b, b) / 5200.0) * in_ * (1.0 - gone);
        o = vec4(deep.rgb * 0.45, 1.0) * air * 0.46;
        float y0 = p.y + 78.0 - 30.0 * sin(p.x * 0.0052 + at * 0.55) - 14.0 * sin(p.x * 0.013 - at * 0.4);
        float rays = 0.35 + 0.65 * noise(vec2(p.x * 0.055 + p.y * 0.010, at * 0.55)) + 0.25 * noise(vec2(p.x * 0.17, at * 0.8));
        float hang = smoothstep(16.0, -4.0, y0) * exp(min(0.0, y0) * 0.0165) * exp(-sq(p.x / (wide * 0.86))) * smoothstep(-272.0, -190.0, p.y);
        vec3 au = mix(mix(vec3(0.16, 0.95, 0.66), accent.rgb, 0.35), vec3(0.46, 0.30, 0.98), smoothstep(0.0, 110.0, -y0));
        float up_ = ease(0.10, 1.2, at) * (1.0 - gone);
        o += vec4(au, 0.35) * hang * rays * 0.62 * up_;
    }

    // ── Crystals behind, one after the other from the middle
    {
        const vec2 full = vec2(560.0) * 0.84;
        const vec2 at0 = vec2(0.0, -115.5);
        float stand = ease(0.12 + 0.30 * min(1.0, abs(p.x) / 170.0), 0.62 + 0.36 * min(1.0, abs(p.x) / 170.0), at);
        vec2 l = p - at0;
        float foot = 66.0;
        l.y = foot - (foot - l.y) / max(0.02, stand);
        l.x /= 0.75 + 0.25 * stand;
        vec4 c = crestAt(l, vec2(0.5, 0.25), vec2(0.5, 0.249), full, pass);
        // A light climbs in them.
        float climb = exp(-sq((l.y + 150.0 * fract(at * 0.42 + 0.35) - 50.0) / 26.0));
        c.rgb += accent.rgb * c.a * (0.20 * climb + 0.10);
        lay(o, c, step(0.02, stand) * (1.0 - smoothstep(0.0, 0.55, gone)));
        // ── The compass turns in
        vec2 s = p - vec2(0.0, -96.0);
        float come = ease(0.05, 0.90, at);
        float grow = (0.55 + 0.45 * come) * (1.0 + 0.10 * gone);
        vec4 ring = crestAt(turn(s, -1.9 * (1.0 - come) + 0.5 * gone * gone) / grow, vec2(0.25, 0.75), vec2(0.249), full, pass);
        lay(o, ring, smoothstep(0.0, 0.25, at) * (1.0 - smoothstep(0.1, 0.7, gone)));
        float L = length(s);
        // Two arcs of light run round it.
        for (int n = 0; n < 2; n++) {
            float f = float(n), R = (88.5 + 6.5 * f) * grow, way = n == 1 ? -1.0 : 1.0;
            float u = fract((atan(s.x, -s.y) * way + at * (1.7 - 0.5 * f) + f * 2.3) / 6.28318);
            float tail = pow(1.0 - u, 3.5) * step(u, 0.7);
            o += vec4(mix(accent.rgb, vec3(1.0), tail * 0.75), 0.5) * (cov(abs(L - R) - 0.55) + 0.20 * exp(-abs(L - R) * 0.35)) * tail * come * (1.0 - gone);
        }
        // ── and its star strikes.
        float hit = ease(0.22, 0.70, at), big = mix(2.1, 1.0, hit) * (1.0 + 0.012 * sin(at * 2.6));
        vec4 st = crestAt(turn(s, 1.57 * (1.0 - hit)) / big, vec2(0.75), vec2(0.249), full, pass + 0.10);
        lay(o, st, smoothstep(0.20, 0.38, at) * (1.0 - smoothstep(0.2, 0.8, gone)));
        float beat = (0.55 + 0.12 * sin(at * 3.0) + 2.8 * exp(-sq((at - 0.66) * 6.0))) * smoothstep(0.2, 0.6, at) * (1.0 - gone);
        vec2 g = abs(s);
        o += vec4(mix(accent.rgb, vec3(1.0), 0.6), 0.35) * (exp(-L * 0.075) * 0.40 + exp(-g.y * 0.55) * exp(-g.x * 0.017) * 0.26 + exp(-g.x * 0.55) * exp(-g.y * 0.022) * 0.22) * beat;
        // The blow goes out as a ring.
        float wave = at - 0.62;
        if (wave > 0.0 && wave < 0.7)
            o += vec4(accent.rgb, 0.2) * exp(-abs(L - 60.0 - wave * 420.0) * 0.09) * (1.0 - wave / 0.7) * 0.42;
    }

    // ── The plate freezes from the middle out, and goes to frost again
    {
        float n = fbm(p * vec2(0.020, 0.028)), born = 0.22 + 0.62 * abs(p.x) / (wide + 90.0) + 0.26 * (n - 0.5) + 0.0011 * abs(p.y - MID.y);
        float here = smoothstep(born, born + 0.09, at), edge = here * exp(-max(0.0, at - born - 0.05) * 7.0);
        float off = smoothstep(0.0, 0.16, gone * 1.25 - 0.10 - n * 0.85 - 0.12 * abs(p.x) / wide);
        vec4 c = plateAt(p - MID, wide, vec2(1760.0, 360.0), pass);
        // The breaks in the ice carry a slow light.
        float vein = smoothstep(0.10, 0.45, c.b) * smoothstep(1.0, 0.45, c.b);
        c.rgb += accent.rgb * vein * c.a * 0.20 * (0.5 + 0.5 * sin(p.x * 0.021 - at * 2.4)) ;
        c.rgb = mix(c.rgb, vec3(0.90, 0.98, 1.0) * c.a, clamp(edge * 0.95, 0.0, 1.0));
        lay(o, c, here * (1.0 - off));
        float burn = off * (1.0 - off) * 4.0;
        o += vec4(mix(accent.rgb, vec3(1.0), 0.5), 0.4) * burn * c.a * 0.7;
    }

    // ── The line of sound under the name, parted for the words on it
    {
        float y = p.y - 122.0, ax = abs(p.x) - gap;
        float run = ease(0.30, 1.35, at) * (half_ + 210.0 - gap);
        if (run > 0.0 && ax > 0.0 && ax < run + 20.0) {
            float fade = smoothstep(run, run * 0.35, ax) * smoothstep(0.0, 26.0, ax);
            float line = exp(-sq(y / (0.65 * px + 0.25)));
            float id = floor(ax / 9.0), fx = (fract(ax / 9.0) - 0.5) * 9.0;
            float way = p.x < 0.0 ? 3.0 : 11.0;
            float amp = (3.0 + 19.0 * sq(noise(vec2(id * 0.45 + way, at * 2.6)))) * exp(-sq((ax - 95.0) / 85.0)) * ease(0.5, 1.2, at);
            float needle = smoothstep(1.0, 0.0, abs(y) / max(amp, 0.5)) * exp(-sq(fx / (0.55 + 0.8 * (1.0 - min(1.0, abs(y) / max(amp, 0.5))))));
            float w = 7.0 * sin(ax * 0.045 - at * 3.0) * exp(-sq((ax - 95.0) / 70.0));
            float thread = exp(-sq((y - w) / 0.9)) * 0.40 + exp(-sq((y + w * 0.7) / 0.9)) * 0.28;
            vec3 c = mix(accent.rgb, vec3(1.0), 0.35);
            float g = (line * 0.75 + needle + thread) * fade * (1.0 - gone);
            o = vec4(c, 0.8) * g + o * (1.0 - 0.8 * min(1.0, g));
        }
    }

    // ── The letters
    if (abs(p.x) < half_ + 30.0 && abs(p.y - MID.y) < word.y * 0.5 + 30.0) {
        // Facets: cells drawn long aslant, like broken ice.
        vec2 g = turn(p, 0.42) / vec2(17.0, 27.0), gi = floor(g), id = gi;
        float d1 = 9.0, d2 = 9.0;
        vec2 to = vec2(0.0);
        for (int y = -1; y <= 1; y++)
            for (int x = -1; x <= 1; x++) {
                vec2 n = gi + vec2(float(x), float(y));
                vec2 v = n + 0.15 + 0.7 * vec2(hash21(n), hash21(n + 19.0)) - g;
                float d = dot(v, v);
                if (d < d1) { d2 = d1; d1 = d; id = n; to = v; } else d2 = min(d2, d);
            }
        float seam = sqrt(d2) - sqrt(d1);
        float h = hash21(id + 3.0), h2 = hash21(id + 8.0);
        float born = 0.55 + 0.50 * abs(p.x) / max(260.0, half_) + 0.22 * h;
        float here = smoothstep(born, born + 0.22, at), flash = here * exp(-max(0.0, at - born - 0.10) * 5.5);
        here *= 1.0 - smoothstep(h * 0.62, h * 0.62 + 0.30, gone);
        vec2 slip = vec2(h - 0.5, -0.9 * h2) * 16.0 * (gone * gone + (1.0 - smoothstep(born, born + 0.42, at)) * 0.7);
        vec2 q = p - slip;

        vec2 slope = vec2(0.0);
        float deepIn = 0.0, halo = 0.0;
        for (int n = 0; n < 12; n++) {
            float a = float(n) * 0.5236;
            vec2 v = vec2(cos(a), sin(a));
            float near_ = text(q + v * 2.2), far_ = text(q + v * 5.0);
            slope += v * (near_ + far_);
            deepIn += near_ * 0.5 + far_ * 0.5;
            halo += text(q + v * 11.0) + text(q + v * 19.0) * 0.7;
        }
        slope /= 8.0; deepIn /= 12.0; halo /= 20.4;
        float body = text(q);
        // The cold light about them, and their own shadow.
        o = mix(o, vec4(deep.rgb * 0.25, 1.0), smoothstep(0.0, 0.5, halo) * 0.45 * here);
        o += vec4(accent.rgb, 0.25) * halo * (0.42 + 0.9 * flash) * here;

        // Which way the surface leans: the bevel, and the facet's own tilt.
        vec3 nrm = normalize(vec3(-slope * 1.7 + (vec2(h, h2) - 0.5) * 0.85 + to * 0.22, 0.75));
        vec3 sun_ = normalize(vec3(-0.45, -0.75, 0.55));
        float dif = max(0.0, dot(nrm, sun_));
        float up = clamp((q.y - MID.y) / (word.y * 0.36) * 0.5 + 0.5, 0.0, 1.0);
        vec3 ice = mix(vec3(0.90, 0.97, 1.0), mix(accent.rgb, vec3(0.30, 0.62, 0.92), 0.45), smoothstep(0.05, 0.62, up));
        ice = mix(ice, vec3(0.80, 0.94, 1.0), smoothstep(0.66, 1.0, up) * 0.75);
        vec3 c = ice * (0.42 + 0.78 * dif) * (0.88 + 0.24 * h2);
        // What it bends into itself from the sky behind.
        c += mix(accent.rgb, vec3(0.55, 0.45, 1.0), h) * 0.22 * noise(q * 0.03 + nrm.xy * 3.0 + at * 0.25);
        // Flaws and tiny bubbles inside, hoarfrost at the foot.
        c += vec3(0.85, 0.96, 1.0) * smoothstep(0.10, 0.0, seam) * 0.38;
        c += 0.35 * smoothstep(0.80, 0.95, noise(q * 0.62)) * step(0.55, noise(q * 0.09 + 5.0));
        float rime = smoothstep(0.52, 1.0, up + 0.42 * (fbm(q * 0.13) - 0.5));
        c = mix(c, vec3(0.93, 0.98, 1.0) * (0.80 + 0.35 * noise(q * 1.3)), rime * 0.55);
        // Its edge catches the light, above more than below.
        float edge = smoothstep(0.92, 0.52, deepIn);
        c += vec3(1.0) * edge * (0.20 + 0.75 * max(0.0, dot(normalize(slope + 1e-4), vec2(0.45, 0.80))));
        float spec = pow(max(0.0, dot(reflect(-sun_, nrm), vec3(0.0, 0.0, 1.0))), 14.0);
        c += vec3(1.0) * spec * 0.65;
        // A gleam that goes over them, twice.
        float s = q.x + (q.y - MID.y) * 0.55;
        for (int n = 0; n < 2; n++) {
            float w = mix(-half_ - 90.0, half_ + 90.0, (at - (n == 0 ? 0.80 : 1.95)) / 0.80);
            if (n == 1) w = -w;
            c += vec3(1.0) * (exp(-sq((s - w) / 13.0)) * 0.75 + exp(-sq((s - w + 30.0) / 4.0)) * 0.45);
        }
        c = mix(c, vec3(1.0), clamp(flash * 0.9, 0.0, 1.0));
        float k = body * here;
        o = vec4(min(c, vec3(1.0)), 1.0) * k + o * (1.0 - k);

        // Points of light on the corners.
        for (int n = 0; n < 9; n++) {
            float f = float(n), tw = at * 0.75 + hash21(vec2(f, 2.0)) * 3.0, e = floor(tw), u = fract(tw);
            vec2 w = MID + (vec2(hash21(vec2(f, e + 5.0)), hash21(vec2(f, e + 17.0))) - 0.5) * word * vec2(0.94, 0.46);
            float on = text(w) * sin(u * 3.14159);
            vec2 l = abs(p - w);
            float R = 5.0 + 12.0 * hash21(vec2(f, e));
            o += vec4(1.0, 1.0, 1.0, 0.8) * on * on * (exp(-l.y * 1.5) * exp(-l.x / R * 2.4) + exp(-l.x * 1.5) * exp(-l.y / R * 2.4)) * smoothstep(0.7, 1.2, at) * (1.0 - gone);
        }
    }

    // ── Star dust, drifting up; more of it as the letters go
    for (int n = 0; n < 2; n++) {
        float f = float(n), z = 21.0 + 13.0 * f;
        vec2 g = (p + vec2(8.0 * sin(at * 0.8 + p.y * 0.02), at * (15.0 + 10.0 * f) + 90.0 * gone * gone)) / z + f * 31.0;
        vec2 id = floor(g);
        float h = hash21(id), h2 = hash21(id + 5.0);
        vec2 l = (fract(g) - 0.25 - 0.5 * vec2(h2, hash21(id + 9.0))) * z;
        float r = 0.55 + 1.15 * h2;
        float m = exp(-dot(l, l) / (r * r)) + 0.18 * exp(-length(l) * 0.55);
        float where_ = exp(-qu(p.x / (half_ + 170.0))) * exp(-sq((p.y - MID.y) / 88.0));
        o += vec4(mix(accent.rgb, h2 > 0.72 ? gold.rgb : vec3(1.0), 0.6), 0.5) * m * step(0.70 - 0.45 * gone, h) * (0.5 + 0.5 * sin(at * (2.0 + 4.0 * h2) + h * 40.0)) * where_ * in_ * (0.75 + gone);
    }
    fragColor = clamp(o, 0.0, 1.0) * (1.0 - smoothstep(0.45, 1.0, gone)) * qt_Opacity;
    fragColor.rgb = shifted(fragColor.rgb, shift);
}
