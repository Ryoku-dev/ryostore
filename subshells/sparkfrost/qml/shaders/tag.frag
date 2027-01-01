#version 440
#extension GL_GOOGLE_include_directive : require
// A title tag from the tag workshop (Settings → Identity), in one pass:
// its shape (capsule, ribbon, diamond, ice shard or cut corners) as a
// distance field, the fill from the deep colour on the left to the light
// one on the right, a glassy top, the outline, a glow round it, and the
// surface effects, each with its own intensity (0 = off), speed and
// colour (alpha 0 = the tag's own):
//   frost   ice that grows in from the edges, and needles outside them;
//   sweep   a beam of light that passes over every few seconds;
//   sparks  four-point stars that twinkle round the tag;
//   pulse   the tag and its glow breathing;
//   flow    the gradient flowing along the tag;
//   aurora  bands of aurora drifting through it;
//   flame   fire that licks up from its top;
//   orbit   lights that run round its outline;
//   rays    shafts of light through trees;   maple, petals, snow  what falls;
//   water   a lit surface at its foot;       embers  sparks that rise;
//   slash   a blade that cuts across;        ink     a dry brush round it;
//   veil    aurora standing on its top edge; stars   a small sky inside;
//   meteor  a falling star;                  constel stars joined by a line;
//   mist    fog along the foot;              beat    the music's bass;
//   koi     two fish along the foot;         lantern paper lanterns under it;
//   crystal ice grown at its corners;        rain    rain, and its splashes;
//   bolt    lightning that runs through;     rockets fireworks inside.
// Under them a tag can have a scene: 1 the torii in the red forest, 2 the
// red sun over the sea, 3 bamboo; 4 the polar night, 5 a galaxy, 6 the moon
// over pines. Scenes are painted in heights of the tag (r) from the tag's
// three colours, and what stands at their left rises a little over the edge
// (`pop`). Nothing in them is ruled: edges, sizes and places come from noise.
// The item is larger than the tag by `margin` on every side, for the glow,
// the needles and the sparks. Colours are opaque; the output is
// premultiplied.

// tools/build-shaders.sh builds it once for each scene (tag0 … tag6), with
// SCENE defined: a graphics driver takes seconds for all of them in one.
#ifdef SCENE
#define HAS(n) (SCENE == n)
#define NORTH (SCENE > 3)
#else
#define HAS(n) 1
#define NORTH 1
#endif

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;      // px, the whole item
    vec4 body;      // the tag: x, y, width, height, px
    float margin;   // px round the tag
    float shape;    // 0 capsule, 1 ribbon, 2 diamond, 3 shard, 4 cut corners,
                    // 5 slant, 6 ticket, 7 crest
    float t;        // seconds
    float outline;  // 0..1
    float glow;     // 0..1
    float seed;
    vec4 deep;      // the left colour
    vec4 light;     // the right colour
    vec4 fxA;       // intensity: frost, sweep, sparks, pulse
    vec4 fxB;       // intensity: flow, aurora, flame, orbit
    vec4 spA;       // speed of the same
    vec4 spB;
    vec4 cFrost;
    vec4 cSweep;
    vec4 cSparks;
    vec4 cPulse;
    vec4 cFlow;
    vec4 cAurora;
    vec4 cFlame;
    vec4 cOrbit;
    float scene;    // 0 none, 1..6
    float trim;     // 0..1, how much of the frame
    float bass;     // 0..1, the sound's, for beat
    float frame;    // 0 none, 1 line, 2 corners, 3 brush, 4 ice, 5 gold
                    // cracks, 6 blossom, 7 rope, 8 neon, 9 lacquer, 10 gilt,
                    // 11 dial, 12 lava, 13 wings
    float pure;     // 1 with the scene's own colours, 0 dyed by yours
    vec4 third;     // the scene's light: aurora, sun, nebula, moon
    vec4 cFrame;
    vec4 fxC;       // rays, maple, petals, water
    vec4 fxD;       // embers, slash, ink, veil
    vec4 fxE;       // stars, meteor, snow, constel
    vec4 fxF;       // mist, beat, -, -
    vec4 spC;
    vec4 spD;
    vec4 spE;
    vec4 spF;
    vec4 cRays;
    vec4 cMaple;
    vec4 cPetals;
    vec4 cWater;
    vec4 cEmbers;
    vec4 cSlash;
    vec4 cInk;
    vec4 cVeil;
    vec4 cStars;
    vec4 cMeteor;
    vec4 cSnow;
    vec4 cConstel;
    vec4 cMist;
    vec4 cBeat;
    vec4 fxG;       // crystal, rain, bolt, rockets; koi and lantern are fxF.zw
    vec4 spG;
    vec4 cKoi;
    vec4 cLantern;
    vec4 cCrystal;
    vec4 cRain;
    vec4 cBolt;
    vec4 cRockets;
    float matter;   // what the body is made of: 0 a plain plate, 1 ice,
                    // 2 molten gold, 3 aurora, 4 magma, 5 storm, 6 fire, 7 orbits
};
layout(binding = 1) uniform sampler2D art;
#if NORTH
layout(binding = 2) uniform sampler2D north;    // tools/art/north.py
#endif

float style;        // which sheet (ornate.glsl), by the frame
#include "ornate.glsl"

// Screen pixels in one of ours: a tag is often drawn larger than it is, and
// its edges must be as sharp as the screen, not as the drawing.
float fine = 1.0;

float hash21(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}

float noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), u.x),
               mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), u.x), u.y);
}

float fbm(vec2 p) {
    float v = 0.0;
    float a = 0.5;
    for (int i = 0; i < 4; i++) {
        v += a * noise(p);
        p = p * 2.03 + vec2(17.1, 9.2);
        a *= 0.5;
    }
    return v;
}

