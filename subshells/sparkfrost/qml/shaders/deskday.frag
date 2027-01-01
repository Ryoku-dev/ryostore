#version 440
#extension GL_GOOGLE_include_directive : require
// The clock on the desktop, "Day": the bar's hour between its crescents, and
// under it the whole day on one line. Over the line stands its light, tallest
// at noon: an aurora, or the sun on an engraved sea. What has passed is lit.
#include "deskclock.glsl"

void main() {
    vec2 px = qt_TexCoord0 * size, p = px - vec2(290.0, 114.0);
    o = vec4(0.0);
    const float H = 66.0, X = 262.0, L = 102.0;
    float ax = abs(p.x), v = clamp(p.y / H, -1.0, 1.0), x = 152.0 + 20.0 * (1.0 - v * v), g = 40.0 * v / H, slant = sqrt(1.0 + g * g);
    float d = (ax - x) / slant, inside = in_(abs(p.y) - H * part(0.05, 0.50));
    // A shade of its own, for no wallpaper is dark everywhere.
    vec2 z1 = p / vec2(222.0, 82.0), z2 = (p - vec2(0.0, 156.0)) / vec2(176.0, 42.0);
    float lone = sq((p.y - L - 6.0) / 26.0);
    float bare_ = (1.0 - 0.74 * exp(-pow(dot(z1, z1), 1.5))) * (1.0 - 0.62 * exp(-pow(dot(z2, z2), 1.4))) * (1.0 - 0.56 * exp(-lone) * (1.0 - smoothstep(X * 0.80, X + 26.0, ax)));
    lay(deep.rgb, (1.0 - bare_) * smoothstep(0.0, 20.0, px.y) * part(0.0, 0.25));

    vec2 q = p - vec2(0.0, L);
    float hour = clamp(q.x / X * 0.5 + 0.5, 0.0, 1.0), here = (now * part(0.10, 0.75) * 2.0 - 1.0) * X;
    float noon = 0.5 * (span.x + span.y), wide = max(0.08, 0.36 * (span.y - span.x));
    float light = exp(-sq((hour - noon) / wide)), passing = wave(abs(q.x - here), 560.0), past = 1.0 - smoothstep(here - 3.0, here + 3.0, q.x);
    float within = 1.0 - smoothstep(X * 0.86, X + 6.0, ax);
    if (ink < 0.5) {
        // The aurora stands on the line and lies under it in still water.
        float tall = (26.0 + 62.0 * light) * mix(0.30, 1.0, smoothstep(-20.0, 90.0, here - q.x + 700.0 * part(0.70, 1.0))) * (1.0 + 0.45 * passing), below = step(0.0, q.y);
        vec2 s = vec2(q.x + below * 5.0 * (eNoise(vec2(q.x * 0.05, q.y * 0.6 - t * 0.5)) - 0.5), -abs(q.y) * mix(1.0, 2.6, below));
        vec3 c = curtain(s, 0.0, tall, 2.0, 0.6) + 0.45 * curtain(s * vec2(0.7, 1.0) + vec2(33.0, 0.0), 0.0, tall * 1.35, 3.0, 2.1);
        vec2 text_ = (p - vec2(0.0, 0.0)) / vec2(170.0, 62.0);
        c *= within * part(0.05, 0.30) * (1.0 + 1.8 * passing) * mix(0.34, 1.0, past) * mix(1.0, 0.30, below) * clear() * (1.0 - 0.65 * exp(-pow(dot(text_, text_), 2.0)));
        glow(c * 0.95);
    } else {
        vec2 s = q - vec2((noon * 2.0 - 1.0) * X, 0.0);
        float ray = 0.55 * light * clamp(1.0 + q.y / (10.0 + 30.0 * light), 0.0, 1.0);
        lay(lamp() * 0.75, swell(p * vec2(0.6, 1.0), 4.2, ray) * step(q.y, 0.0) * within * 0.8);
        glow(lamp() * vec3(0.26, 0.20, 0.18) * exp(-max(length(s) - 30.0, 0.0) / 22.0) * step(q.y, 0.0) * part(0.25, 0.90));
        if (q.y < 0.0) disc(s - vec2(0.0, 40.0 * (1.0 - part(0.20, 0.90))), 30.0, min(1.0, roll * 5.0));
        float shine = exp(-sq(s.x / 40.0));
        lay(mix(bone.rgb * 0.86, accent.rgb * 1.1, shine), swell(p, 4.6, (0.55 + 0.45 * passing - 0.024 * q.y) * part(0.0, 0.40) * (0.42 + 0.58 * exp(-sq(s.x / 130.0)))) * in_(max(-q.y, q.y - 20.0)) * within * mix(0.55, 0.95, past));
    }
    vec2 h = p / vec2(185.0, 70.0);
    falling(px, within * smoothstep(0.0, 30.0, px.y) * (1.0 - smoothstep(L - 14.0, L, p.y)) * (1.0 - 0.8 * exp(-pow(dot(h, h), 2.0))) * 0.9);

    // ── The crescents
    float tap = sqrt(max(0.0, 1.0 - v * v));
    glow(accent.rgb * (1.0 - smoothstep(H - 34.0, H + 4.0, abs(p.y))) * (exp(-abs(d) / 5.0) * 0.32 + exp(-abs(d) / 15.0) * 0.11) * part(0.10, 0.55));
    lay(mix(accent.rgb, vec3(1.0), 0.12), inside * line(d, 0.8 + 2.4 * tap));
    float n = (H - p.y) / (2.0 * H) * 30.0, k = clamp(floor(n), 0.0, 29.0), m = p.x < 0.0 ? k : 59.0 - k, five = step(mod(m + (p.x < 0.0 ? 0.0 : 1.0), 5.0), 0.5);
    float on = step(m + 0.5, minute * part(0.40, 0.92)), hot = spark(m);
    lay(markHue(on), line(abs(n - k - 0.5) * 2.0 * H / 30.0, 1.3 + 0.4 * five) * in_(max(6.0 - d, d - 12.0 - 5.0 * five)) * inside * mix(0.55, 1.0, on));
    glow(mix(accent.rgb, vec3(1.0), 0.55) * hot * exp(-sq((n - k - 0.5) * 2.0 * H / 30.0) / 4.0) * smoothstep(3.0, 6.0, d) * (1.0 - smoothstep(12.0, 22.0, d)) * inside);
    float half_ = minute < 30.0 ? minute / 30.0 : (60.0 - minute) / 30.0, my = H - half_ * 2.0 * H;
    bead(length(p - vec2((minute < 30.0 ? -1.0 : 1.0) * (152.0 + 20.0 * (1.0 - sq(my / H)) + 9.0), my)));
    lay(accent.rgb, line(d - 24.0, 1.0) * 0.45 * tap * inside);

    // ── The day
    float run = in_(max(ax - X, q.x + X - 2.0 * X * part(0.0, 0.50)));
    glow(gold.rgb * 0.22 * exp(-abs(q.y) / 3.0) * run * past);
    glow(mix(gold.rgb, vec3(1.0), 0.4) * passing * exp(-abs(q.y) / 5.0) * run);
    lay(gold.rgb, line(q.y, 1.5) * run * mix(0.45, 1.0, past));
    // Sunrise and sunset.
    for (int i = 0; i < 2; i++) {
        float at = ((i == 0 ? span.x : span.y) * 2.0 - 1.0) * X;
        lay(gold.rgb, in_(max(abs(q.x - at) - 0.7, abs(q.y) - 5.5)) * run * 0.9);
    }
    float cell = clamp(floor((q.x / X * 0.5 + 0.5) * 4.0 + 0.5), 0.0, 4.0), e = gem(q - vec2((cell / 2.0 - 1.0) * X, 0.0), 5.2);
    float to = in_(q.x + X - 8.0 - 2.0 * X * part(0.0, 0.50)) * min(1.0, roll * 8.0);
    lay(deep.rgb, in_(e) * to);
    lay(bone.rgb, line(e, 1.2) * to);
    vec2 s = q - vec2(here, 0.0);
    if (dot(s, s) < 900.0) {
        stand(s, 13.0 * part(0.05, 0.20));
        float a = length(s) > 0.5 ? atan(s.y, s.x) / 6.2831853 * 24.0 : 0.0;
        lay(gold.rgb, in_(length(vec2((fract(a) - 0.5) * 6.2831853 / 24.0 * 17.0, length(s) - 17.0 - 2.6 * jump())) - 0.8) * part(0.70, 0.95));
    }
    fragColor = o * qt_Opacity * min(1.0, roll * 12.0);
}
