#version 440
#extension GL_GOOGLE_include_directive : require
// One wallpaper on the wallpaper page.
// kind 0: a slab of ice standing on the lake. Frost lies over the picture and
// draws back to the rim when it is the chosen one.
// kind 1: a hanging scroll. The picture is an ink wash, and its colours run
// into it from the middle when it is the chosen one.
// `open` grows the slab, or unrolls the scroll; `strike` is the moment it is
// put on the desktop: one stroke, and its two halves part and are gone.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 full;      // the whole item, px
    vec2 at;        // where the card starts in it
    vec2 size;      // the card, px
    float kind;
    float front;    // 0 beside, 1 chosen
    float open;
    float strike;
    float have;     // the picture has come
    float crisp;    // the sharp picture has come
    float ratio;    // width / height of the picture
    float ratio2;   // and of the sharp one
    float wet;      // 0 drawn in ink, or under frost .. 1 all its colours
    float drawn;    // the ink drawing has come
    float slide;    // cards away from the middle
    float seed;
    float t;
    float live;     // how much of the film shows
    float far;      // 0 in front .. 1 at the edge of the row
    vec4 accent;
    vec4 bone;
    vec4 deep;
    vec4 shift;     // shift.glsl
};
layout(binding = 1) uniform sampler2D source;
layout(binding = 2) uniform sampler2D sharp;
layout(binding = 3) uniform sampler2D ink;
layout(binding = 4) uniform sampler2D film;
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
// Cells round scattered points: .x distance to the nearest seam, .y a number.
vec2 cells(vec2 x) {
    vec2 n = floor(x), f = fract(x);
    float a = 8.0, b = 8.0, id = 0.0;
    for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) {
        vec2 g = vec2(float(i), float(j)), r = g + vec2(hash1(n + g), hash1(n + g + 17.0)) - f;
        float d = dot(r, r);
        if (d < a) { b = a; a = d; id = hash1(n + g + 3.0); } else if (d < b) b = d;
    }
    return vec2(sqrt(b) - sqrt(a), id);
}
// Frost as crystals set at random: each a small facet that catches the light
// its own way, with a bright seam round it. .x seams, .y the facets' light.
vec2 crystals(vec2 p) {
    vec2 w = p + (noise(p * 0.021 + seed) - 0.5) * 22.0;
    vec2 a = cells(w / vec2(38.0, 46.0) + seed * 9.0), b = cells(w / vec2(15.0, 12.0) + seed * 5.0);
    float line = exp(-a.x * 13.0) * 0.8 + exp(-b.x * 7.0) * 0.30;
    return vec2(line, a.y * 0.55 + b.y * 0.45);
}
// The picture filling a box of shape `box`, at uv 0..1 of it.
vec2 cover(vec2 uv, float box, float pic) {
    uv -= 0.5;
    // Where there is room beside, it moves slower than its frame.
    if (box > pic) uv.y *= pic / box; else uv.x = uv.x * box / pic + slide * 0.045 * (1.0 - box / pic);
    return clamp(uv + 0.5, 0.002, 0.998);
}
vec3 look(vec2 uv, float box) {
    vec3 a = texture(source, cover(uv, box, ratio)).rgb;
    if (crisp > 0.001) a = mix(a, texture(sharp, cover(uv, box, ratio2)).rgb, crisp);
    if (live > 0.001) a = mix(a, texture(film, cover(uv, box, 1.7778)).rgb, live);
    return a;
}
float line(vec2 uv, float box) { return texture(ink, cover(uv, box, 1.7778)).r; }
float lum(vec3 c) { return dot(c, vec3(0.30, 0.59, 0.11)); }
vec4 over(vec4 top, vec4 under) { return top + under * (1.0 - top.a); }