float sdRoundBox(vec2 p, vec2 b, float r) {
    vec2 q = abs(p) - b + r;
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

// Distance to the tag's outline, px: negative inside.
float shapeDist(vec2 p, float hw, float hh) {
    int s = int(shape + 0.5);
    if (s == 1) {
        // A ribbon: both ends cut in a swallowtail.
        float n = min(hh * 0.85, hw * 0.4);
        float k = n / hh;
        float ends = (abs(p.x) - (hw - n + k * abs(p.y))) / sqrt(1.0 + k * k);
        return max(abs(p.y) - hh, ends);
    }
    if (s == 2) {
        // A long diamond: flat top and bottom, pointed ends.
        float ends = (abs(p.x) + abs(p.y) - hw) * 0.70710678;
        return max(abs(p.y) - hh, ends);
    }
    if (s == 3) {
        // An ice shard: an uneven six-sided crystal, its sides broken at
        // different heights.
        vec2 v[6];
        v[0] = vec2(-hw + hh * 0.55, -hh);
        v[1] = vec2(hw - hh * 0.25, -hh);
        v[2] = vec2(hw, -hh * 0.2);
        v[3] = vec2(hw - hh * 0.7, hh);
        v[4] = vec2(-hw + hh * 0.15, hh);
        v[5] = vec2(-hw, hh * 0.3);
        float dd = dot(p - v[0], p - v[0]);
        float sg = 1.0;
        for (int i = 0, j = 5; i < 6; j = i, i++) {
            vec2 e = v[j] - v[i];
            vec2 w = p - v[i];
            vec2 b = w - e * clamp(dot(w, e) / dot(e, e), 0.0, 1.0);
            dd = min(dd, dot(b, b));
            bvec3 cnd = bvec3(p.y >= v[i].y, p.y < v[j].y, e.x * w.y > e.y * w.x);
            if (all(cnd) || all(not(cnd)))
                sg = -sg;
        }
        return sg * sqrt(dd);
    }
    if (s == 4) {
        // Cut corners, like the game's plates: top left and bottom right.
        float c = min(hh, hw) * 0.8;
        float box = sdRoundBox(p, vec2(hw, hh), 0.0);
        float tl = ((-hw - hh + c) - (p.x + p.y)) * 0.70710678;
        float br = ((p.x + p.y) - (hw + hh - c)) * 0.70710678;
        return max(box, max(tl, br));
    }
    if (s == 5) {
        // Slanted, both ends leaning the same way.
        float k = 0.5;
        return max(abs(p.y) - hh, (abs(p.x + p.y * k) - (hw - hh * k)) / sqrt(1.0 + k * k));
    }
    if (s == 6) {
        // A ticket: a round bite out of each end.
        float box = sdRoundBox(p, vec2(hw, hh), 2.0);
        return max(box, hh * 0.62 - length(vec2(abs(p.x) - hw, p.y)));
    }
    if (s == 7) {
        // A crest: cut shoulders and a point under the middle.
        float a = (abs(p.x) + abs(p.y) - hw - hh + hh * 0.7) * 0.70710678;
        float body = max(sdRoundBox(p, vec2(hw, hh), 0.0), a);
        float point = (abs(p.x) * 0.5 + p.y - hh - hh * 0.32) / 1.118;
        return min(body, max(point, hh * 0.5 - p.y));
    }
    // A capsule.
    return sdRoundBox(p, vec2(hw, hh), hh);
}

float hash11(float x) {
    return hash21(vec2(x, x * 1.37 + 3.1));
}

// How much of a shape at distance `x` (heights) covers this pixel.
float cover(float x) {
    return clamp(0.5 - x * body.w * fine, 0.0, 1.0);
}

// How far along the edge a point is, px, clockwise from the top left: along
// the straight sides as it is, round the ends by angle. No jumps, no shear.
float edgeRun(vec2 p, float hw, float hh) {
    float l = max(0.0, hw - hh);
    if (p.x > l)
        return 2.0 * l + hh * atan(p.x - l, -p.y);
    if (p.x < -l)
        return 4.0 * l + hh * (3.14159265 + atan(-l - p.x, p.y));
    return p.y < 0.0 ? p.x + l : 3.0 * l + 3.14159265 * hh - p.x;
}

// Not pow(x, 2.0): below zero it is no number on some cards.
float sq(float x) { return x * x; }
float segment(vec2 p, vec2 a, vec2 b) {
    vec2 e = b - a;
    vec2 w = p - a;
    return length(w - e * clamp(dot(w, e) / dot(e, e), 0.0, 1.0));
}

float starShape(vec2 q, float sz) {
    q = abs(q);
    return exp(-q.x / sz) * exp(-q.y * q.y / (0.05 * sz * sz)) + exp(-q.y / sz) * exp(-q.x * q.x / (0.05 * sz * sz));
}

// Small stars in a grid of cells; `far` 0..1 is how small.
float starField(vec2 r, float cell, float s, float keep) {
    vec2 id = floor(r / cell);
    float h = hash21(id + seed * 19.0);
    if (h > keep)
        return 0.0;
    vec2 at = (id + 0.2 + 0.6 * vec2(hash21(id + 4.7), hash21(id + 8.1))) * cell;
    float tw = 0.35 + 0.65 * pow(0.5 + 0.5 * sin(s * (0.8 + 2.0 * h) + h * 40.0), 2.0);
    vec2 q = (r - at) * body.w;
    float sz = 0.6 + 1.1 * hash21(id + 2.2);
    return clamp(exp(-dot(q, q) / (0.55 * sz)) + 0.55 * starShape(q, 1.5 * sz) * step(0.55, sz), 0.0, 1.0) * tw;
}

// How far the nearest crack is, where broken pieces meet.
float cracks(vec2 p) {
    vec2 id = floor(p), f = fract(p);
    float a = 9.0, b = 9.0;
    vec2 near = vec2(0.0), next = vec2(1.0);
    for (int j = -1; j <= 1; j++) {
        for (int i = -1; i <= 1; i++) {
            vec2 g = vec2(float(i), float(j));
            vec2 o = g + 0.1 + 0.8 * vec2(hash21(id + g), hash21(id + g + 7.7)) - f;
            float d = dot(o, o);
            if (d < a) {
                b = a; next = near;
                a = d; near = o;
            } else if (d < b) {
                b = d; next = o;
            }
        }
    }
    vec2 e = next - near;
    return abs(dot(0.5 * (near + next), e / max(0.001, length(e))));
}

// ── Painting
float ridge(vec2 p) {
    float v = 0.0;
    float a = 0.55;
    for (int i = 0; i < 4; i++) {
        v += a * (1.0 - abs(2.0 * noise(p) - 1.0));
        p = p * 2.1 + vec2(5.3, 11.7);
        a *= 0.48;
    }
    return v;
}

// Fine stars, a few brighter ones among them.
float dust(vec2 r, float s) {
    float v = 0.0;
    for (int i = 0; i < 2; i++) {
        float cell = 0.085 + 0.075 * float(i);
        vec2 q = r + float(i) * 3.7 + seed * 5.0;
        vec2 id = floor(q / cell);
        float h = hash21(id);
        if (h > 0.62)
            continue;
        vec2 o = (q - (id + 0.32 + 0.36 * vec2(hash21(id + 4.7), hash21(id + 8.1))) * cell) * body.w;
        float m = pow(hash21(id + 2.2), 5.0);
        float tw = 0.7 + 0.3 * sin(s * (1.0 + 3.0 * h) + h * 50.0);
        v += exp(-dot(o, o) / (0.30 + 0.45 * m)) * (0.22 + 0.9 * m) * tw;
    }
    return v;
}

// The aurora's curtains: x along, y up from the foot, 0..1. Each hangs from
// a line that folds on itself; where it folds it is seen edge on, brighter.
float foldLine(float a, float s, float k) {
    float w = noise(vec2(a * 0.8 + s * 0.05, s * 0.07 + k * 5.0)) * 1.7;
    return noise(vec2(a * 1.2 + w, s * 0.09 + k * 9.0)) * 0.75 + noise(vec2(a * 3.4 - w, s * 0.12 + k * 4.0)) * 0.25;
}
vec3 curtains(float x, float y, float s, vec3 low, vec3 high) {
    vec3 sum = vec3(0.0);
    for (int i = 0; i < 3; i++) {
        float k = float(i);
        float a = x * (0.85 + 0.45 * k) + k * 3.7;
        float f = foldLine(a, s, k);
        float slope = abs(foldLine(a + 0.05, s, k) - f) / 0.05;
        float up = y - (0.02 + 0.11 * k + 0.50 * f - 0.10);
        float fold = 0.35 + 1.25 * smoothstep(0.10, 1.10, slope);
        float strand = 0.35 + 0.65 * noise(vec2(a * 21.0 + f * 9.0, s * 0.45 + k * 3.0));
        strand *= 0.65 + 0.35 * noise(vec2(a * 57.0, s * 0.9 + k));
        float patch1 = smoothstep(0.12, 0.72, noise(vec2(a * 1.1 - s * 0.13, k * 3.0 + s * 0.05)));
        float len = 0.10 + 0.34 * noise(vec2(a * 4.0 + s * 0.12, k + 2.0));
        float lit = up > 0.0 ? (0.35 + 0.65 * smoothstep(0.0, 0.04, up)) * exp(-up / len) : 0.35 * exp(up * 16.0);
        vec3 c = mix(low, high, smoothstep(0.04, 0.50, up));
        c = mix(c, mix(low, vec3(1.0, 0.55, 0.75), 0.45), smoothstep(0.05, 0.0, abs(up - 0.01)) * 0.5);
        sum += c * lit * fold * strand * (0.12 + 0.88 * patch1) * (1.90 - 0.40 * k);
    }
    return 1.0 - exp(-sum * 1.5);
}

// ── The scenes. `r` in heights from the tag's top left; wide = its width.
const float artX = 0.98;    // where the thing at the left stands

// A gate in lacquer: two legs that lean in, a beam through them, the plaque,
// the double lintel with its ends drawn up and a dark roof on it; a straw
// rope with paper strips. Premultiplied.
float slab(vec2 q, vec2 b) {
    q = abs(q) - b;
    return max(q.x, q.y);
}
vec4 torii(vec2 r, vec3 hot, vec3 dark, vec3 sun) {
    vec2 q = r - vec2(artX, 0.81);
    float up = -q.y, ax = abs(q.x);
    float at = 0.305 - 0.055 * up;
    float k = clamp((ax - at) / 0.043, -1.0, 1.0);
    float bow = up - 0.62 * ax * ax * ax - 0.05 * ax * ax;
    float leg = max(abs(ax - at) - 0.043, max(-up - 0.01, up - 0.78));
    float foot = max(abs(ax - at) - 0.060, abs(up - 0.035) - 0.050);
    float nuki = slab(vec2(q.x, up - 0.580), vec2(0.415, 0.031));
    float plaque = slab(vec2(q.x, up - 0.690), vec2(0.056, 0.082));
    float lower = slab(vec2(q.x, bow - 0.772), vec2(0.485, 0.027));
    float upper = max(abs(bow - 0.838) - 0.041, ax - 0.560 - (bow - 0.838) * 0.7);
    float roof = max(abs(bow - 0.893) - 0.017, ax - 0.610 - (bow - 0.893) * 0.7);
    vec3 red = mix(hot, vec3(1.0), 0.06), shade = mix(dark, hot, 0.22) * 0.55;
    vec3 lamp = mix(sun, vec3(1.0), 0.25);
    vec4 o = vec4(0.0);
    // The legs are round: lit in front, a rim of the sun inside.
    vec3 c = mix(shade, red, sqrt(1.0 - k * k) * (0.62 - 0.38 * k));
    c = mix(c, lamp, 0.65 * smoothstep(-0.55, -0.95, k));
    c *= 1.0 - 0.50 * smoothstep(0.10, 0.0, 0.550 - up) * step(up, 0.550) - 0.45 * smoothstep(0.10, 0.0, 0.745 - up) * step(up, 0.745) * step(0.6, up);
    float on = cover(leg);
    o = vec4(c, 1.0) * on;
    on = cover(foot);
    o = vec4(mix(dark * 0.10, dark * 0.75, smoothstep(0.02, 0.085, up) * (0.5 - 0.5 * k)), 1.0) * on + o * (1.0 - on);
    on = cover(nuki);
    float lie = clamp((up - 0.549) / 0.062, 0.0, 1.0);
    o = vec4(mix(mix(shade, red, 0.35 + 0.65 * lie), lamp, 0.55 * smoothstep(0.80, 0.98, lie)), 1.0) * on + o * (1.0 - on);
    on = cover(plaque);
    float rim = slab(vec2(q.x, up - 0.690), vec2(0.034, 0.060));
    o = vec4(mix(dark * 0.16, mix(lamp, vec3(1.0, 0.80, 0.42), 0.55), max(cover(-rim), cover(slab(vec2(q.x, up - 0.690), vec2(0.007, 0.040))))), 1.0) * on + o * (1.0 - on);
    on = cover(lower);
    lie = clamp((bow - 0.745) / 0.054, 0.0, 1.0);
    o = vec4(mix(shade, red, 0.25 + 0.55 * lie), 1.0) * on + o * (1.0 - on);
    on = cover(upper);
    lie = clamp((bow - 0.797) / 0.082, 0.0, 1.0);
    o = vec4(mix(mix(shade, red, 0.45 + 0.55 * lie), lamp, 0.30 * smoothstep(0.35, 0.75, lie)), 1.0) * on + o * (1.0 - on);
    on = cover(roof);
    lie = clamp((bow - 0.876) / 0.034, 0.0, 1.0);
    o = vec4(mix(dark * 0.12, mix(hot, vec3(1.0), 0.55), smoothstep(0.55, 0.95, lie)), 1.0) * on + o * (1.0 - on);
    // The rope hangs between the legs, thicker in its middle.
    float bend = ax / 0.262;
    float sag = up - 0.500 + 0.055 * (1.0 - bend * bend);
    float th = 0.012 + 0.016 * (1.0 - bend * bend);
    on = cover(max(abs(sag) - th, ax - 0.262));
    float ply = 0.5 + 0.5 * sin(q.x * 105.0 + sag * 90.0);
    o = vec4(vec3(0.98, 0.86, 0.62) * (0.50 + 0.50 * ply) * (0.80 + 7.0 * sag), 1.0) * on + o * (1.0 - on);
    for (int i = 0; i < 3; i++) {
        float n = float(i) - 1.0;
        float dn = 0.448 + 0.022 * n * n - up;
        float x = q.x - 0.135 * n - 0.20 * dn * sin(t * 1.3 + n * 1.7);
        float fold = floor(dn / 0.042);
        float hang = max(abs(x - 0.013 * (fold - 1.0) * (1.0 - 2.0 * step(0.5, fract(n * 0.5 + 0.5)))) - 0.019, max(-dn, dn - 0.126));
        on = cover(hang);
        o = vec4(vec3(1.0, 0.98, 0.95) * (0.74 + 0.26 * fract(dn / 0.042)), 1.0) * on + o * (1.0 - on);
    }
    return o;
}

// Where the boughs are thick: over the whole top, open round the gate.
float boughs(vec2 r, float fl) {
    float open1 = exp(-sq((r.x - artX) * 1.55));
    return noise(r * vec2(2.0, 3.0) + 11.0 * fl + seed * 5.0) * 0.62 + noise(r * vec2(5.6, 6.8) + 5.0 * fl) * 0.38 + (0.36 - 0.07 * fl - 0.36 * open1 - r.y) * (0.95 + 0.2 * fl);
}

// The wood round the gate, without its stream.
vec3 forest(vec2 r, float wide, float s, vec3 hot, vec3 dark, vec3 sun) {
    vec2 g = (r - vec2(artX, 0.36)) * vec2(0.72, 1.15);
    float haze = fbm(r * vec2(1.3, 2.4) + vec2(s * 0.03, 4.0));
    float glow = exp(-dot(g, g) * 2.1) * (0.80 + 0.45 * haze);
    vec2 g2 = (r - vec2(wide * 0.80, 0.34)) * vec2(0.50, 1.3);
    glow += 0.48 * exp(-dot(g2, g2) * 1.8) * (0.55 + 0.7 * haze);
    vec3 fog = mix(dark * (0.42 + 0.55 * haze), hot * 0.92, clamp(glow * 1.05, 0.0, 1.0));
    fog = mix(fog, mix(hot, sun, 0.70), 0.75 * smoothstep(0.55, 1.15, glow));
    // The sun, low behind the gate.
    float disc = length(r - vec2(artX, 0.40)) - 0.250;
    vec3 c = mix(fog, mix(sun, vec3(1.0, 0.98, 0.94), 0.45), cover(disc) * 0.80);
    c += sun * 0.30 * exp(-max(disc, 0.0) * 9.0);
    // Three depths of trunks, the far ones lost in the light.
    for (int l = 0; l < 3; l++) {
        float fl = float(l);
        float cell = 0.21 + 0.25 * fl;
        float x = r.x + fl * 1.31 + seed;
        float id = floor(x / cell);
        float h = hash11(id + fl * 37.0);
        if (h > 0.82 - 0.14 * fl)
            continue;
        float lean = (hash11(id + 71.0 + fl) - 0.5) * 0.16;
        float bend = 0.018 * (1.0 + fl) * sin(r.y * 3.6 + h * 40.0);
        float mid = (id + 0.30 + 0.4 * hash11(id + 13.0 + fl)) * cell;
        // None before the gate.
        if (fl > 0.5 && abs(mid - fl * 1.31 - seed - artX) < 0.52)
            continue;
        float lx = x - mid - lean * (0.8 - r.y) - bend;
        float w = (0.008 + 0.012 * h + 0.015 * fl) * (0.85 + 0.35 * r.y + 0.9 * smoothstep(0.66, 0.84, r.y));
        float k = clamp(lx / w, -1.0, 1.0);
        float to = mid - fl * 1.31 - seed > artX ? -1.0 : 1.0;
        float bark = noise(vec2(lx * 62.0, r.y * 8.0 + id));
        vec3 trunk = mix(dark * 0.13, dark * 0.62, 0.5 * bark + 0.4 * sqrt(1.0 - k * k));
        trunk = mix(trunk, mix(hot, sun, 0.55), clamp(glow, 0.0, 1.0) * 0.80 * smoothstep(0.35, 0.95, k * to));
        trunk = mix(trunk, fog, 0.62 - 0.29 * fl);
        c = mix(c, trunk, cover(abs(lx) - w));
    }
    // The bank, its grass blade by blade and leaves lying in it.
    float edge = 0.735 + 0.05 * (noise(vec2(r.x * 2.6, 3.0)) - 0.5);
    float lit1 = clamp(glow, 0.0, 1.0);
    for (int l = 0; l < 2; l++) {
        float fl = float(l);
        float x = r.x / (0.026 + 0.010 * fl) + 7.0 * fl;
        float id = floor(x);
        float h = hash11(id + fl * 9.0);
        float tall = 0.030 + 0.065 * h * noise(vec2(r.x * 3.0, 4.0 + fl));
        float up = clamp((edge + 0.035 * fl - r.y) / tall, 0.0, 1.0);
        float w = abs(fract(x) - 0.5 - 0.35 * (h - 0.5) * up) - 0.5 * (1.0 - up);
        float on = cover(max(w * 0.026, edge + 0.035 * fl - tall - r.y));
        c = mix(c, mix(dark * 0.13, mix(dark, hot, 0.55), lit1 * (0.35 + 0.65 * h) * (0.4 + 0.6 * up)), on);
    }
    // Leaves, dab by dab: lit where the sun comes through, in clumps.
    for (int l = 0; l < 3; l++) {
        float fl = float(l);
        float cell = 0.052 + 0.012 * fl;
        vec2 q = r + vec2(0.012 * sin(s * 0.6 + r.y * 4.0 + fl), 0.005 * sin(s * 0.9 + r.x * 5.0));
        vec2 base = floor(q / cell - 0.5);
        for (int j = 0; j < 4; j++) {
            float jy = floor(float(j) * 0.5 + 0.1);
            vec2 id = base + vec2(float(j) - 2.0 * jy, jy);
            float h = hash21(id + 31.0 * fl);
            vec2 at = (id + 0.2 + 0.6 * vec2(hash21(id + 4.7), hash21(id + 8.1))) * cell;
            float m = boughs(at, fl);
            if (m < 0.44 + 0.13 * h)
                continue;
            float an = 6.2832 * hash21(id + 2.9) + 0.25 * sin(s * 0.8 + h * 20.0);
            vec2 o = q - at;
            o = vec2(o.x * cos(an) + o.y * sin(an), o.y * cos(an) - o.x * sin(an)) / cell;
            float d1 = (length(o * vec2(1.0, 1.55)) - 0.60 - 0.25 * h) * cell * 0.72;
            float under = boughs(at + vec2(0.0, 0.055), fl);
            float sh = clamp(0.42 + 3.4 * (m - under - 0.045) + 0.42 * (h - 0.5) + 0.55 * lit1 - 0.55 * smoothstep(0.62, 0.95, m), 0.0, 1.0);
            vec3 leaf = mix(mix(dark * 0.22, hot * 0.72, smoothstep(0.0, 0.55, sh)), mix(hot, mix(sun, vec3(1.0), 0.25), 0.68), smoothstep(0.55, 1.0, sh));
            leaf *= 0.88 + 0.24 * step(0.0, o.y);
            c = mix(c, mix(leaf, fog, 0.32 - 0.16 * fl), cover(d1));
        }
    }
    return c;
}

vec3 redForest(vec2 r, float wide, float s, vec3 hot, vec3 dark, vec3 sun) {
    float line = 0.80 + 0.008 * sin(r.x * 3.0) + 0.012 * (noise(vec2(r.x * 4.0, 1.0)) - 0.5);
    if (r.y < line)
        return forest(r, wide, s, hot, dark, sun);
    // The stream gives it all back, broken by its ripples.
    float dy = r.y - line;
    float rip = noise(vec2(r.x * 3.2 + s * 0.25, r.y * 46.0 - s * 1.2)) - 0.5;
    vec2 q = vec2(r.x + rip * (0.03 + 0.42 * dy), line - 0.015 - dy * 2.9);
    vec3 c = forest(q, wide, s, hot, dark, sun);
    vec4 gate = torii(q, hot, dark, sun);
    c = gate.rgb + c * (1.0 - gate.a);
    c = mix(c, dark * 0.35, 0.30) * (0.92 - 0.9 * dy);
    // Light on the crests, longer towards us.
    float crest = noise(vec2(r.x * 7.0 + s * 0.35, r.y * 52.0 - s * 1.5));
    float under = exp(-sq((r.x - artX) * 1.35)) + 0.16;
    c = mix(c, mix(sun, vec3(1.0), 0.35), smoothstep(0.66, 0.84, crest) * under * 0.80);
    return c * (0.55 + 0.45 * smoothstep(0.0, 0.03, dy));
}

float cloud(vec2 r, float s) {
    vec2 q = vec2(r.x * 0.95 - s * 0.020, r.y * 4.6);
    return fbm(q + fbm(q * 1.3 + 7.0) * 0.9);
}
vec3 dawn(vec2 r, float wide, float s, vec3 hot, vec3 dark, vec3 sun) {
    vec2 g = (r - vec2(artX, 0.42)) * vec2(0.55, 1.0);
    float near = exp(-dot(g, g) * 2.4);
    vec3 c = mix(dark * 0.32, hot * hot * 0.80, smoothstep(-0.05, 0.66, r.y));
    c = mix(c, mix(hot, sun, 0.55), near * 0.60);
    // Clouds in long banks, lit from the sun's side.
    float cl = cloud(r, s);
    float on = smoothstep(0.44, 0.68, cl);
    float rim = smoothstep(0.44, 0.52, cl) * smoothstep(0.64, 0.52, cl);
    vec3 cc = mix(dark * 0.42, mix(hot, sun, 0.35) * 0.80, clamp(near * 0.9 + 0.5 * (cloud(r + vec2(0.0, 0.05), s) - cl) * 4.0, 0.0, 1.0));
    c = mix(c, cc, on * 0.85);
    c += sun * rim * (0.10 + 0.55 * near);
    // Far hills, two of them, in haze.
    for (int i = 0; i < 2; i++) {
        float k = float(i);
        float top = 0.655 - (0.17 - 0.07 * k) * smoothstep(0.35, 0.95, ridge(vec2(r.x * (0.62 + 0.5 * k) + 4.0 * k + seed * 3.0, 2.0 + k)));
        c = mix(c, mix(mix(hot, dark, 0.55), dark * 0.30, 0.35 + 0.4 * k), cover(top - r.y) * 0.9);
    }
    return c;
}
vec3 seaOfSun(vec2 r, float wide, float s, vec3 hot, vec3 dark, vec3 sun) {
    float line = 0.64;
    if (r.y < line)
        return dawn(r, wide, s, hot, dark, sun);
    // The sea: swells that grow towards us.
    float dy = (r.y - line) / (1.0 - line);
    float z = 1.0 / (dy + 0.10);
    vec2 w = vec2((r.x - artX) * z * 0.85, z * 2.4 + s * 0.55);
    float swell = fbm(w * vec2(1.0, 1.4)) * 0.65 + noise(w * vec2(2.7, 3.6) + s * 0.3) * 0.35;
    vec3 c = dawn(vec2(r.x + (swell - 0.5) * 0.25, line - 0.05 - dy * 0.45), wide, s, hot, dark, sun) * (0.40 + 0.25 * swell);
    c = mix(c, dark * 0.16, smoothstep(0.52, 0.30, swell) * 0.75);
    // The path of light under the sun.
    float path1 = exp(-sq((r.x - artX) / (0.20 + 0.42 * dy)));
    float gli = noise(vec2(r.x * 15.0 + swell * 4.0, r.y * 52.0 - s * 1.1));
    c += mix(hot, sun, 0.75) * path1 * (0.22 + 1.1 * smoothstep(0.48, 0.80, gli));
    // Foam on the near crests.
    float crest = smoothstep(0.56, 0.62, swell) * smoothstep(0.72, 0.62, swell) * smoothstep(0.25, 0.9, dy);
    c += mix(sun, vec3(1.0), 0.5) * crest * (0.16 + 0.40 * smoothstep(0.45, 0.75, noise(r * vec2(30.0, 44.0) + s * 0.4)));
    return c;
}

vec3 bambooMist(vec2 r, float wide, float s, vec3 hot, vec3 dark, vec3 sun) {
    vec2 g = (r - vec2(wide * 0.44, 0.34)) * vec2(0.50, 1.1);
    float haze = fbm(r * vec2(1.1, 2.2) + vec2(s * 0.06, 0.0));
    float lit = exp(-dot(g, g) * 1.7) * (0.60 + 0.8 * haze);
    vec3 fog = mix(dark * 0.50, hot * hot * 0.95, clamp(lit * 0.9, 0.0, 1.0)) + sun * pow(lit, 2.4) * 0.60;
    vec3 c = fog;
    // Three depths of stems; the near ones round, dark and sharp.
    for (int l = 0; l < 3; l++) {
        float fl = float(l);
        float cell = 0.13 + 0.15 * fl;
        float wind = (0.010 + 0.012 * fl) * sin(s * 0.55 + r.x * 0.9 + fl * 2.0) * (1.0 - r.y);
        float x = r.x + wind + fl * 0.77 + seed * 2.0;
        float id = floor(x / cell);
        float h = hash11(id + fl * 31.0);
        if (h > 0.86)
            continue;
        float curve = (h - 0.4) * 0.12 * (0.9 - r.y) * (1.2 - r.y);
        float lx = x - (id + 0.25 + 0.5 * hash11(id + 5.0 + fl)) * cell - curve;
        float w = (0.012 + 0.015 * fl) * (0.75 + 0.6 * h);
        float seg = r.y * (1.9 + 1.1 * h) + h * 7.0;
        float node = smoothstep(0.045, 0.0, abs(fract(seg) - 0.5));
        float around = clamp(lx / w, -1.0, 1.0);
        float shade = sqrt(max(0.0, 1.0 - around * around)) * (0.55 + 0.45 * around);
        vec3 stalk = mix(dark * 0.10, mix(hot, sun, 0.35) * 0.85, shade * (0.30 + 0.70 * lit));
        stalk = mix(stalk, stalk * 0.4 + sun * 0.16, node);
        stalk = mix(stalk, fog, 0.52 - 0.25 * fl);
        stalk += mix(hot, sun, 0.5) * 0.34 * lit * exp(-sq((around - 0.45) * 5.0));
        c = mix(c, stalk, smoothstep(0.5 + 0.7 * (2.0 - fl), -0.5, (abs(lx) - w - 0.005 * node) * body.w));
    }
    // Leaves hanging in from above, one by one, in two depths.
    for (int l = 0; l < 2; l++) {
        float fl = float(l);
        float cell = 0.17 + 0.07 * fl;
        vec2 q = r + vec2(0.012 * sin(s * 0.8 + r.x * 2.0) + fl * 0.43, 0.0);
        vec2 idc = floor(q / cell);
        for (int j = -1; j <= 1; j++) {
            for (int i = -1; i <= 1; i++) {
                vec2 id = idc + vec2(float(i), float(j));
                float h = hash21(id + 23.0 * fl + seed * 3.0);
                vec2 at = (id + vec2(hash21(id + 1.7), hash21(id + 6.1))) * cell;
                float open1 = exp(-sq((at.x - fl * 0.43 - 1.0) * 1.6));
                if (h > 1.02 - 1.35 * at.y - 0.30 * open1 + 0.25 * (noise(at * 2.3) - 0.5))
                    continue;
                vec2 lp = q - at;
                float an = 0.5 + 2.1 * hash21(id + 9.0) + 0.08 * sin(s + h * 9.0);
                lp = vec2(lp.x * cos(an) + lp.y * sin(an), lp.y * cos(an) - lp.x * sin(an));
                float len = cell * (0.75 + 0.35 * h);
                float al = clamp(lp.x / len, 0.0, 1.0);
                lp.y -= (h - 0.5) * 0.9 * lp.x * lp.x / len;
                float wd = len * 0.24 * sqrt(al) * (1.0 - al) * 1.9;
                float on = cover(abs(lp.y) - wd) * step(0.0, lp.x) * step(lp.x, len);
                vec3 leaf = mix(dark * 0.16, mix(hot, sun, 0.45) * (0.40 + 0.75 * lit), hash21(id + 4.0) * 0.75 + 0.2 * step(0.0, lp.y));
                c = mix(c, mix(leaf, fog, 0.40 - 0.30 * fl), on * 0.92);
            }
        }
    }
    return mix(c, fog * 1.1, smoothstep(0.50, 1.05, r.y) * (0.20 + 0.60 * haze));
}

// Two stems near us, each with its own bend, and sprays of leaves.
// Premultiplied.
vec4 bambooNear(vec2 r, vec3 hot, vec3 dark, vec3 sun) {
    vec4 o = vec4(0.0);
    vec3 lamp = mix(sun, vec3(1.0), 0.20);
    for (int i = 0; i < 2; i++) {
        float k = 1.0 - float(i);
        float wind = 0.018 * sin(t * 0.7 + k) * (1.0 - r.y);
        float at = mix(0.80, 1.14, k) + mix(0.11, -0.09, k) * sq(0.9 - r.y) + wind;
        float w = mix(0.074, 0.050, k);
        float seg = r.y * mix(1.95, 2.6, k) + 0.36 + 0.41 * k;
        float node = fract(seg) - 0.5;
        float lx = r.x - at;
        w += 0.010 * smoothstep(0.055, 0.0, abs(node));
        float around = clamp(lx / w, -1.0, 1.0);
        float sh = sqrt(1.0 - around * around);
        vec3 stem = mix(dark * 0.30, mix(hot, sun, 0.25), clamp(sh * (0.62 + 0.42 * around), 0.0, 1.0));
        stem = mix(stem, lamp, 0.70 * exp(-sq((around - 0.42) * 6.0)));
        stem = mix(stem, lamp, 0.45 * smoothstep(-0.80, -0.97, around));
        stem *= 0.93 + 0.12 * noise(vec2(lx * 95.0, seg * 3.0));
        // The joint: a dark groove, a pale ring above it.
        stem = mix(stem, dark * 0.12, smoothstep(0.020, 0.006, abs(node - 0.010)));
        stem = mix(stem, mix(stem, lamp, 0.75), smoothstep(0.022, 0.008, abs(node + 0.030)) * sh);
        stem *= 1.0 - 0.30 * smoothstep(0.22, 0.03, node) * step(0.02, node);
        float on = cover(max(abs(lx) - w, mix(-0.20, -0.08, k) - r.y + 0.5 * lx * k)) * step(r.y, 0.985);
        o = vec4(stem, 1.0) * on + o * (1.0 - on);
    }
    // Sprays: four from the joints, five leaves in each, hung like a hand.
    for (int i = 0; i < 20; i++) {
        float n = floor(float(i) / 5.0 + 0.01), k = float(i) - 5.0 * n;
        float h = hash11(float(i) + 2.7), side = fract(n * 0.5) < 0.25 ? 1.0 : -1.0;
        vec2 from = vec2(n < 0.5 ? 1.10 : n < 1.5 ? 0.78 : n < 2.5 ? 1.20 : 0.74, n < 0.5 ? -0.10 : n < 1.5 ? 0.12 : n < 2.5 ? 0.30 : 0.50);
        from += vec2(side * (0.10 - 0.025 * k), 0.012 * k + 0.008 * sin(t * 0.9 + n));
        float an = 0.02 + 0.36 * k + 0.16 * (h - 0.5) + 0.07 * sin(t * (0.8 + 0.4 * h) + n * 2.0);
        vec2 q = r - from;
        q.x *= side;
        vec2 l = vec2(q.x * cos(an) + q.y * sin(an), q.y * cos(an) - q.x * sin(an));
        float len = 0.24 + 0.10 * h;
        float al = l.x / len;
        l.y -= 0.35 * l.x * l.x;
        float in1 = clamp(al, 0.0, 1.0);
        float wd = len * 0.36 * sqrt(in1) * (1.0 - in1) * (1.0 + 0.3 * h);
        float on = cover(max(abs(l.y) - wd, max(-l.x, l.x - len)));
        vec3 leaf = mix(mix(dark, hot, 0.35), mix(hot, lamp, 0.55), clamp(0.15 + 0.75 * h + (l.y < 0.0 ? 0.28 : 0.0), 0.0, 1.0));
        leaf = mix(leaf, lamp, 0.55 * cover(abs(l.y) - 0.004) * (1.0 - in1));
        o = vec4(leaf * (0.72 + 0.35 * in1), 1.0) * on + o * (1.0 - on);
    }
    return o;
}

#if NORTH
// The lake of the lock screen, modelled and rendered: the whole width of it
// in the tag, its far shore always at the same height. rgb, and what is land,
// what mirrors, what glows.
float shore;
vec2 northAt(vec2 r, float wide) {
    float part = min(1.0, 3.404 / wide);
    float from = clamp(0.875 - 0.80 * part, 0.0, 1.0 - part);
    shore = (0.885 - from) / part;
    return vec2(r.x / max(wide, 3.404), from + r.y * part);
}
vec4 northern(vec2 r, float wide, out vec3 mask) {
    vec2 uv = clamp(northAt(r, wide), vec2(0.002), vec2(0.998));
    float lod = max(0.0, log2(1280.0 / (max(wide, 3.404) * body.w * fine)) - 0.5);
    mask = textureLod(north, vec2(uv.x, (uv.y * 372.0 + 378.0) / 1264.0), lod).rgb;
    vec3 c = textureLod(north, vec2(uv.x, (uv.y * 372.0 + 2.0) / 1264.0), lod).rgb;
    return vec4(c, dot(c, vec3(0.30, 0.55, 0.15)));
}
// Someone is home: the hut's window, and its light on the snow.
vec3 window(vec2 r, float wide) {
    vec2 uv = northAt(r, wide) - vec2(0.803, 0.720);
    uv *= vec2(3.404, 1.0);
    float pane = smoothstep(0.022, 0.012, max(abs(uv.x), abs(uv.y)));
    return vec3(1.0, 0.66, 0.30) * (1.3 * pane + 0.55 * exp(-length(uv * vec2(1.0, 1.25)) * 15.0)) * (0.93 + 0.07 * sin(t * 2.3) * sin(t * 1.7));
}
vec3 polarNight(vec2 r, float wide, float s, vec3 cold, vec3 dark, vec3 low, vec3 high) {
    vec3 m;
    vec4 l = northern(r, wide, m);
    vec3 sky = mix(dark * 0.05, dark * 0.42, smoothstep(0.0, 0.9, r.y)) + vec3(0.86, 0.93, 1.0) * dust(r, s) * 0.9;
    vec3 au = curtains(r.x, 0.80 - r.y, s, low, high);
    sky = sky * (1.0 - 0.4 * au.g) + au * 1.15;
    vec3 wash = curtains(r.x, 0.42, s, low, high);
    vec3 ground = l.a * mix(cold, vec3(1.0), 0.42) * 0.92 + l.a * (low * 0.55 + wash) * (0.30 + 0.55 * wash.g);
    ground += mix(low, cold, 0.45) * m.b * (0.50 + 0.14 * sin(s * 0.9 + r.x * 3.0));
    float dy = max(0.0, r.y - shore), rip = (noise(vec2(r.x * 5.0 + s * 0.1, r.y * 70.0 - s * 0.6)) - 0.5) * (0.02 + 0.4 * dy);
    vec3 deep1 = curtains(r.x + rip, 0.10 + dy * 3.4, s, low, high) * 0.85 + dark * 0.14;
    ground = mix(ground, deep1 + ground * 0.35, m.g * 0.85);
    return mix(sky, ground, smoothstep(0.25, 0.75, m.r)) + window(r, wide);
}
vec3 moonLake(vec2 r, float wide, float s, vec3 cold, vec3 dark, vec3 moon) {
    vec3 m;
    vec4 l = northern(r, wide, m);
    vec2 q = r - vec2(1.24, 0.36);
    const float rad = 0.30;
    float d = length(q), near = exp(-dot(q * vec2(0.6, 1.0), q * vec2(0.6, 1.0)) * 2.2);
    vec3 sky = mix(dark * 0.07, dark * 0.60, smoothstep(0.0, 0.95, r.y)) + vec3(0.88, 0.94, 1.0) * dust(r, s) * (1.0 - near) * 0.9;
    vec3 halo = mix(cold, moon, 0.55);
    sky += halo * (0.34 * exp(-max(d - rad, 0.0) * 5.5) + 0.10 * smoothstep(0.035, 0.0, abs(d - rad * 1.62)));
    vec3 face = textureLod(north, vec2((clamp(q.x / rad / 2.06 + 0.5, 0.0, 1.0) * 508.0 + 2.0) / 1280.0, (clamp(q.y / rad / 2.06 + 0.5, 0.0, 1.0) * 508.0 + 754.0) / 1264.0), max(0.0, log2(512.0 / (2.06 * rad * body.w * fine)) - 0.7)).rgb;
    sky = mix(sky, mix(moon, vec3(1.0), 0.25) * pow(max(face.r, 0.0), 1.55) * 1.12, smoothstep(0.2, 0.8, face.g) * step(d, rad * 1.06));
    // Thin cloud passes before it.
    float cl = smoothstep(0.50, 0.82, fbm(vec2(r.x * 0.8 - s * 0.03, r.y * 4.6) + fbm(r * vec2(1.4, 4.0)) * 0.7));
    sky = mix(sky, mix(dark * 0.7, halo * 0.75, near), cl * 0.55);
    vec3 ground = l.a * mix(cold, moon, 0.25 + 0.45 * near) * (0.62 + 0.75 * near);
    ground += cold * m.b * 0.30;
    float dy = max(0.0, r.y - shore);
    float road = exp(-sq((r.x - 1.24) / (0.16 + 1.4 * dy))) * (0.35 + 0.9 * smoothstep(0.42, 0.80, noise(vec2(r.x * 11.0, r.y * 90.0 - s * 0.8))));
    ground = mix(ground, dark * 0.30 + ground * 0.45 + halo * road * 0.95, m.g * 0.85);
    return mix(sky, ground, smoothstep(0.25, 0.75, m.r)) + window(r, wide);
}
// Seen from above and laid on its side: old stars, young arms, gas that burns.
vec4 spiral(vec2 r, float s, vec3 cold, vec3 neb) {
    vec2 q = r - vec2(1.02, 0.47);
    q = vec2(q.x * 0.940 + q.y * 0.342, q.y * 0.940 - q.x * 0.342);
    vec2 p = vec2(q.x, q.y * 2.05) / 1.02;
    float an = -s * 0.045;
    p = vec2(p.x * cos(an) - p.y * sin(an), p.x * sin(an) + p.y * cos(an));
    float R = length(p);
    vec3 g = vec3(0.0);
    if (R < 0.98) {
        g = textureLod(north, vec2((p.x * 0.5 + 0.5) * 508.0 + 514.0, (p.y * 0.5 + 0.5) * 508.0 + 754.0) / vec2(1280.0, 1264.0), max(0.0, log2(512.0 / (2.04 * body.w * fine)) - 0.2)).rgb;
        g *= g;
    }
    float core = exp(-dot(q, q * vec2(1.0, 2.2)) * 85.0);
    vec3 c = vec3(1.0, 0.80, 0.56) * g.r * 1.15 + mix(cold, vec3(0.75, 0.88, 1.0), 0.35) * g.g * 1.7 + mix(neb, vec3(1.0, 0.40, 0.62), 0.5) * g.b * 1.9;
    c += vec3(1.0, 0.93, 0.80) * (core * 1.2 + 0.20 * exp(-length(q) * 9.0));
    c += mix(cold, neb, 0.5) * 0.10 * exp(-R * 2.2);
    c = 1.0 - exp(-c * 1.25);
    return vec4(c, max(c.r, max(c.g, c.b)));
}
vec3 deepSpace(vec2 r, float s, vec3 cold, vec3 dark, vec3 neb) {
    vec2 q = r * vec2(0.55, 1.1) + vec2(s * 0.006, seed * 9.0);
    vec2 w = vec2(fbm(q * 1.5 + s * 0.01), fbm(q * 1.5 + 5.2));
    float gas = fbm(q * 1.3 + w * 1.5), lane = smoothstep(0.48, 0.72, fbm(q * vec2(2.0, 3.0) + w * 2.2 + 20.0));
    vec3 c = dark * 0.13 + neb * sq(smoothstep(0.38, 0.86, gas)) * 0.62 + cold * sq(smoothstep(0.50, 0.90, fbm(q * 2.1 - w * 1.2 + 8.0))) * 0.45;
    c *= 1.0 - 0.80 * lane;
    c += vec3(0.92, 0.95, 1.0) * dust(r, s) * (1.0 - 0.5 * lane) * 1.1;
    vec4 g = spiral(r, s, cold, neb);
    return g.rgb + c * (1.0 - g.a * 0.85);
}
#endif

// Things that drift down (or up): colour and alpha, premultiplied.
// kind 0 a maple leaf, 1 a petal, 2 a flake, 3 an ember.
vec4 drift(vec2 px, float kind, float s, float amt, vec3 a, vec3 b) {
    vec4 sum = vec4(0.0);
    // One more comes little by little, and all of them grow clearer.
    float count = 2.0 + 10.0 * amt;
    float clear = 0.45 + 0.55 * amt;
    float up = step(2.5, kind);
    for (int i = 0; i < 12; i++) {
        float k = float(i);
        if (k >= count)
            break;
        float h = hash11(k + kind * 23.0 + seed * 11.0);
        float h2 = hash11(k * 1.7 + 40.0 + kind);
        float life = fract(s * (0.10 + 0.08 * h) + h2);
        float turn = floor(s * (0.10 + 0.08 * h) + h2);
        float x = hash11(k * 3.1 + turn * 5.7 + kind) * size.x;
        x += (up > 0.5 ? 5.0 : 13.0) * sin(life * 7.0 + h * 9.0) - (1.0 - up) * 12.0 * life;
        float y = mix(-3.0, size.y + 3.0, up > 0.5 ? 1.0 - life : life);
        vec2 q = px - vec2(x, y);
        float al = smoothstep(0.0, 0.12, life) * smoothstep(1.0, 0.8, life) * min(1.0, count - k) * clear;
        // Gone before the item's own edge.
        vec2 rim = min(vec2(x, y), size - vec2(x, y));
        al *= smoothstep(2.5, 8.0, min(rim.x, rim.y));
        if (dot(q, q) > 80.0)
            continue;
        float shape1;
        float tone = h;
        if (kind < 1.5) {
            // It turns as it falls, and shows its thin side.
            float an = s * (0.8 + h) + h * 20.0;
            q = vec2(q.x * cos(an) - q.y * sin(an), q.x * sin(an) + q.y * cos(an));
            q.x /= 0.35 + 0.65 * abs(sin(s * (1.1 + h2) + h * 6.0));
            // Some are nearer: larger, and out of focus.
            float close = step(0.80, h);
            float rad = (kind < 0.5 ? 2.4 : 1.9) + 2.0 * h2 + 1.4 * close;
            float soft = 1.0 + 1.6 * close;
            if (kind < 0.5) {
                // A maple leaf: seven points, the middle one longest, a stem.
                float th = abs(atan(q.x, -q.y));
                float reach = max(1.0 - th * 2.2, max(0.92 - abs(th - 0.80) * 2.3, max(0.72 - abs(th - 1.60) * 2.3, 0.42 - abs(th - 2.35) * 1.8)));
                reach = rad * 1.45 * max(reach, 0.30);
                float vein = smoothstep(0.35, 0.0, abs(q.x)) * step(q.y, 0.0);
                shape1 = clamp((reach - length(q)) * fine * 0.55 / soft + 0.5, 0.0, 1.0) * (1.0 - 0.35 * close);
                tone = clamp(h * 0.6 + 0.45 * length(q) / rad - 0.35 * vein, 0.0, 1.0);
                shape1 = max(shape1, clamp((0.38 - abs(q.x)) * fine + 0.5, 0.0, 1.0) * step(0.0, q.y) * step(q.y, rad * 1.1) * 0.8);
            } else {
                // Notched at the tip, darker at the base.
                float notch = 0.35 * rad * smoothstep(0.35 * rad, 0.0, abs(q.x)) * step(0.0, q.y);
                shape1 = clamp(((1.0 - length(q / vec2(rad * 0.60, rad))) * rad * 0.7 - notch) / soft + 0.4, 0.0, 1.0) * (1.0 - 0.3 * close);
                tone = clamp(0.5 - 0.6 * q.y / rad, 0.0, 1.0);
            }
        } else if (kind < 2.5) {
            shape1 = exp(-dot(q, q) / (0.7 + 1.6 * h2));
        } else {
            shape1 = exp(-dot(q, q) / (0.5 + 0.7 * h2)) + 0.35 * exp(-dot(q, q) / 7.0);
            shape1 *= 0.65 + 0.35 * sin(s * 6.0 + h * 30.0);
        }
        shape1 = clamp(shape1 * al, 0.0, 1.0);
        sum = vec4(mix(a, b, tone), 1.0) * shape1 + sum * (1.0 - shape1);
    }
    return sum;
}

#if HAS(0)
// ── What a tag without a scene is made of. Large shapes, three colours that
// are far apart, and something that moves at every look.
// Cells: which one, where its middle is, and how far its wall.
float cells(vec2 q, out vec2 id, out vec2 off) {
    vec2 n = floor(q), f = fract(q);
    float best = 9.0;
    for (int j = -1; j <= 1; j++)
        for (int i = -1; i <= 1; i++) {
            vec2 g = vec2(float(i), float(j)), c = g + 0.12 + 0.76 * vec2(hash21(n + g), hash21(n + g + 19.7)) - f;
            float e = dot(c, c);
            if (e < best) {
                best = e;
                off = c;
                id = n + g;
            }
        }
    float wall = 9.0;
    for (int j = -2; j <= 2; j++)
        for (int i = -2; i <= 2; i++) {
            vec2 g = vec2(float(i), float(j)), c = g + 0.12 + 0.76 * vec2(hash21(n + g), hash21(n + g + 19.7)) - f, w = c - off;
            if (dot(w, w) > 1e-4)
                wall = min(wall, dot(0.5 * (off + c), normalize(w)));
        }
    return wall;
}
vec3 heatRamp(float x, vec3 dk, vec3 md, vec3 hi) {
    vec3 c = mix(dk * 0.10, dk * 1.15, smoothstep(0.0, 0.34, x));
    c = mix(c, md, smoothstep(0.28, 0.60, x));
    c = mix(c, hi, smoothstep(0.56, 0.84, x));
    return mix(c, vec3(1.0, 0.98, 0.92), smoothstep(0.86, 1.12, x));
}
vec3 substance(int m, vec2 r, float wide, float s, vec3 dk, vec3 md, vec3 ac) {
    vec3 c = dk;
    float u = r.x / wide;
    if (m == 1) {
        // Ice: shards in two depths, each catching the light in its turn,
        // and the other colour passing through from behind.
        vec2 id, off, id2, off2;
        vec2 q = vec2(r.x + 0.35 * r.y, r.y) * vec2(1.25, 1.55) + seed * 9.0;
        float wall = cells(q, id, off);
        float deepWall = cells(q * 0.62 + vec2(4.0 + 0.10 * sin(s * 0.5), 2.0 + 0.06 * cos(s * 0.4)), id2, off2);
        float h = hash21(id + 3.0), tilt = dot(off, vec2(0.55, 0.85));
        float turn = pow(0.5 + 0.5 * cos(h * 40.0 + s * 0.9 - r.x * 1.3), 5.0);
        float through = exp(-sq((u - 0.5 - 0.55 * sin(s * 0.31)) * 2.6)) + 0.6 * exp(-sq((u - 0.5 + 0.55 * sin(s * 0.23 + 1.0)) * 3.2));
        c = mix(dk * 0.14, mix(dk, md, 0.30), clamp(0.05 + 0.55 * h + 0.75 * tilt, 0.0, 1.0));
        c += ac * 0.62 * through * (0.25 + 0.75 * hash21(id2)) * (0.55 + 0.45 * r.y);
        c += mix(md, ac, 0.25) * 0.22 * smoothstep(0.05, 0.0, deepWall);
        c += mix(md, vec3(1.0), 0.45) * turn * (0.30 + 0.7 * clamp(0.5 + tilt, 0.0, 1.0)) * 0.80;
        c += mix(md, vec3(1.0), 0.65) * (0.55 * smoothstep(0.045, 0.005, wall) + 0.22 * exp(-wall * 14.0)) * (0.45 + 0.75 * turn);
    } else if (m == 2) {
        // Gold that has not set: folds that slide, a hard light on their backs.
        float lean = r.x * 0.62 - r.y * 0.50 + seed * 5.0 - s * 0.10;
        float w = noise(vec2(lean * 1.3, r.y * 0.9 + s * 0.13)) + 0.45 * noise(vec2(lean * 2.9 + 4.0, r.y * 1.7 - s * 0.10));
        float x = 0.5 + 0.5 * sin(lean * 5.2 + w * 5.0);
        float fine1 = 0.5 + 0.5 * sin(lean * 13.0 + w * 9.0 + r.y * 2.0);
        x = clamp(x * 0.86 + 0.14 * fine1, 0.0, 1.0);
        c = mix(dk * 0.45, mix(dk, md, 0.55), smoothstep(0.0, 0.42, x));
        c = mix(c, md, smoothstep(0.35, 0.72, x));
        // What lies under a fold is lit by the next one, warm.
        c = mix(c, ac * 0.80, 0.55 * smoothstep(0.30, 0.10, x) * smoothstep(0.0, 0.10, x));
        c += vec3(1.0, 0.96, 0.82) * (0.75 * pow(x, 10.0) + 0.25 * pow(fine1, 9.0) * x);
    } else if (m == 3) {
        // The sky itself: curtains over a dark ridge, and their light on snow.
        c = mix(dk * 0.10, dk * 0.55, r.y) + vec3(0.9, 0.95, 1.0) * dust(r, s);
        vec3 au = curtains(r.x * 0.92 + 2.0, 1.06 - r.y * 1.10, s * 1.9, ac, md);
        c = c * (1.0 - 0.6 * max(au.g, au.b)) + au * 1.35;
        float top = 0.78 - 0.20 * ridge(vec2(r.x * 0.75 + seed * 7.0, 2.0)) + 0.03 * noise(vec2(r.x * 12.0, 1.0));
        vec3 snow = mix(dk * 0.20, mix(ac, md, 0.35) * 0.75, smoothstep(0.35, 0.85, ridge(vec2(r.x * 3.2 + (r.y - top) * 2.0, r.y * 2.2))));
        c = mix(c, snow, cover(top - r.y));
    } else if (m == 4) {
        // Magma: plates that drift, the fire between them, heat that runs along.
        vec2 id, off;
        vec2 q = r * vec2(1.15, 1.45) + vec2(s * 0.06, seed * 7.0) + 0.30 * vec2(noise(r * 2.3 + s * 0.10), noise(r * 2.3 + 9.0));
        float wall = cells(q, id, off);
        float run = 0.62 + 0.38 * sin(s * 1.5 - r.x * 1.9 + 2.0 * noise(vec2(r.x, s * 0.3)));
        float hot = exp(-wall * (15.0 - 8.5 * run)) * (0.72 + 0.50 * run) + 0.10 * fbm(r * 3.0 - s * 0.2);
        c = heatRamp(hot, dk, md, ac);
        float rough = fbm(q * 4.5 + id * 3.0);
        vec3 rock = vec3(0.060, 0.040, 0.042) + dk * 0.28 * rough + md * 0.22 * smoothstep(0.25, -0.5, dot(off, vec2(0.4, 0.9)) + 0.25 * rough);
        c = mix(c, rock + md * 0.35 * hot, smoothstep(0.07, 0.15, wall - 0.05 * run));
    } else if (m == 5) {
        // A storm held in glass: cloud, and arcs that never lie still.
        float cl = fbm(r * vec2(0.9, 1.7) + vec2(-s * 0.12, fbm(r * 1.6 + s * 0.06) * 1.6));
        c = mix(dk * 0.12, mix(dk, md, 0.45), smoothstep(0.30, 0.78, cl));
        float k0 = floor(s * 1.1), ph = fract(s * 1.1), flash = step(0.55, hash11(k0 + 2.0)) * (exp(-ph * 7.0) + 0.6 * exp(-sq((ph - 0.22) * 22.0)));
        c += mix(md, ac, 0.5) * flash * 0.55 * smoothstep(0.35, 0.8, cl);
        for (int i = 0; i < 3; i++) {
            float k = float(i), x = r.x * (1.0 + 0.3 * k) + k * 17.0;
            float y = 0.5 + 0.62 * (noise(vec2(x * 1.1 - s * 0.35, s * 0.5 + k)) - 0.5) + 0.34 * (noise(vec2(x * 3.4, s * 1.3 + k * 3.0)) - 0.5) + 0.13 * (noise(vec2(x * 9.0, s * 3.0 + k)) - 0.5);
            float off1 = abs(r.y - y), on = smoothstep(0.30, 0.62, noise(vec2(x * 0.8 + s * 0.6, s * 0.9 + k * 5.0))) * (0.75 + 0.9 * flash);
            vec3 arc = i == 1 ? ac : md;
            c += arc * on * (0.55 * exp(-off1 * 9.0) + 0.5 * exp(-off1 * 26.0)) + vec3(1.0) * on * smoothstep(0.045, 0.008, off1) * 0.95;
        }
    } else if (m == 6) {
        // Fire from the foot up.
        vec2 q = vec2(r.x * 1.25, r.y * 0.85 + s * 0.85);
        q.x += 0.45 * (fbm(q * 1.5 + 4.0) - 0.5);
        float n = fbm(q * vec2(1.3, 0.9)) * 0.65 + fbm(q * vec2(2.9, 1.9) + vec2(3.0, s * 0.5)) * 0.35;
        float x = (n - 0.5) * 2.5 + 0.10 + 0.72 * r.y;
        c = heatRamp(x, dk, md, ac);
    } else {
        // Worlds round the star of the tag, gas and dust behind them.
        vec2 q = r * vec2(0.6, 1.0) + vec2(s * 0.02, seed * 9.0);
        float w = fbm(q * 1.5), gas = fbm(q * 1.4 + w * 1.8), gas2 = fbm(q * 2.2 - w * 1.5 + 8.0);
        c = dk * 0.20 + md * sq(smoothstep(0.34, 0.82, gas)) * 0.60 + ac * sq(smoothstep(0.44, 0.86, gas2)) * 0.52;
        c += vec3(0.95, 0.97, 1.0) * dust(r, s) * 1.1;
        vec2 o = r - vec2(0.72, 0.5);
        float R = length(o * vec2(1.0, 2.3));
        c += mix(ac, vec3(1.0), 0.3) * 0.50 * exp(-R * 2.6);
        for (int i = 0; i < 4; i++) {
            float k = float(i), a = 0.62 + k * (wide - 1.15) / 3.9, b = 0.27 + 0.085 * k;
            vec2 e = o / vec2(a, b);
            float l = length(e), g = abs(l - 1.0) * l / max(length(e / vec2(a, b)), 1e-3);
            c += mix(md, vec3(1.0), 0.45) * 0.60 * clamp(1.15 - g * body.w * fine * 0.8, 0.0, 1.0);
            float an = s * (0.75 - 0.13 * k) + k * 2.4, rad = 0.135 + 0.055 * hash11(k + 2.0);
            vec2 d1 = (o - vec2(cos(an) * a, sin(an) * b)) / rad;
            float z = 1.0 - dot(d1, d1), fr = sin(an) * 0.5 + 0.5;
            vec3 tint = i == 0 ? ac : i == 1 ? mix(md, vec3(1.0), 0.35) : i == 2 ? vec3(1.0, 0.60, 0.42) * (0.4 + 0.6 * pure) + md * 0.6 * (1.0 - pure) : mix(ac, md, 0.6);
            c += tint * 0.28 * exp(max(z, -9.0) * 0.9) * step(z, 0.0);
            vec2 sunw = normalize(-o + vec2(1e-3));
            float day = clamp(dot(vec3(d1, sqrt(max(z, 0.0))), normalize(vec3(sunw, 0.65))), 0.0, 1.0);
            c = mix(c, tint * (0.28 + 1.10 * day) + vec3(1.0) * pow(day, 12.0) * 0.45, clamp(z * rad * body.w * fine * 0.5 + 0.5, 0.0, 1.0) * step(-0.8, z));
        }
    }
    return c;
}
#endif

// The scene at a point, and what stands before it and over the edge.
vec3 scenery(int sc, vec2 r, float wide, vec3 low, vec3 high) {
    vec3 col = deep.rgb;
    if (sc < 0)
        col = deep.rgb;
#if HAS(1)
    else if (sc == 1)
        col = redForest(r, wide, t, light.rgb, deep.rgb, third.rgb);
#endif
#if HAS(2)
    else if (sc == 2)
        col = seaOfSun(r, wide, t, light.rgb, deep.rgb, third.rgb);
#endif
#if HAS(3)
    else if (sc == 3)
        col = bambooMist(r, wide, t, light.rgb, deep.rgb, third.rgb);
#endif
#if HAS(4)
    else if (sc == 4)
        col = polarNight(r, wide, t, light.rgb, deep.rgb, low, high);
#endif
#if HAS(5)
    else if (sc == 5)
        col = deepSpace(r, t, light.rgb, deep.rgb, third.rgb);
#endif
#if HAS(6)
    else
        col = moonLake(r, wide, t, light.rgb, deep.rgb, third.rgb);
#endif
    return col;
}
vec4 nearby(int sc, vec2 r) {
    vec4 pop = vec4(0.0);
    vec2 q = r - vec2(artX, 0.40);
    if (sc < 0) {
        pop = vec4(0.0);
    }
#if HAS(1)
    else if (sc == 1) {
        pop = torii(r, light.rgb, deep.rgb, third.rgb);
    }
#endif
#if HAS(2)
    else if (sc == 2) {
        // The sun, half behind the sea and the clouds.
        float dd = length(q) - 0.455;
        float k = clamp(0.5 + q.y, 0.0, 1.0);
        vec3 face = mix(mix(third.rgb, vec3(1.0, 0.95, 0.85), 0.55), mix(light.rgb, third.rgb, 0.30), smoothstep(0.05, 0.85, k + 0.10 * (fbm(q * 5.0 + t * 0.05) - 0.5)));
        float veil1 = smoothstep(0.50, 0.72, cloud(r, t)) * smoothstep(0.10, 0.45, r.y) * 0.72;
        float behind = 1.0 - smoothstep(0.630, 0.650, r.y);
        float on = cover(dd * 0.55) * (1.0 - veil1) * behind;
        float cor = 0.45 * exp(-max(dd, 0.0) * 7.0) * behind * (1.0 - 0.5 * veil1);
        pop = vec4(mix(light.rgb, third.rgb, 0.45), 0.55) * cor * (1.0 - on) + vec4(face, 1.0) * on;
    }
#endif
#if HAS(3)
    else if (sc == 3) {
        pop = bambooNear(r, light.rgb, deep.rgb, third.rgb);
    }
#endif
#if HAS(4)
    else if (sc == 4) {
        // The star of the shell over the lake, cut to eight points.
        q = r - vec2(0.98, 0.34);
        float br = 0.90 + 0.07 * sin(t * 1.3) + 0.03 * sin(t * 3.7);
        vec2 w = abs(q), di = abs(vec2(q.x + q.y, q.x - q.y)) * 0.707;
        float a1 = min(w.x * 6.2 + w.y, w.y * 6.2 + w.x), a2 = min(di.x * 5.0 + di.y, di.y * 5.0 + di.x);
        float on = cover((a1 - 0.27) * 0.16), on2 = cover((a2 - 0.12) * 0.20);
        float half1 = w.x > w.y ? step(0.0, q.y * q.x) : step(0.0, -q.x * q.y), half2 = di.x > di.y ? step(0.0, (q.x - q.y) * (q.x + q.y)) : step(0.0, -(q.x - q.y) * (q.x + q.y));
        float halo1 = clamp(0.50 * exp(-length(q) * 7.0) + 0.030 / (0.05 + dot(q, q) * 40.0), 0.0, 1.0) * br * smoothstep(0.85, 0.30, length(q));
        pop = vec4(mix(light.rgb, vec3(1.0), 0.45), 1.0) * halo1;
        pop = vec4(mix(mix(deep.rgb, light.rgb, 0.55), mix(light.rgb, vec3(1.0), 0.45), half2), 1.0) * on2 + pop * (1.0 - on2);
        pop = vec4(mix(mix(light.rgb, vec3(1.0), 0.25), vec3(1.0), half1), 1.0) * on + pop * (1.0 - on);
    }
#endif
    return pop;
}

void over(inout vec4 o, vec3 c, float a) {
    a = clamp(a, 0.0, 1.0);
    o = vec4(c, 1.0) * a + o * (1.0 - a);
}
// Two koi swim the length of it and come back, their tails working.
// Premultiplied, px.
vec4 koiFish(vec2 px, float s) {
    vec4 o = vec4(0.0);
    for (int i = 0; i < 2; i++) {
        float k = float(i);
        float len = body.z + 60.0;
        float run = s * (7.0 + 4.0 * k) + 90.0 * k + 40.0 * seed;
        float lap = floor(run / len);
        float dir = fract((lap + k) * 0.5) < 0.25 ? 1.0 : -1.0;
        float x = run - lap * len - 30.0;
        vec2 at = vec2(dir > 0.0 ? body.x + x : body.x + body.z - x, body.y + body.w * (0.86 - 0.15 * k) + 1.8 * sin(s * 0.9 + k * 2.0));
        vec2 q = (px - at) / (1.30 - 0.25 * k);
        q.x *= dir;
        // The body bends more towards the tail.
        float back = clamp((8.0 - q.x) / 20.0, 0.0, 1.0);
        q.y -= 2.6 * back * back * sin(q.x * 0.30 + s * 5.5 + k);
        float a = clamp((q.x + 9.0) / 18.0, 0.0, 1.0);
        float half1 = 3.0 * sqrt(a) * sqrt(max(0.0, 1.0 - a)) * (1.0 + 0.55 * a) + 0.25;
        float fish = clamp((half1 - abs(q.y)) * fine + 0.5, 0.0, 1.0) * step(-9.0, q.x) * step(q.x, 9.0);
        float fan = clamp((-7.5 - q.x) / 6.5, 0.0, 1.0);
        float fins = clamp((0.5 + 3.4 * fan - abs(q.y)) * fine + 0.5, 0.0, 1.0) * step(-14.0 + 2.2 * (1.0 - abs(q.y) * 0.4), q.x) * step(q.x, -7.5);
        vec2 w = vec2(q.x - 3.0, abs(q.y) - 2.6);
        w = vec2(w.x * 0.7 + w.y * 0.7, w.y * 0.7 - w.x * 0.7);
        fins = max(fins, clamp((1.0 - length(vec2(w.x + 1.6, w.y) / vec2(3.0, 1.1))) * 1.6 * fine + 0.5, 0.0, 1.0));
        vec3 red = cKoi.a > 0.0 ? cKoi.rgb : vec3(0.98, 0.27, 0.13);
        vec3 white = vec3(1.0, 0.96, 0.92);
        float spot = smoothstep(0.47, 0.56, noise(vec2(q.x * 0.24 + 7.0 * k, q.y * 0.3 + 3.0 * k)));
        vec3 skin = mix(white, red, spot) * (1.0 - 0.32 * abs(q.y) / 3.0);
        over(o, mix(white, red, 0.35), fins * 0.62);
        over(o, skin, fish);
        over(o, vec3(0.05), clamp(1.0 - length(vec2(q.x - 6.6, abs(q.y) - 1.1)) * 1.3, 0.0, 1.0));
    }
    return o;
}
// Paper lanterns hung from the lower edge, the same on both sides.
vec4 lanterns(vec2 p, float hw, float hh, float s) {
    vec4 o = vec4(0.0);
    vec3 pap = cLantern.a > 0.0 ? cLantern.rgb : mix(light.rgb, vec3(1.0, 0.36, 0.14), 0.6 * pure);
    float side = p.x < 0.0 ? -1.0 : 1.0;
    float room = hw - hh * 0.9 - 6.0;
    for (int i = 0; i < 3; i++) {
        float k = float(i);
        float x = room * (0.96 - 0.33 * k);
        float drop = 3.0 + 1.6 * fract(k * 0.5 + 0.5) * 2.0;
        float sway = 0.10 * sin(s * 1.2 + k * 1.7 + side);
        vec2 q = vec2(abs(p.x) - x, p.y - hh);
        q.x -= sway * side * q.y;
        float str = clamp(0.75 - abs(q.x) * 1.4, 0.0, 1.0) * step(0.0, q.y) * step(q.y, drop);
        over(o, pap * 0.45, str);
        vec2 c = q - vec2(0.0, drop + 4.0);
        float lamp = 0.86 + 0.14 * sin(s * 2.3 + k * 2.1 + side) * sin(s * 5.1 + k);
        o += vec4(pap, 0.6) * 0.42 * lamp * exp(-dot(c, c) / 26.0) * step(-0.5, q.y) * (1.0 - o.a);
        float body1 = clamp((1.0 - length(c / vec2(3.7, 3.5))) * 3.5 * fine + 0.5, 0.0, 1.0);
        float ribs = 0.82 + 0.18 * cos(c.y * 3.6);
        vec3 lit = mix(pap * 0.62, mix(pap, vec3(1.0, 0.90, 0.62), 0.75), exp(-dot(c, c) / 7.0)) * ribs * (0.75 + 0.35 * lamp);
        over(o, lit, body1);
        float caps1 = max(clamp((0.8 - abs(abs(c.y) - 3.5)) * fine + 0.5, 0.0, 1.0) * clamp((1.9 - abs(c.x)) * fine + 0.5, 0.0, 1.0), 0.0);
        over(o, vec3(0.13, 0.05, 0.03), caps1);
        over(o, vec3(0.98, 0.78, 0.40), clamp(0.7 - abs(c.x), 0.0, 1.0) * step(4.2, c.y) * step(c.y, 6.6));
    }
    return o;
}
// Ice grown at the lower corners, light passing through it now and then.
vec4 crystals(vec2 p, float hw, float hh, float s) {
    vec4 o = vec4(0.0);
    vec3 ice = cCrystal.a > 0.0 ? cCrystal.rgb : mix(light.rgb, vec3(0.62, 0.90, 1.0), 0.6);
    vec2 a = vec2(abs(p.x), p.y);
    for (int i = 0; i < 5; i++) {
        float k = float(i);
        float lean = i == 0 ? 0.16 : i == 1 ? 0.72 : i == 2 ? -0.42 : i == 3 ? 1.22 : -0.95;
        float len = i == 0 ? 24.0 : i == 1 ? 19.0 : i == 2 ? 16.0 : i == 3 ? 12.0 : 9.0;
        len *= 0.55 + 0.45 * fxG.x + 0.03 * sin(s * 0.8 + k);
        float w = i == 0 ? 3.3 : i == 1 ? 2.8 : 2.2;
        vec2 q = a - vec2(hw - 9.0 - (lean < 0.0 ? 3.0 : 0.0), hh + 3.0);
        float cs = cos(lean), sn = sin(lean);
        vec2 l = vec2(q.x * cs + q.y * sn, q.x * sn - q.y * cs);
        float d = max(max(abs(l.x) - w + max(0.0, l.y - (len - w * 1.8)) * 0.58, -l.y), l.y - len);
        float up = clamp(l.y / len, 0.0, 1.0);
        float facet = l.x + 0.25 * w;
        vec3 c = facet < 0.0 ? mix(ice * 0.62, mix(ice, vec3(1.0), 0.75), up) : mix(ice * 0.20, ice * 0.72, up);
        c += vec3(1.0) * (0.40 * smoothstep(0.6, 0.0, abs(facet)) + 0.6 * exp(-sq((up - fract(s * 0.13 + k * 0.27) * 1.9 + 0.45) * 7.0)));
        over(o, ice * 0.12, clamp((0.7 - d) * fine + 0.5, 0.0, 1.0) * 0.7);
        over(o, min(c, vec3(1.0)), clamp(-d * fine + 0.5, 0.0, 1.0));
    }
    return o;
}
// Rain in two depths, slanting; x how much of it is here.
float rainFall(vec2 px, float s) {
    float v = 0.0;
    for (int i = 0; i < 2; i++) {
        float k = float(i);
        float cell = 4.6 + 2.6 * k;
        float x = px.x + px.y * 0.22 + 31.0 * k;
        float id = floor(x / cell), h = hash11(id + 60.0 * k);
        float fall = px.y / (25.0 + 13.0 * k) - s * (1.5 + 0.9 * h + 0.7 * k) + h * 9.0;
        float y = fract(fall);
        float keep = step(hash11(id + 7.0 * floor(fall)), 0.70);
        float off = abs(x - (id + 0.5 + 0.5 * (h - 0.5)) * cell);
        v += clamp((0.42 + 0.22 * k - off) * fine + 0.5, 0.0, 1.0) * smoothstep(0.45, 0.98, y) * smoothstep(1.0, 0.985, y) * keep * (0.40 + 0.38 * k);
    }
    return v;
}
// Lightning from end to end, with a branch: x the line, y its light.
vec2 lightning(vec2 p, float hw, float hh, float s) {
    float turn = floor(s / 3.1), ph = s - turn * 3.1;
    if (ph > 0.75)
        return vec2(0.0);
    float side = hash11(turn + 3.0) > 0.5 ? 1.0 : -1.0;
    float x = p.x * side;
    float grow = clamp((ph / 0.13) * 2.0 * hw - hw, -hw, hw);
    float live = smoothstep(0.75, 0.10, ph) * (0.72 + 0.28 * sin(ph * 46.0));
    float y0 = (noise(vec2(x * 0.045, turn * 7.0)) - 0.5) * hh * 1.9 + (noise(vec2(x * 0.19, turn * 3.0 + 5.0)) - 0.5) * 9.0 + (noise(vec2(x * 0.7, turn)) - 0.5) * 3.0;
    float from = (hash11(turn + 9.0) - 0.6) * hw;
    float y1 = y0 + (x - from) * (hash11(turn + 1.0) > 0.5 ? 0.34 : -0.34) + (noise(vec2(x * 0.4, turn + 20.0)) - 0.5) * 5.0;
    float d0 = abs(p.y - y0) * 0.75, d1 = abs(p.y - y1) * 0.75 + max(0.0, x - from - 34.0) * 0.12 + 40.0 * step(x, from);
    float lead = step(x, grow);
    float line = clamp((0.75 - d0) * fine + 0.5, 0.0, 1.0) + 0.6 * clamp((0.45 - d1) * fine + 0.5, 0.0, 1.0);
    return vec2(min(line, 1.0), exp(-d0 / 3.2) + 0.5 * exp(-d1 / 2.4)) * lead * live;
}
// Fireworks: three at a time, each a ring of sparks that slows and falls.
vec4 rocketSky(vec2 px, float s) {
    vec4 o = vec4(0.0);
    for (int i = 0; i < 3; i++) {
        float k = float(i);
        float clock = s * 0.42 + k * 0.37;
        float turn = floor(clock), ph = clock - turn;
        float h = hash11(turn * 3.0 + k * 11.0);
        vec2 at = body.xy + vec2(body.z * (0.08 + 0.84 * hash11(turn + k * 5.0 + 2.0)), body.w * (0.18 + 0.36 * h));
        vec3 c = cRockets.a > 0.0 ? cRockets.rgb : h < 0.33 ? mix(light.rgb, vec3(1.0), 0.25) : h < 0.66 ? mix(third.rgb, vec3(1.0), 0.20) : vec3(1.0, 0.82, 0.42);
        if (ph < 0.22) {
            // On its way up.
            vec2 q = px - vec2(at.x, mix(body.y + body.w, at.y, sqrt(ph / 0.22)));
            float a = exp(-dot(q, q) / 1.2) + 0.5 * step(0.0, q.y) * exp(-abs(q.x) * 2.2 - q.y / 4.0);
            over(o, vec3(1.0, 0.90, 0.70), a * 0.9);
            continue;
        }
        float life = (ph - 0.22) / 0.78;
        float open1 = 1.0 - exp(-life * 4.5);
        vec2 q = px - at - vec2(0.0, 5.0 * life * life);
        float reach = body.w * (0.34 + 0.22 * hash11(turn + k));
        float fade = smoothstep(1.0, 0.35, life);
        for (int j = 0; j < 2; j++) {
            float ring = float(j);
            float n = 13.0 - 5.0 * ring;
            float a = atan(q.y, q.x) / 6.2831853 * n + h * 3.0;
            float id = floor(a + 0.5);
            float an = (id - h * 3.0) / n * 6.2831853;
            vec2 dir = vec2(cos(an), sin(an));
            float far = reach * open1 * (1.0 - 0.45 * ring) * (0.86 + 0.28 * hash11(id + n + turn));
            float along = dot(q, dir), off = abs(q.x * dir.y - q.y * dir.x);
            float tail = smoothstep(far - 7.0 * (1.0 - life) - 1.0, far, along) * step(along, far + 0.6) * clamp((0.55 - off) * fine + 0.5, 0.0, 1.0);
            float bead = exp(-dot(q - dir * far, q - dir * far) / 0.8);
            float gl1 = 0.6 + 0.4 * sin(s * 21.0 + id * 9.0);
            over(o, mix(c, vec3(1.0), 0.65 * bead), (tail * 0.65 + bead * mix(1.0, gl1, life)) * fade);
        }
        o += vec4(c, 0.4) * 0.45 * exp(-dot(q, q) / 60.0) * smoothstep(0.16, 0.0, life);
    }
    return o;
}

void main() {
    vec2 px = qt_TexCoord0 * size;
    fine = clamp(1.0 / max(0.05, fwidth(px.x)), 0.5, 8.0);
    float hw = body.z * 0.5;
    float hh = body.w * 0.5;
    vec2 c = body.xy + vec2(hw, hh);
    vec2 p = px - c;
    float d = shapeDist(p, hw, hh);
    float inside = clamp(0.5 - d * fine, 0.0, 1.0);

    float u = clamp((px.x - body.x) / max(1.0, body.z), 0.0, 1.0);
    float v = clamp((px.y - body.y) / max(1.0, body.w), 0.0, 1.0);

    // Pulse: the fill and the glow breathe.
    float pulse = fxA.w > 0.0 ? fxA.w * (0.5 + 0.5 * sin(t * spA.w * 3.3)) : 0.0;

    // The fill: deep on the left, the light colour darkened at 55%, light
    // on the right. Flow moves it along as a triangle wave, seamless.
    float g = u;
    float flowWave = 0.0;
    if (fxB.x > 0.0) {
        float f = fract(u * 0.7 - t * spB.x * 0.16);
        flowWave = 1.0 - abs(2.0 * f - 1.0);
        g = mix(u, flowWave, fxB.x);
    }
    vec3 mid = light.rgb * 0.8;
    vec3 col = g < 0.55 ? mix(deep.rgb, mid, g / 0.55) : mix(mid, light.rgb, (g - 0.55) / 0.45);
    if (fxB.x > 0.0 && cFlow.a > 0.0)
        col = mix(col, cFlow.rgb, 0.45 * fxB.x * flowWave);

    float sway = -2.05 + 0.75 * sin(t * 0.31) + 0.20 * sin(t * 0.83);
    lamp = vec2(cos(sway), sin(sway));
    vec2 nrm = vec2(shapeDist(p + vec2(0.5, 0.0), hw, hh) - shapeDist(p - vec2(0.5, 0.0), hw, hh), shapeDist(p + vec2(0.0, 0.5), hw, hh) - shapeDist(p - vec2(0.0, 0.5), hw, hh));
    nrm /= max(length(nrm), 1e-3);
#if HAS(0)
    if (matter > 0.5 && d < 1.0) {
        float k = body.w / 26.0, fw = body.z / body.w;
        col = vec3(0.0);
        // Two looks at each pixel, so that thin walls stay whole.
        for (int i = 0; i < 2; i++) {
            vec2 at = (px - body.xy + (i == 0 ? vec2(-0.25, -0.20) : vec2(0.25, 0.20)) / fine) / body.w;
            col += clamp(substance(int(matter + 0.5), at, fw, t, deep.rgb, light.rgb, third.rgb), 0.0, 1.0);
        }
        col *= 0.5;
        float grey = dot(col, vec3(0.30, 0.55, 0.15));
        col = clamp(mix(vec3(grey), col, 1.35), 0.0, 1.0);
        col = mix(col, col * col * (3.0 - 2.0 * col), 0.65);
        if (fxB.x > 0.0)
            col += (cFlow.a > 0.0 ? cFlow.rgb : third.rgb) * 0.34 * fxB.x * flowWave * flowWave;
        // Quiet behind the words.
        col *= 1.0 - (matter > 1.5 && matter < 2.5 ? 0.52 : matter > 4.5 && matter < 5.5 ? 0.62 : 0.34) * smoothstep(0.05, 0.16, u) * smoothstep(1.0, 0.90, u) * smoothstep(0.0, 0.32, v) * smoothstep(1.0, 0.72, v);
        // A polished dome: dark under the edge, a bevel, light on its shoulder.
        float facing = dot(nrm, lamp), bw = 2.3 * k;
        col *= 0.55 + 0.45 * smoothstep(0.0, 5.0 * k, -d);
        vec3 cut = mix(deep.rgb * 0.25, mix(mix(light.rgb, third.rgb, 0.5 + 0.5 * sin(u * 5.0 - t * 0.8)), vec3(1.0), 0.28), smoothstep(-0.65, 0.95, facing));
        col = mix(col, cut, clamp((d + bw) * fine + 0.5, 0.0, 1.0));
        col += vec3(1.0) * smoothstep(0.8, 0.0, abs(d + bw)) * (0.10 + 0.55 * max(facing, 0.0));
        float shoulder = smoothstep(0.42, 0.10, v) * smoothstep(bw, bw + 1.0, -d);
        col = 1.0 - (1.0 - clamp(col, 0.0, 1.0)) * (1.0 - vec3(0.11) * shoulder);
    }
#endif

    // The scene in place of the plain fill, and what rises over the edge.
    vec2 r = (px - body.xy) / body.w;
    float wide = body.z / body.w;
#ifdef SCENE
    int sc = SCENE;
#else
    int sc = int(scene + 0.5);
#endif
    vec4 pop = vec4(0.0);
    vec3 low = third.rgb;
    vec3 high = mix(light.rgb, vec3(0.56, 0.30, 1.0), 0.72 * pure);
    if (sc > 0) {
        // Four looks at every pixel: nothing in a scene has a jagged edge.
        bool ahead = r.x > -0.3 && r.x < 2.3;
        vec3 sum = vec3(0.0);
        for (int i = 0; i < 4; i++) {
            vec2 o = i == 0 ? vec2(-0.125, -0.375) : i == 1 ? vec2(0.375, -0.125) : i == 2 ? vec2(-0.375, 0.125) : vec2(0.125, 0.375);
            vec2 at = r + o / (body.w * fine);
            if (d < 1.0)
                sum += clamp(scenery(sc, at, wide, low, high), 0.0, 1.0);
            if (ahead)
                pop += nearby(sc, at);
        }
        pop *= 0.25;
        if (d < 1.0)
            col = sum * 0.25;
#if NORTH
        // Small pictures need more colour and more depth than large ones.
        if (d < 1.0) {
            float grey = dot(col, vec3(0.30, 0.55, 0.15));
            col = clamp(mix(vec3(grey), col, 1.42), 0.0, 1.0);
            col = mix(col, col * col * (3.0 - 2.0 * col), 0.55) * 1.12;
        }
#endif
        // Quieter behind the words, darker towards the edges.
        col *= mix(1.0, 0.60, smoothstep(1.35, 1.95, r.x) * smoothstep(0.0, 0.25, r.y) * smoothstep(1.05, 0.8, r.y));
        col *= 0.72 + 0.28 * smoothstep(0.0, 9.0, -d);
        // Flow over a scene: its colours pass across it as light.
        if (fxB.x > 0.0) {
            vec3 fc = cFlow.a > 0.0 ? cFlow.rgb : mix(third.rgb, light.rgb, flowWave);
            col = 1.0 - (1.0 - clamp(col, 0.0, 1.0)) * (1.0 - fc * 0.62 * fxB.x * flowWave * flowWave);
        }
    }
    // Stars: a small sky inside, over any fill.
    if (fxE.x > 0.0)
        col += (cStars.a > 0.0 ? cStars.rgb : vec3(0.92, 0.97, 1.0)) * (starField(r + vec2(t * spE.x * 0.012, 0.0), 0.19, t * spE.x, 0.25 + 0.35 * fxE.x) + 0.7 * starField(r + 5.0, 0.31, t * spE.x * 0.8, 0.5)) * fxE.x;

    // Rays: shafts of light leaning through it.
    if (fxC.x > 0.0) {
        float s = t * spC.x;
        float a = r.x + r.y * 0.85;
        float n = noise(vec2(a * 2.3 + sin(s * 0.13) * 0.8, s * 0.22)) * 0.65 + noise(vec2(a * 6.1 - s * 0.05, s * 0.3 + 4.0)) * 0.35;
        float shaft = smoothstep(0.50, 0.80, n);
        // The one that always falls through the gate.
        shaft = max(shaft, exp(-sq((a - 1.62 - 0.05 * sin(s * 0.3)) * 6.5)) * 0.9);
        vec3 rc = cRays.a > 0.0 ? cRays.rgb : mix(light.rgb, mix(third.rgb, vec3(1.0), 0.4), 0.55);
        col += rc * shaft * (1.0 - 0.8 * v) * 0.52 * fxC.x;
    }

    // Water: lines of light rocking along the foot.
    if (fxC.w > 0.0) {
        float s = t * spC.w;
        float dep = clamp((v - 0.62) / 0.38, 0.0, 1.0);
        float rip = sin(px.y * 2.1 + 2.2 * sin(px.x * 0.075 + s * 0.9) + 1.1 * sin(px.x * 0.19 - s * 1.3));
        float glint = noise(vec2(px.x * 0.33 - s * 1.2, px.y * 1.1 + s * 0.8));
        vec3 wc = cWater.a > 0.0 ? cWater.rgb : mix(light.rgb, vec3(1.0), 0.35);
        col += wc * dep * (0.32 * smoothstep(0.2, 0.95, rip) + 0.8 * smoothstep(0.72, 0.92, glint)) * fxC.w;
    }

    // Mist: fog along the foot, drifting.
    if (fxF.x > 0.0) {
        float s = t * spF.x;
        float n = fbm(vec2(r.x * 1.1 - s * 0.16, r.y * 2.4 + s * 0.05)) * 0.6 + fbm(vec2(r.x * 2.3 + s * 0.10, r.y * 3.4)) * 0.4;
        float fog = smoothstep(0.30, 0.75, n) * smoothstep(0.15, 0.95, v);
        col = mix(col, cMist.a > 0.0 ? cMist.rgb : mix(light.rgb, vec3(1.0), 0.45), fog * 0.62 * fxF.x);
    }

    // Rockets, rain and lightning, behind the words; koi in the water.
    vec2 zap = vec2(0.0);
    if (fxG.w > 0.0 && d < 1.0) {
        vec4 f = rocketSky(px, t * spG.w) * fxG.w;
        col = f.rgb + col * (1.0 - clamp(f.a, 0.0, 1.0));
    }
    if (fxG.y > 0.0 && d < 1.0)
        col = mix(col, cRain.a > 0.0 ? cRain.rgb : mix(light.rgb, vec3(0.90, 0.97, 1.0), 0.75), clamp(rainFall(px, t * spG.y) * (0.35 + 0.75 * fxG.y), 0.0, 1.0));
    vec3 zapCol = cBolt.a > 0.0 ? cBolt.rgb : mix(light.rgb, vec3(0.72, 0.82, 1.0), 0.45);
    if (fxG.z > 0.0) {
        zap = lightning(p, hw, hh, t * spG.z) * fxG.z;
        col += zapCol * zap.y * 0.75;
        col = mix(col, vec3(1.0), zap.x);
    }
    if (fxF.z > 0.0 && d < 1.0) {
        vec4 f = koiFish(px, t * spF.z) * min(1.0, 0.35 + 0.75 * fxF.z);
        col = f.rgb + col * (1.0 - f.a);
    }

    // Constel: stars along the tag, a line drawn from one to the next.
    if (fxE.w > 0.0) {
        float s = t * spE.w;
        float step1 = 0.62;
        float id = floor(r.x / step1);
        float run = fract(s * 0.09) * 1.5;
        float net = 0.0;
        for (int i = -1; i <= 1; i++) {
            float k = id + float(i);
            vec2 a = vec2((k + 0.2 + 0.6 * hash11(k + seed * 5.0)) * step1, 0.16 + 0.66 * hash11(k + 7.7));
            vec2 b = vec2((k + 1.2 + 0.6 * hash11(k + 1.0 + seed * 5.0)) * step1, 0.16 + 0.66 * hash11(k + 8.7));
            float drawn = smoothstep(0.0, 0.03, run - r.x / wide) * smoothstep(1.5, 1.25, run);
            net += smoothstep(1.0, 0.0, segment(r, a, b) * body.w) * 0.42 * drawn;
            vec2 q = (r - a) * body.w;
            net += (exp(-dot(q, q) / 1.1) + 0.6 * starShape(q, 2.0)) * (0.55 + 0.45 * sin(s * 1.7 + k * 2.0));
        }
        col += (cConstel.a > 0.0 ? cConstel.rgb : mix(light.rgb, vec3(1.0), 0.6)) * clamp(net, 0.0, 1.0) * fxE.w;
    }

    // Aurora: soft bands of green, violet and blue drifting through.
    if (fxB.y > 0.0) {
        float s = t * spB.y;
        float a1 = sin(u * 5.0 + s * 0.9 + sin(v * 3.0 + s * 0.6) * 1.4);
        float a2 = sin(u * 2.6 - s * 0.7 + 1.7 + v * 1.3);
        vec3 au1 = cAurora.a > 0.0 ? cAurora.rgb : third.rgb;
        vec3 au2 = high;
        vec3 au3 = light.rgb;
        vec3 aur = mix(mix(au1, au2, 0.5 + 0.5 * a1), au3, 0.25 + 0.25 * a2);
        float veil = 0.55 + 0.45 * sin(u * 9.0 - s * 1.3 + v * 2.0);
        col = mix(col, aur, fxB.y * (0.35 + 0.3 * veil));
    }

    // Glass: a lighter top.
    col += vec3(sc > 0 ? 0.04 : matter > 0.5 ? 0.0 : 0.13) * (1.0 - smoothstep(0.0, 0.55, v));
    vec3 pulseCol = cPulse.a > 0.0 ? cPulse.rgb : light.rgb;
    col = mix(col, col * 1.25 + pulseCol * 0.12, pulse);

    // Beat: the bass swells from the middle of the tag and lights its rim.
    float beat = fxF.y * bass;
    vec3 beatCol = cBeat.a > 0.0 ? cBeat.rgb : mix(light.rgb, vec3(1.0), 0.3);
    if (beat > 0.0) {
        col += beatCol * beat * (0.16 + 0.55 * exp(-max(-d, 0.0) / (1.5 + 5.0 * beat)));
        float bar = smoothstep(0.0, 0.12, 0.12 + beat * 0.85 * noise(vec2(floor(px.x / 4.0) * 0.7, t * 3.0)) - (1.0 - v)) * step(0.25, fract(px.x / 4.0));
        col += beatCol * bar * 0.35 * beat;
    }

    // Sweep: a slanted beam crosses the tag, then a pause.
    if (fxA.y > 0.0) {
        float period = 3.4 / max(0.1, spA.y);
        float ph = mod(t + seed * 7.0, period) / period;
        float pos = mix(-0.25, 1.25, clamp(ph * 2.4, 0.0, 1.0));
        float bx = px.x - (body.x + pos * body.z) + p.y * 0.7;
        float band = exp(-bx * bx / 50.0) + 0.35 * exp(-(bx - 7.0) * (bx - 7.0) / 8.0);
        vec3 sweepCol = cSweep.a > 0.0 ? cSweep.rgb : vec3(1.0);
        col += sweepCol * band * 0.7 * fxA.y;
    }

    // Frost: ice growing in from the outline, and needles outside it.
    float frostIn = 0.0;
    float frostOut = 0.0;
    vec3 frostCol = cFrost.a > 0.0 ? cFrost.rgb : mix(light.rgb, vec3(1.0), 0.72);
    if (fxA.x > 0.0) {
        float grow = 0.6 + 0.4 * sin(t * spA.x * 0.7 + seed * 5.0);
        float depth = (4.0 + 6.0 * grow) * (0.5 + 0.5 * fxA.x);
        float n = fbm(px * 0.21 + seed * 13.0);
        float edge = clamp(1.0 + d / depth, 0.0, 1.0);
        frostIn = smoothstep(0.62, 0.86, n * 0.75 + edge * 0.55) * edge * fxA.x;
        // Needles: thin bright spikes along the outline, by angle cells.
        float ang = atan(p.y, p.x * (hh / max(hw, 1.0)));
        float cells = 40.0;
        float ci = floor(ang / 6.2831853 * cells);
        float h = hash21(vec2(ci, seed * 31.0));
        float reach = (2.0 + 5.0 * h) * grow * fxA.x;
        float frac = fract(ang / 6.2831853 * cells) - 0.5;
        float needle = exp(-frac * frac * 60.0) * step(0.45, h);
        frostOut = needle * smoothstep(reach, 0.0, d) * step(0.0, d) * 0.9;
        frostOut += smoothstep(0.66, 0.82, fbm(px * 0.45 + seed * 7.0)) * smoothstep(3.0 * grow, 0.0, d) * step(0.0, d) * 0.5 * fxA.x;
    }
    col = mix(col, frostCol, clamp(frostIn * 0.8, 0.0, 1.0));

    // Sparks: four-point stars that twinkle near the tag.
    float spark = 0.0;
    if (fxA.z > 0.0) {
        float cell = 12.0;
        vec2 id = floor(px / cell);
        for (int j = -1; j <= 1; j++) {
            for (int i = -1; i <= 1; i++) {
                vec2 cid = id + vec2(float(i), float(j));
                float h = hash21(cid + seed * 17.0);
                if (h > 0.35 + 0.35 * fxA.z)
                    continue;
                vec2 sp = (cid + vec2(hash21(cid + 7.1), hash21(cid + 3.3))) * cell;
                float sd = shapeDist(sp - c, hw, hh);
                if (sd < -3.0 || sd > margin - 3.0)
                    continue;
                float ph = hash21(cid + 1.7) * 6.2831853;
                float tw = pow(max(0.0, sin(t * spA.z * (1.1 + h * 1.6) + ph)), 6.0);
                vec2 q = px - sp;
                float sz = 0.8 + 1.8 * hash21(cid + 9.9);
                float arms = exp(-abs(q.x) / (1.6 * sz)) * exp(-q.y * q.y / (0.35 * sz)) + exp(-abs(q.y) / (1.6 * sz)) * exp(-q.x * q.x / (0.35 * sz));
                spark += (arms * 0.7 + exp(-dot(q, q) / (0.6 * sz))) * tw;
            }
        }
        spark = clamp(spark * fxA.z, 0.0, 1.0);
    }

    // Flame: licks up from the top edge, brighter at its root.
    float fire = 0.0;
    vec3 fireCol = cFlame.a > 0.0 ? cFlame.rgb : mix(light.rgb, vec3(1.0, 0.50, 0.12), 0.35 * smoothstep(0.0, 0.3, light.r - light.b));
    if (fxB.z > 0.0) {
        float s = t * spB.z;
        // Tongues: pulled up, pinched, and each at its own height.
        float rise = max(d, 0.0) / (6.0 + 9.0 * fxB.z);
        float bend = (noise(vec2(px.x * 0.06, px.y * 0.09 + s * 1.6)) - 0.5) * 7.0 * rise;
        vec2 at = vec2(px.x + bend, px.y);
        float n = noise(vec2(at.x * 0.26, at.y * 0.075 + s * 2.1)) * 0.62 + noise(vec2(at.x * 0.61 + 7.0, at.y * 0.17 + s * 3.6)) * 0.38;
        float tall = 0.45 + 0.75 * noise(vec2(px.x * 0.085 + 3.0, s * 0.7));
        float body1 = n + 0.34 - 1.05 * rise / tall;
        fire = smoothstep(0.18, 0.52, body1) * smoothstep(-2.0, 0.5, d) * smoothstep(hh * 0.7, -hh * 0.6, p.y) * fxB.z;
        // Hottest at the root, a dark red at the tips.
        fireCol = mix(mix(deep.rgb, fireCol, 0.45), mix(fireCol, mix(third.rgb, vec3(1.0, 0.85, 0.35), 0.5 * pure * smoothstep(0.0, 0.3, light.r - light.b)), smoothstep(0.60, 1.05, body1)), smoothstep(0.24, 0.52, body1));
        fire *= smoothstep(margin, margin * 0.6, d);
        col += fireCol * fxB.z * 0.35 * smoothstep(0.45, 0.0, v) * n;
    }

    // Orbit: two lights chase each other round the outline.
    float ride = 0.0;
    if (fxB.w > 0.0) {
        float turns = t * spB.w * 0.22;
        // How far round this point is, by the box's own edge.
        float per = 4.0 * max(0.0, hw - hh) + 6.2831853 * hh;
        float s = edgeRun(p, hw, hh);
        for (int i = 0; i < 2; i++) {
            float b = fract(turns + float(i) * 0.5 - s / per) * per;
            // Ahead of it the light ends softly.
            float back = step(b, per * 0.5);
            b = min(b, per - b);
            back = max(back, exp(-b * b / 3.0));
            ride += exp(-b / 26.0) * back * exp(-d * d / 2.2) + exp(-b * b / 6.0) * exp(-abs(d) / 2.6);
        }
        ride = clamp(ride * fxB.w, 0.0, 1.0) * smoothstep(7.0, 3.0, abs(d));
    }

    // The glow round it.
    float halo = 0.0;
    if (glow > 0.0 && d > 0.0) {
        // At most 4.5 px of spread, gone well inside the margin.
        float r = 1.5 + 3.0 * glow;
        halo = exp(-d * d / (2.0 * r * r)) * glow * (0.7 + 0.5 * pulse);
        halo *= smoothstep(margin, margin * 0.6, d);
    }

    halo = clamp(halo + beat * 0.8 * exp(-max(d, 0.0) * max(d, 0.0) / 18.0) * step(0.0, d), 0.0, 1.0);

    // Ink: a dry brush drawn round the tag, wet at its left.
    float ink = 0.0;
    if (fxD.z > 0.0 && d > -1.0) {
        float bristle = noise(vec2(px.x * 0.045 + seed * 9.0, px.y * 0.85)) * 0.7 + noise(vec2(px.x * 0.16, px.y * 1.7 + 6.0)) * 0.3;
        float reach = (2.0 + 9.0 * bristle * (1.15 - 0.4 * u)) * (0.4 + 0.6 * fxD.z) + 0.8 * sin(t * spD.z * 0.6 + px.x * 0.05);
        ink = smoothstep(reach, reach - 2.2, d) * smoothstep(margin, margin * 0.55, d) * (0.72 + 0.28 * smoothstep(0.25, 0.6, bristle));
        vec2 blot = floor(px / 9.0);
        float bh = hash21(blot + seed * 3.0);
        vec2 bq = px - (blot + 0.3 + 0.4 * vec2(hash21(blot + 1.0), hash21(blot + 2.0))) * 9.0;
        ink = max(ink, step(bh, 0.22) * clamp(0.6 + 1.6 * bh * 4.0 - length(bq), 0.0, 1.0) * smoothstep(margin * 0.8, margin * 0.4, d));
        ink *= min(1.0, fxD.z * 1.4);
    }

    // Veil: curtains of aurora that stand on the tag's top edge.
    vec3 veilCol = vec3(0.0);
    if (fxD.w > 0.0 && d > -1.0 && p.y < 0.0) {
        vec3 vlow = cVeil.a > 0.0 ? cVeil.rgb : third.rgb;
        vec3 vhigh = cVeil.a > 0.0 ? mix(cVeil.rgb, vec3(0.7, 0.4, 1.0), 0.35) : high;
        float up = (-p.y - hh) / margin;
        float ends = smoothstep(hw + 2.0, hw - 12.0, abs(p.x));
        veilCol = curtains(r.x + 4.0, up * 0.85 + 0.30, t * spD.w * 1.2, vlow, vhigh) * 1.05 * ends * smoothstep(1.0, 0.45, up) * smoothstep(-0.5, 0.6, d) * fxD.w;
    }

    // Meteor: one crosses over it now and then, its tail behind.
    float met = 0.0;
    if (fxE.y > 0.0) {
        float period = 3.6 / max(0.1, spE.y);
        float k = floor((t + seed * 11.0) / period);
        float ph = fract((t + seed * 11.0) / period) * 3.4;
        if (ph < 1.0) {
            vec2 from = vec2(size.x * (0.35 + 0.65 * hash11(k)), 2.0);
            vec2 dir = normalize(vec2(-1.0, 0.36));
            vec2 q = px - (from + dir * ph * (40.0 + body.z * 0.5));
            float along = dot(q, -dir);
            float off = abs(q.x * dir.y - q.y * dir.x);
            // Ahead of it the width would turn negative and exp() overflow;
            // 0 * infinity is no number, and NVIDIA draws that white.
            float back = max(0.0, along);
            float tail = step(0.0, along) * exp(-back / 13.0) * exp(-off * off / (0.35 + 0.02 * back));
            met = clamp(tail + exp(-dot(q, q) / 2.2) + 0.5 * starShape(q, 2.6), 0.0, 1.0) * smoothstep(0.0, 0.12, ph) * smoothstep(1.0, 0.7, ph) * fxE.y;
        }
    }

    // Slash: a blade's line through the tag, and the glow it leaves.
    float cutLine = 0.0;
    float cutGlow = 0.0;
    if (fxD.y > 0.0) {
        float period = 4.2 / max(0.1, spD.y);
        float k = floor((t + seed * 5.0) / period);
        float ph = fract((t + seed * 5.0) / period) * period * max(0.6, spD.y);
        if (ph < 1.3) {
            float an = (hash11(k + 3.0) - 0.5) * 0.36 - 0.14;
            float side = hash11(k + 8.0) > 0.5 ? 1.0 : -1.0;
            vec2 q = vec2(p.x * cos(an) + p.y * sin(an), p.y * cos(an) - p.x * sin(an));
            float len = hw + 13.0;
            float head = mix(-len, len, clamp(ph / 0.16, 0.0, 1.0));
            float x = q.x * side;
            float in1 = step(x, head) * smoothstep(-len, -len + 14.0, x) * smoothstep(len, len - 14.0, x);
            float thin = 0.35 + 1.1 * (1.0 - abs(x) / len);
            cutLine = in1 * smoothstep(thin + 0.6, thin - 0.4, abs(q.y)) * smoothstep(0.42, 0.14, ph) * fxD.y;
            cutGlow = in1 * exp(-abs(q.y) / 2.6) * smoothstep(1.3, 0.1, ph) * 0.8 * fxD.y;
        }
    }

    // The outline: a hairline on the edge.
    float line = (1.0 - smoothstep(0.0, 1.1, abs(d + 0.55))) * outline;
    // The frame, along the edge: `per` round it, `run` how far along.
    vec4 rim1 = vec4(0.0);
    int fr = int(frame + 0.5);
    bool carved = fr == 1 || fr == 2 || fr == 4 || fr > 9;
    if (carved && trim > 0.0 && d > -14.0) {
        // Modelled pieces: a rail along the edge, and one at each end.
        style = fr == 4 ? 1.0 : fr == 10 ? 0.0 : fr == 11 ? 4.0 : fr == 12 ? 2.0 : fr == 13 ? 5.0 : 3.0;
        bool gold = (fr == 10 || fr == 11) && pure > 0.5, fiery = fr == 12 && pure > 0.5;
        cold = cFrame.a > 0.0 ? cFrame.rgb : gold ? vec3(0.97, 0.86, 0.58) : fiery ? vec3(1.0, 0.56, 0.36) : mix(light.rgb, vec3(1.0), fr == 4 ? 0.22 : 0.10);
        dark = cFrame.a > 0.0 ? cFrame.rgb * 0.34 : gold ? vec3(0.44, 0.29, 0.09) : fiery ? vec3(0.55, 0.13, 0.06) : deep.rgb;
        // Two colours along it, trading places.
        if (cFrame.a == 0.0)
            cold = mix(cold, gold ? vec3(1.0, 0.66, 0.46) : fiery ? vec3(1.0, 0.80, 0.36) : mix(third.rgb, vec3(1.0), 0.12), 0.70 * smoothstep(0.25, 0.85, 0.5 + 0.5 * sin(p.x * 0.045 + p.y * 0.05 - t * 0.7)));
        white = mix(cold, vec3(1.0), 0.72);
        heat = noise(px * 0.11 + vec2(t * 0.16, -t * 0.10)) * 0.62 + noise(px * 0.30 + vec2(-t * 0.22, t * 0.17)) * 0.38;
        texels = 5.0 / fine;
        float k = (0.34 + 0.24 * trim) * body.w / 33.0, mir = p.x < 0.0 ? -1.0 : 1.0;
        // Both halves from the top's middle, so that left and right agree.
        float run = edgeRun(vec2(abs(p.x), p.y), hw, hh) - max(0.0, hw - hh), lap = 2.0 * hw;
        float near = exp(-sq((run - mod(t * 22.0 + seed * 90.0, lap + 160.0)) / 9.0));
        vec2 T = vec2(-nrm.y, nrm.x) * mir;
        float y = d / k;
        vec4 piece = vec4(0.0);
        if (y > -4.5 && y < 24.5)
            piece = lit(peek(vec2(mod(run / k, 160.0), clamp(62.0 + y, 57.0, 87.0)), k), T, nrm, near * 0.9, 1.0);
        vec4 dim = vec4(0.0, 0.0, 0.0, 0.50 * smoothstep(-8.0 * k, 0.0, d) * inside);
        rim1 = piece + dim * (1.0 - piece.a);
        if (fr != 1) {
            int sh = int(shape + 0.5);
            float end = hw - (sh == 1 ? min(hh * 0.85, hw * 0.4) : sh == 5 ? hh * 0.5 : sh == 3 ? hh * 0.22 : sh == 6 ? hh * 0.62 : 0.0);
            vec2 at = vec2(abs(p.x) - end, -p.y) / (k * 1.12) + vec2(66.0, 27.0);
            if (at.x > 58.0 && at.x < 90.0 && at.y > 0.5 && at.y < 53.5) {
                vec4 q = lit(peek(at, k * 1.12), vec2(mir, 0.0), vec2(0.0, -1.0), 0.25, 1.35);
                rim1 = q + rim1 * (1.0 - q.a);
            }
        }
        rim1 *= min(1.0, trim * 5.0) * smoothstep(margin, margin * 0.75, d);
    } else if (fr > 0 && !carved && trim > 0.0 && abs(d) < 13.0) {
        float run = edgeRun(p, hw, hh);
        vec3 fc = cFrame.a > 0.0 ? cFrame.rgb : mix(light.rgb, vec3(1.0), 0.45);
        float slow = noise(vec2(run * 0.045, seed * 7.0));
        if (fr == 3) {
            // One pull of the brush: wet, thin, wet again, bristles at last.
            float th = (0.7 + 3.4 * slow) * (0.6 + 0.4 * trim);
            float off = d + 0.3 + 2.2 * (noise(vec2(run * 0.08, 3.0)) - 0.5);
            float dry = smoothstep(0.24, 0.50, noise(vec2(run * 0.11, d * 1.6 + 5.0)) + 0.55 * slow - 0.05);
            rim1 = vec4(fc, 1.0) * smoothstep(th, th - 0.9, abs(off)) * dry * 0.95;
        } else if (fr == 5) {
            // Gold in the cracks: the edge, and veins running in from it.
            vec3 gold = cFrame.a > 0.0 ? cFrame.rgb : vec3(0.98, 0.78, 0.38);
            float sh = 0.5 + 0.5 * sin(run * 0.09 + px.y * 0.2 - t * 0.9);
            float a = smoothstep(1.5, 0.5, abs(d + 0.4 + 0.8 * (slow - 0.5)));
            float cr = cracks(px * 0.075 + seed * 20.0) / 0.075;
            a = max(a, smoothstep(0.75, 0.15, cr) * smoothstep(-5.0 - 12.0 * trim * smoothstep(0.35, 0.7, slow), -1.0, d) * inside);
            rim1 = vec4(mix(gold * 0.62, mix(gold, vec3(1.0), 0.55), sh * sh), 1.0) * a;
        } else if (fr == 6) {
            // A twig winds along the edge, with blossom where it likes.
            float wob = 1.9 * sin(run * 0.085) + 2.6 * (noise(vec2(run * 0.06, 8.0)) - 0.5);
            float dense = smoothstep(0.30, 0.62, noise(vec2(run * 0.019, seed * 11.0)));
            float tw = smoothstep(1.0 * dense + 0.35, 0.2 * dense, abs(d - 1.0 - wob)) * smoothstep(0.0, 0.25, dense);
            rim1 = vec4(mix(deep.rgb * 0.30, fc, 0.30), 1.0) * tw;
            for (int i = -1; i <= 1; i++) {
                float cell = 9.0;
                float id = floor(run / cell) + float(i);
                float h = hash11(id + seed * 13.0);
                float at = (id + 0.2 + 0.6 * hash11(id + 6.0)) * cell;
                float dn = smoothstep(0.30, 0.62, noise(vec2(at * 0.019, seed * 11.0)));
                if (h > 0.30 + 0.65 * dn * trim)
                    continue;
                float wb = 1.9 * sin(at * 0.085) + 2.6 * (noise(vec2(at * 0.06, 8.0)) - 0.5);
                // Round the ends a step of `run` is as long as the way out is.
                float far = abs(p.x) > hw - hh ? length(vec2(abs(p.x) - hw + hh, p.y)) / hh : 1.0;
                vec2 q = vec2((run - at) * far, d - 1.0 - wb - 1.6 * (h - 0.3));
                float an = atan(q.y, q.x) + h * 20.0 + 0.12 * sin(t + id);
                float rr = 1.7 + 2.3 * hash11(id + 9.0);
                float pet = rr * (0.66 + 0.34 * abs(cos(an * 2.5)));
                float a = clamp((pet - length(q)) * fine + 0.5, 0.0, 1.0);
                vec3 bl = mix(mix(fc, vec3(1.0), 0.45), fc * 0.85, smoothstep(rr, 0.0, length(q)));
                bl = mix(bl, vec3(1.0, 0.86, 0.45), smoothstep(0.9, 0.3, length(q)) * step(2.4, rr));
                rim1 = vec4(bl, 1.0) * a + rim1 * (1.0 - a);
            }
        } else if (fr == 7) {
            // A twisted rope.
            float th = 1.7 + 0.9 * trim;
            float x = clamp((d + 0.2) / th, -1.0, 1.0);
            float ply = fract(run * 0.155 + x * 0.34 + 0.05 * slow);
            vec3 straw = cFrame.a > 0.0 ? cFrame.rgb : mix(vec3(0.90, 0.76, 0.52), light.rgb, 0.12);
            float sh = sqrt(max(0.0, 1.0 - x * x)) * (0.45 + 0.75 * sin(ply * 3.1416)) * (0.82 + 0.3 * noise(vec2(run * 1.4, d * 2.0)));
            rim1 = vec4(straw * sh, 1.0) * clamp((th - abs(d + 0.2)) + 0.5, 0.0, 1.0);
        } else if (fr == 8) {
            // A tube of light, its brightness wandering.
            float on = 0.55 + 0.45 * noise(vec2(run * 0.03 - t * 0.9, 2.0));
            float a = clamp(exp(-abs(d) / 2.6) * 0.75 * on, 0.0, 1.0);
            float co = smoothstep(1.1, 0.2, abs(d)) * on;
            rim1 = vec4(cFrame.a > 0.0 ? cFrame.rgb : light.rgb, 1.0) * a;
            rim1 = vec4(1.0) * co * 0.85 + rim1 * (1.0 - co * 0.85);
        } else {
            // Lacquer: a dark moulding, light along its top, a gold thread.
            float in1 = clamp(d + 4.2, 0.0, 1.0) * clamp(1.3 - d, 0.0, 1.0);
            float roll = sin(clamp((d + 4.0) / 5.0, 0.0, 1.0) * 3.1416);
            float upw = 0.5 - 0.5 * clamp(p.y / hh, -1.0, 1.0);
            vec3 lac = cFrame.a > 0.0 ? cFrame.rgb * 0.45 : deep.rgb * 0.40;
            vec3 lc = lac * (0.45 + 0.75 * roll) + vec3(1.0, 0.95, 0.9) * sq(roll * roll * roll) * (0.08 + 0.55 * upw * smoothstep(0.35, 0.75, slow));
            rim1 = vec4(lc, 1.0) * in1;
            float th = smoothstep(0.9, 0.2, abs(d + 4.4)) * (0.55 + 0.45 * slow);
            rim1 = vec4(0.95, 0.76, 0.40, 1.0) * th + rim1 * (1.0 - th);
        }
        rim1 *= min(1.0, 0.25 + trim);
        rim1 *= smoothstep(margin, margin * 0.6, d);
    }

    vec4 res = vec4(light.rgb, 1.0) * (halo * 0.75);
    res = vec4(mix(fireCol, vec3(1.0, 0.95, 0.8), fire * 0.12), 1.0) * fire + res * (1.0 - fire);
    float fo = clamp(frostOut, 0.0, 1.0);
    res = vec4(frostCol, 1.0) * fo + res * (1.0 - fo);
    float ia = ink * (1.0 - inside);
    res = vec4(cInk.a > 0.0 ? cInk.rgb : deep.rgb * 0.62, 1.0) * ia + res * (1.0 - ia);
    res = vec4(veilCol, max(veilCol.r, max(veilCol.g, veilCol.b)) * 0.75) + res * (1.0 - 0.5 * max(veilCol.g, veilCol.b));
    res = vec4(clamp(col, 0.0, 1.0), 1.0) * inside + res * (1.0 - inside);
    float la = line * 0.8;
    // A scene's outline takes the light of its colours.
    res = vec4(sc > 0 ? mix(light.rgb, vec3(1.0), 0.35 + 0.4 * u) : vec3(1.0), 1.0) * la + res * (1.0 - la);
    res = rim1 + res * (1.0 - rim1.a);
    res = pop + res * (1.0 - pop.a);
    if (fxG.y > 0.0) {
        // Where the drops land: small crowns on the top edge.
        float cell = 9.0;
        float id = floor(px.x / cell);
        float beat1 = t * spG.y * 1.7 + hash11(id) * 5.0;
        float ph = fract(beat1);
        vec2 q = vec2(px.x - (id + 0.25 + 0.5 * hash11(id + floor(beat1))) * cell, p.y + hh);
        float ring = abs(length(q * vec2(1.0, 1.5)) - 1.0 - 3.4 * ph);
        float a = clamp((0.45 - ring) * fine + 0.5, 0.0, 1.0) * step(q.y, 0.0) * (1.0 - ph) * step(abs(p.x), hw - hh * 0.8) * fxG.y;
        res = vec4(mix(light.rgb, vec3(1.0), 0.6), 1.0) * a * 0.8 + res * (1.0 - a * 0.8);
    }
    if (fxF.w > 0.0 && p.y > hh - 2.0) {
        vec4 f = lanterns(p, hw, hh, t * spF.w) * min(1.0, 0.4 + 0.75 * fxF.w);
        res = f + res * (1.0 - clamp(f.a, 0.0, 1.0));
    }
    if (fxG.x > 0.0 && abs(p.x) > hw - 42.0) {
        vec4 f = crystals(p, hw, hh, t * spG.x) * min(1.0, 0.4 + 0.75 * fxG.x);
        res = f + res * (1.0 - f.a);
    }
    vec3 slashCol = cSlash.a > 0.0 ? cSlash.rgb : light.rgb;
    res = vec4(slashCol, 1.0) * cutGlow + res * (1.0 - cutGlow);
    res = vec4(1.0, 0.98, 0.95, 1.0) * cutLine + res * (1.0 - cutLine);
    if (fxC.y > 0.0) {
        vec4 f = drift(px, 0.0, t * spC.y, fxC.y, cMaple.a > 0.0 ? cMaple.rgb : light.rgb * 0.80, cMaple.a > 0.0 ? cMaple.rgb * 0.7 : mix(light.rgb, third.rgb, 0.65));
        res = f + res * (1.0 - f.a);
    }
    if (fxC.z > 0.0) {
        vec4 f = drift(px, 1.0, t * spC.z, fxC.z, cPetals.a > 0.0 ? cPetals.rgb : mix(light.rgb, vec3(1.0), 0.78), cPetals.a > 0.0 ? mix(cPetals.rgb, vec3(1.0), 0.3) : mix(light.rgb, vec3(1.0), 0.45));
        res = f + res * (1.0 - f.a);
    }
    if (fxE.z > 0.0) {
        vec4 f = drift(px, 2.0, t * spE.z, fxE.z, cSnow.a > 0.0 ? cSnow.rgb : vec3(1.0), cSnow.a > 0.0 ? cSnow.rgb : vec3(0.84, 0.95, 1.0));
        res = f + res * (1.0 - f.a);
    }
    if (fxD.x > 0.0) {
        vec4 f = drift(px, 3.0, t * spD.x * 1.5, fxD.x, cEmbers.a > 0.0 ? cEmbers.rgb : mix(third.rgb, vec3(1.0, 0.74, 0.36), 0.7 * pure), cEmbers.a > 0.0 ? cEmbers.rgb : mix(light.rgb, vec3(1.0, 0.38, 0.16), 0.7 * pure));
        res = f + res * (1.0 - f.a);
    }
    vec3 metCol = cMeteor.a > 0.0 ? cMeteor.rgb : mix(light.rgb, vec3(1.0), 0.8);
    res = vec4(metCol, 1.0) * met + res * (1.0 - met);
    vec3 rideCol = cOrbit.a > 0.0 ? cOrbit.rgb : mix(light.rgb, vec3(1.0), 0.75);
    res = vec4(rideCol, 1.0) * ride + res * (1.0 - ride);
    vec3 sparkCol = cSparks.a > 0.0 ? cSparks.rgb : mix(light.rgb, vec3(1.0), 0.65);
    res = vec4(sparkCol, 1.0) * spark + res * (1.0 - spark);
    fragColor = res * qt_Opacity;
}
