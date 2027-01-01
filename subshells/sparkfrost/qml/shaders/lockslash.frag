#version 440
#extension GL_GOOGLE_include_directive : require
// How the Ryoku edition's lock screen ends: a katana is drawn from its
// scabbard, cuts the picture four times, and the pieces slip along their cuts
// and fall, leaves with them. The picture is `source`, the sword and its
// scabbard are `blade` (katana.frag); under it all is the desktop. Output is
// premultiplied.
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
    vec2 hit;       // px, the clock's middle
    float unit;
    float at;       // seconds
    vec4 accent;
    vec4 gold;
    vec4 shift;     // shift.glsl
};
#include "shift.glsl"
layout(binding = 1) uniform sampler2D source;
layout(binding = 2) uniform sampler2D blade;

#include "engrave.glsl"
#include "flora.glsl"

const float FALL = 2.32;
const float SWING = 0.34;   // one cut

vec2 dirOf(int n) { return n == 0 ? vec2(0.940, -0.342) : n == 1 ? vec2(0.899, 0.438) : n == 2 ? vec2(-0.259, 0.966) : vec2(0.616, 0.788); }
float offOf(int n) { return n == 0 ? 0.035 : n == 1 ? 0.060 : n == 2 ? -0.200 : -0.225; }
float timeOf(int n) { return n == 0 ? 1.02 : n == 1 ? 1.29 : n == 2 ? 1.54 : 1.77; }
float lineAt(vec2 q, int n) { vec2 d = dirOf(n); return dot(q, vec2(-d.y, d.x)) - offOf(n); }
vec2 rot(vec2 p, float a) { float c = cos(a), s = sin(a); return vec2(c * p.x - s * p.y, s * p.x + c * p.y); }

float glide(float x) { x = clamp(x, 0.0, 1.0); return x * x * x * (x * (x * 6.0 - 15.0) + 10.0); }

// The sword (row 0) or its scabbard (row 1): p in lengths of the sword from
// its pommel, y down.
vec4 steel(vec2 p, float row) {
    const float A = 0.2448;
    if (abs(p.y) > A * 0.245 || p.x < -0.008 || p.x > 1.03)
        return vec4(0.0);
    return texture(blade, vec2((p.x + 0.01) / 1.02, 0.5 + (p.y + (row - 0.5) * 0.5 * A) / A));
}

