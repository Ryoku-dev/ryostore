#version 440
#extension GL_GOOGLE_include_directive : require
// The engraved bar of the Ryoku edition: a black plate with a sea cut in
// lines. The sun stands before the clock by day, the moon after it by
// night, and between them a light passes under the clock; what plays swells the sea out from the clock, and each beat runs along it.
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
    vec2 gapL;      // the free stretches, x from and to
    vec2 gapR;
    vec2 box;       // the clock's, x from and to
    vec2 sun;       // where it stands, px
    vec2 moon;
    vec2 up;        // how far the sun and the moon are out of the sea, 0..1
    vec2 glow;      // the light between them: x px, strength
    float sunR;
    vec4 air;       // cloud, rain, snow, storm, 0..1
    vec2 haze;      // fog, wind
    float gust;     // how hard the branch is shaken, 0..1
    float gone;     // the way the wind has gone
    float free;     // 1: laid over another bar, no plate and no scale
    float scene;    // the mountain and the gate, 0..1
    float big;      // the size of the weather and the season, 1 = small
    vec4 season;    // spring, summer, autumn, winter, 0..1
    float join;     // 1: goes on quietly under the groups and the clock
    float t;
    float born;     // 0..1, how far the lines have been cut
    float solid;    // the plate's opacity
    float strength; // the lines' own, 0..1
    float act;
    float bass;
    float beat;
    vec4 l0; vec4 l1; vec4 l2; vec4 l3;
    vec4 paper;
    vec4 ink;
    vec4 accent;
    vec4 fire;      // the sun, the maple
    float moonAt;   // through its month, 0 new .. 0.5 full; below 0 the old crescent
    float moonLit;  // the light it gives, 0..1
    float south;    // -1: the moon stands on its head
    float mist;     // on the water round sunrise, 0..1
    vec4 fest;      // fireworks, lights on the branch, lanterns, bats
    float hearts;
    vec4 dye;       // the wallpaper's colour on the branch, a its share
    float loud;     // how loud the last second or two were, 0..1
};

#include "engrave.glsl"
#include "flora.glsl"

// The branch and what falls from it lean to the wallpaper's colour: what has
// a colour takes much of it, snow and bark a breath.
vec3 dyed(vec3 c) {
    if (dye.a < 0.01) return c;
    float hi = max(c.r, max(c.g, c.b)), lo = min(c.r, min(c.g, c.b));
    float sat = hi > 0.01 ? (hi - lo) / hi : 0.0;
    // Deepened: palettes are pale, and pale over red is mud.
    vec3 w = max(dye.rgb - 0.55 * min(dye.r, min(dye.g, dye.b)), vec3(0.0));
    w /= max(0.1, max(w.r, max(w.g, w.b)));
    return mix(c, w * hi, dye.a * mix(0.16, 0.86, smoothstep(0.12, 0.6, sat)));
}

float pick(vec4 v, float i) { return dot(v, step(abs(vec4(0.0, 1.0, 2.0, 3.0) - i), vec4(0.5))); }
float band(float i) { return pick(l0, i) + pick(l1, i - 4.0) + pick(l2, i - 8.0) + pick(l3, i - 12.0); }
float level(float u) {
    float f = clamp(u, 0.0, 1.0) * 15.0, i = floor(f), k = fract(f);
    k = k * k * (3.0 - 2.0 * k);
    return mix(band(i), band(min(15.0, i + 1.0)), k);
}
float inside(float x, vec2 r, float s) { return r.y - r.x < 24.0 ? 0.0 : smoothstep(r.x - 4.0, r.x + s, x) * smoothstep(r.y + 4.0, r.y - s, x); }

// A cloud as in the old prints: two to four rounded bands of mist laid over
// one another, each cloud its own. s its size, id its own number.
float kasumi(vec2 p, float s, vec2 id) {
    float d = 1e3;
    for (int n = 0; n < 4; n++) {
        float f = float(n), a = eHash(id + vec2(f, 3.0)), b = eHash(id + vec2(f, 17.0));
        if (n > 1 && a < 0.28 * (f - 1.0)) continue;
        float half_ = s * mix(11.0, 33.0, b) * (1.0 - 0.17 * f), r = s * (3.5 - 0.25 * f);
        vec2 q = p - s * vec2((a - 0.5) * 34.0, -3.5 - 5.6 * f);
        float c = length(vec2(max(abs(q.x) - half_, 0.0), q.y)) - r;
        // Bands flow into one another with a small round corner.
        float m = clamp(0.5 + 0.5 * (d - c) / (2.2 * s), 0.0, 1.0);
        d = mix(d, c, m) - 2.2 * s * m * (1.0 - m);
    }
    return d;
}
// One bank of clouds, cut in lines: x its ink, y how much it hides.
vec2 bank(vec2 px, float cell, float way1, float foot, float s, float seed, float h) {
    // Each place is looked at only near a cloud that can reach it.
    float x = px.x - way1;
    float i = floor(x / cell), d = 1e3, y = 0.0;
    for (int n = -1; n <= 1; n++) {
        float c = i + float(n);
        // Some places stay open, so they never stand in a row.
        if (eHash(vec2(c, seed)) > air.x * 0.86) continue;
        float k = eHash(vec2(c, seed + 7.0)), z = s * (0.70 + 0.55 * k * k);
        vec2 p = vec2(x - (c + 0.5) * cell - (eHash(vec2(c, seed + 5.0)) - 0.5) * cell * 0.75, px.y - foot - 9.0 * (eHash(vec2(c, seed + 3.0)) - 0.5));
        if (abs(p.x) > 57.0 * z + 2.0 || abs(p.y + 12.0 * z) > 15.0 * z + 2.0) continue;
        float e = kasumi(p, z, vec2(c, seed));
        if (e < d) { d = e; y = clamp(-p.y / (20.0 * z), 0.0, 1.0); }
    }
    if (d > 1.0) return vec2(0.0);
    float body = clamp(0.5 - d, 0.0, 1.0);
    float rim = clamp(1.0 - abs(d + 0.6), 0.0, 1.0);
    float heavy = max(air.y, air.w);
    float cut = burin(px.y, 3.0, (0.20 + 0.80 * y) * (0.72 - 0.26 * heavy) + 0.08);
    // A second, finer contour inside the first.
    float fold = clamp(1.0 - abs(d + 3.4) * 1.2, 0.0, 1.0) * 0.5;
    return vec2(max(max(rim * 0.95, fold), cut * body * 0.62 * smoothstep(-3.4, -4.6, d)), body);
}
// A mountain far away, r from its peak: how high it stands at x, 0..1.
float fuji(float ax) { return exp(-pow(max(ax - 0.07, 0.0) * 2.5, 0.86)); }

// The moon's lit face at p (1 = its rim), moonAt of the way through its
// month: the edge of the shadow is half an ellipse.
float moonFace(vec2 p, float r) {
    vec2 q = turn(p, 0.34) * south;
    float x = q.x * (moonAt < 0.5 ? 1.0 : -1.0), s = sqrt(max(0.0, r * r - q.y * q.y));
    return clamp(0.5 - (length(p) - r), 0.0, 1.0) * clamp(x - cos(6.28318 * moonAt) * s + 0.5, 0.0, 1.0);
}
float disc(vec2 p, float r) { return clamp(0.5 - (length(p) - r), 0.0, 1.0); }
// Bright and never of one hue twice in a row.
vec3 spark(float r) {
    return r < 0.25 ? fire.rgb * 1.15 : (r < 0.45 ? vec3(1.0, 0.82, 0.42) : (r < 0.65 ? vec3(0.55, 0.86, 1.0) : (r < 0.82 ? accent.rgb * 1.1 : vec3(1.0, 0.72, 0.86))));
}
// A heart, its point down, about r from its middle.
float heart(vec2 p, float r) {
    p /= r; p.x = abs(p.x); p.y = 0.45 - p.y;
    float d = p.x + p.y > 1.0 ? length(p - vec2(0.25, 0.75)) - 0.35355 : min(length(p - vec2(0.0, 1.0)), length(p - 0.5 * max(p.x + p.y, 0.0))) * sign(p.x - p.y);
    return d * r;
}

// A stick from a to b, ra thick at one end and rb at the other.
float twig(vec2 p, vec2 a, vec2 b, float ra, float rb) {
    vec2 q = p - a, d = b - a;
    float k = clamp(dot(q, d) / dot(d, d), 0.0, 1.0);
    return length(q - d * k) - mix(ra, rb, k);
}
// How high the bough runs at x.
float bough(float x) {
    return x < 20.0 ? 9.0 + (x - 20.0) * 0.2 : (x < 33.0 ? 9.0 - (x - 20.0) * 0.108 : (x < 47.0 ? 7.6 + (x - 33.0) * 0.1 : (x < 61.0 ? 9.0 + (x - 47.0) * 0.143 : 11.0 + (x - 61.0) * 0.289)));
}

