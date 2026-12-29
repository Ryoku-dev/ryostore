#version 440
#extension GL_GOOGLE_include_directive : require
// Your name in the Ryoku edition, after the lock screen has fallen: the sun
// rises, the sword and its sheath cross before it, and a board of black
// lacquer comes in two halves, the name cut with it; they slide home and are
// joined with gold, then the seal comes down. Sun, sword and board are painted
// by tools/art/logo.py. In `words`
// red is the name, green the seal's sign. Everything in px of a 1080 screen,
// from the middle. Output is premultiplied.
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
    vec2 word;      // what `words` measures: the name, then a square for the seal
    float px;       // one screen px
    float at;       // seconds since it came
    float gone;     // 0 .. 1 as it goes
    float fit;      // how much the words were made smaller
    vec4 accent;
    vec4 gold;
    vec4 shift;     // shift.glsl
};
#include "shift.glsl"
layout(binding = 1) uniform sampler2D words;

#include "engrave.glsl"
#include "flora.glsl"
#include "plate.glsl"

const float SEAL = 96.0;    // side of the seal's square in the words
const float CUT = -0.115;   // how the cut lies

float fbm(vec2 p) { return 0.55 * eNoise(p) + 0.28 * eNoise(p * 2.1 + 7.0) + 0.17 * eNoise(p * 4.3 + 3.0); }
float ease(float a, float b, float x) { x = clamp((x - a) / (b - a), 0.0, 1.0); return 1.0 - qu(1.0 - x); }
float cov(float d) { return clamp(0.5 - d / px, 0.0, 1.0); }
vec4 raw(vec2 p) {
    vec2 uv = p / word + 0.5;
    return uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0 ? vec4(0.0) : texture(words, uv);
}
// The words lie so that the name alone is in the middle.
float text(vec2 p) { return raw(p - vec2(SEAL * 0.5 * fit, -4.0)).r; }
vec3 leafGold(vec2 p, float l) {
    float f = fbm(p * 0.11), g = eNoise(p * 0.9);
    vec3 c = mix(vec3(0.50, 0.30, 0.09), vec3(1.0, 0.83, 0.47), clamp(0.25 + 0.85 * l + 0.55 * (f - 0.5), 0.0, 1.0));
    return c + vec3(1.0, 0.92, 0.70) * smoothstep(0.80, 0.98, g) * 0.35;
}

