#version 440
#extension GL_GOOGLE_include_directive : require
// The sheet of a note: 0 plain, 1 lines, 2 a grid, 3 dots, 4 the aurora,
// 5 engraved waves, 6 petals, 7 snow. Dark or light paper. Frost: a cut
// sheet with one corner folded over; Ryoku: paper torn by hand. Premultiplied.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;
    float kind;
    float bright;   // 0 dark paper, 1 light
    float ink;      // 0 Frost, 1 Ryoku
    float pitch;    // px from line to line
    float first;    // px to the first one
    float seed;
    float t;
    float fine;
    float hot;      // 0..1, under the pointer
    vec4 paper;
    vec4 tone;
};
#include "engrave.glsl"
#include "flora.glsl"

float in_(float d) { return clamp(0.5 - d * fine, 0.0, 1.0); }
float line(float d, float w) { return clamp((w * 0.5 - abs(d)) * fine + 0.5, 0.0, 1.0); }

void main() {
    vec2 px = qt_TexCoord0 * size, c = size * 0.5, p = px - c;
    float fold = min(20.0, size.y * 0.26);
    // ── The sheet's edge
    float box = max(abs(p.x) - c.x, abs(p.y) - c.y) + 1.0, d;
    vec2 k = size - px;
    if (ink < 0.5) {
        d = max(box, (fold - k.x - k.y) * 0.7071);
        d = max(d, (9.0 - px.x - px.y) * 0.7071);
    } else {
        float along = abs(p.x) / c.x > abs(p.y) / c.y ? px.y : px.x + 300.0;
        d = box + 1.4 * eNoise(vec2(along * 0.12, seed * 40.0)) + 1.0 * eNoise(vec2(along * 0.55, seed * 90.0));
    }
    float body = in_(d);
    // ── Paper
    float grain = eNoise(px * vec2(0.9, 0.35) + seed * 50.0) * 0.6 + eNoise(px * 0.11 + seed * 9.0) * 0.4 - 0.5;
    vec3 o = paper.rgb * (1.0 + grain * mix(0.16, 0.045, bright));
    o += tone.rgb * mix(0.055, 0.0, bright) * (1.0 - qt_TexCoord0.y);
    float y = px.y - first, soft = mix(0.34, 0.42, bright);
    vec3 mark = mix(o, tone.rgb * mix(1.0, 0.62, bright), soft);
    float inside = smoothstep(4.0, 12.0, -box);
    if (kind > 0.5 && kind < 1.5) {
        float at = abs(fract(y / pitch + 0.5) - 0.5) * pitch;
        o = mix(o, mark, line(at, 1.0) * inside);
    } else if (kind > 1.5 && kind < 2.5) {
        vec2 g = abs(fract(vec2(p.x, y) / pitch + 0.5) - 0.5) * pitch;
        o = mix(o, mark, max(line(g.x, 1.0), line(g.y, 1.0)) * 0.75 * inside);
    } else if (kind > 2.5 && kind < 3.5) {
        vec2 g = (fract(vec2(p.x, y) / pitch + 0.5) - 0.5) * pitch;
        o = mix(o, mark, in_(length(g) - 1.1) * inside * 1.4);
    } else if (kind > 3.5 && kind < 4.5) {
        // Hung along the foot, away from what is written.
        float x = px.x / 62.0 + seed * 9.0, sway = eNoise(vec2(x + t * 0.05, 1.0)) * 0.7 + 0.3 * eNoise(vec2(x * 2.7 - t * 0.08, 7.0));
        float tall = min(size.y * 0.62, 130.0), foot = size.y - 6.0 - 26.0 * sway, up = (foot - px.y) / tall;
        float ray = 0.55 + 0.45 * eNoise(vec2(px.x * 0.16 + sway * 6.0, t * 0.25));
        float a = smoothstep(-0.05, 0.05, up) * exp(-max(up, 0.0) * 3.4) * ray;
        vec3 head = mix(tone.rgb, tone.brg, 0.45);
        vec3 l = mix(tone.rgb, head, clamp(up * 1.6, 0.0, 1.0));
        o = bright > 0.5 ? mix(o, l * 0.85, a * 0.42) : o + l * a * 0.42;
        vec2 cell = floor(px / 23.0), f = fract(px / 23.0) - 0.2 - 0.6 * vec2(eHash(cell + seed), eHash(cell + 8.0 + seed));
        float s = step(0.80, eHash(cell + 3.0 + seed)) * in_(length(f * 23.0) - 0.7);
        o = mix(o, mix(vec3(1.0), tone.rgb * 0.6, bright), s * 0.5 * inside);
    } else if (kind > 4.5 && kind < 5.5) {
        // A sun low at the right, and the sea before it.
        float shore = size.y - min(size.y * 0.30, 44.0), r = min(size.y * 0.26, 34.0);
        vec2 s = px - vec2(size.x - r * 2.2, shore);
        o = mix(o, mix(tone.rgb, paper.rgb, 0.30), sunDisc(s, r) * step(px.y, shore) * 0.85);
        float w = px.y + 2.0 * sin(px.x * 0.045 + px.y * 0.1 + t * 0.2 + seed * 9.0), q = abs(fract(w / 4.6) - 0.5) * 4.6;
        float deepness = smoothstep(shore, size.y, px.y);
        o = mix(o, mark, clamp((0.9 - 0.45 * deepness - q) * fine + 0.5, 0.0, 1.0) * step(shore, px.y) * inside * (0.9 - 0.4 * abs(s.x) / size.x));
    } else if (kind > 5.5) {
        // Blown into the lower right corner, away from what is written.
        float cellw = size.y < 50.0 ? 13.0 : 19.0;
        vec2 j = floor(px / cellw);
        for (int a = -1; a <= 1; a++) for (int b = -1; b <= 1; b++) {
            vec2 id = j + vec2(float(a), float(b)), h = vec2(eHash(id + seed * 7.0), eHash(id + 31.0 + seed));
            vec2 at = (id + 0.2 + 0.6 * h) * cellw, e = at / size;
            float far = smoothstep(0.88, 1.62, e.x * 0.95 + e.y * 0.85 + (size.y < 50.0 ? 0.5 : 0.0));
            if (eHash(id + 77.0) > far * 0.95) continue;
            vec2 q = px - at;
            if (kind < 6.5) {
                q = turn(q, h.x * 6.28 + 0.25 * sin(t * 0.7 + h.y * 9.0));
                float m = in_(petal(q, 4.4 + 2.6 * h.y));
                o = mix(o, mix(tone.rgb, vec3(bright > 0.5 ? 0.75 : 1.0), 0.25), m * inside * (0.35 + 0.30 * h.x));
            } else {
                // Six arms, small.
                float r = 3.0 + 4.0 * h.y, ang = length(q) > 0.01 ? atan(q.y, q.x) + h.x * 3.0 : 0.0, l = length(q);
                ang = abs(mod(ang, 1.0471976) - 0.5235988);
                vec2 v = l * vec2(cos(0.5235988 - ang), sin(0.5235988 - ang));
                float arm = min(max(abs(v.y) - 0.35, v.x - r), max(abs(v.y - (r * 0.62 - v.x) * -0.8) - 0.4, abs(v.x - r * 0.75) - r * 0.2));
                o = mix(o, mix(vec3(1.0), tone.rgb, bright > 0.5 ? 0.9 : 0.35), in_(arm) * inside * (0.35 + 0.4 * h.x));
            }
        }
    }
    // ── Its rim
    float rim = ink < 0.5 ? 0.55 : 0.22;
    o = mix(o, tone.rgb * mix(1.0, 0.7, bright), line(d + 1.2, 1.1) * (rim + 0.40 * hot));
    if (ink > 0.5) o = mix(o, mix(vec3(0.0), vec3(1.0), bright), 0.16 * exp(d / 2.2));
    vec4 res = vec4(o * body, body);
    if (ink < 0.5) {
        // The corner turned over, with its shade on the sheet.
        float cutd = (k.x + k.y - fold) * 0.7071;
        res.rgb *= 1.0 - 0.38 * exp(-max(cutd, 0.0) / 5.0) * step(0.0, cutd) * step(max(k.x, k.y), fold * 1.5) * mix(1.0, 0.5, bright);
        float flap = max(max(k.x - fold, k.y - fold), (fold - k.x - k.y) * 0.7071);
        vec3 back = mix(paper.rgb, tone.rgb, 0.40) * (0.75 + 0.5 * clamp(cutd / 14.0, 0.0, 1.0));
        float a = in_(flap) * step(1.0, k.x) * step(1.0, k.y);
        res = vec4(back * a, a) + res * (1.0 - a);
        res.rgb += tone.rgb * line(cutd, 1.0) * 0.6 * a;
    }
    fragColor = res * qt_Opacity;
}