void main() {
    vec2 px = qt_TexCoord0 * size;
    float h = size.y - 4.0;
    vec4 o = vec4(paper.rgb, 1.0) * solid * step(px.y, h);
    float gap = max(inside(px.x, gapL, 26.0), inside(px.x, gapR, 26.0));
    if (free > 0.5) o *= gap;
    // Joined, the open stretches fade far out into the rest of the bar.
    float soft = max(smoothstep(gapL.x - 30.0, gapL.x + 110.0, px.x) * smoothstep(gapL.y + 20.0, gapL.y - 50.0, px.x),
                     smoothstep(gapR.x - 20.0, gapR.x + 50.0, px.x) * smoothstep(gapR.y + 30.0, gapR.y - 110.0, px.x));
    float mid = (box.x + box.y) * 0.5;
    float far = abs(px.x - mid) - (box.y - box.x) * 0.5;
    // How far along its own side of the clock this place is.
    float reach = px.x < mid ? mid - gapL.x : gapR.y - mid;
    float u = clamp(far / max(60.0, reach), 0.0, 1.0);
    float lvl = act * gap > 0.0 ? level(pow(u, 0.8)) * act * gap : 0.0;
    float run = beat < 0.0 ? 0.0 : (1.0 - beat) * min(1.0, beat * 11.0) * act * exp(-sq((far - beat * reach) / 34.0)) * gap;

    // The sea: slow swells, and the sound heaving the lines up.
    float low = smoothstep(2.0, h, px.y);
    float hump = exp(-sq((px.y - h * 0.72) / (h * 0.38)));
    float swell = 2.4 * sin(px.x * 0.019 + t * 0.40) + 1.5 * sin(px.x * 0.047 - t * 0.55 + px.y * 0.05) + 2.6 * (eNoise(vec2(px.x * 0.028 - t * 0.12, px.y * 0.05)) - 0.5);
    // Wind and storm raise the sea, and so does a loud passage.
    swell *= 1.0 + 0.5 * haze.y + 0.7 * air.w + 0.9 * loud;
    float chop = 0.72 + 0.28 * sin(px.x * 0.30 + sin(px.x * 0.071) * 3.0 + t * 1.2);
    // Dusk and dawn: a swell of light on its way to the other side.
    float dx = px.x - glow.x;
    float dusk = glow.y * exp(-dx * dx / 26000.0);
    float crest = glow.y * exp(-dx * dx / 2600.0);
    float q = px.y + swell * (0.4 + 0.6 * low) + (lvl * 19.0 * chop + run * 6.0 + crest * 7.0) * hump;
    // Summer: the air over the sea trembles under the sun.
    q += season.y * up.x * 1.5 * exp(-sq((px.x - sun.x) / 46.0)) * sin(px.x * 0.55 + t * 3.1) * sin(px.y * 0.8 - t * 4.3);
    vec2 ps = px - sun, pm = px - moon;
    float ds = length(ps) - sunR, dm = length(pm) - sunR;
    float litS = up.x * exp(-max(ds, 0.0) / 34.0);
    float litM = up.y * moonLit * exp(-max(dm, 0.0) / 26.0);
    // The road of light under each, broken by the waves.
    float glint = 0.55 + 0.45 * sin(q * 2.1 + t * 1.7 + sin(px.x * 0.4 + t) * 1.5);
    float road = low * glint * (up.x * exp(-ps.x * ps.x / 420.0) + up.y * moonLit * exp(-pm.x * pm.x / 260.0));
    float light = max(litS, litM);
    float wide = 0.10 + 0.17 * low + 0.22 * eNoise(vec2(px.x * 0.013 + t * 0.05, q * 0.09));
    wide += 0.30 * light * (0.4 + 0.6 * low) + 0.26 * road + 0.42 * lvl * hump + 0.4 * run + 0.26 * dusk * (0.3 + 0.7 * low) + 0.2 * crest;
    // Groups stand on a quieter plate; the clock's own is bare.
    float quiet = mix(free > 0.5 ? 0.0 : 0.30, 1.0, gap) * smoothstep(-6.0, 10.0, far);
    quiet = mix(quiet, 0.34 + 0.66 * soft, join * step(0.5, free));
    wide *= strength * quiet;
    // Under a covered sky the upper lines thin out, so the weather reads.
    float foul = max(air.x * 0.75, max(air.y, max(air.z, haze.x)));
    wide *= 1.0 - 0.62 * foul * (1.0 - 0.75 * low) * (1.0 - 0.6 * light);
    // Cut outward from the clock when the bar appears.
    float cutAt = born * (size.x * 0.5 + 60.0);
    float cutting = smoothstep(cutAt, cutAt - 90.0, abs(px.x - mid));
    // Rings of light round the sun, cut into the lines and going outward.
    float rays = up.x * gap * smoothstep(1.0, 5.0, ds) * exp(-max(ds, 0.0) / 24.0) * smoothstep(0.55, 1.0, sin(ds * 0.72 - t * 1.3));
    wide *= 1.0 - 0.75 * rays;
    float line = burin(q, 3.0, wide * cutting) * step(px.y, h - 2.0) * step(1.0, px.y);
    vec3 red = mix(fire.rgb, ink.rgb, 0.22);
    vec3 col = mix(ink.rgb, red, clamp(litS * 0.95 + dusk * 0.95 + road * up.x * 0.6 + run * 0.6 * up.x, 0.0, 1.0));
    float a = line * mix(0.42, 0.80, clamp(mix(gap, soft, join) * 0.7 + light * 0.3 + dusk * 0.3, 0.0, 1.0));
    o = vec4(col * a, a) + o * (1.0 - a);
    vec3 warm = fire.rgb * dusk * 0.16 * low * quiet * cutting * step(px.y, h);
    o.rgb += warm;

    // The night's stars, cut as small crosses over the sea.
    vec2 cell = vec2(23.0, 13.0), id = floor(px / cell), sp = px - (id + 0.5) * cell;
    float r1 = eHash(id + 3.7);
    sp -= (vec2(eHash(id + 9.1), eHash(id + 21.3)) - 0.5) * vec2(13.0, 5.0);
    sp = abs(sp);
    float arm = 1.0 + 1.6 * eHash(id + 5.0);
    float star = step(r1, 0.24 + 0.14 * (1.0 - moonLit)) * step(px.y, h * 0.62) * max(step(sp.x, 0.5) * step(sp.y, arm), step(sp.y, 0.5) * step(sp.x, arm));
    star *= (1.0 - 0.85 * air.x) * (1.0 - haze.x) * up.y * gap * smoothstep(4.0, 12.0, dm) * (0.45 + 0.55 * sin(t * (0.5 + r1 * 4.0) + r1 * 80.0)) * strength * cutting;
    star = clamp(star, 0.0, 1.0) * (moon.x > mid ? step(mid, px.x) : 1.0);
    o = vec4(ink.rgb * star, star) + o * (1.0 - star);

    // Both discs go down behind the foot of the sea.
    float seen = mix(free > 0.5 ? 0.0 : 0.34, 1.0, gap) * smoothstep(-4.0, 4.0, far) * smoothstep(h - 1.0, h - 3.0, px.y) * strength * cutting;
    // The sun: its bars drift down it, wider toward the foot.
    float n = 2.5, sh = ps.y / sunR, g = (sh + 1.0) * n - t * 0.10;
    float open = 0.06 + 0.36 * clamp(sh * 0.5 + 0.5, 0.0, 1.0);
    float slat = clamp((abs(fract(g) - 0.5) * 2.0 - open) * sunR / n * 0.5 + 0.5, 0.0, 1.0);
    float sunA = clamp(0.5 - ds, 0.0, 1.0) * slat * seen;
    vec3 blaze = fire.rgb * (1.0 + 0.22 * (0.5 - sh * 0.5) + 0.14 * bass * act) * (1.0 - 0.28 * max(air.y, max(air.z, haze.x)));
    o = vec4(blaze * sunA, sunA) + o * (1.0 - sunA);
    // The moon: a crescent, its dark side hatched.
    float moonA = (moonAt < 0.0 ? moonDisc(pm, sunR) : moonFace(pm, sunR)) * (1.0 - 0.30 * max(air.y, haze.x));
    if (moonA > 0.0) {
        // Seas on its lit side.
        float seas = clamp(0.5 - (length(pm - sunR * vec2(-0.62, 0.10)) - sunR * 0.15), 0.0, 1.0) + clamp(0.5 - (length(pm - sunR * vec2(-0.40, 0.55)) - sunR * 0.20), 0.0, 1.0) + clamp(0.5 - (length(pm - sunR * vec2(-0.72, -0.30)) - sunR * 0.10), 0.0, 1.0) + clamp(0.5 - (length(pm - sunR * vec2(0.05, 0.80)) - sunR * 0.09), 0.0, 1.0);
        if (moonAt >= 0.0) seas += 0.8 * disc(pm - sunR * vec2(0.34, -0.36), sunR * 0.24) + 0.8 * disc(pm - sunR * vec2(0.52, 0.10), sunR * 0.17) + 0.7 * disc(pm - sunR * vec2(-0.12, -0.46), sunR * 0.17);
        moonA *= 1.0 - 0.30 * clamp(seas, 0.0, 1.0);
    }
    float hatch = clamp(0.5 - dm, 0.0, 1.0) * (1.0 - moonA) * 0.34 * step(0.55, fract((pm.x + pm.y) / 3.5));
    float rim = clamp(1.0 - abs(dm), 0.0, 1.0) * 0.35;
    float dark = clamp(0.5 - dm, 0.0, 1.0) * seen * 0.85;
    o = vec4(paper.rgb * dark, dark) + o * (1.0 - dark);
    float moonLight = moonA;
    moonA = max(moonA, max(hatch, rim)) * seen;
    vec3 face = moonAt < 0.0 ? ink.rgb : mix(ink.rgb, vec3(1.0), 0.35 * clamp(moonLight, 0.0, 1.0));
    o = vec4(face * moonA, moonA) + o * (1.0 - moonA);
    float beat2 = 1.0 + bass * act;
    o.rgb += fire.rgb * exp(-max(ds, 0.0) / 10.0) * step(0.0, ds) * 0.26 * seen * up.x * beat2;
    o.rgb += ink.rgb * exp(-max(dm, 0.0) / 11.0) * step(0.0, dm) * (0.13 + 0.03 * sin(t * 0.8)) * seen * up.y * moonLit * beat2;

    // The weather, over the open stretches only: the figures stay clear.
    float open_ = gap * smoothstep(-4.0, 4.0, far) * strength * cutting * step(px.y, h - 1.0);
    // The weather goes on behind the words, faintly; the snow lies all along.
    float all_ = strength * cutting * step(px.y, h - 1.0);
    float air_ = mix(open_, (0.26 + 0.74 * soft) * all_, join), lies = mix(open_, all_, join);
    float bolt = 0.0, flash = 0.0, boltX = 0.0, near = 0.0;
    if (air.w > 0.01) {
        // One stroke in every six seconds, at its own moment and place.
        float k = floor(t / 6.0), at = t - k * 6.0 - 4.5 * eHash(vec2(k, 2.0));
        flash = at < 0.0 ? 0.0 : air.w * exp(-at * 5.0) * (0.55 + 0.45 * step(0.0, sin(at * 38.0)));
        vec2 side = eHash(vec2(k, 5.0)) < 0.5 && gapL.y - gapL.x > 70.0 || gapR.y - gapR.x < 70.0 ? gapL : gapR;
        float bx = mix(side.x + 30.0, side.y - 30.0, eHash(vec2(k, 9.0)));
        float zig = (eNoise(vec2(px.y * 0.17, k)) - 0.5) * 30.0 + (eNoise(vec2(px.y * 0.6, k + 3.0)) - 0.5) * 7.0;
        float dl = abs(px.x - bx - zig);
        bolt = flash * step(11.0, px.y) * (clamp(1.5 - dl, 0.0, 1.0) + 0.35 * exp(-dl / 5.0));
        // An arm that leaves it half way down.
        float lean = eHash(vec2(k, 13.0)) < 0.5 ? -1.0 : 1.0, arm2 = max(0.0, px.y - 22.0);
        float da = abs(px.x - bx - zig - lean * arm2 * 0.9 - 3.0 * (eNoise(vec2(px.y * 0.5, k + 8.0)) - 0.5));
        bolt += 0.6 * flash * step(22.0, px.y) * step(px.y, 36.0) * clamp(1.2 - da, 0.0, 1.0);
        // Between the strokes, lightning far off: light and no bolt.
        float k2 = floor(t / 4.3), a2 = t - k2 * 4.3 - 3.2 * eHash(vec2(k2, 15.0));
        float sheet = a2 < 0.0 ? 0.0 : 0.5 * air.w * exp(-a2 * 6.0) * (0.6 + 0.4 * step(0.0, sin(a2 * 30.0)));
        boltX = bx;
        if (sheet > flash) { flash = sheet; boltX = mix(side.x, side.y, eHash(vec2(k2, 19.0))); }
        near = flash * (0.30 + 0.70 * exp(-abs(px.x - boltX) / 110.0));
        // The sky lights up behind the mountain, and the sea answers.
        o.rgb += ink.rgb * near * open_ * (0.30 * (1.0 - low) + 0.75 * line);
    }
    if (fest.x > 0.01) {
        // Fireworks: each goes up from the sea on a thread of light and opens
        // in one or two rings that slow, sink and go out.
        for (int n = 0; n < 6; n++) {
            float f = float(n);
            if (f >= 1.0 + 5.0 * fest.x) break;
            float P2 = 3.1 + 0.37 * f, k = floor(t / P2 + f * 0.37), age = (t / P2 + f * 0.37 - k) * P2;
            float r = eHash(vec2(k, 31.0 + f)), r2 = eHash(vec2(k, 47.0 + f)), r3 = eHash(vec2(k, 59.0 + f));
            vec2 side = gapR.y - gapR.x < 70.0 || (gapL.y - gapL.x > 70.0 && fract(k * 0.5 + f * 0.5) < 0.5) ? gapL : gapR;
            vec2 c = vec2(mix(side.x + 24.0, side.y - 24.0, r), mix(13.0, 23.0, r2));
            vec2 p = px - c;
            if (abs(p.x) > 46.0) continue;
            vec3 hue = spark(r3);
            float rise = 0.75, on = fest.x * open_;
            if (age < rise) {
                float y = mix(h - 4.0, c.y, 1.0 - sq(1.0 - age / rise)), back = px.y - y;
                float tail = clamp(1.1 - abs(p.x + 0.8 * sin(px.y * 0.7 + r * 9.0)), 0.0, 1.0) * step(0.0, back) * exp(-back / 6.0);
                o = over(o, vec3(1.0, 0.90, 0.70), clamp(tail, 0.0, 1.0) * on);
                continue;
            }
            float a = age - rise, out_ = 1.0 - exp(-3.4 * a), fade = smoothstep(2.3, 1.2, a);
            if (fade <= 0.0) continue;
            p.y -= 2.4 * a * a;
            // The sea's lines step back behind it.
            float hall = (17.0 + 7.0 * r2) * min(big, 1.3) * out_;
            o = over(o, mix(paper.rgb, hue, 0.10 * exp(-2.0 * a)), 0.86 * smoothstep(hall + 5.0, hall * 0.55, length(p)) * fade * on * smoothstep(h - 3.0, h - 11.0, px.y));
            for (int m = 0; m < 2; m++) {
                float g = float(m), count = 13.0 - 5.0 * g, R = (15.0 + 7.0 * r2) * min(big, 1.3) * (1.0 - 0.45 * g) * out_;
                float an = atan(p.y, p.x) / 6.28318 * count + r * 3.0 + g * 0.5, i = floor(an);
                float mine = eHash(vec2(i - count * floor(i / count), k + g)), rad = R * (0.86 + 0.22 * mine), l = length(p);
                float across = (fract(an) - 0.5) * 6.28318 / count * l, along = rad - l;
                float dot_ = clamp(1.75 - length(vec2(across, along)), 0.0, 1.0);
                float trail = clamp(1.25 - abs(across), 0.0, 1.0) * step(0.0, along) * exp(-along / (2.0 + 9.0 * exp(-1.6 * a)));
                float glow2 = 0.45 * exp(-length(vec2(across, along)) / 2.4);
                float twinkle = a < 0.9 ? 1.0 : 0.55 + 0.45 * sin(t * 21.0 + mine * 40.0);
                vec3 hue2 = m == 0 ? hue : mix(vec3(1.0, 0.94, 0.80), spark(fract(r3 + 0.4)), 0.5);
                o = over(o, mix(hue2, vec3(1.0), 0.55 * dot_ * exp(-1.6 * a)), clamp(max(dot_, 0.75 * trail) + glow2, 0.0, 1.0) * fade * twinkle * on);
            }
            // The flash as it opens, and its light on the water.
            o.rgb += hue * on * (0.55 * exp(-length(p) / 9.0) * exp(-7.0 * a) + 0.30 * line * low * exp(-abs(p.x) / 20.0) * fade);
        }
    }
    if (scene > 0.01) {
        // The mountain, on whichever side is long enough; the sun and the
        // moon go behind it. Its foot is lost in mist.
        float wl = gapL.y - gapL.x, wr = gapR.y - gapR.x;
        for (int n = 0; n < 2; n++) {
            float wide = n == 0 ? wl : wr;
            if (wide < 330.0 || (n == 1 && wl >= 330.0)) continue;
            float R = 78.0 * big, tall = min(h - 13.0, 25.0 * big);
            vec2 m = vec2(n == 0 ? gapL.x + wide * 0.60 : gapR.y - wide * 0.60, px.y);
            float dx = px.x - m.x, ax = abs(dx) / R;
            if (ax > 1.5) continue;
            float notch = 0.9 * eNoise(vec2(dx * 0.45, 5.0)) * step(ax, 0.10);
            float top = h - 7.0 - tall * fuji(ax) + notch, down = px.y - top;
            float in_ = clamp(down + 0.5, 0.0, 1.0) * smoothstep(1.5, 0.9, ax);
            float mist = smoothstep(h - 6.0, h - 15.0, px.y);
            // Snow runs down its gullies, further in winter than in summer.
            float gully = eNoise(vec2(dx * 0.42 / (0.35 + ax), 21.0));
            float line_ = tall * (0.20 + 0.26 * season.w + 0.12 * season.x + 0.08 * season.z) * (0.62 + 0.85 * gully);
            float cap = clamp(line_ - (px.y - (h - 7.0 - tall)) + 0.5, 0.0, 1.0);
            // Its flanks are cut along the slope, one in the light.
            float flank = burin(dx / (0.30 + 1.1 * (px.y - (h - 7.0 - tall)) / tall), 4.0, dx * (sun.x - m.x) > 0.0 ? 0.46 : 0.26);
            o = over(o, paper.rgb, in_ * mist * 0.94 * scene * open_);
            o = over(o, ink.rgb * 0.62, flank * in_ * mist * (1.0 - cap) * scene * open_);
            // Lightning cuts the ridges out of the dark, on the side it struck.
            if (near > 0.005) {
                float faces = dx * (boltX - m.x) > 0.0 ? 1.0 : 0.22;
                o = over(o, mix(ink.rgb, vec3(1.0), 0.6), clamp(near * 1.3, 0.0, 1.0) * faces * (0.30 + 0.70 * flank) * in_ * mist * scene * open_);
                o = over(o, vec3(1.0), clamp(near * 1.6, 0.0, 1.0) * clamp(1.6 - abs(down), 0.0, 1.0) * mist * scene * open_);
            }
            o = over(o, mix(vec3(0.95), fire.rgb, 0.45 * clamp(litS + dusk * 0.5, 0.0, 1.0)) * (dx * (sun.x - m.x) > 0.0 ? 1.0 : 0.80), cap * in_ * scene * open_);
            o = over(o, ink.rgb, clamp(1.1 - abs(down), 0.0, 1.0) * mist * in_ * 0.9 * scene * open_);
            if (fest.y > 0.01) {
                // A star on its peak.
                vec2 q2 = abs(px - vec2(m.x, h - 8.5 - tall));
                float ray = max(exp(-q2.x / 4.4 - q2.y * 1.3), exp(-q2.y / 5.0 - q2.x * 1.3));
                o = over(o, vec3(1.0, 0.88, 0.55), clamp(ray * (1.25 + 0.35 * sin(t * 1.6)), 0.0, 1.0) * fest.y * scene * open_);
            }
        }
        // The gate, in the water by the clock.
        float K = min(big, 1.35);
        if (wr > 56.0 + 104.0 * K) {
            vec2 g = vec2(px.x - gapR.x - 34.0 - 14.0 * K, px.y - (h - 4.0)) / K;
            float gx = abs(g.x), up2 = -g.y;
            if (gx < 20.0) {
                float lift = 0.012 * gx * gx;
                float post = max(abs(gx - 8.0 + 0.055 * up2) - 1.15, max(-up2, up2 - 20.0));
                float lintel = max(abs(up2 - 21.4 - lift) - 1.35, gx - 14.5 - 0.35 * (up2 - 21.4));
                float under2 = max(abs(up2 - 18.9 - lift * 0.8) - 0.7, gx - 12.6);
                float tie = max(abs(up2 - 14.2) - 0.85, gx - 10.6);
                float plate = max(gx - 1.1, abs(up2 - 16.6) - 1.9);
                float foot2 = max(abs(gx - 8.0) - 1.8, max(-up2, up2 - 2.6));
                float gate = min(min(min(post, lintel), min(under2, tie)), min(plate, foot2)) * K;
                o = over(o, paper.rgb, clamp(1.9 - gate, 0.0, 1.0) * 0.85 * scene * open_);
                vec3 red = accent.rgb * (g.x < 0.0 ? 1.0 : 0.80) * (1.0 - 0.45 * clamp(0.5 - foot2 * K, 0.0, 1.0));
                red = mix(red, paper.rgb + 0.05, clamp(0.5 - (lintel + 0.9) * K, 0.0, 1.0) * 0.35);
                o = over(o, red, clamp(0.5 - gate, 0.0, 1.0) * scene * open_);
                // Snow on its roof and on its tie.
                float sg = min(max(abs(up2 - 23.2 - lift) - 0.95 * sqrt(max(0.0, 1.0 - gx * gx / 215.0)) - 0.2, gx - 14.6), max(abs(up2 - 15.5) - 0.45, gx - 10.2));
                o = over(o, vec3(0.96), clamp(0.5 - sg * K, 0.0, 1.0) * season.w * scene * open_);
                // It trembles in the water under it.
                float refl = max(abs(gx - 8.0 + 0.5 * sin(px.y * 1.7 + t * 2.0)) - 1.2, max(up2, -up2 - 4.0));
                o = over(o, accent.rgb * 0.7, clamp(0.5 - refl * K, 0.0, 1.0) * 0.6 * (1.0 - season.w) * scene * open_);
            }
        }
    }
    if (air.x > 0.01) {
        float way1 = t * 2.0 + gone * 7.0;
        vec2 c1 = bank(px, 104.0 * big, way1 * 0.55, 19.0 + 12.0 * (big - 1.0), 0.72 * big, 11.0, h) * air_;
        vec2 c2 = bank(px, 149.0 * big, way1, 27.0 + 18.0 * (big - 1.0), 0.95 * big, 37.0, h) * air_;
        // Near the sun or the moon the clouds take its light.
        vec3 lit = mix(ink.rgb, mix(fire.rgb, ink.rgb, 0.25), clamp(litS * 0.9 + dusk * 0.8, 0.0, 1.0));
        vec3 under = mix(paper.rgb, ink.rgb, 0.05 + 0.30 * flash);
        o = vec4(under * c1.y * 0.80, c1.y * 0.80) + o * (1.0 - c1.y * 0.80);
        o = vec4(lit * c1.x * 0.6, c1.x * 0.6) + o * (1.0 - c1.x * 0.6);
        o = vec4(under * c2.y * 0.88, c2.y * 0.88) + o * (1.0 - c2.y * 0.88);
        o = vec4(lit * c2.x, c2.x) + o * (1.0 - c2.x);
    }
    o = vec4(vec3(1.0) * bolt * open_, bolt * open_) + o * (1.0 - clamp(bolt * open_, 0.0, 1.0));
    o.rgb += ink.rgb * flash * 0.16 * open_;
    if (air.y > 0.01) {
        // Two sheets of strokes, slanted by the wind.
        float wet = 0.0;
        for (int n = 0; n < 2; n++) {
            float f = float(n), w = 6.0 + 3.0 * f;
            float x = px.x + px.y * (0.18 + 0.55 * max(haze.y, 0.6 * gust)) + f * 31.0, i = floor(x / w);
            float r = eHash(vec2(i, 51.0 + f)), run2 = fract((px.y - t * (62.0 + 40.0 * r + 22.0 * f)) / 58.0 + r * 9.0);
            float at = abs(x - (i + 0.2 + 0.6 * eHash(vec2(i, 77.0))) * w);
            wet += step(r, 0.25 + 0.7 * air.y) * clamp(1.05 - at, 0.0, 1.0) * smoothstep(0.42, 0.80, run2) * step(run2, 0.985) * (0.80 - 0.32 * f);
        }
        // Rings where it meets the sea.
        vec2 rc = vec2(17.0, 5.0), ri = floor(px / rc), rp = px - (ri + 0.5) * rc;
        float beat3 = fract(t * 1.1 + eHash(ri + 4.0) * 7.0);
        wet += step(h - 11.0, px.y) * step(eHash(ri + 61.0), 0.5 * air.y) * clamp(1.0 - abs(length(rp * vec2(1.0, 2.6)) - 6.0 * beat3), 0.0, 1.0) * (1.0 - beat3) * 0.9;
        wet = clamp(wet, 0.0, 1.0) * air_ * smoothstep(8.0, 18.0, px.y) * 0.95;
        o = vec4(ink.rgb * wet, wet) + o * (1.0 - wet);
    }
    if (air.z > 0.01) {
        float white = 0.0;
        for (int n = 0; n < 3; n++) {
            float f = float(n);
            vec2 sc = vec2(13.0 + 6.0 * f, 17.0 + 5.0 * f);
            vec2 p = px - vec2((t * 1.5 + gone * 14.0) * (0.7 + 0.3 * f), t * (6.0 + 4.0 * f));
            vec2 i = floor(p / sc);
            float fr = eHash(i + 83.0 + f);
            vec2 c = (i + 0.3 + 0.4 * vec2(eHash(i + 13.0 + f), eHash(i + 29.0 + f))) * sc + vec2(2.2 * sin(t * (0.5 + 0.6 * fr) + fr * 40.0), 0.0);
            white += step(eHash(i + 71.0 + f), 0.22 + 0.5 * air.z) * clamp(0.9 + 0.55 * f + 0.7 * fr - length(p - c), 0.0, 1.0) * (0.55 + 0.2 * f);
        }
        white = clamp(white, 0.0, 1.0) * air_ * 0.9;
        o = vec4(ink.rgb * white, white) + o * (1.0 - white);
    }
    // The season. One branch hangs in from the outer end of each side, the
    // same on both, and goes through the year: it blossoms, comes into leaf,
    // turns to red maple, and carries snow, ice and red berries.
    // Everything here is measured in units of K pixels.
    vec3 pink = mix(ink.rgb, accent.rgb, 0.42), amber = vec3(0.95, 0.76, 0.36);
    float any = max(max(season.x, season.y), max(season.z, season.w));
    if (any > 0.01) {
        float K = big, H = h / K;
        vec2 P = px / K;
        float edge = strength * cutting * step(px.y, h - 1.0) * smoothstep(-4.0, 4.0, far);
        float blown = t * 0.35 + gone;
        // Winter: snow lies along the shore in long drifts, one behind the
        // other. They stand still; only the frost on them glints.
        if (season.w > 0.01) {
            // Nowhere are they higher than this.
            if (P.y > H - 15.0) for (int n = 0; n < 2; n++) {
                float f = float(n), x = P.x + f * 137.0;
                float hill = (n == 0 ? 3.2 + 5.6 * eNoise(vec2(x / 47.0, 311.0)) : 0.6 + 6.2 * eNoise(vec2(x / 34.0, 313.0))) + 1.1 * eNoise(vec2(x / 11.0, 317.0 + f));
                // Low under the words.
                hill *= mix(1.0, 0.36 + 0.64 * soft, join);
                float deep = (P.y - (H - 1.0 - hill * season.w * (0.85 + 0.3 * air.z))) * K;
                float in_ = clamp(deep + 0.5, 0.0, 1.0) * lies * smoothstep(0.0, 0.3, season.w);
                // White at the crest, then cut in lines that follow it.
                float shade = burin(deep - 1.0, 2.6, clamp(0.96 - deep * (n == 0 ? 0.11 : 0.065), 0.25, 1.0));
                float lip = clamp(2.6 - deep, 0.0, 1.0);
                vec3 snow = mix(mix(paper.rgb, ink.rgb, 0.12), n == 0 ? ink.rgb * 0.86 : vec3(0.95), max(shade, lip));
                o = over(o, paper.rgb, clamp(deep + 1.8, 0.0, 1.0) * 0.7 * lies * smoothstep(0.0, 0.3, season.w));
                o = over(o, snow, in_);
            }
            vec2 gc = vec2(17.0, 10.0), gi = floor(P / gc);
            if (eHash(gi + 331.0) <= 0.5) {
                vec2 gp = abs(P - (gi + 0.25 + 0.5 * vec2(eHash(gi + 311.0), eHash(gi + 317.0))) * gc);
                float gleam = pow(max(0.0, sin(t * (0.5 + eHash(gi + 319.0)) + 40.0 * eHash(gi + 323.0))), 14.0);
                float g = gleam * max(0.0, 1.0 - min(gp.x, gp.y) * 1.6 * K) * max(0.0, 1.0 - max(gp.x, gp.y) / 3.4);
                o = over(o, vec3(1.0), clamp(g * season.w * open_, 0.0, 1.0));
            }
            // A falling star, now and then, in a clear night.
            float k = floor(t / 13.0), at = (t - k * 13.0 - 9.0 * eHash(vec2(k, 341.0))) / 0.9;
            if (at > 0.0 && at < 1.0) {
                vec2 side = eHash(vec2(k, 343.0)) < 0.5 ? gapL : gapR;
                vec2 a = vec2(mix(side.x + 60.0, side.y - 20.0, eHash(vec2(k, 347.0))), 5.0), v = vec2(-72.0, 21.0);
                vec2 rel = px - a - v * at;
                float back = clamp(dot(rel, -v) / dot(v, v) / 0.5, 0.0, 1.0);
                float tr = clamp(1.6 - length(rel + v * 0.5 * back), 0.0, 1.0) * (1.0 - back) * sin(3.1416 * at);
                o = over(o, vec3(1.0), tr * up.y * (1.0 - air.x) * season.w * open_);
            }
        }
        // Summer: gulls by day, fireflies by night.
        if (season.y > 0.01) {
            float x = P.x - t * 4.0 - gone * 5.0, i = floor(x / 66.0), r = eHash(vec2(i, 401.0));
            vec2 p = vec2(x - (i + 0.5) * 66.0 - 22.0 * (r - 0.5), P.y - 8.0 - 9.0 * eHash(vec2(i, 403.0)));
            float s = 5.0 + 3.0 * eHash(vec2(i, 407.0)), ax = abs(p.x) / s;
            float wing = -(2.8 + 2.0 * sin(t * 3.6 + r * 20.0)) * sin(min(ax, 1.0) * 2.2);
            // Wings thick at the shoulder and thin at the tip, a body, a tail.
            float gd = abs(p.y - wing) - 0.75 * (1.0 - ax);
            float gull = clamp(0.6 - gd * K, 0.0, 1.0) * step(ax, 1.0);
            gull = max(gull, clamp(0.5 - (length(p * vec2(0.42, 1.0)) - 0.95) * K, 0.0, 1.0));
            float hem = clamp(1.8 - gd * K, 0.0, 1.0) * step(ax, 1.05);
            float there = step(r, 0.62) * up.x * season.y * open_;
            o = over(o, paper.rgb, hem * 0.6 * there);
            o = over(o, mix(ink.rgb, vec3(1.0), 0.25), gull * there);
            float fire = 0.0;
            for (int n = 0; n < 2; n++) {
                float f = float(n);
                vec2 c = vec2(33.0, 20.0), z = P + vec2(f * 17.0, f * 9.0), j = floor(z / c);
                float a = eHash(j + 411.0 + f), b = eHash(j + 419.0 + f);
                vec2 m = (j + 0.5) * c + vec2(9.0 * sin(t * (0.23 + 0.2 * a) + a * 40.0), 5.0 * sin(t * (0.31 + 0.2 * b) + b * 40.0));
                float d = length(z - m), on = pow(0.5 + 0.5 * sin(t * (0.9 + a) + b * 40.0), 3.0);
                fire += step(b, 0.72) * on * (clamp(0.5 - (d - 1.1) * K, 0.0, 1.0) + 0.5 * exp(-d / 3.0));
            }
            fire = clamp(fire, 0.0, 1.0) * up.y * season.y * open_ * (1.0 - 0.8 * air.y) * smoothstep(3.0, 9.0, px.y);
            o = over(o, amber, fire);
        }
        // Petals and red leaves on the wind, and on the water.
        for (int n = 0; n < 3; n++) {
            float f = float(n), w = max(season.x, season.z);
            if (w < 0.01) break;
            vec2 c = vec2(42.0 + 9.0 * f, 29.0), z, m, j;
            float a, b;
            if (n < 2) {
                z = P - vec2(t * 4.0 + 13.0 * blown, t * (5.2 + 2.0 * f)) + vec2(f * 23.0, f * 13.0);
                j = floor(z / c); a = eHash(j + 501.0 + f); b = eHash(j + 509.0 + f);
                m = (j + 0.5) * c + vec2(10.0 * (a - 0.5) + 6.0 * sin(t * (0.8 + a) + b * 30.0), 10.0 * (b - 0.5));
            } else {
                z = vec2(P.x - t * 2.4, P.y); j = vec2(floor(z.x / c.x), 0.0);
                a = eHash(j + 521.0); b = eHash(j + 523.0);
                m = vec2((j.x + 0.5) * c.x + 20.0 * (a - 0.5), H - 5.0 + 1.0 * sin(t * 0.9 + a * 20.0));
            }
            if (eHash(j + 541.0 + f) > 0.55) continue;
            float lie = n < 2 ? 0.45 + 0.55 * abs(sin(t * (0.9 + b) + a * 20.0)) : 0.5;
            vec2 p = z - m;
            if (dot(p, p) > 260.0) continue;
            p = n < 2 ? turn(p, t * (0.5 + a) * (b < 0.5 ? 1.0 : -1.0) + a * 6.28) * vec2(1.0, 1.0 / lie) : turn(p * vec2(1.0, 2.0), a * 6.28);
            float dp = petal(p, 3.3) * lie * K, dm2 = maple(p, 5.8) * lie * K;
            o = over(o, paper.rgb, clamp(1.7 - (season.z > season.x ? dm2 : dp), 0.0, 1.0) * w * 0.6 * open_);
            o = over(o, dyed(mix(pink, ink.rgb, 0.15 + 0.4 * a + 0.25 * clamp(p.y / 3.3, -1.0, 1.0))), clamp(0.5 - dp, 0.0, 1.0) * season.x * open_);
            o = over(o, dyed(fire.rgb * (0.72 + 0.4 * b) * (1.0 - 0.35 * veins(p))), clamp(0.5 - dm2, 0.0, 1.0) * season.z * open_);
        }
        // The branch.
        bool onLeft = px.x < mid;
        float wideOf = onLeft ? gapL.y - gapL.x : gapR.y - gapR.x;
        // On a short stretch it is smaller, on a very short one it is not there.
        float B = min(K, wideOf / 150.0);
        vec2 e = vec2(onLeft ? px.x - gapL.x : gapR.y - px.x, px.y) / B;
        if (B > 0.85 && e.x > -8.0 && e.x < 100.0) {
            // It breathes in calm air; wind and rain bend it and shake it up
            // and down, in gusts, more toward its tip. Each side in its turn.
            float lag = onLeft ? 0.0 : 1.7, bend = max(e.x, 0.0) / 78.0;
            float puff = 0.45 + 0.55 * smoothstep(-0.5, 0.8, sin(t * 0.47 + lag) + 0.6 * sin(t * 0.83 + 2.0 * lag));
            float shake = 0.62 * sin(t * 2.9 - e.x * 0.022 + lag) + 0.30 * sin(t * 4.7 - e.x * 0.05 + 2.0 * lag);
            e.y -= 0.7 * bend * sin(t * 0.9 + e.x * 0.03 + lag) + gust * pow(bend, 1.2) * (1.2 + 8.4 * shake * puff);
            e.x -= gust * bend * 1.4 * shake * puff;
            vec4 under_ = o;
            o = vec4(0.0);
            float show = any * edge * smoothstep(-8.0, 6.0, e.x);
            float d = twig(e, vec2(-10.0, 3.0), vec2(20.0, 9.0), 2.3, 1.7);
            d = min(d, twig(e, vec2(20.0, 9.0), vec2(33.0, 7.6), 1.7, 1.4));
            d = min(d, twig(e, vec2(33.0, 7.6), vec2(47.0, 9.0), 1.4, 1.1));
            d = min(d, twig(e, vec2(47.0, 9.0), vec2(61.0, 11.0), 1.1, 0.8));
            d = min(d, twig(e, vec2(61.0, 11.0), vec2(80.0, 16.5), 0.8, 0.35));
            d = min(d, twig(e, vec2(18.0, 8.6), vec2(29.0, 13.5), 1.1, 0.8));
            d = min(d, twig(e, vec2(29.0, 13.5), vec2(38.0, 20.5), 0.8, 0.4));
            d = min(d, twig(e, vec2(43.0, 8.6), vec2(58.0, 3.4), 0.9, 0.35));
            d = min(d, twig(e, vec2(58.0, 10.6), vec2(68.0, 21.0), 0.7, 0.35));
            d = min(d, twig(e, vec2(8.0, 6.6), vec2(13.0, 13.0), 0.7, 0.35));
            o = over(o, paper.rgb, clamp(2.4 - d * B, 0.0, 1.0) * 0.85 * show);
            // Bark: cut along the wood, darker toward its foot.
            float bark = 0.62 + 0.38 * step(0.42, eNoise(vec2(e.x * 0.32, e.y * 1.7)));
            o = over(o, ink.rgb * bark * (0.92 - 0.25 * season.w), clamp(0.5 - d * B, 0.0, 1.0) * show);
            if (season.w > 0.01) {
                // Icicles: each its own length and bend, thick where it leaves
                // the wood, clear, with a bright flank; now and then one drips.
                for (int n = 0; n < 13; n++) {
                    float f = float(n), r = eHash(vec2(f, 701.0)), r2 = eHash(vec2(f, 709.0));
                    vec2 c = vec2(2.0 + 5.6 * f + 2.6 * (r2 - 0.5), 0.0);
                    if (abs(e.x - c.x) > 8.0) continue;
                    c.y = bough(c.x) + 0.7;
                    float z = (2.2 + 12.5 * r * r * r2 + (n == 2 || n == 6 || n == 10 ? 8.5 : 0.0)) * season.w;
                    vec2 g = e - c;
                    float v = clamp(g.y / z, 0.0, 1.0);
                    g.x -= 0.5 * sin(v * 2.4 + r * 9.0) - 0.5 * sin(r * 9.0);
                    float w = (0.55 + 0.085 * z) * pow(1.0 - v, 0.75) * (1.0 + 0.13 * sin(g.y * 1.9 + r * 20.0)) + 1.3 * exp(-max(g.y, 0.0) / 0.9);
                    float l = max(abs(g.x) - w, max(-g.y - 0.6, g.y - z));
                    float in_ = clamp(0.5 - l * B, 0.0, 1.0);
                    o = over(o, paper.rgb, clamp(1.7 - l * B, 0.0, 1.0) * 0.75 * show * season.w);
                    float flank = smoothstep(0.75, 0.15, abs(g.x + w * 0.55) * B);
                    float run3 = exp(-sq((g.y - z * 4.0 * fract(t * 0.11 + r)) / 1.3));
                    o = over(o, mix(paper.rgb, ink.rgb, 0.34 + 0.18 * v) + vec3(0.62 * flank + 0.45 * run3), in_ * 0.95 * show * season.w);
                    if (z > 7.0) {
                        float u = fract(t / (5.0 + 5.0 * r2) + r) * (5.0 + 5.0 * r2), fall = max(0.0, u - 3.6);
                        vec2 q2 = e - c - vec2(0.5 * sin(2.4 + r * 9.0) - 0.5 * sin(r * 9.0), z + 0.3 + 26.0 * fall * fall);
                        float dr = length(q2 * vec2(1.0, fall > 0.0 ? 0.6 : 1.0)) - 0.85 * smoothstep(1.0, 3.6, u);
                        o = over(o, vec3(0.95), clamp(0.5 - dr * B, 0.0, 1.0) * step(1.0, u) * show * season.w);
                    }
                }
                // Snow, in cushions that sag between the knots.
                float by = bough(e.x);
                float a1 = fract(e.x / 11.0) * 2.0 - 1.0, a2 = fract(e.x / 6.5 + 0.37) * 2.0 - 1.0;
                float pile = max((2.0 + 2.2 * eHash(vec2(floor(e.x / 11.0), 721.0))) * sqrt(max(0.0, 1.0 - a1 * a1)), (1.4 + 1.6 * eHash(vec2(floor(e.x / 6.5 + 0.37), 727.0))) * sqrt(max(0.0, 1.0 - a2 * a2)));
                pile = (pile + 1.0) * season.w * smoothstep(80.0, 60.0, e.x);
                float sn = max(by - 0.5 - pile - e.y, e.y - by - 0.5 + 0.5 * eNoise(vec2(e.x * 0.5, 9.0)));
                o = over(o, paper.rgb, clamp(1.5 - sn * B, 0.0, 1.0) * 0.6 * show * step(e.x, 79.0) * season.w);
                float lee = clamp((e.y - by + 0.5 + pile) / max(pile, 0.5), 0.0, 1.0);
                o = over(o, vec3(0.97) * (1.0 - 0.30 * lee * lee - 0.12 * step(0.55, lee) * step(0.5, fract((px.x + px.y) / 3.0))), clamp(0.5 - sn * B, 0.0, 1.0) * show * step(e.x, 79.0));
                // Red berries at the tips, each bunch under its own cap of snow.
                for (int n = 0; n < 4; n++) {
                    vec2 c = n == 0 ? vec2(39.0, 23.0) : (n == 1 ? vec2(69.0, 23.0) : (n == 2 ? vec2(60.0, 5.6) : vec2(13.5, 15.5)));
                    c.x += 0.5 * sin(t * 0.8 + float(n));
                    if (length(e - c) > 9.0) continue;
                    for (int k = 0; k < 6; k++) {
                        float f = float(k), a = f * 2.4 + float(n);
                        vec2 p = e - c - vec2(cos(a), sin(a) * 0.9) * 1.55 * sqrt(f) * season.w;
                        float bd = length(p) - 1.55 * season.w;
                        o = over(o, paper.rgb, clamp(1.3 - bd * B, 0.0, 1.0) * 0.8 * show * season.w);
                        o = over(o, accent.rgb * (0.95 - 0.28 * clamp(p.y, -1.0, 1.5)), clamp(0.5 - bd * B, 0.0, 1.0) * show);
                        o = over(o, vec3(1.0), clamp(0.5 - (length(p - vec2(-0.5, -0.55)) - 0.35) * B, 0.0, 1.0) * 0.85 * show * season.w);
                    }
                    vec2 p = e - c + vec2(0.0, 2.6);
                    float cp = max(length(p * vec2(0.55, 1.0)) - 1.7 * season.w, p.y - 0.5 - 0.5 * sin(e.x * 1.9));
                    o = over(o, vec3(0.96), clamp(0.5 - cp * B, 0.0, 1.0) * show * season.w);
                }
            }
            if (season.x + season.y + season.z > 0.01) for (int n = 0; n < 11; n++) {
                float f = float(n), r = eHash(vec2(f, 601.0));
                vec2 c = n < 4 ? (n == 0 ? vec2(12.0, 11.5) : (n == 1 ? vec2(28.0, 15.5) : (n == 2 ? vec2(39.0, 22.0) : vec2(5.0, 4.5))))
                    : (n < 7 ? (n == 4 ? vec2(33.0, 6.0) : (n == 5 ? vec2(59.0, 5.0) : vec2(48.0, 12.0)))
                    : (n < 9 ? (n == 7 ? vec2(66.0, 13.0) : vec2(80.0, 17.0)) : (n == 9 ? vec2(68.0, 22.5) : vec2(22.0, 7.0))));
                if (length(e - c) > 15.0) continue;
                vec2 p = turn(e - c, (r - 0.5) * 2.4 + 0.12 * sin(t * (0.9 + r) + r * 9.0) + 0.30 * gust * sin(t * (4.0 + 2.0 * r) + r * 30.0));
                if (season.x > 0.01) {
                    float z = (4.0 + 1.9 * r) * season.x, b = blossom(p, z) * B, u = clamp(length(p) / z, 0.0, 1.0);
                    o = over(o, paper.rgb, clamp(1.6 - b, 0.0, 1.0) * 0.8 * show * season.x);
                    // Pale at the edge, deep at the heart, a line down each petal.
                    vec3 bc = mix(mix(accent.rgb, pink, 0.55 + 0.45 * u), ink.rgb, 0.25 * r + 0.45 * u * u);
                    float a = atan(p.x, -p.y), fold = pow(abs(sin(2.5 * a)), 9.0);
                    o = over(o, bc * (1.0 - 0.35 * fold), clamp(0.5 - b, 0.0, 1.0) * show);
                    // Stamens.
                    vec2 sp2 = vec2(abs(fract(a * 7.0 / 6.2832) - 0.5) * 6.2832 / 7.0 * length(p), length(p) - z * 0.42);
                    o = over(o, vec3(1.0, 0.93, 0.80), clamp(0.5 - (length(sp2 - vec2(0.0)) - 0.42) * B, 0.0, 1.0) * show * season.x);
                    o = over(o, accent.rgb * 0.7, clamp(0.5 - (length(p) - 0.75) * B, 0.0, 1.0) * show * season.x);
                }
                if (season.y > 0.01) {
                    for (int k = 0; k < 3; k++) {
                        vec2 g = turn(p, k == 0 ? 1.0 : (k == 1 ? -0.9 : 0.05)) - vec2(0.0, 4.6);
                        float z = (4.8 + 1.7 * r) * season.y, l = leaf(g, z) * B;
                        o = over(o, paper.rgb, clamp(1.6 - l, 0.0, 1.0) * 0.8 * show * season.y);
                        // One half in the light, ribs, and a pale middle vein.
                        float rib = step(0.62, fract((g.y - abs(g.x) * 0.8) * 0.62));
                        float lit2 = 0.50 + 0.34 * step(0.0, g.x) - 0.20 * rib + 0.4 * clamp(0.9 - abs(g.x) * B * 1.6, 0.0, 1.0);
                        o = over(o, mix(paper.rgb, ink.rgb, lit2), clamp(0.5 - l, 0.0, 1.0) * show);
                    }
                }
                if (season.z > 0.01) {
                    float z = (6.0 + 2.6 * r) * season.z, b = maple(p, z) * B;
                    o = over(o, paper.rgb, clamp(1.7 - b, 0.0, 1.0) * 0.8 * show * season.z);
                    o = over(o, fire.rgb * (0.70 + 0.5 * r + 0.18 * clamp(-p.y / z, -1.0, 1.0)) * (1.0 - 0.42 * veins(p)), clamp(0.5 - b, 0.0, 1.0) * show);
                }
            }
            o.rgb = o.a > 0.003 ? dyed(o.rgb / o.a) * o.a : o.rgb;
            o += under_ * (1.0 - o.a);
            if (fest.y > 0.01) {
                // A string of lights hung along it, glowing in turn.
                float seg2 = e.x / 9.0, i = floor(seg2), z = fract(seg2) * 2.0 - 1.0;
                float cord = bough(e.x) + 1.2 + 3.0 * (1.0 - z * z);
                float in2 = step(-1.0, e.x) * step(e.x, 72.0) * fest.y * show;
                o = over(o, mix(paper.rgb, ink.rgb, 0.55), clamp(0.9 - abs(e.y - cord) * B, 0.0, 1.0) * in2);
                vec2 b2 = vec2(e.x - (i + 0.5) * 9.0, e.y - bough((i + 0.5) * 9.0) - 6.0);
                float r = eHash(vec2(i, onLeft ? 811.0 : 821.0)), hue = i - 4.0 * floor(i / 4.0);
                vec3 lamp = hue < 0.5 ? vec3(1.0, 0.30, 0.24) : (hue < 1.5 ? vec3(1.0, 0.80, 0.34) : (hue < 2.5 ? vec3(0.36, 0.88, 0.50) : vec3(0.42, 0.72, 1.0)));
                float on = 0.50 + 0.50 * sin(t * 1.4 + hue * 1.5708 + r), bd = length(b2 * vec2(1.25, 0.9)) - 1.55;
                o = over(o, lamp, clamp(0.55 * on * exp(-max(bd, 0.0) / 2.6), 0.0, 1.0) * in2);
                o = over(o, paper.rgb, clamp(1.2 - bd * B, 0.0, 1.0) * 0.35 * in2);
                o = over(o, mix(lamp * 0.55, mix(lamp, vec3(1.0), 0.35), on), clamp(0.5 - bd * B, 0.0, 1.0) * in2);
            }
        }
    }
    if (fest.z > 0.01) {
        // Paper lanterns that drift on the water, and a few let go into the sky.
        for (int n = 0; n < 2; n++) {
            float f = float(n), W = (n == 0 ? 46.0 : 71.0) * big;
            float x = px.x - t * (n == 0 ? 2.2 : 1.4) + f * 29.0, i = floor(x / W), r = eHash(vec2(i, 901.0 + f)), r2 = eHash(vec2(i, 907.0 + f));
            float climb = fract(t / 26.0 + r);
            vec2 c = vec2((i + 0.5 + 0.4 * (r2 - 0.5)) * W, n == 0 ? h - 7.0 * big + 0.9 * sin(t * 1.1 + r * 20.0) : mix(h - 8.0, 2.0, climb));
            vec2 p = vec2(x, px.y) - c;
            p = turn(p, 0.10 * sin(t * 0.9 + r * 12.0)) / (big * (n == 0 ? 1.0 : 0.72));
            float keep = step(r2, 0.72) * fest.z * open_ * (n == 0 ? 1.0 : smoothstep(0.0, 0.15, climb) * smoothstep(1.0, 0.75, climb));
            float ld = max(abs(p.x) - 2.9 - 0.10 * p.y, abs(p.y) - 3.9), flame = 0.86 + 0.14 * sin(t * 6.0 + r * 50.0);
            float cap = max(abs(p.x) - 3.5, abs(abs(p.y) - 4.1) - 0.5);
            vec3 warm2 = mix(fire.rgb, vec3(1.0, 0.66, 0.28), 0.65);
            o = over(o, warm2, clamp(0.45 * flame * exp(-length(max(abs(p) - vec2(2.9, 3.9), 0.0)) / 3.4), 0.0, 1.0) * keep);
            o = over(o, mix(warm2, vec3(1.0, 0.95, 0.78), exp(-dot(p - vec2(0.0, 1.0), p - vec2(0.0, 1.0)) / 7.0) * flame), clamp(0.5 - ld * big, 0.0, 1.0) * keep);
            o = over(o, paper.rgb, clamp(0.8 - cap * big, 0.0, 1.0) * 0.85 * keep);
            // Its light on the water, broken by the waves.
            if (n == 0) o.rgb += warm2 * keep * 0.55 * step(h - 4.5 * big, px.y) * exp(-abs(p.x + 0.8 * sin(px.y * 1.9 + t * 2.0)) / 2.4) * flame;
        }
    }
    if (fest.w > 0.01) {
        // Bats cross the sky in small flocks; a pumpkin sits by the clock.
        float x = px.x / big - t * 11.0, i = floor(x / 52.0), r = eHash(vec2(i, 921.0));
        vec2 p = vec2(x - (i + 0.5) * 52.0 - 16.0 * (r - 0.5), px.y / big - 9.0 - 9.0 * eHash(vec2(i, 923.0)) - 2.2 * sin(t * 1.3 + r * 30.0));
        float ax = abs(p.x) / 8.0, flap = sin(t * 10.0 + r * 40.0);
        float top = -(1.4 + 2.2 * flap) * sin(min(ax, 1.0) * 2.4), under3 = top + (2.9 - 1.1 * abs(sin(ax * 9.4))) * (1.0 - ax * 0.75);
        float wing = max(max(top - p.y, p.y - under3), (ax - 1.0) * 8.0);
        float body2 = min(length(p * vec2(1.3, 0.8) - vec2(0.0, 0.5)) - 1.7, max(abs(abs(p.x) - 0.9) - 0.55 - 0.4 * (p.y + 1.6), abs(p.y + 1.9) - 0.9));
        float bat = min(wing, body2) * big, there2 = step(r, 0.62) * fest.w * open_;
        o = over(o, paper.rgb, clamp(1.7 - bat, 0.0, 1.0) * 0.8 * there2);
        o = over(o, mix(ink.rgb, fire.rgb, 0.22), clamp(0.5 - bat, 0.0, 1.0) * there2);
        if (gapL.y - gapL.x > 150.0) {
            vec2 g = (px - vec2(gapL.y - 26.0 * big, h - 8.0 * big)) / big;
            float lobes = min(min(length(g * vec2(1.35, 1.0)), length((g - vec2(4.0, 0.3)) * vec2(1.35, 1.05))), length((g + vec2(4.0, -0.3)) * vec2(1.35, 1.05))) - 6.3;
            float stalk = seg(g, vec2(0.0, -5.5), vec2(1.5, -9.0)) - 0.9;
            vec2 q2 = vec2(abs(g.x), g.y);
            float eye = max(abs(q2.x - 3.0) - 1.7 - 0.55 * (q2.y + 1.0), abs(q2.y + 1.2) - 1.5);
            float grin = max(max(abs(g.x) - 5.2, abs(g.y - 2.4 + 0.07 * g.x * g.x) - 1.1), 0.9 - abs(fract(g.x / 2.8) - 0.5) * 2.8);
            float ember = 0.80 + 0.20 * sin(t * 5.0) * sin(t * 3.1);
            vec3 rind = vec3(0.95, 0.46, 0.12) * (0.62 + 0.38 * abs(cos(g.x * 0.78))) * (1.0 - 0.05 * max(g.y, 0.0));
            float w3 = fest.w * open_;
            o = over(o, vec3(1.0, 0.55, 0.15), 0.35 * ember * exp(-max(lobes, 0.0) / 4.0) * w3);
            o = over(o, paper.rgb, clamp(1.8 - min(lobes, stalk) * big, 0.0, 1.0) * 0.85 * w3);
            o = over(o, vec3(0.42, 0.55, 0.25), clamp(0.5 - stalk * big, 0.0, 1.0) * w3);
            o = over(o, rind, clamp(0.5 - lobes * big, 0.0, 1.0) * w3);
            o = over(o, vec3(1.0, 0.92, 0.55) * ember, clamp(0.6 - min(eye, grin) * big, 0.0, 1.0) * w3);
        }
    }
    if (hearts > 0.01) {
        // Hearts that rise from the sea and sway.
        for (int n = 0; n < 2; n++) {
            float f = float(n), W = (34.0 + 17.0 * f) * big, x = px.x - t * 1.5 + 19.0 * f, i = floor(x / W), r = eHash(vec2(i, 941.0 + f));
            float life = fract(t / (9.0 + 5.0 * r) + r * 7.0), z = (3.6 + 2.6 * eHash(vec2(i, 947.0 + f))) * big * smoothstep(0.0, 0.2, life);
            vec2 p = vec2(x - (i + 0.5) * W - 5.0 * sin(t * 0.8 + r * 20.0), px.y - mix(h - 4.0, 5.0, life));
            p = turn(p, 0.25 * sin(t * 1.1 + r * 9.0));
            float hd = heart(p, max(z, 0.6)), keep = step(r, 0.8) * hearts * open_ * smoothstep(1.0, 0.7, life);
            vec3 rose = mix(accent.rgb, vec3(1.0, 0.36, 0.50), 0.6);
            o = over(o, rose, 0.30 * exp(-max(hd, 0.0) / 3.0) * keep);
            o = over(o, paper.rgb, clamp(1.4 - hd, 0.0, 1.0) * 0.6 * keep);
            o = over(o, mix(rose, vec3(1.0), 0.45 * clamp(-p.y / max(z, 1.0), 0.0, 1.0)), clamp(0.5 - hd, 0.0, 1.0) * keep);
        }
    }
    if (mist > 0.01) {
        // The morning's mist: long flat banks low on the water, one behind the
        // other, that take the colour of the sun coming up through them.
        for (int n = 0; n < 3; n++) {
            float f = 2.0 - float(n), way = t * (1.1 + 0.6 * f) * (n == 1 ? -1.0 : 1.0) + 60.0 * f;
            float thick = eNoise(vec2((px.x + way) * 0.011, 961.0 + f)) * 0.7 + eNoise(vec2((px.x + way * 1.7) * 0.034, 967.0 + f)) * 0.3;
            float there3 = smoothstep(0.30 + 0.05 * f, 0.56, thick);
            // A clear upper edge that rolls, and below it the bank thins out.
            float edge2 = h - 3.0 - 6.0 * f - 7.0 * there3 * thick - 0.8 * sin((px.x + way * 2.0) * 0.075 + f * 2.0);
            float down2 = px.y - edge2;
            float veil = clamp(down2 + 0.5, 0.0, 1.0) * exp(-max(down2, 0.0) / (6.0 + 2.0 * f)) * there3;
            float lip = clamp(1.3 - abs(down2 - 0.8), 0.0, 1.0);
            float thread = burin(down2 + 0.8, 3.2, 0.40) * step(2.0, down2);
            vec3 tone = mix(paper.rgb, ink.rgb, 0.46 + 0.34 * lip + 0.16 * thread);
            tone = mix(tone, mix(fire.rgb, vec3(1.0, 0.88, 0.74), 0.35 + 0.35 * lip), clamp(litS * 0.8 + dusk * 0.45, 0.0, 0.75) * (0.55 + 0.45 * max(lip, thread)));
            o = over(o, tone, clamp(veil * mist * 1.25, 0.0, 0.92) * air_);
        }
    }
    if (haze.x > 0.01) {
        float m = eNoise(vec2(px.x * 0.011 - t * 0.10, px.y * 0.09 + 3.0)) * 0.6 + eNoise(vec2(px.x * 0.03 + t * 0.07, px.y * 0.16)) * 0.4;
        float mist = haze.x * smoothstep(0.30, 0.75, m) * 0.62 * air_;
        o = vec4(mix(paper.rgb, ink.rgb, 0.42) * mist, mist) + o * (1.0 - mist);
    }

    // The foot: a rule, a scale under it, and the rule's own beat.
    float rule = step(h - 1.0, px.y) * step(px.y, h) * (0.55 + 0.45 * run) * cutting;
    if (free > 0.5) {
        fragColor = o * qt_Opacity;
        return;
    }
    o = vec4(ink.rgb * rule, rule) + o * (1.0 - rule);
    float s = mod(abs(px.x - mid), 40.0);
    float tick = step(s, 1.0) * step(h, px.y) * step(px.y, h + 3.0) + step(mod(s, 8.0), 1.0) * step(h, px.y) * step(px.y, h + 1.5) * 0.5;
    tick *= 0.55 * cutting;
    o = vec4(ink.rgb * tick, tick) + o * (1.0 - tick);
    // The place of whichever is up, on the scale.
    float markS = step(abs(px.x - sun.x), max(0.6, 3.5 - (px.y - h))) * step(h, px.y) * smoothstep(0.0, 0.4, up.x);
    float markM = step(abs(px.x - moon.x), max(0.6, 3.5 - (px.y - h))) * step(h, px.y) * smoothstep(0.0, 0.4, up.y);
    o = vec4(accent.rgb * markS, markS) + o * (1.0 - markS);
    o = vec4(ink.rgb * markM, markM) + o * (1.0 - markM);
    fragColor = o * qt_Opacity;
}
