#version 440
// What moves in the wallpaper's cells: letters that rain, a swell, stars, or the sound (columns, waves, a ring, ripples, a
// torn picture or a mosaic); and the real picture under the pointer. It reads the cells already written, so a step costs
// two reads a pixel, and up to five in a mosaic.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float kind;       // 1 rain, 2 swell, 3 stars, 4 sound
    float amount;     // 0..1, how far in it is
    float time;
    float lens;       // pixels around the pointer, 0 for none
    vec2 box;
    vec2 cell;
    vec2 eye;         // the pointer, in pixels
    vec4 back;
    vec4 ink;
    vec4 s0; vec4 s1; vec4 s2; vec4 s3; vec4 s4; vec4 s5; vec4 s6; vec4 s7;   // how loud each band is; of ripples, how loud it was
    vec4 p0; vec4 p1; vec4 p2; vec4 p3; vec4 p4; vec4 p5; vec4 p6; vec4 p7;   // where each one's peak is
    vec4 r0; vec4 r1; vec4 r2; vec4 r3; vec4 r4; vec4 r5;                     // the colours, from one end to the other
    float form;       // 0 columns, 1 waves, 2 ring, 3 ripples, 4 torn, 5 mosaic
    float edge;       // 0 bottom, 1 top, 2 left, 3 right, 4 top and bottom, 5 the middle
    float fill;       // 0 light, 1 solid, 2 shades, 3 dots, 4 letters, 5 only the line
    float reach;
    float wide;       // cells of a column, and of the room after it
    float space;
    float inked;      // 0 in the picture's own colours
    float climbs;     // the colours go up a column, not along the bands
    float beat;
    float bass;
    float drift;      // how far ripples are between two of their steps
};
layout(binding = 1) uniform sampler2D cells;
layout(binding = 2) uniform sampler2D real;

