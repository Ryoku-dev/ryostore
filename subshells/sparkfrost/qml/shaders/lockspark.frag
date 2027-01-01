#version 440
#extension GL_GOOGLE_include_directive : require
// The lock screen's night in the SparkFrost edition: stars and the milky way,
// the aurora (lockaurora.frag) over a frozen lake (assets/lock, painted by
// tools/art/frost.py) which it lights as it moves, a dial of
// light round the clock whose foot is the portrait's place, sound running in
// from both edges to it, mist and snow. A key typed sends a ring out. Output
// is opaque.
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
    vec2 centre;    // the clock's middle, px
    float unit;     // px of one unit (about the height)
    vec2 look;      // the pointer, -1..1
    float t;
    float grown;    // 0..1, how much has been drawn
    float key;      // seconds since the last key
    float bad;      // 0..1, a wrong password
    float busy;     // 0..1
    float minute;   // 0..60
    vec4 accent;
    vec4 gold;
    vec4 deep;
    float line;     // the horizon, 0..1 from the top
    vec4 shift;     // shift.glsl
    vec4 art;       // where the painting lies: its place at 0,0 and its share
    float shown;    // 0..1, the painting has come
};
#include "shift.glsl"
layout(binding = 1) uniform sampler2D land;
layout(binding = 2) uniform sampler2D veil;
layout(binding = 3) uniform sampler2D mask;     // land, mirror of the lake, light in the crystals
layout(binding = 4) uniform sampler2D light;    // aurora from the left, from the right, the lamp

vec3 lin(vec3 c) { return c * c * (0.75 * c + 0.25 * sqrt(c)); }
vec3 hazeOf(float x) { return texture(veil, vec2(x, 0.35)).rgb + texture(veil, vec2(x + 0.05, 0.60)).rgb + texture(veil, vec2(x - 0.06, 0.80)).rgb; }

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
// For what is wide and soft.
float fbm3(vec2 p) { return 0.53 * noise(p) + 0.27 * noise(p * 2.03 + vec2(17.1, 9.2)) + 0.14 * noise(p * 4.12 + vec2(43.9, 27.9)); }
const float TAU = 6.2831853;
// Where the camp fire burns in the painting, and the hut's chimney.
const vec2 CAMP = vec2(0.2600, 0.7180), CHIMNEY = vec2(0.8190, 0.5460);

// Smoke going straight up in the still cold, then aside: x how thick, y how
// much of the fire is still in it. `p` from its foot, y down.
vec2 smoke(vec2 p, float wide, float seed) {
    float s_ = -p.y;
    if (s_ <= 0.0 || s_ >= 0.24 || abs(p.x) >= 0.12)
        return vec2(0.0);
    float off = 0.80 * s_ * s_ + 0.08 * sin(s_ * 40.0 - t * 0.7 + seed) * s_ + (noise(vec2(s_ * 24.0 - t * 0.35, 2.0 + seed)) - 0.5) * 0.30 * s_;
    float puff = exp(-sq((p.x - off) / (0.0022 * wide + 0.075 * s_))) * smoothstep(0.24, 0.02, s_) * smoothstep(0.0, 0.006, s_);
    puff *= 0.35 + 0.85 * fbm(vec2(p.x * 38.0 + seed, s_ * 26.0 - t * 0.45));
    return vec2(puff, exp(-s_ * 40.0));
}

