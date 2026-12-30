#version 440
#extension GL_GOOGLE_include_directive : require
// The bar's ice, in the editions of ice. A sheet of it lies under each end,
// split into planes that take the light each their own way; a frozen eave
// runs along the screen's edge with icicles hanging from it, and crystals
// stand on the snow at the foot. With `join` it belongs to the landscape
// (Landscape.qml): the sheets melt away into it instead of ending, the eave
// goes on over the whole bar, and small crystals stand by the clock too.
// Dark and quiet where words are. Premultiplied.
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
    vec2 ends;      // how far the left and the right one reach, px
    vec2 box;       // the clock's, x from and to
    float foot;     // where the snow lies, px
    float t;
    float strength; // 0..1.5
    float join;     // 0..1
    float ground;   // how much of the snow at the foot is drawn here, 0..1
    float melt;     // 0 hard frost .. 1 summer or rain: shorter, and dripping
    vec4 parts;     // sheet, icicles, crystals, and frost ferns, 0..1 each
    float bass;
    float beat;     // 0..1 as it runs, below 0 none
    vec4 paper;
    vec4 ink;
    vec4 accent;
    vec4 shift;     // shift.glsl
};
#include "shift.glsl"

#include "engrave.glsl"

const vec3 WHITE = vec3(0.95, 0.985, 1.0);
vec4 on(vec4 o, vec3 c, float a) { return vec4(c * a, a) + o * (1.0 - a); }

// A fern of frost from the origin along +x: a stem with side needles.
float fern(vec2 p, float len) {
    float u = p.x / len;
    if (u < -0.05 || u > 1.05) return 0.0;
    float y = abs(p.y - 1.6 * sin(p.x * 0.07)), v = clamp(1.0 - y * 1.1, 0.0, 1.0);
    float reach = 15.0 * (1.0 - u) * smoothstep(0.0, 0.12, u);
    float k = abs(fract((p.x - y * 0.75) / 5.0) - 0.5) * 5.0;
    v = max(v, clamp(1.0 - k * 1.5, 0.0, 1.0) * step(y, reach) * (1.0 - 0.6 * y / max(reach, 0.1)));
    return v * (1.0 - u * 0.6);
}

// A row of icicles, `cell` apart: laid over o. Each is a round rod of clear
// ice: dark in its core, a hard light down one side, a soft one thrown back
// on the other, rings where it froze in turns, and a drop at its tip.
vec4 icicles(vec4 o, vec2 p, float cell, float lo, float hi, float seed, float dim, vec3 deep, vec3 cold, float a) {
    float i = floor(p.x / cell);
    for (int n = -1; n <= 1; n++) {
        float c = i + float(n), r = eHash(vec2(c, seed)), r2 = eHash(vec2(c, seed + 4.0));
        if (r2 < 0.14) continue;
        float len = mix(lo, hi, r * r) * (1.0 - 0.45 * melt), w0 = cell * (0.13 + 0.07 * r2) * (0.70 + 0.45 * r);
        float u = clamp(p.y / len, 0.0, 1.0), dx = p.x - (c + 0.35 + 0.3 * eHash(vec2(c, seed + 9.0))) * cell;
        float w = w0 * (0.10 + 0.90 * pow(1.0 - u, 0.85)) + 0.22 * sin(p.y * 1.5 + r * 30.0) * (1.0 - u) + 2.0 * exp(-p.y / 1.5);
        float d = max(abs(dx) - w, p.y - len), in_ = clamp(0.5 - d, 0.0, 1.0);
        // The drop swells at the tip, lets go and falls.
        float turn_ = fract(t * (0.05 + 0.16 * melt) * (0.6 + r2) + r * 9.0), fall = max(0.0, turn_ - 0.8) / 0.2;
        vec2 q = vec2(dx, p.y - len - 0.6 - 26.0 * fall * fall);
        float drop = clamp(1.6 * smoothstep(0.1, 0.7, turn_) + 0.2 - length(q * vec2(1.0, 0.8)), 0.0, 1.0) * (1.0 - fall) * step(0.35, r2 * (0.6 + melt));
        o = on(o, WHITE, drop * a * 0.9);
        if (in_ <= 0.0) continue;
        float s = clamp(dx / max(w, 0.4), -1.0, 1.0);
        vec3 col = mix(cold * 0.62, deep, 0.80 * (1.0 - s * s));
        col += cold * 0.34 * smoothstep(0.25, 0.95, s);
        col = mix(col, WHITE, 0.92 * exp(-sq((s + 0.52) * 3.4)) * (0.65 + 0.35 * sin(p.y * 0.9 + r * 20.0)));
        col += cold * 0.16 * smoothstep(0.6, 1.0, sin(p.y * 2.1 + r * 11.0));
        // Light gathers toward the tip, and a gleam slides down now and then.
        col = mix(col, WHITE, 0.45 * u * u + 0.7 * exp(-sq((u - fract(t * 0.09 + r * 5.0) * 4.0) * 5.0)));
        o = on(o, deep * 0.5, clamp(1.7 - d, 0.0, 1.0) * (1.0 - in_) * 0.55 * a);
        o = on(o, col * dim, in_ * a);
    }
    return o;
}

