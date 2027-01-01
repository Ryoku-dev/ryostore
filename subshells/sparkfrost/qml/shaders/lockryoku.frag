#version 440
#extension GL_GOOGLE_include_directive : require
// The lock screen in the Ryoku edition: the great red sun behind the clock,
// cut in lines like a print, clouds on fire under it, and before it a bay
// (assets/lock, painted by tools/art/ryoku.py): a gate in the water, the
// mountain, a pagoda on its rock, a boat coming in. The painting is still;
// here the sea moves and mirrors it, the lamps flicker, the boughs sway and
// let their leaves go. Output is opaque.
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
    vec2 centre;
    float unit;
    vec2 look;
    float t;
    float grown;
    float key;
    float bad;
    float busy;
    float minute;
    vec4 accent;
    vec4 gold;
    vec4 deep;
    float line;     // the horizon, 0..1 from the top
    vec4 shift;     // shift.glsl
    vec4 art;       // where the painting lies: its place at 0,0 and its share
    float shown;    // 0..1, the painting has come
};
#include "shift.glsl"
#include "engrave.glsl"
#include "flora.glsl"
layout(binding = 1) uniform sampler2D land;
layout(binding = 2) uniform sampler2D mask;     // land, the sun's light on it, the lamps'
layout(binding = 3) uniform sampler2D sea;      // the same, seen in still water
layout(binding = 4) uniform sampler2D seamask;
layout(binding = 5) uniform sampler2D bough;
layout(binding = 6) uniform sampler2D boughmask;
layout(binding = 7) uniform sampler2D leaves;   // four, side by side
layout(binding = 8) uniform sampler2D clouds;   // tiles both ways: thick, fine

const vec3 FIRE = vec3(1.0, 0.44, 0.13);
const float R = 0.272;

float cov(float d) { return clamp(0.5 - d, 0.0, 1.0); }
vec3 lin(vec3 c) { return c * c * (0.75 * c + 0.25 * sqrt(c)); }
float fbm(vec2 p) {
    float v = 0.0, a = 0.5;
    for (int i = 0; i < 5; i++) {
        v += a * eNoise(p);
        p = mat2(1.62, 1.18, -1.18, 1.62) * p + 7.3;
        a *= 0.5;
    }
    return v;
}

// Clouds (tools/art/clouds.py): how thick at q. They lie in rows that grow
// flatter and closer toward the sea, and the fine ones drift faster.
vec2 cloudAt(vec2 q, float up) {
    float far = 1.0 / (0.30 + max(up, 0.0));
    return vec2(q.x * (0.16 + 0.085 * far), 0.42 * far);
}
float cloud(vec2 q, float up, float low) {
    vec2 p = cloudAt(q, up);
    float n = texture(clouds, fract(p + vec2(-t * 0.0011, t * 0.0002))).r;
    float f = texture(clouds, fract(p * vec2(1.7, 1.3) + vec2(0.31 - t * 0.0021, 0.17))).g;
    return smoothstep(0.50 - 0.12 * low, 0.86 - 0.10 * low, n + 0.22 * (f - 0.5)) + 0.16 * smoothstep(0.55, 0.95, f);
}
// The sky without the sun's disc, in light. `up` from the horizon, in heights.
vec3 heaven(vec2 q, float up, vec3 red, vec3 ink) {
    float r = length(q);
    float low = (1.0 - smoothstep(0.0, 0.42, up));
    vec3 c = mix(vec3(0.0030, 0.0024, 0.0030), red * 0.050 + vec3(0.004, 0.0015, 0.001), low * low);
    c += red * (0.105 * exp(-max(0.0, r - R) * 9.0) + 0.016 * exp(-max(0.0, r - R) * 2.2)) * grown;
    return c;
}

