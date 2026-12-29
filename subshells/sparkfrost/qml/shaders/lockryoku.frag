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
    float low = smoothstep(0.42, 0.0, up);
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
    vec2 lu = clamp(uv + vec2(0.0, (1.0 - grown) * -0.02), 0.0, 1.0);
    // The boat rides the swell, its bow a little after its stern.
    vec2 bo = (lu - vec2(0.6530, 0.8800)) / vec2(0.088, 0.075);
    float rides = smoothstep(1.15, 0.80, max(abs(bo.x), abs(bo.y)));
    float swell = (sin(t * 0.85) * 0.0011 + sin(t * 1.27 + 1.0) * 0.0004 + bo.x * 0.0011 * sin(t * 0.72 + 0.8)) * rides;
    lu.y += swell;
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
        float past = step(floor(turn_ + 0.5), minute + 0.01);
        c = mix(c, link, cov(near - 0.35 - 0.3 * five) * step(R + 0.010, rr) * step(rr, R + 0.018 + 0.008 * five) * (0.12 + 0.62 * past));
        // Clouds pass before the sun's foot, their edges burning.
        float lowly = smoothstep(0.45, 0.05, up);
        float d0 = min(1.0, cloud(q, up, lowly));
        if (d0 > 0.0) {
            vec2 to = normalize(-ps + 1e-4) * 0.016;
            float d1 = cloud(q + to, up - to.y, lowly);
            float lit = clamp((d0 - d1) * 1.9 + 0.16, 0.0, 1.0) * exp(-max(0.0, rr - R) * 1.5);
            vec3 body = vec3(0.0065, 0.0050, 0.0055) + lred * 0.020 * lowly;
            body += lred * lit * 0.66 + lin(vec3(1.0, 0.60, 0.38)) * lit * lit * 0.36;
            // Open round the clock, or nobody could read it.
            float veil = d0 * mix(1.0, 0.0, smoothstep(R + 0.02, R - 0.10, rr) * smoothstep(0.17, 0.05, q.y)) * grown;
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
            float keep = smoothstep(1.4, 0.35, fr * dist * dist / unit * 0.9);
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
        l += lin(m.bbb) * FIRE * flick * 2.1;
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
        float free = smoothstep(0.50, 0.16, reach_) + bu.y * 0.8;       // how far from where it is held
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