void main() {
    vec2 p = (qt_TexCoord0 - 0.5) * size;
    float half_ = (word.x - SEAL * fit) * 0.5;
    vec4 o = vec4(0.0);
    vec2 dir = vec2(cos(CUT), sin(CUT)), nn = vec2(-dir.y, dir.x);
    float side = dot(p, nn), along = dot(p, dir), way = side < 0.0 ? -1.0 : 1.0;
    float home = ease(0.12, 1.00, at), part = gone * gone;

    float wide = max(330.0, half_ + 165.0);
    float run1 = mix(-wide - 260.0, wide + 260.0, (at - 1.05) / 0.85), run2 = mix(wide + 260.0, -wide - 260.0, (at - 2.0) / 0.95);
    vec2 pass = rake(p.x, run1) * 1.05 + rake(p.x, run2) * 0.70 + vec2(0.15 + 0.05 * sin(at * 1.7), 0.10 - 0.04 * sin(at * 1.3));
    const vec2 full = vec2(680.0, 540.0) * 1.06;

    // Past the board there is nothing, save when the sword flies in or out.
    if (abs(p.x) > max(wide + 170.0, 560.0) && at > 0.80 && gone < 0.001) {
        fragColor = vec4(0.0);
        return;
    }

    // ── Dusk about it, so it stands off any desktop
    {
        vec2 b = max(abs(p) - vec2(wide - 60.0, 40.0), vec2(0.0));
        o = vec4(0.012, 0.004, 0.004, 1.0) * exp(-dot(b, b) / 5200.0) * ease(0.1, 0.7, at) * (1.0 - gone) * 0.46;
    }

    // ── The sun rises, its rays breathe
    {
        float up_ = ease(0.0, 0.80, at);
        vec2 q = p - vec2(0.0, -24.0 + 150.0 * (1.0 - up_) + 60.0 * part);
        float L = length(q), R = 145.0, show = smoothstep(0.0, 0.35, at) * (1.0 - smoothstep(0.2, 0.9, gone));
        o += vec4(accent.rgb, 0.25) * exp(-max(0.0, L - R) * 0.030) * (1.0 - cov(L - R)) * 0.42 * show;
        float a = atan(q.y, q.x) / 6.28318, sh = eNoise(vec2(a * 40.0 + 40.0, at * 0.5)) * eNoise(vec2(a * 95.0 + 95.0, -at * 0.7));
        o += vec4(accent.rgb, 0.15) * smoothstep(0.16, 0.7, sh) * exp(-max(0.0, L - R) * 0.018) * step(R, L) * 0.55 * show * smoothstep(size.y * 0.5, size.y * 0.5 - 110.0, abs(p.y));
        vec4 c = crestAt(q, vec2(0.25, 0.31481), vec2(0.2495, 0.3140), full, pass);
        // Heat runs through its lines.
        c.rgb *= 1.0 + 0.28 * sin(q.y * 0.045 + at * 1.8 + 2.0 * fbm(q * 0.012));
        c.rgb += accent.rgb * c.a * 0.10;
        lay(o, c, show);
    }

    // ── The sheath from the left, the sword from the right; they cross
    for (int n = 0; n < 2; n++) {
        float sgn = n == 0 ? 1.0 : -1.0, t0 = n == 0 ? 0.16 : 0.30;
        float in2 = ease(t0, t0 + 0.42, at), shake = exp(-max(0.0, at - t0 - 0.30) * 9.0) * step(t0 + 0.30, at) * sin(at * 70.0) * 0.012;
        const float A = 0.47;
        vec2 ax = vec2(cos(A), -sin(A));                    // up to the right
        vec2 q = p - vec2(0.0, -8.0);
        q.x *= -sgn;                                        // the sheath is the sword's mirror
        q += ax * (520.0 * (1.0 - in2) + 300.0 * part);
        q = turn(q, shake);
        vec2 l = vec2(dot(q, ax), dot(q, vec2(-ax.y, ax.x)));
        l.x -= n == 0 ? 0.0 : 62.0;
        vec4 c = crestAt(l, n == 0 ? vec2(0.5, 0.8926) : vec2(0.5, 0.7259), vec2(0.4999, 0.0800), full, pass);
        if (n == 1) {
            // A glint runs up the steel.
            float glint = exp(-sq((l.x - mix(-120.0, 420.0, (at - 0.75) / 0.45)) / 16.0)) + exp(-sq((l.x - mix(-120.0, 420.0, (at - 2.1) / 0.6)) / 22.0)) * 0.7;
            c.rgb += vec3(1.0, 0.95, 0.88) * glint * c.a * step(-125.0, l.x);
        }
        // The one above throws its shadow on the other.
        lay(o, vec4(0.0, 0.0, 0.0, 1.0), crestAt(l - vec2(-3.0, 9.0), n == 0 ? vec2(0.5, 0.8926) : vec2(0.5, 0.7259), vec2(0.4999, 0.0800), full, vec2(0.0)).a * 0.38 * in2 * (1.0 - gone));
        lay(o, c, smoothstep(0.0, 0.25, in2) * (1.0 - smoothstep(0.15, 0.75, gone)));
    }
    // Sparks where they strike.
    {
        float t = at - 0.62;
        if (t > 0.0 && t < 0.55)
            for (int n = 0; n < 16; n++) {
                float f = float(n), h = eHash(vec2(f, 41.0)), a = f * 0.3927 + h;
                vec2 v = vec2(cos(a), sin(a) - 0.4) * (120.0 + 260.0 * h), c = vec2(0.0, -8.0) + v * t + vec2(0.0, 420.0) * t * t;
                vec2 w = normalize(v + vec2(0.0, 840.0) * t), l = p - c;
                o += vec4(1.0, 0.78, 0.42, 0.6) * exp(-abs(dot(l, vec2(-w.y, w.x))) * 0.9) * exp(-abs(dot(l, w)) * 0.12) * (1.0 - t / 0.55);
            }
    }

    // ── The board, its halves on either side of the cut
    {
        float in_ = smoothstep(0.10, 0.36, at) * (1.0 - smoothstep(0.30, 0.90, gone));
        vec2 q = p - way * dir * (150.0 * (1.0 - home) + 130.0 * part) - way * nn * (9.0 * (1.0 - home) + 7.0 * part);
        // Its tassels swing after it.
        vec2 b = q - vec2(0.0, 2.0);
        float low = max(0.0, b.y - 80.0);
        b.x += low * (0.050 * sin(at * 2.3 + sign(b.x)) + 0.42 * exp(-max(0.0, at - 0.55) * 2.6) * sin((at - 0.55) * 9.0) * step(0.55, at)) * way;
        // And the twigs above stir.
        float high = max(0.0, -b.y - 70.0);
        b.y += high * 0.045 * sin(at * 2.0 + b.x * 0.012);
        float mine = clamp(side * way / px + 0.5, 0.0, 1.0);
        vec4 c = plateAt(b, wide, vec2(1760.0, 440.0), pass);
        // Gold dust in the lacquer, a grain at a time.
        vec2 g = (b + vec2(3.0, 0.0)) / 13.0, gi = floor(g);
        float h = eHash(gi + 2.0), h2 = eHash(gi + 11.0);
        vec2 l = (fract(g) - 0.3 - 0.4 * vec2(h2, eHash(gi + 5.0))) * 13.0;
        float drift = smoothstep(0.42, 0.72, fbm(vec2(b.x * 0.0060 + 3.0, b.y * 0.020 - b.x * 0.004)));
        float in3 = step(abs(b.y), 48.0) * step(abs(b.x), wide - 20.0);
        c.rgb += leafGold(b, 0.8) * cov(length(l) - 0.55 - 0.9 * h2 * h2) * step(0.62, h) * drift * in3 * (0.35 + 0.65 * sq(0.5 + 0.5 * sin(at * (1.4 + 3.0 * h2) + h * 50.0)));
        lay(o, c, mine * in_);
    }

    // ── The name
    if (abs(p.x) < wide + 40.0 && abs(p.y) < word.y * 0.5 + 40.0) {
        vec2 q = p - way * dir * (120.0 * (1.0 - home) + 120.0 * part) - way * nn * (7.0 * (1.0 - home) + 5.0 * part);
        // Each half stays its own side of the cut.
        float mine = clamp(side * way / px + 0.5, 0.0, 1.0);
        float body = text(q);
        vec2 slope = vec2(0.0);
        float deepIn = 0.0, shadow = 0.0;
        if (abs(q.x) < half_ + 16.0)
        for (int n = 0; n < 10; n++) {
            float a = float(n) * 0.62832;
            vec2 v = vec2(cos(a), sin(a));
            float s = text(q + v * 2.0), f = text(q + v * 4.6);
            slope += v * (s + f);
            deepIn += (s + f) * 0.05;
            shadow += text(q + v * 7.0 - vec2(3.0, 6.0)) * 0.1;
        }
        slope /= 7.0;
        float in_ = smoothstep(0.08, 0.40, at) * (1.0 - smoothstep(0.35, 0.95, gone));
        o = mix(o, vec4(0.0, 0.0, 0.0, 1.0), shadow * 0.70 * in_);
        // Paper-white from a full brush: hairs in it, thicker ink at the rim.
        float hair = 0.6 * eNoise(vec2(q.x * 0.045 + q.y * 0.012, q.y * 0.75 - q.x * 0.10)) + 0.4 * eNoise(vec2(q.x * 0.11, q.y * 1.7 - q.x * 0.22));
        vec3 c = mix(vec3(0.99, 0.955, 0.885), vec3(0.80, 0.735, 0.635), smoothstep(0.45, 0.80, hair) * 0.75);
        c *= 0.93 + 0.14 * fbm(q * 0.07);
        float l = dot(normalize(vec3(-slope * 1.4, 0.8)), normalize(vec3(-0.4, -0.75, 0.6)));
        c *= 0.70 + 0.42 * l;
        // Dipped in gold at the foot.
        float foot = smoothstep(word.y * 0.045, word.y * 0.27, q.y + 13.0 * (fbm(q * vec2(0.05, 0.02)) - 0.5) * 2.0);
        c = mix(c, leafGold(q, l * 0.95 - 0.15), foot * 0.92);
        c = mix(c, leafGold(q, 0.95 * l), smoothstep(0.80, 0.55, deepIn) * 0.75);
        // A gleam over it.
        float w = mix(-half_ - 80.0, half_ + 80.0, (at - 1.20) / 0.55);
        c += vec3(1.0, 0.93, 0.80) * exp(-sq((q.x + q.y * 0.5 - w) / 15.0)) * 0.55;
        // Worn through where the brush ran dry.
        float worn = smoothstep(0.865, 0.90, hair + 0.05 * (1.0 - foot));
        o = over(o, min(c, vec3(1.0)), body * mine * in_ * (1.0 - 0.75 * worn));

        // Where it was cut: white heat as the halves meet, then gold in it.
        float meet = at - 0.62, wob = side + 1.1 * (eNoise(vec2(along * 0.09, 1.0)) - 0.5);
        float run = mix(-wide, wide, clamp(meet / 0.42, 0.0, 1.0));
        float drawn = smoothstep(run + 1.0, run - 30.0, along) * step(0.0, meet) * (1.0 - smoothstep(0.0, 0.25, gone));
        float join = max(max(text(p + nn * 2.0), text(p - nn * 2.0)), 0.80 * step(abs(p.y - 2.0), 60.0) * smoothstep(wide - 52.0, wide - 62.0, abs(p.x)));
        o = over(o, leafGold(p, 0.75 + 0.35 * sin(along * 0.05 - at * 2.5)) * 1.08, cov(abs(wob) - 1.55) * drawn * join);
        float hot = exp(-max(0.0, meet - 0.10) * 3.6) * drawn * exp(-qu(along / (half_ + 90.0)));
        o += vec4(1.0, 0.90, 0.72, 0.8) * exp(-abs(side) * 1.3) * hot + vec4(accent.rgb, 0.3) * exp(-abs(side) * 0.16) * hot * 0.8;
        o += vec4(1.0, 0.93, 0.80, 0.9) * exp(-length((p - dir * run) * vec2(0.35, 1.0)) * 0.22) * step(0.0, meet) * (1.0 - smoothstep(0.38, 0.52, meet));
    }

    // ── The seal, brought down on the paper
    {
        float t = at - 1.12, down = clamp(t / 0.16, 0.0, 1.0);
        float big = 1.0 + 0.9 * sq(1.0 - down) + 0.05 * exp(-max(0.0, t - 0.16) * 14.0) * sin(max(0.0, t - 0.16) * 40.0);
        vec2 c = vec2(half_ + 44.0 * fit + 6.0, 14.0);
        vec2 q = turn((p - c) / big, 0.055);
        float R = 27.0 * max(0.75, fit);
        vec2 b = abs(q) - R + 4.0;
        float d = length(max(b, vec2(0.0))) + min(max(b.x, b.y), 0.0) - 4.0 + 2.2 * (fbm(q * 0.19) - 0.5) + 0.9 * (eNoise(q * 0.8) - 0.5);
        float sign_ = raw(vec2(word.x * 0.5 - SEAL * 0.5 * fit, 0.0) + q * (SEAL * fit / (2.0 * R)) * 0.86).g;
        float rim = cov(abs(d + 4.2) - 0.75);
        float blot = 0.80 + 0.26 * fbm(q * 0.12);
        float bare = smoothstep(0.76, 0.84, eNoise(q * 0.62) * 0.6 + eNoise(q * 0.21) * 0.4);
        vec3 red = mix(accent.rgb, vec3(0.80, 0.10, 0.07), 0.35) * blot;
        red = mix(red, vec3(0.98, 0.93, 0.85), max(sign_, rim * 0.85));
        float k = cov(d) * smoothstep(0.0, 0.10, t) * (1.0 - bare * 0.8) * (1.0 - smoothstep(0.1, 0.6, gone));
        o = over(o, red, k);
        float ring = t > 0.16 ? exp(-(t - 0.16) * 6.0) : 0.0;
        o += vec4(accent.rgb, 0.3) * exp(-abs(max(b.x, b.y) - (t - 0.16) * 130.0) * 0.30) * ring * 0.55;
    }

    // ── Leaves that came down with the pieces
    for (int n = 0; n < 9; n++) {
        float f = float(n), h = eHash(vec2(f, 21.0)), h2 = eHash(vec2(f, 25.0)), h3 = eHash(vec2(f, 29.0));
        float a = at * (0.8 + 0.4 * h) + gone * 0.8;
        vec2 c = vec2((h * 2.0 - 1.0) * (half_ + 230.0) + 34.0 * sin(a * (1.6 + h2) + f), mix(-230.0, 40.0, h3) + a * (46.0 + 26.0 * h2));
        float R = 6.0 + 9.0 * h2;
        vec2 l = p - c;
        if (dot(l, l) > R * R * 2.2)
            continue;
        l = turn(l, a * (1.4 + 2.0 * h) * (h2 > 0.5 ? 1.0 : -1.0) + f);
        l.x /= 0.32 + 0.68 * abs(cos(a * (1.8 + h3) + f));
        vec3 k = mix(mix(accent.rgb, vec3(0.95, 0.36, 0.12), h), vec3(0.98, 0.72, 0.30), step(0.7, h3)) * (1.0 - 0.40 * veins(l)) * (0.82 + 0.3 * eNoise(l * 0.5));
        o = over(o, k, cov(acer(l, R)) * smoothstep(0.0, 0.4, at) * smoothstep(size.y * 0.5, size.y * 0.5 - 50.0, abs(p.y)));
    }
    fragColor = clamp(o, 0.0, 1.0) * (1.0 - smoothstep(0.55, 1.0, gone)) * qt_Opacity;
    fragColor.rgb = shifted(fragColor.rgb, shift);
}