float luma(vec3 c) { return dot(c, vec3(0.299, 0.587, 0.114)); }
float hash(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
vec3 lift(vec3 c) { return min(c * pow(max(luma(c), 0.03), -0.5) + 0.04, 1.0); }
// A letter of five by five dots, each of them whole pixels and twice as tall as wide.
float letter(int n, vec2 in_) {
    float unit = max(1.0, floor(cell.x / 6.0));
    vec2 size = vec2(unit, min(unit * 2.0, floor(cell.y / 6.0)));
    vec2 p = floor((in_ * cell - floor((cell - size * 5.0) * 0.5)) / size);
    if (p.x < 0.0 || p.x > 4.0 || p.y < 0.0 || p.y > 4.0) return 0.0;
    return float((n >> (4 - int(p.x) + 5 * int(p.y))) & 1);
}
float level(float x) {
    vec4 all[8] = vec4[8](s0, s1, s2, s3, s4, s5, s6, s7);
    float at = clamp(x, 0.0, 1.0) * 31.0;
    int a = int(at), b = min(a + 1, 31);
    return mix(all[a / 4][a % 4], all[b / 4][b % 4], fract(at));
}
float peak(float x) {
    vec4 all[8] = vec4[8](p0, p1, p2, p3, p4, p5, p6, p7);
    int a = int(clamp(x, 0.0, 1.0) * 31.0 + 0.5);
    return all[a / 4][a % 4];
}
vec3 ramp(float x) {
    vec4 all[6] = vec4[6](r0, r1, r2, r3, r4, r5);
    float at = clamp(x, 0.0, 1.0) * 5.0;
    int a = int(at);
    return mix(all[a], all[min(a + 1, 5)], fract(at)).rgb;
}
// One of sixteen letters, another every half second.
float written(vec2 at, vec2 in_) {
    int all[16] = int[16](8550478, 19208287, 4278244, 7612392, 12650165, 5214692, 12680255, 4271082, 32573888, 32043164, 15252014, 15521390, 14815620, 33044542, 18157905, 4347332);
    return letter(all[int(hash(at + floor(time * 2.0 + hash(at) * 9.0) * 0.37) * 15.99)], in_);
}

// Where a point stands in the sound: how far under the top of its column it is, in cells (under 0 it is out of it), how
// far up it is, the room there is, and its band.
vec4 stand(vec2 p) {
    vec2 size = box / cell, c = p / cell;
    float pitch = wide + space;
    vec2 from = edge < 0.5 ? vec2(0.5, 1.0) : edge < 1.5 ? vec2(0.5, 0.0) : edge < 2.5 ? vec2(0.0, 0.5) : edge < 3.5 ? vec2(1.0, 0.5) : vec2(0.5);
    if (form < 1.5) {
        bool across = edge < 1.5 || edge > 3.5;
        float line = across ? c.x : size.y - c.y, lines = across ? size.x : size.y;
        float up = edge < 0.5 ? size.y - c.y : edge < 1.5 ? c.y : edge < 2.5 ? c.x : edge < 3.5 ? size.x - c.x : edge < 4.5 ? min(c.y, size.y - c.y) : abs(c.y - size.y * 0.5);
        float room = (across ? size.y : size.x) * reach * (edge > 3.5 ? 0.5 : 1.0);
        if (form < 0.5) {
            float band = (floor(line / pitch) + 0.5) * pitch / lines;
            return vec4(mod(line, pitch) < wide ? level(band) * room - up + 0.5 : -1.0, up, room, band);
        }
        float x = line / lines;
        float roll = 0.62 + 0.38 * sin(line * 0.11 / max(wide, 1.0) * 2.0 + time * 1.7) * cos(line * 0.043 - time * 0.9);
        return vec4(level(x) * room * roll - up + 0.5, up, room, x);
    }
    vec2 away = p - from * box;
    float far = length(away), least = min(box.x, box.y);
    if (form < 2.5) {
        float turn = atan(away.x, -away.y) / 3.14159265;
        float inner = least * 0.15 * (edge < 3.5 ? 1.7 : 1.0) * (1.0 + 0.35 * bass);
        float sectors = max(8.0, floor(6.2831853 * inner * 1.5 / (pitch * cell.x)));
        float s = (turn * 0.5 + 0.5) * sectors;
        float a = (floor(s) + 0.5) / sectors * 2.0 - 1.0;
        float band = edge < 0.5 ? abs(a) * 2.0 : edge < 1.5 ? (1.0 - abs(a)) * 2.0 : edge < 3.5 ? abs(abs(a) * 2.0 - 1.0) : abs(a);
        float up = (far - inner) / cell.x, room = least * (edge < 3.5 ? 0.7 : 0.42) * reach / cell.x;
        return vec4(up > 0.0 && fract(s) * pitch < wide ? max(level(band) * room, 1.0) - up + 0.5 : -1.0, up, room, band);
    }
    float out_ = far / (length(max(from, 1.0 - from) * box) * reach);
    float loud = level(out_ - drift / 31.0) * (1.0 - out_ * 0.8);
    bool here = out_ < 1.0 && mod(floor(far / cell.y), pitch) < wide;
    return vec4(here ? loud - 0.12 : -1.0, loud, 1.0, out_);
}
vec3 heard(vec3 col, vec3 whole, vec2 px, vec2 at, vec2 in_, vec2 grid, bool paper, vec3 mark) {
    col = clamp(col * (paper ? 1.0 - 0.4 * beat * bass : 1.0 + 0.9 * beat * bass), 0.0, 1.0);
    vec2 middle = (at + 0.5) * cell;
    if (form > 4.5) {
        for (float n = 16.0; n > 1.5; n *= 0.5) {
            vec2 tile = floor(at / vec2(n, n * 0.5));
            float band = hash(tile + n);
            float loud = level(band) * (0.45 + reach);
            if (loud < 0.16 + n / 24.0 + hash(tile + n + 5.0) * 0.12) continue;
            vec2 size = vec2(n, n * 0.5) * cell, first = tile * size;
            vec3 one = (texture(cells, (first + size * vec2(0.25, 0.25)) / box).rgb + texture(cells, (first + size * vec2(0.75, 0.25)) / box).rgb
                + texture(cells, (first + size * vec2(0.25, 0.75)) / box).rgb + texture(cells, (first + size * 0.75) / box).rgb) * 0.25;
            vec3 tone = inked > 0.5 ? mix(one, ramp(climbs > 0.5 ? loud : band) * (0.35 + luma(one)), 0.6) : one;
            return mix(col, tone, amount);
        }
        return col;
    }
    if (form > 3.5) {
        float strip = floor(at.y / (wide + space));
        float band = hash(vec2(strip, 5.0));
        float loud = level(band);
        float slip = floor(loud * loud * reach * 0.3 * amount * grid.x) * (hash(vec2(strip, floor(time * 0.8))) < 0.5 ? -1.0 : 1.0);
        if (mod(at.y, wide + space) >= wide || slip == 0.0) return col;
        vec3 torn = texture(cells, fract((px + vec2(slip * cell.x, 0.0)) / box)).rgb;
        if (inked > 0.5) torn = mix(torn, ramp(climbs > 0.5 ? loud : band) * (0.3 + luma(texture(cells, fract((px + vec2(slip * 0.5 * cell.x, 0.0)) / box)).rgb)), 0.55);
        return torn;
    }
    // Dots and lines go by the eighth of a cell, the rest by the whole one.
    vec2 dotted = cell / vec2(2.0, 4.0), spot = (floor(px / dotted) + 0.5) * dotted;
    bool fine = fill > 4.5 || fill > 2.5 && fill < 3.5;
    vec4 s = stand(fine ? spot : middle);
    float share = form > 2.5 ? s.y : clamp(s.y / max(s.x + s.y, 1.0), 0.0, 1.0);
    vec3 tint = inked < 0.5 ? (paper ? whole * 0.35 : lift(whole)) : ramp(climbs > 0.5 ? (form > 2.5 ? s.y : s.y / max(s.z, 1.0)) : s.w);
    vec3 dark = inked < 0.5 ? mark : tint;
    if (form < 2.5 && form != 1.0 && s.x != -1.0) {
        float top = peak(s.w) * s.z;
        if (top > 1.0 && abs(s.y - top) < (fine ? 0.13 : 0.5)) return mix(col, mix(tint, mark, inked < 0.5 ? 0.7 : 0.25), amount);
    }
    if (s.x < 0.0) return col;
    if (fill < 0.5) {
        vec3 lit = paper ? col * 0.62 + dark * 0.12 : min(col * 1.55 + dark * 0.16, 1.0);
        if (inked > 0.5) lit = mix(lit, dark, 0.34);
        if (form < 2.5 && s.x < 1.0) lit = mix(lit, dark, 0.7);
        return mix(col, lit, (form > 2.5 ? min(1.0, s.y * 1.6) : 0.45 + 0.55 * share) * amount);
    }
    if (fill < 1.5) return mix(col, tint, (form > 2.5 ? min(1.0, s.y * 1.5) : 1.0) * amount);
    if (fill < 2.5) {
        vec2 d = mod(floor(px / dotted), 4.0);
        float order = mod(d.x + d.y * 2.0, 4.0) * 0.25 + mod(floor(d.y * 0.5) + d.x, 2.0) * 0.125;
        return mix(col, tint, (floor(share * 4.0 + 0.7) * 0.25 > order ? 1.0 : 0.0) * amount);
    }
    if (fill < 3.5) return mix(col, tint, step(length((px - spot) / dotted.x), 0.42) * (form > 2.5 ? min(1.0, s.y * 1.8) : 1.0) * amount);
    if (fill < 4.5) return mix(mix(col, back.rgb, 0.45 * amount), tint, written(at, in_) * (0.35 + 0.65 * share) * amount);
    bool rim = min(min(stand(spot + vec2(dotted.x, 0.0)).x, stand(spot - vec2(dotted.x, 0.0)).x), min(stand(spot + vec2(0.0, dotted.y)).x, stand(spot - vec2(0.0, dotted.y)).x)) < 0.0;
    if (form > 2.5) rim = s.y > 0.22 && s.y >= level(s.w - (drift - 1.0) / 31.0) * (1.0 - s.w * 0.8) && s.y >= level(s.w - (drift + 1.0) / 31.0) * (1.0 - s.w * 0.8);
    return rim ? mix(col, tint, amount) : col;
}

void main() {
    vec2 px = qt_TexCoord0 * box;
    vec2 at = floor(px / cell);
    vec2 in_ = px / cell - at;
    vec2 middle = (at + 0.5) * cell;
    vec2 grid = ceil(box / cell);
    vec3 col = texture(cells, qt_TexCoord0).rgb;
    bool paper = luma(back.rgb) > 0.5;

    if (amount > 0.0) {
        vec3 whole = (texture(cells, (middle - vec2(0.0, cell.y * 0.25)) / box).rgb + texture(cells, (middle + vec2(0.0, cell.y * 0.25)) / box).rgb) * 0.5;
        if (kind < 1.5) {
            float lane = hash(vec2(at.x, 3.0));
            float length_ = mix(7.0, 24.0, hash(vec2(at.x, 7.0)));
            float span = grid.y + length_ + lane * 40.0;
            float behind = mod(floor(time * mix(5.0, 14.0, hash(vec2(at.x, 11.0))) + lane * span) - at.y, span);
            if (hash(vec2(at.x, 19.0)) < 0.55 && behind < length_) {
                float trail = 1.0 - behind / length_;
                float mark = written(at, in_);
                vec3 tint = paper ? mix(whole * 0.35, ink.rgb, 0.6) : mix(lift(whole), ink.rgb, 0.5);
                if (behind < 1.0) tint = paper ? ink.rgb * 0.5 : mix(ink.rgb, vec3(1.0), 0.6);
                col = mix(col, back.rgb, 0.45 * trail * amount);
                col = mix(col, tint, mark * pow(trail, 0.7) * amount);
            }
        } else {
        // On the picture itself: a dark cell is lit and a bright one is inked, whatever the theme.
        paper = luma(whole) > 0.55;
        vec3 ink = (luma(ink.rgb) < luma(back.rgb)) == paper ? ink.rgb : back.rgb;
        if (kind < 2.5) {
            float h = (sin(at.x * 0.06 + time * 0.9) + sin(at.y * 0.15 - time * 0.7) + sin(at.x * 0.035 + at.y * 0.1 + time * 0.5)) / 3.0;
            h = floor(h * 4.0 + 0.5) / 4.0 * amount;
            col = clamp(col * (1.0 + 0.55 * h) + (paper ? -0.05 : 0.09) * max(h, 0.0) * (paper ? vec3(1.0) : ink), 0.0, 1.0);
        } else if (kind < 3.5) {
            float seed = hash(at * 1.7 + 0.5);
            if (seed > 0.982) {
                float beat = pow(max(0.0, sin(time * mix(0.5, 1.5, hash(at + 9.0)) + hash(at + 3.0) * 6.283)), 3.0);
                int n = seed > 0.996 && beat > 0.6 ? 4357252 : seed > 0.989 && beat > 0.35 ? 145536 : 4096;
                vec3 tint = paper ? ink * 0.6 : mix(lift(whole), vec3(1.0), 0.55);
                col = mix(col, tint, letter(n, in_) * beat * amount);
            }
        } else {
            col = heard(col, whole, px, at, in_, grid, paper, ink);
        }
        }
    }
    if (lens > 1.0 && distance(middle, eye) / lens + (hash(at) - 0.5) * 0.4 < 1.0) col = texture(real, qt_TexCoord0).rgb;
    fragColor = vec4(col, 1.0) * qt_Opacity;
}