// ── Ice
// Four corners cut, two of them deep. Negative inside.
float slab(vec2 p) {
    vec2 h = size * 0.5, q = p - h, a = abs(q) - h;
    float deepCut = min(size.x * 0.24, 34.0), cut = q.x * q.y > 0.0 ? deepCut : deepCut * 0.42;
    return max(max(a.x, a.y), (a.x + a.y + cut) * 0.7071);
}
vec3 iced(vec2 p, float d, vec3 cold) {
    float box = size.x / size.y, in1 = -d, bevel = 1.0 - smoothstep(0.0, 9.0, in1);
    vec2 n = normalize(vec2(slab(p + vec2(1.0, 0.0)) - slab(p - vec2(1.0, 0.0)), slab(p + vec2(0.0, 1.0)) - slab(p - vec2(0.0, 1.0))) + 1e-4);
    // What is left of the frost: all of it, or the rim.
    vec2 c = (p / size - 0.5) * 2.0;
    float room = min(size.x, size.y), rim = 1.0 - smoothstep(0.0, room * 0.095, in1);
    float grow = noise(p * 0.018 + seed * 3.0) * 0.6 + noise(p * 0.07) * 0.25;
    float reach = wet * 1.7 - 0.35 - grow * 0.5;
    float clearing = smoothstep(0.0, 0.32, reach - length(c * vec2(0.62, 0.72)) + 0.30 * wet);
    vec2 k = crystals(p);
    float f = k.x, ice = (1.0 - clearing) * (0.66 + 0.34 * k.y);
    // At the rim whole crystals stay, fewer the farther in.
    float edge = smoothstep(0.0, 0.12, rim - 0.18 - 0.72 * k.y) * 0.72;
    ice = max(ice, edge);
    // Seen through it: spread, and bent at the bevel.
    vec2 bend = -n * bevel * 11.0 + (vec2(noise(p * 0.09), noise(p * 0.09 + 5.0)) - 0.5) * 11.0 * ice;
    vec3 pic = look((p + bend) / size, box);
    if (ice > 0.02) {
        float r = 7.0 * ice;
        pic = pic * 0.28 + 0.18 * (look((p + bend + vec2(r, 0.4 * r)) / size, box) + look((p + bend - vec2(r, 0.4 * r)) / size, box)
                                 + look((p + bend + vec2(-0.4 * r, r)) / size, box) + look((p + bend - vec2(-0.4 * r, r)) / size, box));
    }
    float l = lum(pic);
    vec3 hoar = mix(pic, cold * (0.12 + 0.75 * l), 0.62) * 0.72 + cold * (0.02 + 0.13 * k.y * k.y + 0.24 * f + 0.03 * noise(p * 0.9));
    // Drawn into the ice: what was light stands out as frost.
    if (drawn > 0.001 && ice > 0.02) {
        float v = line((p + bend * 0.35) / size, box);
        vec3 cut = cold * (0.030 + 0.54 * v * v + 0.08 * v) * (0.92 + 0.16 * k.y) + pic * 0.16 + cold * f * 0.10;
        hoar = mix(hoar, cut, drawn * (1.0 - clearing));
    }
    vec3 col = mix(pic, hoar, clamp(ice, 0.0, 1.0));
    // Wet line where the frost is drawing back.
    float run1 = clearing * (1.0 - clearing) * 4.0 * smoothstep(0.02, 0.2, wet) * (1.0 - smoothstep(0.9, 1.0, wet));
    col += cold * run1 * 0.28;
    // The cut faces: lit from up left, dark away.
    float lit = dot(n, normalize(vec2(-0.55, -0.83)));
    col = mix(col, cold * (0.20 + 0.55 * max(lit, 0.0)) + pic * 0.35, bevel * 0.62);
    col += cold * (exp(-abs(in1 - 1.0) / 0.8) * (0.42 + 0.58 * max(lit, 0.0)) + exp(-abs(in1 - 9.0) / 0.7) * 0.22 * (0.5 + 0.5 * lit));
    // A glint that walks along the rim of the chosen one.
    float run = fract(atan(c.y, c.x + 1e-4) / 6.2832 - t * 0.045);
    col += mix(cold, vec3(1.0), 0.5) * bevel * front * smoothstep(0.86, 0.96, run) * smoothstep(1.0, 0.96, run) * 0.8;
    // Struck: it cracks from the middle out.
    if (strike > 0.0) {
        vec2 v = cells(p / 62.0 + seed);
        float r = length(p - size * 0.5) / length(size * 0.5), wave = strike * 3.0;
        float hit = smoothstep(wave, wave - 0.25, r);
        col += cold * exp(-v.x * 22.0) * hit * 1.2 + cold * (v.y - 0.4) * hit * 0.25;
    }
    return col;
}