// One crystal: a six-sided column, three of its faces to us, a cut tip.
// p from the middle of its foot, y up.
vec4 crystal(vec4 o, vec2 p, float w, float h, float lean, float seed, vec3 deep, vec3 cold, float a) {
    p.x -= p.y * lean;
    float tipAt = w * 0.30, side = p.x > tipAt ? w - tipAt : w + tipAt;
    float roof = h - abs(p.x - tipAt) / side * (p.x > tipAt ? 0.22 : 0.42) * h;
    float d = max(abs(p.x) - w, max(p.y - roof, -p.y)), in_ = clamp(0.5 - d, 0.0, 1.0);
    o = on(o, deep * 0.45, clamp(1.9 - d, 0.0, 1.0) * (1.0 - in_) * 0.6 * a * step(-1.0, p.y));
    if (in_ <= 0.0) return o;
    float up = clamp(p.y / h, 0.0, 1.0), face = p.x < -w * 0.34 ? 0.0 : (p.x < w * 0.42 ? 1.0 : 2.0);
    float lit = face < 0.5 ? 0.44 : (face < 1.5 ? 0.86 : 0.20);
    vec3 col = mix(deep, cold, lit * (0.50 + 0.50 * up));
    // Depth: faults that cross it, seen through the front face.
    float fault = smoothstep(0.80, 1.0, sin(p.y * 0.55 + p.x * 0.9 + seed * 17.0) * 0.6 + sin(p.y * 0.23 - p.x * 1.3 + seed * 5.0) * 0.4);
    col = mix(col, WHITE, fault * 0.30 * smoothstep(1.8, 3.0, w) * step(0.5, face) * step(face, 1.5));
    // The roof takes the light.
    float cut_ = step(h * 0.80 - abs(p.x - tipAt) * 1.1, p.y);
    col = mix(col, WHITE, 0.42 * cut_ * step(face, 1.5));
    float e1 = clamp(1.0 - abs(p.x + w * 0.34) * 1.3, 0.0, 1.0), e2 = clamp(1.0 - abs(p.x - w * 0.42) * 1.3, 0.0, 1.0);
    float rim = clamp(1.0 - abs(d + 0.6), 0.0, 1.0);
    float shine = exp(-sq((up - fract(t * 0.10 + seed) * 2.2) * 5.0));
    col = mix(col, WHITE, clamp(0.65 * e1 + 0.35 * e2 + 0.55 * rim + 0.6 * shine * step(0.5, face) * step(face, 1.5), 0.0, 1.0));
    // Snow blown against its foot.
    col = mix(col, WHITE, 0.6 * smoothstep(3.0, 0.0, p.y));
    return on(o, col, in_ * a);
}
// A stand of them about x = 0; `k` its height. The same seen from either side.
vec4 stand(vec4 o, vec2 p, float k, vec3 deep, vec3 cold, float a) {
    if (abs(p.x) > 34.0 || a < 0.01) return o;
    o.rgb += accent.rgb * 0.20 * (0.8 + bass) * a * k * exp(-length(p * vec2(0.8, 0.8) - vec2(0.0, 9.0 * k)) / 12.0);
    o = crystal(o, p - vec2(-12.5, 0.0), 2.3, 14.0 * k, -0.34, 0.11, deep, cold, a);
    o = crystal(o, p - vec2(12.0, 0.0), 2.5, 16.0 * k, 0.30, 0.37, deep, cold, a);
    o = crystal(o, p - vec2(-6.0, 0.0), 3.2, 25.0 * k, -0.15, 0.62, deep, cold, a);
    o = crystal(o, p - vec2(6.6, 0.0), 3.0, 21.0 * k, 0.17, 0.83, deep, cold, a);
    o = crystal(o, p - vec2(0.4, 0.0), 4.0, 33.0 * k, 0.02, 0.29, deep, cold, a);
    o = crystal(o, p - vec2(-9.4, 0.0), 2.0, 9.0 * k, -0.42, 0.51, deep, cold, a);
    return crystal(o, p - vec2(9.6, 0.0), 1.8, 8.0 * k, 0.44, 0.93, deep, cold, a);
}