void main() {
    vec2 q = (qt_TexCoord0 * size - hit) / unit;
    float side = 0.5 * size.x / unit, head = -hit.y / unit, foot = (size.y - hit.y) / unit;
    float px = 1.0 / unit;
    vec4 o = vec4(0.0);

    // ── The pieces: every side of every cut; each knows where it is by now
    float fall = max(0.0, at - FALL);
    for (int m = 0; m < 16; m++) {
        vec4 sgn = vec4(mod(float(m), 2.0), mod(floor(float(m) / 2.0), 2.0), mod(floor(float(m) / 4.0), 2.0), mod(floor(float(m) / 8.0), 2.0)) * 2.0 - 1.0;
        vec2 d = vec2(0.0), mid = vec2(0.0);
        bool here = true;
        for (int n = 0; n < 4; n++) {
            float g = n == 0 ? sgn.x : n == 1 ? sgn.y : n == 2 ? sgn.z : sgn.w;
            vec2 v = dirOf(n), nn = vec2(-v.y, v.x);
            float since = at - timeOf(n) - SWING * 0.5;
            // Not cut yet: only the piece's one half stands for both.
            if (since <= 0.0 && g < 0.0)
                here = false;
            float open = smoothstep(0.0, 0.34, since);
            d += (nn * 0.0030 + v * 0.0065) * g * open;
            mid += nn * g * 0.19;
        }
        if (!here)
            continue;
        float rnd = eHash(vec2(float(m), 3.0)), rnd2 = eHash(vec2(float(m), 11.0));
        // The lower ones go first.
        float a = max(0.0, fall - 0.10 * rnd - 0.20 * clamp(0.5 - mid.y, 0.0, 1.0));
        float ease = a * a * (3.0 - 2.0 * min(a, 1.0));
        d += vec2(mid.x * 0.42 * ease + (rnd2 - 0.5) * 0.10 * ease, 1.42 * a * a);
        float turn_ = (rnd - 0.5 + mid.x * 0.8) * 0.75 * ease;
        vec2 p = rot(q - mid - d, -turn_) + mid;
        // Nothing of the desktop shows at the screen's edge before they fall.
        float past = 0.05 * step(ease, 0.0);
        if (abs(p.x) > side + past || p.y < head - past || p.y > foot + past)
            continue;
        float rim = 1e3, heat = 0.0;
        for (int n = 0; n < 4; n++) {
            float g = n == 0 ? sgn.x : n == 1 ? sgn.y : n == 2 ? sgn.z : sgn.w;
            float since = at - timeOf(n) - SWING * 0.5;
            if (since <= 0.0)
                continue;
            float l = lineAt(p, n) * g * unit;
            rim = min(rim, l);
            heat += exp(-max(l, 0.0) * 0.22) * exp(-since * 2.6);
        }
        float in_ = clamp(rim + 0.5, 0.0, 1.0);
        if (in_ <= 0.0)
            continue;
        vec3 c = texture(source, (p * unit + hit) / size).rgb;
        c = c * (1.0 - 0.25 * min(ease, 1.0)) + mix(accent.rgb, shifted(vec3(1.0, 0.9, 0.8), shift), 0.45) * heat * 0.85;
        c = mix(c, gold.rgb, exp(-rim * 0.8) * 0.55);
        float gone = smoothstep(0.72, 1.12, fall);
        vec4 piece = vec4(c, 1.0) * in_ * (1.0 - gone);
        o = piece + o * (1.0 - piece.a);
    }

    // ── Leaves shaken loose, whirling down in front
    if (fall > 0.0) {
        for (int n = 0; n < 22; n++) {
            float f = float(n), h = eHash(vec2(f, 1.0)), h2 = eHash(vec2(f, 5.0)), h3 = eHash(vec2(f, 9.0));
            float a = max(0.0, fall - 0.35 * h3);
            vec2 at_ = vec2((h - 0.5) * 2.0 * side, mix(head, foot * 0.4, h2));
            at_ += vec2((h - 0.5) * 1.1 * (1.0 - exp(-2.2 * a)) + 0.045 * sin(a * (5.0 + 4.0 * h) + f), -0.26 * a + 0.72 * a * a * (0.6 + 0.6 * h3));
            float R = (0.011 + 0.017 * h2) * unit;
            vec2 l = (q - at_) * unit;
            if (dot(l, l) > R * R * 2.2)
                continue;
            l = turn(l, a * (3.0 + 5.0 * h) * (h2 > 0.5 ? 1.0 : -1.0) + f);
            l.x /= 0.30 + 0.70 * abs(cos(a * (4.0 + 3.0 * h3) + f));
            vec3 c = mix(mix(accent.rgb, shifted(vec3(0.95, 0.35, 0.12), shift), h), vec3(0.98, 0.70, 0.28), step(0.72, h3));
            c *= (0.78 + 0.34 * eNoise(l * 0.35 + f)) * (1.0 - 0.35 * veins(l));
            float k = clamp(0.5 - acer(l, R), 0.0, 1.0) * smoothstep(0.0, 0.10, a) * (1.0 - smoothstep(0.85, 1.12, fall));
            o = over(o, c, k);
        }
    }

    // ── The way of each cut: white heat, a wake of dry ink, sparks
    for (int n = 0; n < 4; n++) {
        float since = at - timeOf(n);
        if (since <= 0.0 || since > 1.1)
            continue;
        float way = n == 1 || n == 3 ? -1.0 : 1.0, span = side * 1.18;
        vec2 v = dirOf(n) * way, nn = vec2(-v.y, v.x);
        float along = dot(q, v), l = lineAt(q, n) * way;
        float reach = mix(-span, span, glide(since / SWING));
        // How long ago the point passed here.
        float x = clamp(along / span * 0.5 + 0.5, 0.0, 1.0);
        float passed = since - SWING * (x < 0.5 ? 0.18 + 0.64 * x : 0.18 + 0.64 * x);
        float body = smoothstep(reach + 0.01, reach - 0.09, along);
        float cool = exp(-max(passed, 0.0) * 7.5);
        float bow = 1.0 - 0.75 * sq(abs(along) / span);
        float wide = 0.0105 * bow * cool;
        float hot = smoothstep(wide + 1.5 * px, wide * 0.35, abs(l)) * body * smoothstep(0.02, 0.25, cool);
        // The wake: hairs of a dry brush on the side the sword came from.
        float back = -l;
        float hair = eNoise(vec2(along * 2.6 - since * 0.8, back * 210.0)) * 0.65 + eNoise(vec2(along * 7.0, back * 520.0)) * 0.35;
        float depth = 0.105 * bow * (0.35 + 0.65 * smoothstep(0.0, 0.25, since));
        float wake = smoothstep(0.40, 0.74, hair + 0.22 * (1.0 - back / depth)) * smoothstep(0.0, 0.004, back) * smoothstep(depth, 0.0, back) * body * exp(-max(passed, 0.0) * 4.6);
        o = over(o, mix(accent.rgb, shifted(vec3(1.0, 0.86, 0.72), shift), exp(-max(back, 0.0) * 60.0)), wake * 0.62);
        o += vec4(mix(accent.rgb, shifted(vec3(1.0, 0.72, 0.50), shift), cool * 0.6), 0.35) * exp(-abs(l) * 46.0) * body * cool * 0.62;
        o = mix(o, vec4(1.0, 0.98, 0.94, 1.0), hot);
        for (int j = 0; j < 16; j++) {
            float f = float(j) + float(n) * 31.0, h = eHash(vec2(f, 2.0)), h2 = eHash(vec2(f, 6.0)), h3 = eHash(vec2(f, 8.0));
            float where_ = (float(j) + h) / 16.0;
            float a = since - SWING * (0.18 + 0.64 * where_);
            if (a <= 0.0 || a > 0.55)
                continue;
            float slow = (1.0 - exp(-a * 5.0)) / 5.0;
            vec2 vel = v * (1.1 + 1.6 * h2) + nn * (h3 - 0.5) * 2.6;
            vec2 at_ = nn * offOf(n) * way + v * mix(-span, span, where_) + vel * slow + vec2(0.0, 0.85 * a * a);
            vec2 dir = normalize(vel * exp(-a * 5.0) + vec2(0.0, 1.7 * a) + 1e-4), m = q - at_;
            float al = dot(m, dir), ac = dot(m, vec2(-dir.y, dir.x));
            float len = 0.004 + 0.030 * exp(-a * 5.0);
            float s = exp(-sq(ac * unit / 1.25)) * smoothstep(-len, 0.0, al) * smoothstep(0.003, 0.0, al);
            s += exp(-dot(m, m) * unit * unit * 0.025) * 0.30;
            o += vec4(mix(vec3(1.0, 0.42, 0.14), vec3(1.0, 0.95, 0.80), exp(-a * 7.0)), 0.6) * s * (1.0 - a / 0.55);
        }
    }

    // ── Drawn: it comes in sheathed, the scabbard slides away to the right
    float shown = smoothstep(0.0, 0.22, at) * (1.0 - smoothstep(0.93, 1.07, at));
    if (shown > 0.0) {
        float len = 1.16;
        float in_ = 1.0 - pow(1.0 - clamp(at / 0.55, 0.0, 1.0), 3.0);
        float lift = glide((at - 0.84) / 0.24);
        vec2 p = rot(q - vec2(-0.02 - 0.05 * (1.0 - in_), 0.02 + 0.05 * lift), 0.26 + 0.05 * (1.0 - in_) + 0.35 * lift) / len + vec2(0.5, 0.0);
        // The room darkens, and a stroke of ink lies behind.
        o = mix(o, vec4(0.0, 0.0, 0.0, 1.0), 0.42 * shown);
        float hair = eNoise(vec2(p.x * 3.2, p.y * 150.0)) * 0.6 + eNoise(vec2(p.x * 9.0, p.y * 420.0)) * 0.4;
        float run = mix(-0.2, 1.35, glide(at / 0.42));
        float ink = smoothstep(0.30, 0.62, hair + 0.55 - 5.0 * abs(p.y) - 0.35 * smoothstep(0.7, 1.2, p.x)) * smoothstep(run, run - 0.16, p.x) * smoothstep(-0.14, -0.02, p.x);
        o = mix(o, vec4(0.0, 0.0, 0.0, 1.0), ink * 0.78 * shown);
        float off = 0.98 * glide((at - 0.26) / 0.60);
        vec4 k = steel(p, 0.0);
        // Light runs down the steel behind the scabbard's mouth.
        float mouth = 0.262 + off;
        k.rgb += k.a * vec3(1.0) * (exp(-sq((p.x - mouth + 0.05) * 13.0)) * 0.55 * step(0.02, off) + exp(-sq((p.x - mix(0.2, 1.3, (at - 0.62) / 0.34)) * 17.0)) * 0.7) * step(0.285, p.x);
        o = min(k, vec4(1.0)) * shown + o * (1.0 - k.a * shown);
        k = steel(p - vec2(off, 0.0), 1.0) * (1.0 - smoothstep(0.55, 0.98, off)) * shown;
        o = k + o * (1.0 - k.a);
        // A star of light at the point once it is bare.
        vec2 s = (q - (rot(vec2(0.495, -0.0245) * len, -(0.26 + 0.35 * lift)) + vec2(-0.02, 0.02 + 0.05 * lift))) * unit;
        float g = smoothstep(0.74, 0.85, at) * (1.0 - smoothstep(0.87, 1.02, at));
        o += vec4(1.0, 0.97, 0.92, 0.9) * g * (exp(-abs(s.y) * 0.55) * exp(-abs(s.x) / (0.075 * unit)) + exp(-abs(s.x) * 0.55) * exp(-abs(s.y) / (0.050 * unit)) + exp(-length(s) * 0.075) * 0.6);
    }

    // ── Swung: the point runs along the cut, the wrist turning; the shutter
    // stays open a moment, as a film's does
    for (int n = 0; n < 4; n++) {
        float since = at - timeOf(n);
        if (since <= 0.0 || since > SWING + 0.05)
            continue;
        float way = n == 1 || n == 3 ? -1.0 : 1.0, span = side * 1.18;
        vec2 v = dirOf(n) * way, base = vec2(-dirOf(n).y, dirOf(n).x) * offOf(n);
        float lie = atan(v.y, v.x);
        vec4 sum = vec4(0.0);
        float w = 0.0;
        for (int j = 0; j < 12; j++) {
            float f = float(j), u = glide((since - (f + eHash(gl_FragCoord.xy + 7.0 * at)) * 0.00095) / SWING);
            vec2 tip = base + v * mix(-span, span, u) + vec2(v.y, -v.x) * -0.004;
            float a = lie - mix(1.45, 0.50, u);
            vec2 p = rot(q - tip, -a) / 1.12 + vec2(0.992, -0.0245);
            float weight = 1.0 - f / 14.0;
            sum += steel(p, 0.0) * weight;
            w += weight;
        }
        sum /= w;
        sum *= smoothstep(0.0, 0.03, since) * (1.0 - smoothstep(SWING - 0.02, SWING + 0.05, since));
        sum.rgb += sum.a * vec3(0.10);
        o = sum + o * (1.0 - sum.a);
    }
    fragColor = clamp(o, 0.0, 1.0) * qt_Opacity;
}