// ── Paper
// The cloth the picture is mounted on: waves woven in.
vec3 cloth(vec2 p, vec3 dye, vec3 thread) {
    vec2 g = p / vec2(15.0, 7.5);
    float row = floor(g.y), m = 0.0;
    for (int k = 0; k < 2; k++) {
        float y = row + float(k);
        vec2 q = vec2(fract(g.x + 0.5 * mod(y, 2.0)) - 0.5, (g.y - y) * 0.5);
        float r = length(q) * 2.0;
        if (r < 1.0 && q.y <= 0.0) { m = smoothstep(0.16, 0.05, abs(fract(r * 3.0) - 0.5)); break; }
    }
    float weave = 0.86 + 0.14 * sin(p.x * 3.14) * sin(p.y * 3.14);
    return (dye + thread * m * 0.22) * weave * (0.85 + 0.3 * noise(p * 0.03 + seed));
}
vec4 paper(vec2 p, vec3 red) {
    float w = size.x, h = size.y * open, side = mix(6.0, 13.0, front), top = mix(26.0, 34.0, front), foot = mix(20.0, 26.0, front);
    float edge = clamp(min(min(p.x, w - p.x), min(p.y, h - p.y)) + 0.5, 0.0, 1.0);
    if (edge <= 0.0) return vec4(0.0);
    vec2 a = vec2(side, top), b = vec2(size.x - side, size.y - foot), q = p - a, s = b - a;
    vec3 gold = bone.rgb * vec3(0.92, 0.74, 0.46), dye = mix(deep.rgb + vec3(0.030, 0.027, 0.026), red * 0.17, 0.45);
    vec3 col = cloth(p, dye, gold);
    // Two ribbons hang from the top, over the cloth.
    float rib = min(abs(p.x - w * 0.30), abs(p.x - w * 0.70));
    if (p.y < top) col = mix(col, gold * 0.42, smoothstep(3.4, 2.6, rib));
    float d = max(max(-q.x, q.x - s.x), max(-q.y, q.y - s.y));   // outside the picture, px
    vec3 mount = mix(col, gold * 0.62, smoothstep(2.6, 1.8, d) * smoothstep(0.0, 1.0, d));
    if (d < 0.5) {
        vec2 uv = q / s;
        float box = s.x / s.y;
        vec3 pic = look(uv, box);
        vec2 e = 1.6 / s;
        float l = lum(pic), outline = abs(l - lum(look(uv + vec2(e.x, 0.0), box))) + abs(l - lum(look(uv + vec2(0.0, e.y), box)));
        vec2 g = p + (noise(p * 0.03) - 0.5) * 30.0;
        float fibre = noise(g * vec2(0.9, 0.11) + seed) * 0.30 + noise(p * 1.1) * 0.30 + noise(g * 0.045 + 3.0) * 0.40;
        // Ink wash: a few tones of grey, the lines a little darker.
        float tone = mix(l, floor(l * 5.0 + 0.5 + (fibre - 0.5) * 0.9) / 5.0, 0.45);
        vec3 wash = bone.rgb * (0.045 + 0.84 * tone * (0.86 + 0.28 * fibre)) * (1.0 - min(0.6, outline * 2.4));
        // Drawn: lines and thin washes on old paper.
        if (drawn > 0.001) {
            vec3 sheet = bone.rgb * vec3(0.90, 0.875, 0.825) * (0.90 + 0.14 * fibre);
            float v = line(uv, box);
            // The board's grain in the flat inks, and black that skips.
            float board = noise(vec2(uv.x * box * 9.0 + seed * 31.0, uv.y * 210.0 + 3.0 * noise(uv * vec2(3.0, 9.0) + seed))) - 0.5;
            float flat1 = smoothstep(0.02, 0.35, v) * smoothstep(0.98, 0.75, v);
            v += board * (0.17 * flat1 + 0.10 * (1.0 - smoothstep(0.0, 0.3, v)) * step(0.62, noise(p * vec2(0.05, 0.7) + 9.0)));
            // Wiped dark along the top edge, as a sky is.
            v *= 1.0 - 0.42 * smoothstep(0.17, 0.0, uv.y + 0.03 * noise(vec2(uv.x * 7.0, seed * 9.0)));
            wash = mix(wash, sheet * (0.045 + 0.955 * clamp(v, 0.0, 1.0)), drawn);
        }
        // The colours run in, unevenly, with a dark wet edge before them.
        vec2 c = (uv - 0.5) * vec2(min(box, 1.8), 1.0) * 1.2;
        float bleed = noise(p * 0.016 + seed) * 0.55 + noise(p * 0.05 + 4.0) * 0.28 + noise(p * 0.17) * 0.12;
        float m = wet * 2.35 - length(c) - bleed * 0.95, soak = smoothstep(0.0, 0.16, m);
        col = mix(wash, pic, soak);
        col *= 1.0 - 0.55 * exp(-abs(m) * 13.0) * smoothstep(0.02, 0.2, wet) * (1.0 - smoothstep(0.85, 1.0, wet));
        col = mix(deep.rgb * 2.0 + 0.02, col, have);
        // The paper lies a little under the cloth.
        col *= 0.55 + 0.45 * smoothstep(0.0, 7.0, min(min(q.x, q.y), min(s.x - q.x, s.y - q.y)) + 2.5);
        col = mix(mount, col, clamp(0.5 - d, 0.0, 1.0));
    } else
        col = mount;
    // It bends toward the rod while it unrolls, and at its sides.
    col *= 1.0 - 0.6 * exp(-(h - p.y) / 9.0) - 0.22 * exp(-min(p.x, w - p.x) / 5.0);
    return vec4(col, 1.0) * edge;
}
// A turned rod between x0 and x1 with its middle at y.
vec4 rod(vec2 p, float y, float r, float past, vec3 wood, vec3 knob) {
    float x = min(p.x + past, size.x + past - p.x), v = (p.y - y) / r;
    float end = step(x, past + 1.0), fat = end > 0.5 ? 1.35 : 1.0;
    v /= fat;
    // Knobs, rounded at their ends.
    float a = clamp((1.0 - abs(v)) * r * fat + 0.5, 0.0, 1.0) * smoothstep(-0.5, 0.5, x - (1.0 - sqrt(max(0.0, 1.0 - v * v))) * r * 0.8);
    float light = 0.30 + 0.70 * sqrt(max(0.0, 1.0 - v * v)) * (0.62 - 0.38 * v) + exp(-(v + 0.42) * (v + 0.42) * 38.0) * 0.55;
    float grain = 0.86 + 0.28 * noise(vec2(p.x * 0.05, p.y * 1.3 + seed));
    vec3 c = mix(wood * grain, knob, end) * light;
    c *= 1.0 - 0.5 * exp(-abs(x - past - 1.0) / 1.2);
    return vec4(c, 1.0) * a;
}

