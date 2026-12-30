#version 440
#extension GL_GOOGLE_include_directive : require
// How the dock comes and goes when it hides by itself, on any edge of the
// screen. Ice: icicles grow from the edge and freeze together into the plate;
// leaving, it cracks from where the pointer was and the pieces drop off the
// edge. Ink: it wells up from the edge, and leaving, the picture turns to ink
// that runs off. The whole dock with its icons is `source`. Drawn only while
// it moves. Premultiplied.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;      // the whole item, px
    float side;     // 0 bottom, 1 top, 2 left, 3 right
    float wide;     // room at either end of the plate, px
    float outer;    // room over it, away from the screen's edge
    float gap;      // from the plate to the screen's edge
    float come;     // 0..1
    float go;       // 0..1
    float leaving;  // 1 while it goes
    float kind;     // 0 ice, 1 ink
    float seed;
    float at;       // where the pointer was, px along the plate
    float day;
    vec4 accent;
    vec4 ink;
    vec4 shift;     // shift.glsl
};
layout(binding = 1) uniform sampler2D source;
#include "shift.glsl"

float hash1(vec2 p) {
    vec3 q = fract(vec3(p.xyx) * 0.1031);
    q += dot(q, q.yzx + 33.33);
    return fract((q.x + q.y) * q.z);
}
float noise(vec2 p) {
    vec2 i = floor(p), f = fract(p), u = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash1(i), hash1(i + vec2(1.0, 0.0)), u.x),
               mix(hash1(i + vec2(0.0, 1.0)), hash1(i + vec2(1.0, 1.0)), u.x), u.y);
}
float ramp(float a, float b, float x) { return clamp((x - a) / (b - a), 0.0, 1.0); }
float soft(float a, float b, float x) { x = ramp(a, b, x); return x * x * (3.0 - 2.0 * x); }
float out3(float x) { x = 1.0 - clamp(x, 0.0, 1.0); return 1.0 - x * x * x; }

vec2 span;  // length and depth of the plate
// The picture at p: px along the plate, px from its outer rim to the edge.
vec4 pic(vec2 p) {
    vec2 all = span + vec2(2.0 * wide, outer + gap), q = (p + vec2(wide, outer)) / all;
    if (q.x < 0.0 || q.y < 0.0 || q.x > 1.0 || q.y > 1.0) return vec4(0.0);
    vec2 uv = side < 0.5 ? q : side < 1.5 ? vec2(q.x, 1.0 - q.y) : side < 2.5 ? vec2(1.0 - q.y, q.x) : vec2(q.y, q.x);
    return texture(source, uv);
}
// The plate drawn out to the edge of the screen: inside is negative.
float slab(vec2 p, float foot) {
    float end = span.x * 0.5 - abs(p.x - span.x * 0.5);
    return max(max(-end, p.y - foot), max(-p.y, (13.0 - (end + p.y)) * 0.70710678));
}

