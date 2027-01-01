#version 440
#extension GL_GOOGLE_include_directive : require
// The clock on the desktop, "Dial": the bar's two crescents closed round a
// window on the edition's own place.
#include "deskclock.glsl"

void main() {
    vec2 px = qt_TexCoord0 * size, p = px - vec2(200.0, 204.0);
    o = vec4(0.0);
    const float R = 150.0, lo = 0.42, hi = 2.72159;
    float r = length(p), lens = in_(r - (R - 9.0) * part(0.0, 0.42));
    // A ground for the marks, for no wallpaper is dark everywhere.
    lay(deep.rgb, 0.62 * part(0.0, 0.30) * (1.0 - smoothstep(R + 10.0, R + 40.0, r)));
    if (r < R) {
        // Quiet where the hour is read.
        vec2 q = (p - vec2(0.0, -2.0)) / vec2(128.0, 62.0);
        float calm = 1.0 - 0.88 * exp(-pow(dot(q, q), 2.0));
        moonly = up.y;
        if (ink < 0.5) {
            lay(lake(p, 92.0, 210.0, calm, vec2(-74.0, -48.0), 112.0), lens * 0.96);
        } else {
            lay(mix(deep.rgb + accent.rgb * 0.045, deep.rgb, clamp(0.5 + p.y / 300.0, 0.0, 1.0)), lens * 0.95);
            sea(p, 98.0, 29.0, 175.0, lens, 1.0);
            lay(gold.rgb, line(p.y - 98.0, 1.2) * lens);
        }
        falling(px, lens * calm);
    }
    lay(mix(accent.rgb, bone.rgb, 0.3), line(r - (R - 9.0) * part(0.0, 0.42), 1.0) * mix(1.0, 0.45, part(0.30, 0.60)));

    float a = r > 0.5 ? atan(p.x, -p.y) : 0.0, w = abs(a);
    float shut = lo + (hi - lo) * max(part(0.15, 0.70), 0.001), arc = smoothstep(lo - 0.004, lo + 0.004, w) * (1.0 - smoothstep(shut - 0.004, shut + 0.004, w));
    float u = clamp((w - lo) / (hi - lo), 0.0, 1.0), tap = sqrt(max(0.0, 1.0 - sq(u * 2.0 - 1.0))), d = r - R;
    float soft = smoothstep(lo - 0.10, lo + 0.30, w) * (1.0 - smoothstep(shut - 0.30, shut + 0.10, w));
    glow(accent.rgb * soft * (exp(-abs(d) / 5.0) * 0.32 + exp(-abs(d) / 16.0) * 0.10) * (d < 0.0 ? 0.75 : 1.0));
    lay(mix(accent.rgb, vec3(1.0), 0.12), arc * line(d, 0.8 + 2.2 * tap));
    // Sixty minutes, thirty a side, clockwise.
    float n = u * 30.0, k = clamp(floor(n), 0.0, 29.0), m = a > 0.0 ? k : 59.0 - k, five = step(mod(m + (a > 0.0 ? 0.0 : 1.0), 5.0), 0.5);
    float on = step(m + 0.5, minute * part(0.45, 0.95)), hot = spark(m);
    lay(markHue(on), line(abs(n - k - 0.5) / 30.0 * (hi - lo) * r, 1.2 + 0.5 * five) * in_(max(R + 7.0 - r, r - R - 13.0 - 5.0 * five)) * arc * mix(0.55, 1.0, on));
    glow(mix(accent.rgb, vec3(1.0), 0.55) * hot * exp(-sq((n - k - 0.5) / 30.0 * (hi - lo) * r) / 5.0) * smoothstep(R + 3.0, R + 7.0, r) * (1.0 - smoothstep(R + 12.0, R + 22.0, r)) * arc);
    float half_ = minute < 30.0 ? minute / 30.0 : (60.0 - minute) / 30.0, at = lo + half_ * (hi - lo);
    // A new minute rings outwards from the glass.
    glow(mix(accent.rgb, vec3(1.0), 0.3) * 0.55 * wave(abs(r - R + 9.0), 46.0) * smoothstep(R - 40.0, R - 9.0, r) * exp(-max(r - R, 0.0) / 14.0));
    bead(length(p - vec2((minute < 30.0 ? 1.0 : -1.0) * sin(at), -cos(at)) * (R + 10.0)));
    lay(accent.rgb, line(d - 24.0, 1.0) * smoothstep(lo + 0.12, lo + 0.4, w) * (1.0 - smoothstep(shut - 0.4, shut - 0.12, w)) * 0.45);
    vec2 s = vec2(abs(p.x), p.y);
    float ends = min(gem(s - vec2(sin(lo), -cos(lo)) * R, 4.4), gem(s - vec2(sin(hi), -cos(hi)) * R, 4.4));
    lay(mix(accent.rgb, vec3(1.0), 0.45), in_(ends) * part(0.10, 0.35));
    star(p - vec2(0.0, -R - 4.0 - 34.0 * (1.0 - part(0.0, 0.32))), 19.0 * part(0.0, 0.25) * (1.0 + 0.22 * jump()) + 0.01);
    float foot = gem(p - vec2(0.0, R + 2.0), 7.0);
    lay(gold.rgb, in_(foot) * part(0.60, 0.80));
    lay(deep.rgb, in_(foot + 2.4) * part(0.60, 0.80));
    fragColor = o * qt_Opacity * min(1.0, roll * 12.0);
}