vec4 card(vec2 p) {
    vec3 cold = shifted(vec3(0.62, 0.90, 1.0), shift), red = shifted(vec3(0.80, 0.10, 0.09), shift);
    vec4 c = vec4(0.0);
    float dim = mix(1.0, 0.50, far);
    if (kind < 0.5) {
        // It stands on the ice at the bottom; below that, its likeness.
        float ground = size.y + 5.0, down = p.y - ground;
        bool mirror = down > 0.0;
        vec2 q = p;
        if (mirror) {
            q.y = size.y - down * 1.15;
            q.x += (noise(vec2(p.x * 0.012, down * 0.22 + t * 0.10)) - 0.5) * (4.0 + down * 0.16);
        }
        float d = slab(q);
        // Growing: jagged, from the ground up.
        float jag = noise(vec2(q.x * 0.045, seed * 7.0)) * 0.16 + abs(fract(q.x / 27.0 + seed) - 0.5) * 0.10;
        float g = (q.y / size.y) - (1.0 - open * 1.28) - jag;
        float a = clamp(0.5 - d, 0.0, 1.0) * smoothstep(0.0, 0.006, g);
        if (a > 0.0) {
            vec3 col = mirror ? mix(look(q / size, size.x / size.y), cold * 0.35, 0.35) : iced(q, d, cold);
            col = mix(cold * (0.05 + 0.05 * noise(q * 0.03)), col, max(have, step(-9.0, d) * 0.6));
            col += cold * exp(-g * 46.0) * (1.0 - smoothstep(0.9, 1.0, open)) * 1.1;
            c = vec4(col, 1.0) * a;
        }
        if (mirror) c *= 0.46 * exp(-down / 26.0);
        else {
            // The back edge, seen past the right side: the slab is thick.
            float back = slab(p - vec2(5.0, -3.5));
            vec4 side = vec4(cold * (0.10 + 0.16 * noise(p * vec2(0.3, 0.05))) + cold * exp(-abs(back + 1.0)) * 0.35, 1.0) * clamp(0.5 - back, 0.0, 1.0) * 0.9;
            c = over(c, side * smoothstep(0.0, 0.006, (p.y / size.y) - (1.0 - open * 1.28) - jag));
            // Light it throws round itself.
            c.rgb += cold * front * exp(-max(d, 0.0) / 13.0) * 0.11 * (1.0 - c.a) * smoothstep(0.75, 1.0, open);
        }
    } else {
        vec3 wood = mix(deep.rgb, vec3(0.20, 0.11, 0.07), 0.85), lacquer = red * 0.85;
        float foot = size.y * open;
        // Its shadow on what is behind.
        vec2 b = abs(p - vec2(size.x * 0.5 + 5.0, foot * 0.5 + 9.0)) - vec2(size.x, foot) * 0.5;
        float s = length(max(b, 0.0)) + min(max(b.x, b.y), 0.0);
        c = vec4(0.0, 0.0, 0.0, 0.55 * exp(-max(s, 0.0) / 11.0) * smoothstep(19.0, 6.0, s) * step(0.02, open));
        // The cord, up to its nail.
        float nail = -30.0, u = clamp((p.y - nail) / -nail, 0.0, 1.0), half1 = size.x * 0.5;
        float reach = min(half1 * 0.62, 120.0), line = abs(abs(p.x - half1) - reach * u) * (-nail / sqrt(nail * nail + reach * reach));
        float cord = smoothstep(1.7, 0.7, line) * step(nail, p.y) * step(p.y, 0.0) * smoothstep(0.0, 0.05, open);
        c = over(vec4(red * (0.75 + 0.35 * sin((p.x + p.y) * 1.7)), 1.0) * cord, c);
        c = over(paper(p, red), c);
        c = over(rod(p, 0.0, 4.0, 5.0, wood, vec3(0.42, 0.32, 0.17)) * smoothstep(0.0, 0.05, open), c);
        c = over(rod(p, foot, mix(6.0, 8.5, front), 13.0, wood * 1.15, lacquer) * smoothstep(0.0, 0.05, open), c);
        vec2 n = p - vec2(half1, nail);
        c = over(vec4(vec3(0.62, 0.48, 0.26) * (0.75 - 0.10 * (n.x + n.y)), 1.0) * smoothstep(4.0, 3.0, length(n)) * smoothstep(0.0, 0.05, open), c);
        // What it leaves on the water.
        float down = p.y - size.y - 34.0;
        if (down > 0.0 && p.x > 0.0 && p.x < size.x && open > 0.98) {
            float wave = sin(down * 0.9 - t * 0.7 + noise(vec2(p.x * 0.02, down * 0.1)) * 6.0);
            vec3 pic = look(vec2(p.x / size.x + wave * 0.012, 0.92 - down / size.y), size.x / size.y);
            pic = mix(bone.rgb * lum(pic) * 0.5, pic, front);
            c = over(vec4(pic, 1.0) * 0.30 * exp(-down / 13.0) * smoothstep(-0.5, 0.4, wave), c);
        }
    }
    // Farther ones stand deeper in the dark.
    c.rgb = mix(c.rgb, deep.rgb * c.a, 1.0 - dim);
    return c;
}