// ── Ice that breaks
const float CELL = 25.0;
vec2 heart(vec2 id, float tall) {
    return vec2((id.x + 0.14 + 0.72 * hash1(id + seed)) * CELL, (id.y + 0.14 + 0.72 * hash1(id + seed + 41.0)) * tall);
}
// To whom q belongs, and how far it is from the nearest crack.
vec3 piece(vec2 q, float tall) {
    vec2 i = vec2(floor(q.x / CELL), clamp(floor(q.y / tall), 0.0, 2.0)), best = i;
    float a = 1e6, b = 1e6;
    for (int y = 0; y < 3; y++) for (int x = -2; x <= 2; x++) {
        vec2 id = vec2(i.x + float(x), float(y)), v = heart(id, tall) - q;
        float d = dot(v, v);
        if (d < a) { b = a; a = d; best = id; } else if (d < b) b = d;
    }
    return vec3(best, (sqrt(b) - sqrt(a)) * 0.5);
}
vec4 broken(vec2 p, vec3 cold) {
    float tall = span.y / 3.0, far = max(at, span.x - at) + 1.0;
    vec4 o = vec4(0.0);
    float home = floor(p.x / CELL);
    for (int y = 0; y < 3; y++) for (int x = -2; x <= 2; x++) {
        vec2 id = vec2(home + float(x), float(y)), c = heart(id, tall);
        float h = hash1(id + seed + 7.0), h2 = hash1(id + seed + 19.0);
        // The blow runs out from the pointer; the foot lets go first.
        float start = 0.16 + 0.26 * abs(c.x - at) / far + 0.10 * (2.0 - id.y) / 2.0 + 0.10 * h;
        float t = max(0.0, go - start) / 0.38;
        vec2 off = vec2((h2 - 0.5) * 34.0 * min(t, 1.2), -10.0 * h * sin(min(t * 2.6, 3.1416)) + (span.y + gap + 34.0) * t * t);
        float a = (h - 0.5) * 3.4 * t, cs = cos(a), sn = sin(a);
        vec2 r = p - c - off;
        // Turning about its own length as well, it grows thin.
        float turn_ = max(0.30, abs(cos(t * (1.2 + 2.2 * h2))));
        r = vec2(cs * r.x + sn * r.y, cs * r.y - sn * r.x);
        r.x /= mix(1.0, turn_, step(0.001, t));
        vec2 q = c + r;
        vec3 own = piece(q, tall);
        if (own.x != id.x || own.y != id.y) continue;
        vec4 k = pic(q);
        if (k.a <= 0.0 && o.a > 0.0) continue;
        float split = soft(0.0, 0.10, go - 0.30 * abs(c.x - at) / far), open = min(1.0, t * 6.0);
        k *= 1.0 - open * (1.0 - clamp(own.z + 0.2, 0.0, 1.0));
        // Cracks light up, then each face catches the light as it turns.
        float line = exp(-own.z * 1.5);
        k.rgb = mix(k.rgb, k.rgb * (0.72 + 0.7 * h) + cold * 0.10 * k.a, 0.75 * open);
        k.rgb += (vec3(0.55) + 0.45 * cold) * line * split * (0.95 - 0.35 * open) * k.a;
        k.rgb += cold * pow(abs(sin(t * 3.0 + h * 6.0)), 10.0) * 0.45 * open * k.a;
        o = k + o * (1.0 - k.a);
    }
    // Fine dust thrown up by the blow.
    vec2 cell = vec2(11.0, 13.0);
    float w = go * 1.35, rise = 30.0 * sin(min(w * 2.4, 3.1416)) - 60.0 * w * w;
    vec2 g = p + vec2(0.0, rise), i = floor(g / cell), f = (g / cell - i - 0.2 - 0.6 * vec2(hash1(i + 3.0), hash1(i + 8.0))) * cell;
    float ends = step(0.0, p.x) * step(p.x, span.x);
    float dust = step(0.74, hash1(i + seed)) * clamp(1.6 - abs(f.x) - abs(f.y) + hash1(i + 5.0), 0.0, 1.0);
    dust *= soft(0.12, 0.3, go - 0.24 * abs(p.x - at) / far) * (1.0 - soft(0.45, 0.85, go)) * soft(-outer, -4.0, p.y) * ends;
    o = o * (1.0 - dust) + vec4(mix(vec3(1.0), cold, 0.3), 1.0) * dust * 0.9;
    return o;
}

// ── Ice that grows
// Height of the icicles standing on the edge at column x, 0..1, and which
// way the face there looks.
vec2 spike(float x) {
    float ax = abs(x - span.x * 0.5), most = 0.0, face = 1.0;
    for (int n = 0; n < 3; n++) {
        float s = n == 0 ? 30.0 : n == 1 ? 17.0 : 8.0, g = ax / s + float(n) * 7.3 + seed, i = floor(g), f = fract(g);
        float h = hash1(vec2(i, 11.0 + float(n))), mid = 0.34 + 0.32 * hash1(vec2(i, 17.0));
        float tip = f < mid ? f / mid : (1.0 - f) / (1.0 - mid);
        tip = pow(tip, 1.25) * (0.45 + 0.55 * h) * (n == 0 ? 1.0 : n == 1 ? 0.72 : 0.42);
        if (tip > most) { most = tip; face = f < mid ? 1.0 : 0.0; }
    }
    return vec2(most, face);
}
vec4 grown(vec2 p, vec3 cold) {
    float whole = span.y + gap, away_ = abs(p.x - span.x * 0.5) / (span.x * 0.5);
    float late = 0.24 * away_, up = out3((come - late) / 0.44), fill = soft(0.20 + late, 0.62 + late, come);
    vec2 s = spike(p.x);
    // Tips stand over the rim for a moment, and draw back into it.
    float tall = whole * (0.10 + 1.18 * s.x) * up, floor_ = (whole + 6.0) * fill;
    float top = whole - max(tall * (1.0 - 0.45 * soft(0.62 + late * 0.6, 0.92, come)), floor_);
    float foot = mix(whole + 2.0, span.y, soft(0.58, 0.90, come));
    float d = max(top - p.y, p.y - foot), end = span.x * 0.5 - abs(p.x - span.x * 0.5);
    d = max(d, -end);
    if (p.y > -4.0) d = max(d, (13.0 * fill - (end + p.y)) * 0.70710678);
    float steep = abs(spike(p.x + 1.0).x - s.x) * whole * up * (1.0 - fill);
    float n = d / sqrt(1.0 + min(steep * steep, 60.0)), body = clamp(0.5 - n, 0.0, 1.0);
    // The picture clears from the middle out, behind a line of light.
    float wave = come * 1.62 - 0.60 - 0.58 * away_ + 0.10 * (noise(p * 0.09 + seed) - 0.5), clear = soft(0.0, 0.16, wave);
    float grain = noise(p * vec2(0.55, 0.10) + seed) * 0.6 + noise(p * 0.3) * 0.4, deep = max(-n, 0.0);
    vec3 ice = cold * (0.13 + 0.17 * s.y * (1.0 - 0.6 * fill) + 0.15 * grain + 0.45 * exp(-deep / 2.2));
    ice = mix(ice, vec3(0.86, 0.94, 1.0) * (0.72 + 0.28 * grain), 0.65 * day);
    float a = body * (0.90 - 0.18 * exp(-deep / 5.0));
    vec4 o = vec4(ice * a, a);
    o.rgb += vec3(0.95, 0.99, 1.0) * exp(-abs(n + 0.9) / 0.7) * 0.55 * body;
    vec4 k = pic(p);
    // Tips over the rim stay ice until they are gone.
    o = mix(o * (1.0 - soft(0.80, 1.0, come)), k, clear);
    o.rgb += (cold * 0.6 + 0.35) * exp(-abs(wave - 0.05) / 0.045) * 0.55 * max(k.a, 0.0) * body;
    return o;
}