void main() {
    vec2 px = qt_TexCoord0 * size;
    vec2 q = (px - centre) / unit;
    vec3 ink = gold.rgb, red = accent.rgb;
    vec3 lred = lin(red) * 1.15, link = lin(ink);
    float hzn = (line * size.y - centre.y) / unit;      // the horizon in q
    float up = hzn - q.y;
    float rise = (1.0 - grown) * 0.30;
    vec2 ps = q - vec2(-look.x * 0.004, rise);
    float here = shown * smoothstep(0.0, 0.6, grown);
    float flick = 0.90 + 0.06 * sin(t * 6.7) * sin(t * 3.9) + 0.07 * (eNoise(vec2(t * 7.0, 1.0)) - 0.5) + 0.35 * exp(-key * 2.5) + busy * 0.3 * sin(t * 6.0);
    vec2 uv = art.xy + (qt_TexCoord0 + look * vec2(0.0022, 0.0)) * art.zw;
    // The same place as q gives, but fixed to the painting, on a screen of any
    // shape: what belongs to something painted is put down by it.
    vec2 g_ = vec2((uv.x - 0.5) * 2.33364, uv.y - 0.4);
    float gu = size.y / art.w;
    vec2 lu = clamp(uv + vec2(0.0, (1.0 - grown) * -0.02), 0.0, 1.0);
    // The boat rides the swell, its bow a little after its stern.
    vec2 bo = (lu - vec2(0.6530, 0.8800)) / vec2(0.088, 0.075);
    float rides = (1.0 - smoothstep(0.80, 1.15, max(abs(bo.x), abs(bo.y))));
    float swell = (sin(t * 0.85) * 0.0011 + sin(t * 1.27 + 1.0) * 0.0004 + bo.x * 0.0011 * sin(t * 0.72 + 0.8)) * rides;
    lu.y += swell;
    // The wind in the papers that hang from the gate's rope.
    vec2 ro = (lu - vec2(0.2835, 0.700)) / vec2(0.050, 0.036);
    if (max(abs(ro.x), abs(ro.y)) < 1.0)
        lu.x += 0.0012 * (1.0 - smoothstep(0.75, 1.0, abs(ro.x))) * smoothstep(-0.85, 0.75, ro.y) * (1.0 - smoothstep(0.86, 1.0, ro.y)) * (sin(t * 1.35 + lu.x * 150.0) + 0.5 * sin(t * 2.4 + lu.x * 90.0)) * (0.7 + 0.3 * sin(t * 0.21));
    vec3 paint = texture(mask, lu).rgb;
    vec3 c = vec3(0.0);

    // What the land hides is not worked out.
    if (paint.r * here > 0.996) {
    } else if (up > 0.0) {
        float rr = length(ps), ds = (rr - R) * unit;
        c = heaven(ps, up, lred, link);
        // Rays, wide and soft, more felt than seen.
        float a = atan(ps.x, -ps.y);
        float beam = eNoise(vec2(a * 9.0 + 40.0, t * 0.05)) * eNoise(vec2(a * 23.0 + 9.0, -t * 0.07));
        c += lred * smoothstep(0.18, 0.75, beam) * exp(-max(0.0, rr - R) * 4.2) * step(0.0, ds) * 0.17 * grown;
        // Stars, small crosses of the graver, high and away from the sun.
        vec2 cell = vec2(0.050, 0.043), id = floor(q / cell);
        float h = eHash(id + 50.0);
        if (h < 0.42) {
            vec2 e = abs(q - (id + 0.25 + 0.5 * vec2(eHash(id + 3.0), eHash(id + 7.0))) * cell) * unit;
            float hh = eHash(id + 11.0), arm = 0.6 + 3.6 * hh * hh * hh;
            c += link * exp(-min(e.x, e.y) * 2.2) * smoothstep(arm + 0.7, arm - 0.3, max(e.x, e.y)) * smoothstep(R + 0.05, R + 0.32, rr) * smoothstep(0.05, 0.35, up) * (0.30 + 0.24 * sin(t * (0.7 + h * 4.0) + h * 80.0));
        }
        // Now and then one of them falls.
        float turnN = floor(t / 17.0), age_ = t - turnN * 17.0;
        if (age_ < 1.1 && up > 0.3) {
            float h1 = eHash(vec2(turnN, 5.0)), side = h1 < 0.5 ? -1.0 : 1.0;
            vec2 from = vec2(side * (0.36 + 0.30 * fract(h1 * 7.3)), -0.36 + 0.10 * fract(h1 * 31.0)), way = normalize(vec2(side, 0.42));
            vec2 e = q - from - way * age_ * 0.24;
            float back = -dot(e, way), off_ = abs(dot(e, vec2(-way.y, way.x))) * unit;
            c += link * exp(-off_ * off_ * 0.9) * step(0.0, back) * exp(-back * 22.0) * smoothstep(0.0, 0.15, age_) * (1.0 - smoothstep(0.5, 1.1, age_)) * 0.9;
        }
        // The sun, cut in lines toward its foot; its face not quite even.
        float disc = cov(ds), low = smoothstep(-0.25, 1.0, ps.y / R);
        float cut_ = burin(px.y + sin(px.x * 0.018 + t * 0.35) * 1.4, 7.0, 1.0 - 0.60 * low);
        float face = fbm(ps * vec2(9.0, 15.0) + vec2(t * 0.012, 3.0));
        float limb = sqrt(max(0.0, 1.0 - sq(rr / R)));
        vec3 sun = lred * (0.62 + 0.34 * limb + 0.50 * (face - 0.45)) * mix(1.0, 0.62, low);
        c = mix(c, mix(sun * 0.10, sun, cut_), disc);
        c += lin(vec3(1.0, 0.62, 0.45)) * exp(-abs(ds) * 0.55) * 0.42;
        c += lred * exp(-abs(ds) / (0.016 * unit)) * (0.10 + 0.25 * busy);
        // Marks of the hour round it, lit up to the minute.
        float turn_ = (a < 0.0 ? a + 6.2831853 : a) / 6.2831853 * 60.0;
        float near = abs(fract(turn_ + 0.5) - 0.5) / 60.0 * 6.2831853 * rr * unit;
        float five = step(abs(fract(floor(turn_ + 0.5) / 5.0 + 0.001)), 0.01);
        float past = step(mod(floor(turn_ + 0.5), 60.0), minute + 0.01);
        c = mix(c, link, cov(near - 0.35 - 0.3 * five) * step(R + 0.010, rr) * step(rr, R + 0.018 + 0.008 * five) * (0.12 + 0.62 * past));
        // Clouds pass before the sun's foot, their edges burning.
        float lowly = (1.0 - smoothstep(0.05, 0.45, up));
        float d0 = min(1.0, cloud(q, up, lowly));
        if (d0 > 0.0) {
            vec2 to = normalize(-ps + 1e-4) * 0.016;
            float d1 = cloud(q + to, up - to.y, lowly);
            float lit = clamp((d0 - d1) * 1.9 + 0.16, 0.0, 1.0) * exp(-max(0.0, rr - R) * 1.5);
            vec3 body = vec3(0.0065, 0.0050, 0.0055) + lred * 0.020 * lowly;
            body += lred * lit * 0.66 + lin(vec3(1.0, 0.60, 0.38)) * lit * lit * 0.36;
            // Open round the clock, or nobody could read it.
            float veil = d0 * mix(1.0, 0.0, smoothstep(R + 0.02, R - 0.10, rr) * (1.0 - smoothstep(0.05, 0.17, q.y))) * grown;
            c = mix(c, body, veil * 0.86);
        }
        // Cranes in a loose line, each beating its wings in its own time.
        if (q.y < -0.05)
        for (int n = 0; n < 7; n++) {
            float f = float(n), h1 = eHash(vec2(f, 31.0)), side = 0.5 * size.x / unit;
            float run = fract(t * 0.0075 + 0.13) * 2.6 * side - 1.3 * side;
            vec2 at_ = vec2(run - 0.046 * f - 0.02 * h1, -0.215 + 0.019 * abs(f - 2.0) + 0.008 * sin(t * 0.5 + f) - 0.03 * run);
            float sc = 0.020 + 0.004 * h1;
            vec2 l = (q - at_) / sc;
            if (abs(l.x) > 1.9 || abs(l.y) > 1.5)
                continue;
            float uu = unit * sc, beat = sin(t * (2.7 + h1) + f * 1.9);
            // The far wing, the body with its long neck and legs, the near wing.
            float w = abs(l.x + 0.08), w2 = clamp(w / 1.25, 0.0, 1.0);
            float arch = -0.62 * beat * w2 - 0.22 * sin(w2 * 3.14) - 0.05;
            float thick = 0.17 * (1.0 - w2) * smoothstep(0.0, 0.10, w2 + 0.05) + 0.035 * (1.0 - w2 * w2);
            float wing = max(abs(l.y - arch) - thick, w - 1.25);
            float feather = max(wing, 0.035 - abs(fract(w * 7.0) - 0.5) * 0.4 - step(l.y, arch + 0.02));
            float body_ = length((l - vec2(0.0, 0.02)) * vec2(0.42, 1.0)) - 0.115;
            float neck = seg(l, vec2(0.22, 0.0), vec2(0.78, -0.13)) - 0.034 * (1.3 - l.x);
            float head = length(l - vec2(0.80, -0.13)) - 0.055, bill = seg(l, vec2(0.80, -0.13), vec2(1.02, -0.10)) - 0.012;
            float legs = seg(l, vec2(-0.25, 0.05), vec2(-0.88, 0.12)) - 0.014;
            float d = min(min(feather, body_), min(min(neck, head), min(bill, legs)));
            vec3 col = mix(link * 0.75, vec3(0.012), smoothstep(0.82, 0.92, w2) * step(wing, min(body_, neck)));
            col = mix(col, lred, step(head, 0.0) * step(l.y, -0.13));
            c = mix(c, col * (0.65 + 0.35 * step(l.y, arch)), cov(d * uu) * grown * 0.92);
        }
        // Two junks far out, homeward bound, a lamp at each bow.
        if ((0.36 - g_.y) < 0.06 && g_.x > 0.17 && g_.x < 0.34)
        for (int i = 0; i < 2; i++) {
            float f = float(i), sc = 0.0165 - 0.0060 * f;
            vec2 l = (g_ - vec2(0.262 - 0.052 * f + 0.010 * sin(t * 0.013 + f), 0.36 - 0.0085 - 0.0015 * f + 0.0004 * sin(t * 0.8 + f * 2.0))) / sc;
            if (abs(l.x) > 1.7 || l.y > 0.6 || l.y < -2.8)
                continue;
            float uu = gu * sc;
            l.x += 0.030 * l.y * sin(t * 0.6 + f * 2.0);
            // Battened sails: the great one, its back edge a bow, and a small one before it.
            float d = 9.0;
            for (int j = 0; j < 2; j++) {
                float g = float(j);
                vec2 m = (l - vec2(0.18 - 0.86 * g, -0.42)) / (1.0 - 0.42 * g);
                float high = clamp(-m.y / 1.95, 0.0, 1.0);
                float left_ = -0.40 + 0.10 * high, right_ = 0.52 + 0.16 * sin(high * 2.6) - 0.30 * high * high + 0.035 * abs(sin(high * 15.7));
                float one_ = max(max(left_ - m.x, m.x - right_), max(m.y, -m.y - 1.95 - 0.22 * m.x)) * (1.0 - 0.42 * g);
                float rib = 0.5 - abs(fract(high * 5.0 + 0.10 * m.x) - 0.5);
                vec3 cloth = mix(vec3(0.012, 0.006, 0.006), lred * 0.13 + link * 0.012, smoothstep(left_, right_, m.x) * smoothstep(0.04, 0.16, rib));
                c = mix(c, cloth, cov(one_ * uu) * 0.94 * grown);
                d = min(d, one_);
            }
            float mast = max(abs(l.x - 0.10) - 0.022, max(l.y, -l.y - 2.55));
            float keel = max(max(l.y - 0.10, -l.y - 0.16 - 0.26 * l.x * l.x), abs(l.x + 0.04) - 1.05 - 0.55 * -l.y);
            c = mix(c, vec3(0.009, 0.005, 0.005), cov(min(mast, keel) * uu) * grown);
            vec2 lamp = l - vec2(-1.06, -0.62);
            c += FIRE * flick * (exp(-dot(lamp, lamp) * 60.0) * 1.6 + exp(-dot(lamp, lamp) * 6.0) * 0.16) * grown;
        }
    } else {
        // ── The sea, laid out as the eye sees it: near waves large, far ones
        // fine, and past a pixel only their shine.
        float k = -up;
        float dist = 2.6 / max(k, 0.0008);
        vec2 w = vec2(q.x * dist / 1.18, dist);
        vec2 n = vec2(0.0);
        float amp = 1.0, fr = 0.55, seen = 0.0;
        vec2 way = vec2(0.30, 1.0);
        for (int i = 0; i < 6; i++) {
            float keep = (1.0 - smoothstep(0.35, 1.4, fr * dist * dist / unit * 0.9));
            vec2 p = w * vec2(0.55, 1.0) * fr + way * t * (0.20 + 0.10 * float(i));
            float e = 0.11, h0 = eNoise(p);
            n += vec2(eNoise(p + vec2(e, 0.0)) - h0, eNoise(p + vec2(0.0, e)) - h0) / e * amp * keep;
            seen += keep;
            way = vec2(-way.y * 0.6 + 0.2, way.x + 0.7);
            fr *= 1.9;
            amp *= 0.62;
        }
        // Farther than waves can be told apart the light is drawn out in streaks.
        float streak = eNoise(vec2(q.x * 16.0 + t * 0.10, k * unit * 0.55 - t * 0.35)) - 0.5;
        float stir = 0.012 + 0.10 * k;
        vec2 off = vec2(n.x * stir * 0.42, n.y * stir + streak * 0.012);
        // What the water shows: the sky, the sun's own road, the shore.
        float el = max(0.002, k * 1.02 + off.y * 1.3);
        vec2 rq = vec2(q.x + off.x, hzn - el);
        vec3 m = heaven(rq - vec2(0.0, rise), el, lred, link);
        float road = 0.0;
        for (int i = 0; i < 4; i++) {
            float f = (float(i) - 1.5) * 0.075;
            road += smoothstep(R + 0.012, R - 0.012, length(vec2(rq.x, hzn - el - f - rise) - vec2(0.0)));
        }
        road *= 0.25;
        // The road runs on to the shore's edge, narrowing.
        road = max(road, smoothstep(0.17 + 0.9 * k, 0.0, abs(rq.x)) * (0.35 + 0.65 * smoothstep(-0.04, 0.10, off.y + streak * 0.07)) * exp(-k * 2.0) * 0.72);
        float broken = smoothstep(-0.55, 0.65, n.y * 0.55 + n.x * 0.30 + streak * 2.6);
        m += lred * road * (0.10 + 0.95 * broken) * mix(1.0, 0.62, smoothstep(0.0, 0.22, k)) * grown;
        float glit = smoothstep(0.30, 0.55, n.y * 0.20 + streak * 0.55) * exp(-sq(q.x / (0.16 + 1.1 * k)));
        m += lin(vec3(1.0, 0.55, 0.36)) * glit * 0.55 * grown;
        vec2 su = vec2(uv.x + off.x * 0.55 * art.z, (line + k * unit / size.y - line + (off.y * 0.75) * unit / size.y) * art.w / (1.0 - line));
        su = clamp(su, 0.001, 0.999);
        vec4 sm = texture(seamask, su);
        vec3 sc = lin(texture(sea, su).rgb) * 0.85 + lin(sm.ggg) * lred * 0.95 + lin(sm.bbb) * FIRE * flick * 1.5;
        m = mix(m, sc + m * (1.0 - sm.r), here);
        // Lamps leave a long trembling mark.
        vec3 trail = vec3(0.0);
        su.y -= swell * 2.2;
        for (int i = 1; i < 6; i++)
            trail += lin(texture(seamask, clamp(su - vec2(off.x * 0.4, float(i) * 0.045), 0.001, 0.999)).bbb) * (1.0 - float(i) / 6.0);
        m += trail * FIRE * flick * 0.34 * here * (0.5 + 0.9 * smoothstep(-0.1, 0.25, n.y * 0.3 + streak));
        float cosi = k / sqrt(k * k + 1.39 + q.x * q.x) + n.y * 0.02;
        float fres = 0.06 + 0.94 * pow(clamp(1.0 - cosi, 0.0, 1.0), 4.0);
        c = m * fres * 1.12 + vec3(0.0020, 0.0016, 0.0018) + lred * 0.006;
        // Rings where the gate, the cranes' stone and the boat stand in it.
        for (int i = 0; i < 4; i++) {
            vec3 at_ = i == 0 ? vec3(-0.655, 0.118, 0.030) : i == 1 ? vec3(-0.366, 0.114, 0.012) : i == 2 ? vec3(-0.262, 0.100, 0.036) : vec3(0.360, 0.172, 0.150);
            vec2 e = vec2(max(abs(g_.x - at_.x) - at_.z, 0.0), ((g_.y - 0.36) - at_.y) * 4.4);
            float rr_ = length(e);
            if (rr_ > 0.12)
                continue;
            float wave = 0.5 + 0.5 * sin(rr_ * 300.0 - t * 1.9 + 2.6 * eNoise(vec2(g_.x * 30.0, t * 0.5 + at_.x * 9.0)));
            c += (lred * 0.42 + link * 0.10) * qu(wave) * exp(-rr_ * 26.0) * smoothstep(0.0, 0.010, rr_) * grown;
        }
        // Carp under the near water, going round one another without haste.
        if (k > 0.115 && abs(q.x) < 0.30)
        for (int i = 0; i < 4; i++) {
            float f = float(i), h1 = eHash(vec2(f, 13.0)), way_ = i == 2 ? -1.0 : 1.0;
            float a = t * (0.085 + 0.030 * h1) * way_ + f * 1.75 + 0.35 * sin(t * 0.11 + f), len = 0.032 + 0.009 * h1;
            // The water lies flat before the eye: round it is wide and shallow.
            vec2 r_ = vec2(0.078 + 0.030 * h1, 0.021);
            vec2 at_ = vec2((f < 1.5 ? -0.105 : 0.070) + r_.x * cos(a), hzn + 0.183 + r_.y * sin(a));
            vec2 e = q - at_ + vec2(0.0011 * sin(q.y * 240.0 + t * 1.3), 0.0);
            if (max(abs(e.x), abs(e.y) * 2.5) > len * 1.35)
                continue;
            vec2 dir = normalize(vec2(-sin(a) * r_.x, cos(a) * r_.y * 2.5) * way_), l = vec2(e.x, e.y * 2.5);
            l = vec2(dot(l, dir), dot(l, vec2(-dir.y, dir.x))) / len;
            // It swims from the shoulders back.
            float back = clamp(0.45 - l.x, 0.0, 1.6);
            l.y += 0.085 * back * back * sin(t * 2.6 + l.x * 2.4 + f * 2.0);
            float along = clamp((l.x + 0.74) / 1.62, 0.0, 1.0);
            float body_ = abs(l.y) - 0.262 * pow(along, 0.62) * sqrt(max(0.0, 1.0 - qu(along))) * 1.12;
            body_ = max(body_, abs(l.x - 0.07) - 0.81);
            float fan = clamp((-0.62 - l.x) / 0.42, 0.0, 1.0);
            float tail = max(max(abs(l.y) - 0.035 - 0.27 * fan * sqrt(fan), l.x + 0.62), -l.x - 1.04 + 0.26 * (1.0 - smoothstep(0.0, 0.24, abs(l.y))));
            vec2 w = vec2(l.x - 0.36, abs(l.y) - 0.15);
            w = vec2(w.x * 0.80 + w.y * 0.60, w.y * 0.80 - w.x * 0.60);
            float fin = (length(w * vec2(2.3, 1.0) - vec2(0.0, 0.13)) - 0.15) * 0.6;
            float px_ = len * unit * 0.75;
            float spot = smoothstep(0.44, 0.52, eNoise(l * vec2(2.6, 2.2) + f * 11.0 + 3.0));
            vec3 white = lin(vec3(0.96, 0.88, 0.80)), orange = lin(vec3(0.98, 0.36, 0.08));
            vec3 skin = i == 1 ? lin(vec3(0.98, 0.62, 0.16)) : i == 3 ? orange : mix(white, orange, spot);
            skin *= 0.45 + 0.55 * (1.0 - smoothstep(-0.16, 0.0, body_));
            skin *= 1.0 - 0.7 * exp(-dot((vec2(l.x - 0.70, abs(l.y) - 0.10)) * 26.0, (vec2(l.x - 0.70, abs(l.y) - 0.10)) * 26.0));
            // Below the light on the water, now nearer, now deeper.
            float seen_ = (0.60 + 0.16 * sin(t * 0.17 + f * 2.2)) * (0.80 + 0.35 * (1.0 - smoothstep(-0.3, 0.2, streak * 2.0))) * grown;
            c *= 1.0 - 0.45 * (1.0 - smoothstep(-0.15, 0.30, min(body_, tail))) * seen_;
            c = mix(c, skin * 0.42 + lred * 0.10, cov(min(tail, fin) * px_) * seen_ * 0.62);
            c = mix(c, skin * 0.80 + lred * 0.05, cov(body_ * px_) * seen_);
        }
        // Leaves that have come down ride the water.
        for (int i = 0; i < 6; i++) {
            float f = float(i), h1 = eHash(vec2(f, 47.0)), h2 = fract(h1 * 53.7), kk = 0.045 + 0.165 * fract(f * 0.618 + 0.2), side = 0.5 * size.x / unit + 0.05;
            vec2 at_ = vec2((fract(h1 + t * (0.0009 + 0.0010 * h2)) * 2.0 - 1.0) * side, hzn + kk + 0.0012 * sin(t * (0.6 + 0.4 * h2) + f));
            float r = 0.0060 + 0.050 * kk;
            vec2 e = (q - at_) / r;
            if (max(abs(e.x), abs(e.y) * 2.2) > 1.3)
                continue;
            float dark = (1.0 - smoothstep(0.2, 1.2, length(e * vec2(1.0, 2.2) - vec2(0.0, 0.25))));
            vec2 l = turn(vec2(e.x, e.y * 2.2), h1 * 6.28 + 0.5 * sin(t * 0.13 + f * 3.0));
            c *= 1.0 - 0.35 * dark * grown;
            if (max(abs(l.x), abs(l.y)) < 0.98) {
                vec4 lf = texture(leaves, vec2((clamp(l.x * 0.49 + 0.5, 0.02, 0.98) + floor(h2 * 4.0)) / 4.0, l.y * 0.49 + 0.5));
                c = mix(c, lin(lf.rgb / max(lf.a, 0.02)) * (0.85 + 0.35 * exp(-abs(q.x) * 4.0)), lf.a * 0.95 * grown);
            }
        }
        // ── Paper lanterns set on the water for those who are far away: they
        // drift out past the gate, each with its light broken under it.
        // One to a stretch of water, so only the two nearest are looked at.
        if (k > 0.012 && k < 0.24)
        for (int i = 0; i < 2; i++) {
            const float every = 0.215;
            float f = floor((q.x + t * 0.0018) / every - 0.5) + float(i), h1 = eHash(vec2(f, 71.0)), h2 = fract(h1 * 37.7);
            float kk = 0.038 + 0.060 * fract(f * 0.618 + 0.1), sc = 0.36 * kk;
            vec2 at_ = vec2((f + 0.24 + 0.52 * h1) * every - t * 0.0018, hzn + kk + 0.0011 * sin(t * (0.8 + 0.5 * h2) + f * 2.0));
            vec2 e = (q - at_) / sc;
            if (abs(e.x) > 3.2 || e.y < -3.0 || e.y > 4.2)
                continue;
            float lean = 0.05 * sin(t * (0.7 + 0.4 * h1) + f), uu = unit * sc;
            vec2 b = vec2(e.x + lean * e.y, e.y);
            float glowing = flick * (0.86 + 0.24 * eNoise(vec2(t * 4.0 + f * 9.0, f)));
            // Its light on the water, then the lantern on its raft.
            float under = smoothstep(0.0, 0.25, e.y) * exp(-max(0.0, e.y) * 0.75) * smoothstep(0.62 + 0.25 * e.y, 0.10, abs(e.x + off.x * 26.0 * (1.0 + e.y)));
            c += lin(vec3(1.0, 0.62, 0.26)) * under * (0.35 + 1.1 * smoothstep(-0.3, 0.6, n.y * 0.5 + streak * 2.5)) * glowing * 0.62 * grown;
            c += FIRE * exp(-dot(e * vec2(0.9, 1.0) + vec2(0.0, 0.5), e * vec2(0.9, 1.0) + vec2(0.0, 0.5)) * 0.55) * 0.075 * glowing * grown;
            float half_ = 0.40 + 0.05 * b.y;
            float box_ = max(abs(b.x) - half_, max(b.y + 0.06, -b.y - 1.05));
            float ribs = min(min(abs(abs(b.x) - half_), abs(b.x)) - 0.028, min(abs(b.y + 0.10), abs(b.y + 1.02)) - 0.035);
            vec3 paper = lin(vec3(1.0, 0.70, 0.34)) * (0.55 + 1.15 * exp(-dot(b + vec2(0.0, 0.42), b + vec2(0.0, 0.42)) * 4.5)) * glowing;
            paper = mix(paper, vec3(0.020, 0.009, 0.005), cov(ribs * uu));
            c = mix(c, paper, cov(box_ * uu) * grown);
            c = mix(c, vec3(0.012, 0.007, 0.005), cov(max(abs(b.x) - 0.58, abs(b.y) - 0.065) * uu) * grown);
        }
        // Rings where a leaf comes down, or a fish comes up.
        for (int i = 0; i < 4; i++) {
            float f = float(i), u = t * 0.13 + f * 0.27, cyc = floor(u), age = fract(u) * 7.7;
            float kk = 0.09 + 0.12 * eHash(vec2(cyc, f + 81.0));
            if (age > 3.2 || abs(k - kk) > 0.031)
                continue;
            vec2 at_ = vec2((eHash(vec2(cyc, f + 87.0)) * 2.0 - 1.0) * 0.5 * size.x / unit * 0.9, hzn + kk);
            vec2 e = (q - at_) * vec2(1.0, 4.6);
            float rr_ = length(e);
            if (age < 3.2 && rr_ < 0.14)
                c += (lred * 0.30 + link * 0.10) * (sin((rr_ - age * 0.034) * 420.0) * 0.5 + 0.5) * smoothstep(age * 0.036, age * 0.036 - 0.012, rr_) * smoothstep(age * 0.010 - 0.012, age * 0.030, rr_) * sq(1.0 - age / 3.2) * grown;
        }
        // The crests catch the sky.
        c += (lred * 0.05 + link * 0.012) * smoothstep(0.35, 0.95, n.y * 0.9) * smoothstep(0.0, 0.06, k);
    }

    // ── The painting
    if (here * paint.r > 0.002) {
        vec3 m = paint;
        vec3 l = lin(texture(land, lu).rgb) * 1.35;
        l += lin(m.ggg) * mix(lred, lin(vec3(1.0, 0.62, 0.42)), 0.22) * 1.55;
        float lit_ = flick;
        // Someone goes by behind the paper windows of the house on the left,
        // and in the pagoda a floor grows dim while another is lit.
        if (up > 0.0 && abs(lu.x - 0.185) < 0.050 && abs(lu.y - 0.745) < 0.022) {
            float walk = mix(0.138, 0.232, clamp((fract(t / 31.0) * 31.0 - 4.0) / 13.0, 0.0, 1.0));
            lit_ *= 1.0 - 0.82 * exp(-sq((lu.x - walk + 0.0016 * (1.0 - smoothstep(0.728, 0.735, lu.y))) / (0.0030 - 0.0012 * (1.0 - smoothstep(0.732, 0.738, lu.y)))));
        } else if (abs(lu.x - 0.760) < 0.034 && lu.y > 0.47 && lu.y < 0.69)
            lit_ *= 0.38 + 0.72 * smoothstep(0.30, 0.52, eNoise(vec2(floor((lu.y - 0.470) / 0.0440) * 7.3, t * 0.045)));
        l += lin(m.bbb) * FIRE * lit_ * 2.1;
        // The sun's light eats into the edges that stand before it.
        l += lred * 0.055 * exp(-max(0.0, length(ps) - R) * 7.0) * step(0.0, up);
        c = mix(c, l + c * (1.0 - m.r), here);
    }
    // Mist on the water at the foot of the far shores, drawn along by the wind.
    if (abs(up - 0.03) < 0.19) {
        float bank = exp(-sq((up - 0.012) * 26.0)) * fbm(vec2(q.x * 2.6 - t * 0.016, up * 14.0 + t * 0.006));
        float high = exp(-sq((up - 0.075) * 20.0)) * smoothstep(0.42, 0.75, fbm(vec2(q.x * 2.0 + t * 0.011 + 8.0, up * 22.0)));
        c = mix(c, lred * 0.11 + link * 0.050, clamp(bank * 0.95 + high * 0.34, 0.0, 0.75) * smoothstep(0.2, 0.9, grown));
    }

    // Smoke from two hearths, leaning with the wind.
    if ((0.36 - g_.y) > 0.03 && (0.36 - g_.y) < 0.30 && abs(g_.x) > 0.44)
    for (int i = 0; i < 2; i++) {
        vec2 from = i == 0 ? vec2(-0.742, 0.303) : vec2(0.862, 0.300);
        float h = from.y - g_.y;
        if (h < 0.0 || h > 0.24)
            continue;
        float wide_ = 0.0035 + 0.085 * h, mid = from.x + 0.30 * h * h * 4.0 + 0.012 * sin(h * 26.0 - t * 0.42 + float(i)) * smoothstep(0.0, 0.12, h);
        float e = (g_.x - mid) / wide_;
        if (abs(e) > 2.2)
            continue;
        float puff = fbm(vec2(e * 0.85 + float(i) * 9.0, h * 34.0 - t * 0.30));
        c = mix(c, lred * 0.12 + link * 0.115, clamp(exp(-e * e * 1.1) * smoothstep(0.18, 0.72, puff) * smoothstep(0.0, 0.010, h) * exp(-h * 9.0) * 0.62, 0.0, 0.6) * here);
    }
    // Snow blown off the mountain's top.
    if (abs(g_.x + 0.255) < 0.17 && abs(g_.y - 0.102) < 0.045) {
        float go_ = (g_.x + 0.405) / 0.30, e = (g_.y - 0.109 + 0.024 * go_ - 0.006 * sin(g_.x * 22.0 - t * 0.35)) / (0.004 + 0.018 * max(go_, 0.0));
        float dust = fbm(vec2(g_.x * 15.0 - t * 0.17, g_.y * 46.0 + t * 0.02));
        c = mix(c, link * 0.30 + lred * 0.16, exp(-e * e) * smoothstep(0.30, 0.75, dust) * smoothstep(0.0, 0.12, go_) * (1.0 - smoothstep(0.25, 1.0, go_)) * 0.80 * here);
    }
    // Moths about the stone lantern.
    vec2 mo = (g_ - vec2(0.763, 0.424)) * gu;
    if (dot(mo, mo) < 5200.0 * sq(gu / 1080.0))
        for (int i = 0; i < 4; i++) {
            float f = float(i), a = t * (1.1 + 0.37 * f) + f * 1.9;
            vec2 e = mo - vec2(cos(a) + 0.45 * sin(a * 2.7 + f), 0.62 * sin(a * 1.31) + 0.35 * cos(a * 3.3)) * (24.0 + 7.0 * f) * gu / 1080.0;
            c += lin(vec3(1.0, 0.80, 0.50)) * exp(-dot(e * vec2(0.6 + 0.4 * abs(sin(t * 19.0 + f)), 1.0), e) * 0.42) * 0.55 * here;
        }

    // Fireflies over the reeds and the near rocks, one to a square at most.
    if (up < 0.15 && up > -0.27 && abs(q.x) > 0.30) {
        vec2 g = vec2(q.x, up + 0.27) / 0.14, id = floor(g);
        float h1 = eHash(id + 91.0);
        if (h1 < 0.52) {
            float h2 = fract(h1 * 57.31), h3 = fract(h1 * 191.7);
            vec2 at_ = vec2(0.36 + 0.28 * h2 + 0.10 * sin(t * (0.21 + 0.1 * h3) + h1 * 60.0) + 0.05 * sin(t * 0.77 + h2 * 30.0), 0.36 + 0.28 * h3 + 0.13 * sin(t * (0.33 + 0.2 * h2) + h1 * 80.0));
            vec2 d = (fract(g) - at_) * 0.14 * unit;
            float dd = dot(d, d);
            if (dd < 700.0)
                c += lin(vec3(0.90, 0.95, 0.36)) * (exp(-dd * 0.30) * 0.95 + (exp(-sqrt(dd) * 0.17) - 0.011) * 0.13) * qu(0.5 + 0.5 * sin(t * (0.55 + 0.5 * h2) + h1 * 40.0)) * grown;
        }
    }

    // ── Leaves on the wind, three deep
    for (int n = 0; n < 3; n++) {
        float f = float(n), z = 0.20 + 0.11 * f + 0.10 * f * f;
        vec2 g = q + vec2(t * (0.014 + 0.010 * f), -t * (0.020 + 0.014 * f)) + vec2(0.13, 0.07) * f + look * 0.004 * f;
        vec2 id = floor(g / z);
        float h = eHash(id + 21.0 * f);
        if (h < 0.34) {
            vec2 o = (id + 0.5 + 0.24 * vec2(sin(t * 0.8 + h * 50.0), eHash(id + 5.0) * 2.0 - 1.0)) * z;
            float r = 0.0075 + 0.0060 * f + 0.0075 * f * f * 0.5;
            vec2 l = turn((g - o) / r, t * (0.35 + h) * (h > 0.17 ? 1.0 : -1.0) + h * 20.0);
            float flip = cos(t * (0.9 + h) + h * 30.0);
            l.x /= 0.22 + 0.78 * abs(flip);
            if (max(abs(l.x), abs(l.y)) < 0.98) {
                float wh = floor(h / 0.34 * 4.0);
                vec4 lf = texture(leaves, vec2((clamp(l.x * 0.49 + 0.5, 0.02, 0.98) + wh) / 4.0, l.y * 0.49 + 0.5));
                float near = exp(-max(0.0, length(q - o + g - g) - R) * 2.0);
                c = mix(c, lin(lf.rgb / max(lf.a, 0.02)) * (0.70 + 0.45 * flip * flip + 0.3 * near), lf.a * (0.95 - 0.12 * f) * grown);
            }
        }
    }

    // ── The boughs, close to the eye: they move more than all else
    {
        float s = q.x < 0.0 ? 0.0 : 1.0;
        vec2 bu = art.xy + (qt_TexCoord0 + look * vec2(0.0075, 0.0045)) * art.zw;
        float reach_ = abs(bu.x - 0.5);
        float free = (1.0 - smoothstep(0.16, 0.50, reach_)) + bu.y * 0.8;       // how far from where it is held
        float gust = 0.6 + 0.4 * sin(t * 0.21 + s);
        vec2 mv = vec2(sin(t * 0.62 + 1.7 * s + bu.y * 5.0), cos(t * 0.53 + 2.1 * s + bu.x * 6.0)) * vec2(0.0026, 0.0040) * free * gust;
        // Each leaf besides, a little.
        vec2 lc = bu * vec2(150.0, 64.0);
        mv += (vec2(eNoise(lc + t * 1.1), eNoise(lc + 40.0 - t * 1.3)) - 0.5) * vec2(0.0016, 0.0034) * gust;
        bu += mv;
        bu.y -= (1.0 - grown) * 0.05;
        vec2 tu = vec2(bu.x, bu.y * 2.0);
        if (tu.y > 0.0 && tu.y < 1.0 && here > 0.0) {
            float a = texture(boughmask, tu).r;
            if (a > 0.004) {
                vec3 b = lin(texture(bough, tu).rgb);
                // The sun shines through those nearest to it.
                float thro = exp(-max(0.0, length(q) - R) * 2.4);
                b *= 0.72 + 1.1 * thro + 0.10 * sin(t * 0.9 + lc.x * 0.4);
                c = mix(c, b + c * (1.0 - a), here);
            }
        }
    }

    // A key typed: a ring cut outward from the portrait.
    if (key < 1.4) {
        float kr = length(q - vec2(0.0, 0.25));
        float d = abs(kr - 0.055 - key * 0.42) * unit;
        c = mix(c, mix(lred, link, 0.6), cov(d - 1.1 * (1.0 - key / 1.4)) * 0.75 * (1.0 - key / 1.4));
    }
    c = c / (1.0 + max(c.r, max(c.g, c.b)) * 0.22);
    c = sqrt(max(c, 0.0));
    float vig = smoothstep(0.55, 1.15, length((qt_TexCoord0 - 0.5) * vec2(1.35, 1.25)));
    c *= 1.0 - 0.38 * vig;
    c += red * vig * bad * 0.55;
    c += (eHash(px + fract(t) * 60.0) - 0.5) / 255.0;
    fragColor = vec4(c, 1.0) * qt_Opacity;
    fragColor.rgb = shifted(fragColor.rgb, shift);
}