void main() {
    vec2 px = qt_TexCoord0 * size;
    vec2 q = (px - centre) / unit;          // from the clock's middle, y down
    vec2 s = vec2(abs(q.x), q.y);           // one side stands for both
    float e = 1.0 / unit;                   // a pixel
    float foot = (size.y - centre.y) / unit, head = -centre.y / unit;
    float side = 0.5 * size.x / unit;
    float v = qt_TexCoord0.y;
    vec3 ice = mix(accent.rgb, vec3(0.80, 0.93, 1.0), 0.35);
    // Ice stays ice under a warm accent.
    ice = mix(ice, vec3(0.72, 0.91, 1.0), 0.85 * step(accent.b, accent.r));
    vec3 warm = gold.rgb;
    vec3 ac = mix(accent.rgb, vec3(0.93, 0.25, 0.30), bad);

    float up = line - v;                    // from the horizon
    float rise = (1.0 - grown) * 0.035, here = shown * smoothstep(0.0, 0.5, grown);
    vec2 uv = clamp(art.xy + (qt_TexCoord0 + look * vec2(0.0024, 0.0) + vec2(0.0, rise)) * art.zw, 0.0, 1.0);
    vec3 m = texture(mask, uv).rgb;
    vec4 ve = vec4(0.0);
    if (up > 0.0) {
        // Four places one texel apart: the mean of what they saw.
        vec2 at_ = vec2(qt_TexCoord0.x, v / line), h_ = vec2(0.5 / 640.0, 0.5 / 320.0);
        ve = 0.25 * (texture(veil, at_ + h_) + texture(veil, at_ - h_) + texture(veil, at_ + vec2(h_.x, -h_.y)) + texture(veil, at_ + vec2(-h_.x, h_.y)));
    }

    // ── Sky. What the land hides is not worked out.
    vec2 g0 = q + look * vec2(0.003, 0.002);
    vec3 c = mix(vec3(0.030, 0.062, 0.105), mix(deep.rgb, vec3(0.004, 0.009, 0.022), 0.6), smoothstep(-0.05, 0.62, up));
    if (up > -0.002 && m.r * here < 0.996) {
    // The milky way, aslant: it comes with the aurora.
    c += mix(vec3(0.115, 0.125, 0.215), vec3(0.150, 0.145, 0.265), ve.a) * ve.a * 0.9;

    // Stars: many faint, some with a colour, few with rays.
    for (int n = 0; n < 3; n++) {
        float f = float(n), z = 0.012 + 0.020 * f + 0.028 * f * f;
        vec2 g = q + look * 0.004 * (1.0 + f) + f * 3.1;
        vec2 id = floor(g / z);
        float h = hash21(id + 31.0 * f), h2 = hash21(id + 77.0 + f);
        if (h < 0.30 + 0.45 * ve.a * (1.0 - f * 0.4)) {
            vec2 o = (id + 0.15 + 0.7 * vec2(hash21(id + 3.7), hash21(id + 9.1))) * z;
            vec2 d = abs(g - o) * unit;
            float mag = h2 * h2 * h2;
            float tw = 0.62 + 0.38 * sin(t * (0.7 + 2.6 * h) + h * 90.0);
            float r0 = 0.65 + 0.55 * f + 0.7 * mag;
            float star = exp(-dot(d, d) / (r0 * r0)) * (0.22 + 0.8 * mag + 0.18 * f);
            if (n == 2)
                star += (exp(-d.x * 1.7) * exp(-d.y * (0.42 - 0.24 * mag)) + exp(-d.y * 1.7) * exp(-d.x * (0.42 - 0.24 * mag))) * (0.10 + 0.75 * mag);
            vec3 tint = h2 < 0.33 ? vec3(0.70, 0.84, 1.0) : h2 < 0.72 ? vec3(0.95, 0.97, 1.0) : vec3(1.0, 0.86, 0.66);
            c += tint * star * tw * smoothstep(0.0, 0.16, up);
        }
    }
    // One falls now and then, each on its own way.
    {
        float cyc = floor(t / 7.0), u = fract(t / 7.0) * 7.0;
        float h = hash21(vec2(cyc, 2.0)), h2 = hash21(vec2(cyc, 8.0));
        if (u < 0.9 && h < 0.75) {
            vec2 from = vec2((h2 - 0.5) * 1.6 * side, head + 0.04 + 0.16 * h);
            vec2 way = normalize(vec2(h2 > 0.5 ? -1.0 : 1.0, 0.38 + 0.3 * h));
            vec2 l = q - from;
            float al = dot(l, way), off = abs(dot(l, vec2(-way.y, way.x))) * unit;
            float at_ = u * 0.75;
            float tail = smoothstep(at_ - 0.20, at_, al) * step(al, at_);
            c += vec3(0.85, 0.95, 1.0) * tail * tail * exp(-off * 1.1) * sin(u / 0.9 * 3.14) * 0.9;
        }
    }

    // ── The aurora
    c += ve.rgb;
    }

    // ── The land. The aurora that hangs left lights it from the left, the
    // other from the right; the crystals keep a light of their own.
    if (m.r * here > 0.002) {
        vec3 l = lin(texture(land, uv).rgb), li = texture(light, uv).rgb;
        vec3 left = hazeOf(0.16), right = hazeOf(0.84);
        float breath = 0.94 + 0.06 * sin(t * 0.33 + q.x * 2.1);
        l *= 0.58 * breath;
        // Snow under a bright aurora stays snow at night: the light is soft-kneed.
        left *= 1.25 / (1.0 + 0.55 * max(left.r, max(left.g, left.b)));
        right *= 1.25 / (1.0 + 0.55 * max(right.r, max(right.g, right.b)));
        l += lin(li.rrr) * left + lin(li.ggg) * right;
        // A typed key runs outward through the ice; checking makes it beat.
        float far = length(q - vec2(0.0, 0.25));
        float wave = key < 2.6 ? exp(-sq((far - key * 0.75) * 7.0)) * (1.0 - key / 2.6) : 0.0;
        float own = 0.55 + 0.20 * sin(t * 0.55 + floor(uv.x * 9.0) * 1.9) + 2.6 * wave + busy * (0.7 + 0.7 * sin(t * 5.0 - far * 9.0));
        vec3 cold = mix(mix(vec3(0.20, 0.72, 1.0), ac, 0.30), vec3(1.0, 0.16, 0.20), bad);
        l += lin(m.bbb) * cold * max(0.0, own) * 2.3;
        // Someone is at home; the camp's open fire is less steady than a lamp.
        if (li.b > 0.01) {
        float fire = uv.x > 0.5 ? 0.88 + 0.07 * sin(t * 7.3) * sin(t * 4.1) + 0.04 * sin(t * 17.0 + 2.0 * sin(t * 2.3))
                                : 0.62 + 0.30 * noise(vec2(t * 5.0, 3.0)) + 0.22 * noise(vec2(t * 11.0, 8.0));
        l += lin(li.bbb) * vec3(1.0, 0.46, 0.14) * fire * 1.9;
        }
        // The lake: the aurora upside down in it, shaken a little by the uneven ice.
        float k = max(0.0, -up);
        if (k > 0.0 && m.g > 0.004) {
        float wob = (noise(vec2(q.x * 30.0, q.y * 110.0)) - 0.5) * 0.012 * (1.0 + 3.0 * k);
        vec3 mir = texture(veil, vec2(qt_TexCoord0.x + wob, clamp((line - k * 2.3 + wob) / line, 0.0, 1.0))).rgb;
        l += lin(mir) * m.g * 1.2;
        // Now and then the ice settles: a light runs out through its cracks.
        float turn_ = fract(t / 11.0) * 11.0, from = (hash21(vec2(floor(t / 11.0), 4.0)) - 0.5) * 0.9;
        float at_ = length((q - vec2(from, 0.36)) * vec2(1.0, 2.6));
        float run = exp(-sq((at_ - turn_ * 0.34) * 6.5)) * smoothstep(3.6, 0.8, turn_) + wave * 1.3 + busy * 0.35;
        float vein = smoothstep(0.012, 0.085, dot(l, vec3(0.2, 0.5, 0.3)));
        l += mix(vec3(0.16, 0.62, 0.95), ac, 0.3) * vein * run * 0.34;
        }
        // Snow gives a spark here and there.
        vec2 gi = floor(px / 2.0);
        float glint = hash21(gi), pale = dot(l, vec3(0.3, 0.5, 0.2));
        if (glint > 0.9930)
            l += vec3(0.8, 0.95, 1.0) * smoothstep(0.05, 0.30, pale) * pow(0.5 + 0.5 * sin(t * (0.6 + 1.6 * hash21(gi + 9.0)) + hash21(gi + 5.0) * 60.0), 24.0) * 0.55 * smoothstep(0.05, -0.05, up);
        l = l * (1.0 + l * 0.5) / (1.0 + max(l.r, max(l.g, l.b)) * 0.75);
        // Its edge takes some of the sky's light.
        vec3 land_ = sqrt(max(l, 0.0)), sky = c;
        c = mix(c, land_ + sky * (1.0 - m.r), here);
        c = mix(c, c * vec3(1.25, 0.45, 0.45), bad * 0.7);
    }
    vec2 near_ = size / (art.zw * unit);
    {
        vec2 a_ = smoke((uv - CHIMNEY) * near_, 1.0, 0.0), b_ = smoke((uv - CAMP + vec2(0.0, 0.020)) * near_, 1.8, 5.0);
        vec3 grey = vec3(0.50, 0.58, 0.66), hot = vec3(0.75, 0.55, 0.42);
        c = mix(c, mix(grey, hot, a_.y), clamp(a_.x * 0.50, 0.0, 0.6) * here);
        c = mix(c, mix(grey, hot, b_.y), clamp(b_.x * 0.34, 0.0, 0.5) * here);
    }
    // ── The camp's fire: tongues that part and fall, sparks going up
    {
        vec2 f_ = (uv - CAMP) * near_ / vec2(0.0140, 0.030);
        f_.y = -f_.y;
        if (abs(f_.x) < 3.0 && f_.y > -0.6 && f_.y < 3.6) {
            float sway = (noise(vec2(f_.y * 1.6 - t * 2.6, 1.0)) - 0.5) * 1.1 * max(0.0, f_.y);
            float lick = noise(vec2(f_.x * 2.3 + sway * 2.0, f_.y * 2.2 - t * 3.4)) * 0.62 + noise(vec2(f_.x * 5.0, f_.y * 4.4 - t * 5.2)) * 0.38;
            float body = 1.0 - length(vec2((f_.x + sway) * (0.95 + 0.75 * max(0.0, f_.y)), (f_.y - 0.18) * (f_.y > 0.18 ? 0.86 : 2.6)));
            float hot = clamp(body * 1.35 + (lick - 0.52) * 1.5, 0.0, 1.0);
            vec3 flame = vec3(1.0, 0.36, 0.07) * smoothstep(0.02, 0.35, hot) + vec3(0.55, 0.42, 0.10) * smoothstep(0.30, 0.70, hot) + vec3(0.25, 0.25, 0.22) * smoothstep(0.65, 1.0, hot);
            c = mix(c, c * 0.35 + flame, smoothstep(0.02, 0.30, hot) * here);
            for (int n = 0; n < 6; n++) {
                float f = float(n), u = fract(t * (0.22 + 0.05 * f) + f * 0.37), cyc = floor(t * (0.22 + 0.05 * f) + f * 0.37);
                vec2 o = vec2((hash21(vec2(f, cyc)) - 0.5) * (0.8 + 2.4 * u) + 0.35 * sin(t * 2.0 + f * 2.0) * u, 0.4 + 3.0 * u);
                vec2 d = (f_ - o) * vec2(0.0140, 0.030) * unit;
                c += vec3(1.0, 0.55, 0.18) * exp(-dot(d, d) * 0.9) * (1.0 - u) * here;
            }
        }
    }
    // Mist lies on the lake and drifts.
    if (up < 0.19) {
        // Each worked out only where it lies.
        float bank = exp(-sq((up + 0.012) * 15.0)), near = smoothstep(0.02, -0.28, up);
        if (bank > 0.012)
            bank *= 0.35 + 0.65 * fbm3(vec2(q.x * 2.2 - t * 0.020, q.y * 9.0 + t * 0.008));
        if (near > 0.01)
            near *= smoothstep(0.40, 0.80, fbm3(vec2(q.x * 1.6 + t * 0.028, q.y * 4.2 - t * 0.010) + 6.0));
        c = mix(c, vec3(0.24, 0.38, 0.49), clamp(bank * 0.30 + near * 0.15, 0.0, 0.5) * smoothstep(0.1, 0.8, grown));
    }

    // ── Wind takes the loose snow over the ice in long low skeins
    if (up < 0.03 && up > -0.30) {
        float gust = smoothstep(0.0, 0.9, sin(q.x * 2.3 - t * 0.41) + 0.6 * sin(q.x * 0.9 - t * 0.17 + 1.7)) * smoothstep(0.03, -0.03, up) * smoothstep(-0.30, -0.16, up);
        if (gust > 0.02) {
            float skein = noise(vec2(q.x * 3.2 - t * 0.62, q.y * 34.0 + 0.6 * sin(q.x * 5.0 - t * 0.5)));
            if (skein > 0.27) {
                skein *= noise(vec2(q.x * 9.0 - t * 1.25, q.y * 95.0));
                c += vec3(0.62, 0.78, 0.92) * smoothstep(0.26, 0.72, skein) * gust * 0.20 * here;
            }
        }
    }
    // Sparks of cold light rise from the crystals on both sides.
    if (up < 0.10 && s.x > 0.28) {
        vec2 z = vec2(0.062, 0.085), g = vec2(q.x, q.y + t * 0.011) / z, id = floor(g);
        float h = hash21(id + 91.0);
        if (h < 0.46) {
            float h2 = fract(h * 57.31), h3 = fract(h * 191.7);
            vec2 d = (fract(g) - 0.25 - 0.5 * vec2(h2, h3)) * z * unit;
            d.x += 6.0 * sin(t * 0.6 + h * 40.0);
            float dd = dot(d, d);
            if (dd < 260.0) {
                float life = sq(0.5 + 0.5 * sin(t * (0.5 + 1.3 * h) + h * 70.0)), rr = 0.9 + 1.3 * h2;
                float m_ = exp(-dd / (rr * rr)) + 0.16 * exp(-sqrt(dd) * 0.35);
                c += mix(vec3(0.45, 0.88, 1.0), ac, 0.35) * m_ * life * smoothstep(0.10, -0.02, up) * smoothstep(0.28, 0.46, s.x) * 0.85 * grown;
            }
        }
    }
    // A skein of geese goes over before the aurora, about once a minute.
    {
        float cyc = floor(t / 64.0), u = fract(t / 64.0) * 64.0 / 34.0, way = hash21(vec2(cyc, 6.0)) > 0.5 ? 1.0 : -1.0;
        vec2 lead = vec2(way * (u * 2.0 - 1.0) * (side + 0.30), 0.10 + 0.10 * hash21(vec2(cyc, 9.0)) - 0.10 * u);
        if (u < 1.0 && abs(q.x - lead.x) < 0.24 && abs(q.y - lead.y) < 0.12)
            for (int n = 0; n < 9; n++) {
                float f = float(n), arm = (n - n / 2 * 2) == 0 ? 1.0 : -1.0, back = ceil(f * 0.5), h = hash21(vec2(f, 12.0));
                vec2 l = (q - lead - vec2(-way * back * 0.026, arm * back * 0.0115 + 0.003 * sin(t * 0.7 + f) + 0.004 * h)) / 0.0105;
                l.x *= way;
                float beat = sin(t * (4.2 + h) + f * 0.8), w = abs(l.x + 0.1), arch = -0.75 * beat * w + 0.30 * w * w;
                float wing = max(abs(l.y - arch) - 0.13 * (1.05 - w), w - 1.0);
                float bird = min(wing, length((l - vec2(0.18, 0.03)) * vec2(0.24, 1.0)) - 0.13);
                c = mix(c, vec3(0.012, 0.022, 0.034), clamp(0.5 - bird * 0.0105 * unit, 0.0, 1.0) * 0.86 * grown * (1.0 - m.r * here));
            }
    }

    // ── The dial round the clock
    float R = 0.25, r = length(q);
    if (r < 0.47) {
    float a = atan(q.x, -q.y);          // 0 at the head, clockwise
    float halo = exp(-abs(r - R) * 26.0);
    c = mix(c, deep.rgb * 0.7, 0.50 * smoothstep(R + 0.05, R - 0.04, r));
    c += ac * halo * (0.10 + 0.05 * sin(t * 0.9) + 0.25 * busy);
    float drawn = step(abs(a) / 3.1416, grown * 1.02);
    float ring = clamp(1.3 - abs(r - R) * unit, 0.0, 1.0) * 0.9 + clamp(1.0 - abs(r - R + 0.014) * unit, 0.0, 1.0) * 0.35;
    // Sixty ticks, lit up to the minute.
    float turn = (a < 0.0 ? a + TAU : a) / TAU;
    float k = turn * 60.0, near = abs(fract(k + 0.5) - 0.5) * TAU / 60.0 * r;
    float five = step(abs(fract(floor(k + 0.5) / 5.0 + 0.001)), 0.01);
    float tick = clamp(1.0 - near * unit, 0.0, 1.0) * smoothstep(0.0, e, r - R - 0.010) * smoothstep(0.0, e, R + 0.020 + 0.008 * five - r);
    float past = step(mod(floor(k + 0.5), 60.0), minute + 0.01);
    c += (warm * past * 0.85 + ice * (1.0 - past) * 0.30) * tick * drawn;
    // Light flowing round the ring; two broken arcs turning against each other.
    float flow = 0.62 + 0.38 * sin(a * 3.0 - t * 0.9) * sin(a * 2.0 + t * 0.5);
    c += mix(ice, warm, 0.55) * ring * flow * drawn;
    for (int n = 0; n < 2; n++) {
        float f = float(n), rr = R + 0.044 + 0.017 * f;
        float b = abs(fract((a + t * (f < 0.5 ? 0.06 : -0.045) + f) / TAU * (3.0 + f)) - 0.5) * 2.0;
        float arc = smoothstep(0.36 + 0.2 * f, 0.34 + 0.2 * f, b) * clamp(1.0 - abs(r - rr) * unit, 0.0, 1.0);
        c += ac * arc * (0.50 - 0.15 * f) * drawn;
        c += ice * exp(-length(vec2((b - 0.35 - 0.2 * f) * rr * 0.9, r - rr)) * unit * 0.55) * 0.55 * drawn;
    }

    }
    // ── Sound from both edges to the dial: strands, and needles where they
    // swell (the Tacet's mark).
    float out_ = s.x - R - 0.075;
    if (out_ > -0.03 && abs(q.y) < 0.18) {
        float env = smoothstep(0.0, 0.10, out_) * smoothstep(side - R - 0.05, side - R - 0.40, out_);
        float swell = 0.35 + 0.65 * sq(0.5 + 0.5 * sin(s.x * 7.0 + t * 0.55)) + 0.9 * busy;
        for (int n = 0; n < 4; n++) {
            float f = float(n);
            float y = sin(s.x * (15.0 + 4.0 * f) + t * (0.9 + 0.22 * f) + f * 1.7) * (0.010 + 0.008 * f) * env * swell;
            float d = abs(q.y - y) * unit;
            c += mix(ice, ac, 0.25 * f) * (clamp(1.1 - d, 0.0, 1.0) * (0.55 - 0.11 * f) + exp(-d * 0.28) * 0.055) * smoothstep(-0.02, 0.03, out_) * grown;
        }
        float cell = 0.017, id = floor(s.x / cell);
        float hh = hash21(vec2(id, 5.0));
        float tall = env * swell * (0.012 + 0.060 * hh * hh) * (0.65 + 0.35 * sin(t * (1.2 + 2.0 * hh) + id));
        float dx = abs(s.x - (id + 0.5) * cell), taper = max(0.0, 1.0 - abs(q.y) / max(tall, 1e-4));
        c += mix(ice, warm, step(0.86, hh)) * clamp(1.0 + (0.0016 * taper - dx) * unit, 0.0, 1.0) * step(0.001, taper) * 0.55 * grown;
    }

    // ── Rings of a key typed, and a red one for a wrong word
    vec2 kc = q - vec2(0.0, R);
    float kr = length(kc);
    if (key < 1.4) {
        float w = key * 0.42;
        float ripple = exp(-abs(kr - 0.052 - w) * 70.0) * (1.0 - key / 1.4);
        c += ac * ripple * 0.42;
        c += ice * exp(-abs(kr - 0.052 - w * 0.72) * 260.0) * 0.35 * (1.0 - key / 1.4);
    }

    // ── Snow: far specks, flakes, and a few so near that they blur
    for (int n = 0; n < 5; n++) {
        float f = float(n), z = 0.050 + 0.040 * f + 0.022 * f * f;
        float gust = sin(t * 0.17 + f) * 0.05 + sin(t * 0.071 + f * 2.0) * 0.09;
        vec2 g = q + vec2(gust + t * 0.006 * (f + 1.0), -t * (0.012 + 0.011 * f)) + look * 0.005 * f + f * 1.7;
        vec2 id = floor(g / z);
        float h = hash21(id + 57.0 * f);
        if (h < 0.42 - 0.05 * f) {
            float sz = hash21(id + 13.0);
            vec2 o = (id + 0.5 + vec2(0.30 * sin(t * (0.4 + 0.6 * sz) + h * 40.0), 0.34 * (hash21(id + 2.0) * 2.0 - 1.0))) * z;
            vec2 d = (g - o) * unit;
            float rr = 0.8 + 0.75 * f * (0.5 + sz) + (n == 4 ? 7.0 : 0.0);
            float dd = length(d);
            float flake = n == 4 ? smoothstep(rr, rr * 0.55, dd) * 0.085 : exp(-dd * dd / (rr * rr)) * (0.22 + 0.10 * f);
            c += vec3(0.80, 0.91, 1.0) * flake;
        }
    }

    // The edges fall back; a wrong word reddens them.
    float vig = smoothstep(0.55, 1.15, length((qt_TexCoord0 - 0.5) * vec2(1.35, 1.25)));
    c *= 1.0 - 0.45 * vig;
    c += vec3(0.55, 0.06, 0.10) * vig * bad * 0.8;
    c += (hash21(px + fract(t)) - 0.5) / 255.0;
    fragColor = vec4(c, 1.0) * qt_Opacity;
    fragColor.rgb = shifted(fragColor.rgb, shift);
}