// ── Ink
// Rounded drops along the plate, 0..1.
float drops(float x, float w, float salt) {
    float ax = abs(x - span.x * 0.5) / w + seed * 3.0, i = floor(ax), f = ax - i, most = 0.0;
    for (int n = -1; n <= 1; n++) {
        float h = hash1(vec2(i + float(n), salt)), wide_ = 0.30 + 0.20 * h, u = (f - 0.5 - float(n) - (h - 0.5) * 0.5) / wide_;
        most = max(most, (0.30 + 0.70 * h) * sqrt(max(0.0, 1.0 - u * u)));
    }
    return most;
}
// The drops it leaves behind, each a round head under a long thin tail, let
// go one after another: a distance.
float torn(vec2 p, float t, float whole) {
    float ax = abs(p.x - span.x * 0.5), d = 1e3;
    for (int k = 0; k < 2; k++) {
        float w = k == 0 ? 37.0 : 23.0, i = floor(ax / w);
        for (int n = -1; n <= 1; n++) {
            vec2 id = vec2(i + float(n), seed + float(k) * 9.0);
            float h = hash1(id), h2 = hash1(id + 60.0), r = (k == 0 ? 4.0 + 4.6 * h : 1.8 + 2.4 * h);
            float x = (id.x + 0.5 + (hash1(id + 30.0) - 0.5) * 0.5) * w;
            if (id.x < 0.0 || x > span.x * 0.5 - 12.0 || h2 < 0.12) continue;
            // It clings, stretches, then drops.
            float u = max(0.0, t - 0.10 - 0.42 * h2) / 0.48;
            float y = 10.0 + 26.0 * hash1(id + 90.0) + 7.0 * t + (whole + 60.0) * u * u;
            float tail = (12.0 + 34.0 * h) * (0.55 + 0.9 * min(u, 1.0));
            vec2 q = vec2(ax - x, p.y - y);
            float up = clamp(-q.y / tail, 0.0, 1.0);
            float thin = r * (1.0 - up) * (1.0 - up) * 0.92 + 0.5 * (1.0 - up);
            float drop = q.y > 0.0 ? length(q) - r : max(abs(q.x) - thin * smoothstep(-tail, 0.0, q.y) - r * 0.08 * (1.0 - up), -q.y - tail);
            d = min(d, drop);
        }
    }
    return d;
}
float smin(float a, float b, float k) {
    float h = clamp(0.5 + 0.5 * (b - a) / k, 0.0, 1.0);
    return mix(b, a, h) - k * h * (1.0 - h);
}
// Wet paper takes it unevenly.
float soak(vec2 p) {
    p = vec2(0.80 * p.x - 0.60 * p.y, 0.60 * p.x + 0.80 * p.y);
    return noise(p * 0.052 + seed) * 0.62 + noise(p.yx * 0.125 + seed) * 0.28 + noise(p * 0.31) * 0.10;
}
vec4 wetted(vec2 p, vec3 red) {
    float whole = span.y + gap, ax = abs(p.x - span.x * 0.5), away_ = ax / (span.x * 0.5);
    float n, turned;
    float slow = noise(vec2(ax * 0.045, 9.0 + seed));
    if (leaving > 0.5) {
        // It soaks from the pointer out, sags over the gap, then drains.
        float far = max(at, span.x - at) + 1.0;
        turned = 1.0 - soft(0.0, 0.13, go * 0.95 - 0.27 * abs(p.x - at) / far - 0.13 * soak(p));
        float run = ramp(0.14, 0.52, go - 0.12 * slow), foot = span.y + (gap + 26.0) * run * run * (0.55 + 0.75 * drops(p.x, 21.0, 5.0));
        float fall = ramp(0.24, 1.0, go);
        // The top lets go in slow folds; what clung to it follows in drops.
        float sink = pow(ramp(0.0, 0.74, fall), 1.8);
        float folds = (noise(vec2(ax * 0.024, 4.0 + seed)) * 0.7 + noise(vec2(ax * 0.075, 6.0 + seed)) * 0.3) * 58.0 * soft(0.0, 0.4, fall);
        float top = -2.0 + (whole + 62.0) * sink - folds * (1.0 - 0.4 * sink);
        n = max(top - p.y, slab(vec2(p.x, max(p.y, top > 0.0 ? 14.0 : 0.0)), foot));
        if (fall > 0.0) {
            float left = max(torn(p, fall, whole), slab(vec2(p.x, max(p.y, 14.0)), whole + 30.0));
            n = max(smin(n, left, 9.0 * soft(0.0, 0.2, fall) + 0.01), 1.0 - p.y);
        }
        if (fall <= 0.0) n = slab(p, foot);
    } else {
        // It wells up in the middle and spreads to the ends.
        float late = 0.26 * away_, up = out3((come - late - 0.06 * slow) / 0.50);
        float swell = (drops(p.x, 33.0, 5.0) * 13.0 + drops(p.x, 104.0, 12.0) * 26.0) * sin(3.1416 * clamp(up, 0.0, 1.0)) + 5.0 * (noise(vec2(ax * 0.10 - come * 4.0, 3.0)) - 0.5) * (1.0 - up);
        float top = whole + 4.0 - (whole + 5.0) * up - swell;
        float foot = mix(whole + 2.0, span.y, soft(0.52, 0.86, come + 0.10 * (drops(p.x, 21.0, 6.0) - 0.5)));
        n = max(max(top - p.y, p.y - foot), ax - span.x * 0.5);
        if (p.y > -4.0) n = max(n, (13.0 * up - (span.x * 0.5 - ax + p.y)) * 0.70710678);
        turned = soft(0.0, 0.20, come * 1.62 - 0.58 - 0.56 * away_ - 0.17 * soak(p));
    }
    float body = clamp(0.5 - n, 0.0, 1.0), deep = max(-n, 0.0);
    vec4 k = pic(p);
    // Black, a thin red skin, and one long gloss under it.
    vec3 col = mix(vec3(0.012, 0.009, 0.010), vec3(0.055, 0.035, 0.035), noise(vec2(p.x * 0.03, p.y * 0.14 - (go + come) * 5.0)));
    col += red * exp(-abs(n + 1.1) / 0.8) * (0.85 - 0.35 * leaving) + ink.rgb * exp(-abs(deep - 5.5) / 1.1) * 0.20;
    vec4 o = vec4(col * body, body);
    // The picture bleeds as it is taken: pulled along by the ink.
    vec4 soaked = leaving > 0.5 ? pic(p - vec2(0.0, 12.0 * (1.0 - turned) * noise(vec2(p.x * 0.2, seed)))) : k;
    // On the soaked line a red edge, as on wet paper.
    float line = turned * (1.0 - turned) * 4.0;
    vec4 c = mix(o, soaked * (leaving > 0.5 ? max(body, step(go, 0.15)) : 1.0), turned);
    c.rgb = mix(c.rgb, red * c.a, 0.26 * line * k.a);
    return c;
}

void main() {
    vec2 uv = qt_TexCoord0, p, all;
    if (side < 1.5) { all = size; p = vec2(uv.x, side < 0.5 ? uv.y : 1.0 - uv.y); }
    else { all = size.yx; p = vec2(uv.y, side < 2.5 ? 1.0 - uv.x : uv.x); }
    span = all - vec2(2.0 * wide, outer + gap);
    p = p * all - vec2(wide, outer);
    vec3 cold = shifted(vec3(0.62, 0.90, 1.0), shift);
    vec4 o;
    if (kind > 0.5) o = wetted(p, accent.rgb);
    else o = leaving > 0.5 ? broken(p, cold) : grown(p, cold);
    o.rgb = min(o.rgb, vec3(o.a));
    fragColor = o * qt_Opacity;
}