void main() {
    vec2 px = qt_TexCoord0 * size;
    bool left = px.x < size.x * 0.5;
    float x = left ? px.x : size.x - px.x, W = left ? ends.x : ends.y, y = px.y;
    if (strength < 0.01 || W < 40.0 || (join < 0.01 && x > W + 60.0)) { fragColor = vec4(0.0); return; }
    float s = min(strength, 1.0), more = max(strength, 1.0);
    float clock_ = left ? box.x - px.x : px.x - box.y;  // px short of the clock
    // The sheet is the theme's own colour, so it is one with the landscape;
    // icicles and crystals keep a little blue in their depth.
    vec3 cold = mix(ink.rgb, vec3(0.56, 0.79, 0.97), 0.24);
    vec3 deep = mix(paper.rgb, vec3(0.03, 0.10, 0.17), 0.28);
    vec3 pale = mix(ink.rgb, accent.rgb, 0.22), dark = paper.rgb;

    // Alone, a sheet breaks off by the crystals; joined, it thins out far
    // into the landscape.
    float melts = smoothstep(W + 150.0, W - 90.0, x), breaks = smoothstep(W + 4.0, W - 24.0, x);
    float reach = mix(breaks, melts, join) * step(y, foot);
    float rims = max(smoothstep(16.0, 0.0, y), smoothstep(foot - 8.0, foot, y));
    vec4 o = vec4(0.0);

    float sheet = reach * s * parts.x;
    if (sheet > 0.004) {
        // Planes of the split sheet, each tilted its own way.
        vec2 g = vec2(x + y * 0.55, y * 1.15) / 46.0, id = floor(g);
        float near = 9.0, next = 9.0; vec2 mine = vec2(0.0), at = vec2(0.0);
        for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) {
            vec2 c = id + vec2(float(i), float(j));
            vec2 e = c + 0.1 + 0.8 * vec2(eHash(c), eHash(c + 19.0)) - g;
            float d = dot(e, e);
            if (d < near) { next = near; near = d; mine = c; at = e; } else next = min(next, d);
        }
        float split = (sqrt(next) - sqrt(near)) * 46.0, own = eHash(mine + 5.0), way = 6.2832 * eHash(mine + 31.0);
        float tilt = dot(at, vec2(cos(way), sin(way)));
        float turn_ = 0.5 + 0.5 * sin(t * (0.10 + 0.12 * own) + own * 40.0);
        float sweep = exp(-sq((x - fract(t * 0.035) * (W + 420.0) + 180.0 + y * 0.9) / 60.0));
        float cloud = eNoise(vec2(x * 0.035, y * 0.09) + 7.0) * 0.6 + eNoise(vec2(x * 0.10, y * 0.22)) * 0.4;
        float light = 0.03 + 0.17 * smoothstep(-0.5, 0.7, tilt) + 0.05 * turn_ + 0.11 * sweep + 0.07 * bass;
        light += 0.20 * rims * cloud;
        vec3 col = mix(dark, pale, light * more);
        o = on(o, col, sheet * 0.66);
        // A split is seen twice: its bright lip, and its shade within.
        float lip = clamp(1.1 - split * 0.9, 0.0, 1.0), shade = exp(-sq((split - 3.0) / 1.8));
        float some = smoothstep(0.25, 0.6, eHash(mine + 77.0)) * (0.25 + 0.75 * rims);
        o.rgb *= 1.0 - 0.30 * shade * some;
        o.rgb += mix(pale, WHITE, 0.4) * lip * some * sheet * (0.20 + 0.35 * sweep);
        // Air caught in it.
        vec2 bc = vec2(11.0, 9.0), bi = floor(vec2(x, y) / bc), bp = vec2(x, y) - (bi + 0.2 + 0.6 * vec2(eHash(bi + 41.0), eHash(bi + 43.0))) * bc;
        float br = 0.5 + 1.2 * eHash(bi + 47.0);
        o.rgb += pale * sheet * step(eHash(bi + 53.0), 0.10) * clamp(1.0 - abs(length(bp) - br), 0.0, 1.0) * (0.06 + 0.22 * rims);
        // Frost out of the corners.
        float grow = 0.90 + 0.10 * sin(t * 0.21) + 0.10 * bass;
        vec2 lo = vec2(x, foot - 4.0 - y), hi = vec2(x, y - 4.0);
        float fr = max(fern(vec2(lo.x * 0.985 + lo.y * 0.17, lo.y * 0.985 - lo.x * 0.10), min(150.0, W * 0.55) * grow),
                       fern(vec2(hi.x, hi.y - 2.0 - hi.x * 0.06), min(120.0, W * 0.45) * grow));
        o.rgb += WHITE * fr * sheet * parts.w * (0.07 + 0.40 * rims) * (0.6 + 0.4 * sin(t * 0.9 + x * 0.11));
    }

    // The eave. Over the landscape it is thinner, by the clock thinnest.
    float over_ = mix(breaks, mix(mix(0.42, 1.0, melts), 0.12, smoothstep(50.0, 0.0, clock_)), join);
    if (parts.y > 0.01 && over_ > 0.01) {
        float a = s * parts.y * smoothstep(0.0, 0.25, over_), big = over_ * mix(0.85, 1.0, min(more - 0.0, 1.0));
        // Short over the words and signs, so none hangs into them.
        big *= 1.0 - 0.62 * smoothstep(W + 6.0, W - 30.0, x);
        vec2 p = vec2(x, y);
        o = icicles(o, p + vec2(3.0, 0.0), 8.0, 3.0, 9.5 * big + 1.5, 3.0, 0.60, deep, cold, a * 0.85);
        o = icicles(o, p, 17.0, min(5.0, 4.0 + 6.0 * big), 21.0 * big + 1.0, 23.0, 1.0, deep, cold, a);
        // Its lip: thick and thin, light under it.
        float lipY = 1.4 + 2.2 * over_ * (0.55 + 0.45 * eNoise(vec2(x * 0.06, 2.0))) + 0.7 * over_ * eNoise(vec2(x * 0.31, 5.0));
        float in_ = clamp(lipY - y + 0.5, 0.0, 1.0);
        vec3 c = mix(mix(cold, WHITE, 0.55), cold * 0.55, smoothstep(0.0, lipY, y));
        c = mix(c, WHITE, 0.7 * clamp(1.0 - abs(y - lipY + 0.6), 0.0, 1.0));
        o = on(o, c, in_ * a);
    }

    // Snow at the foot, where the landscape has none of its own.
    float bank = foot - 1.6 - 0.9 * sin(x * 0.05 + 1.0) - 0.6 * sin(x * 0.021 - t * 0.05);
    // Crystals: by the end of the sheet, and joined, small ones by the clock.
    if (parts.z > 0.01) {
        float a = s * parts.z * clamp(foot - y - 0.5, 0.0, 1.0);
        o = stand(o, vec2(x - W - 4.0, foot - 1.5 - y), mix(1.0, 0.86, join) * (1.0 + 0.04 * bass), deep, cold, a);
        if (join > 0.01) o = stand(o, vec2(-clock_ - 6.0 + 24.0, foot - 1.5 - y), 0.46, deep, cold, a * join);
    }
    if (ground > 0.01) {
        float far = mix(smoothstep(W + 32.0, W + 6.0, x), 1.0, join);
        for (int n = 0; n < 2; n++) {
            float f = float(n), top = bank + 1.6 * f + 0.7 * sin(x * 0.083 + f * 2.0);
            float in_ = clamp(y - top + 0.5, 0.0, 1.0) * clamp(foot - y + 0.5, 0.0, 1.0) * far * s * ground;
            float crest = clamp(1.4 - abs(y - top - 0.6), 0.0, 1.0);
            o = on(o, mix(mix(deep, cold, 0.5), WHITE, clamp(0.25 + 0.70 * crest, 0.0, 1.0)), in_);
        }
    }
    // Each beat runs along the foot, in from the screen's edge.
    if (beat >= 0.0) o.rgb += accent.rgb * exp(-sq((x - (1.0 - beat) * W) / 16.0)) * exp(-abs(y - bank) / 2.5) * (1.0 - beat) * 0.8 * s * max(sheet, ground);
    // Glints, on the eave only: never by the words.
    float gx = floor(x / 31.0);
    vec2 gi = vec2(gx, 2.0), e = abs(vec2(x - (gx + 0.25 + 0.5 * eHash(gi + 3.0)) * 31.0, y - 2.5 - 2.5 * eHash(gi + 9.0)));
    float spark = pow(max(0.0, sin(t * (0.4 + eHash(gi + 13.0)) + 40.0 * eHash(gi + 17.0))), 14.0) * step(eHash(gi + 21.0), 0.5);
    o.rgb += WHITE * spark * reach * s * parts.w * clamp(1.2 - min(e.x, e.y) * 1.5, 0.0, 1.0) * clamp(1.0 - max(e.x, e.y) / 4.0, 0.0, 1.0);
    fragColor = vec4(min(o.rgb, vec3(1.0)), clamp(max(o.a, max(o.r, max(o.g, o.b))), 0.0, 1.0)) * qt_Opacity;
    fragColor.rgb = shifted(fragColor.rgb, shift);
}