void main() {
    vec2 p = qt_TexCoord0 * full - at;
    if (strike <= 0.0) {
        fragColor = card(p) * qt_Opacity;
        return;
    }
    // The stroke runs from low left to high right; then each half slides off
    // along it, and fades.
    vec2 along = normalize(vec2(1.0, -0.42)), across = vec2(-along.y, along.x), m = p - size * 0.5;
    float go = smoothstep(0.24, 1.0, strike), far1 = go * go * 1.4 + go * 0.6;
    vec4 c = vec4(0.0);
    for (int i = 0; i < 2; i++) {
        float side = i == 0 ? 1.0 : -1.0;
        vec2 q = p - side * (across * 26.0 + along * 38.0) * far1;
        if (dot(q - size * 0.5, across) * side > 0.0) c = card(q);
    }
    c *= 1.0 - smoothstep(0.42, 0.98, strike);
    // The blade: a line of light that is there and gone.
    float run = dot(m, along) / length(size) + 0.5, head = strike * 5.5;
    float blade = exp(-abs(dot(m, across)) / mix(2.6, 0.7, min(1.0, strike * 3.0))) * smoothstep(head, head - 0.25, run) * smoothstep(-0.12, 0.05, run) * smoothstep(1.12, 0.95, run);
    blade *= 1.0 - smoothstep(0.25, 0.6, strike);
    vec3 light = kind > 0.5 ? mix(shifted(vec3(1.0, 0.25, 0.18), shift), vec3(1.0, 0.96, 0.9), 0.65) : mix(shifted(vec3(0.62, 0.90, 1.0), shift), vec3(1.0), 0.6);
    fragColor = (c + vec4(light, 0.6) * blade * 1.5) * qt_Opacity;
}
