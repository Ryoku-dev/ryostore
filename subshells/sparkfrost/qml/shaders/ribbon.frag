#version 440
// The ribbon under the portrait: a plate, and its two ends folded behind it.
// In the Ryoku edition the plate is gold leaf with a gate before a red sun at
// each end, bands of mist and cherry blossom, its ends red lacquer with
// waves in gold. In the frost one it is a window on the polar night under a
// rim of snow, crystals grown at its corners and icicles below, its ends
// blue ice. The words stand in the middle (Ribbon.qml), where the picture
// grows quiet.

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;
    float margin;   // room round the ribbon for its light, px
    float words;    // half the width of the words, px
    float ryoku;    // 1 gold leaf, 0 polar night
    float t;
};

// Not pow(x, 2.0): below zero it is no number on some cards.
float sq(float x) { return x * x; }
float hash2(vec2 p) {
    vec3 q = fract(vec3(p.xyx) * 0.1031);
    q += dot(q, q.yzx + 33.33);
    return fract((q.x + q.y) * q.z);
}
float noise(vec2 p) {
    vec2 i = floor(p), f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash2(i), hash2(i + vec2(1.0, 0.0)), u.x),
               mix(hash2(i + vec2(0.0, 1.0)), hash2(i + vec2(1.0, 1.0)), u.x), u.y);
}
// Fish-scale waves: how strong the engraved line is here.
float waves(vec2 q) {
    const float R = 6.5;
    float row = floor(q.y / (R * 0.5));
    for (int n = 2; n >= 0; n--) {
        float j = row + float(n);
        float odd = abs(fract(j * 0.5)) > 0.25 ? R : 0.0;
        float x = (fract((q.x + odd) / (2.0 * R)) - 0.5) * 2.0 * R;
        float r = length(vec2(x, q.y - j * R * 0.5));
        if (r <= R)
            return smoothstep(0.85, 0.15, abs(r - R + 0.5)) + 0.75 * smoothstep(0.75, 0.10, abs(r - R * 0.58)) + 0.55 * smoothstep(0.75, 0.10, abs(r - R * 0.22));
    }
    return 0.0;
}
float spark(vec2 q, float s) {
    q = abs(q) / s;
    return exp(-q.x * 2.1 - q.y * 11.0) + exp(-q.y * 1.7 - q.x * 11.0) + 0.55 * exp(-dot(q, q) * 26.0) + 0.16 * exp(-dot(q, q) * 2.2);
}
void over(inout vec4 o, vec3 c, float a) {
    a = clamp(a, 0.0, 1.0);
    o = vec4(c, 1.0) * a + o * (1.0 - a);
}
float box(vec2 q, vec2 b) {
    q = abs(q) - b;
    return max(q.x, q.y);
}
float cov(float d) { return clamp(0.5 - d, 0.0, 1.0); }
// A gate, its middle at 0, 13 px tall.
float gate(vec2 q) {
    float ax = abs(q.x);
    float d = box(vec2(ax - 3.9 - 0.06 * q.y, q.y - 1.2), vec2(0.65, 6.0));
    d = min(d, box(vec2(q.x, q.y + 5.6 + 0.022 * ax * ax), vec2(8.0, 0.95)));
    d = min(d, box(vec2(q.x, q.y + 2.6), vec2(5.9, 0.50)));
    return min(d, box(vec2(q.x, q.y + 4.0), vec2(0.6, 1.2)));
}
// A cherry blossom: x its shape, y the petals' folds.
vec2 blossom(vec2 q, float r, float turn) {
    float a = atan(q.x, -q.y) + turn;
    float k = abs(cos(2.5 * a));
    float l = length(q);
    float notch = 0.13 * smoothstep(0.93, 1.0, k);
    return vec2(l - r * (0.50 + 0.50 * sqrt(k) - notch), smoothstep(0.16, 0.0, abs(k - 0.02)) + smoothstep(r * 0.55, 0.0, l));
}
// A crystal from `foot`, leaning by `lean`: x its shape, y which face, z how far up.
vec3 crystal(vec2 q, vec2 foot, float lean, float len, float w) {
    q -= foot;
    float cs = cos(lean), sn = sin(lean);
    vec2 l = vec2(q.x * cs + q.y * sn, q.x * sn - q.y * cs);
    float tip = max(0.0, l.y - (len - w * 1.7)) * 0.60;
    float d = max(abs(l.x) - w + tip, -l.y);
    return vec3(max(d, l.y - len), l.x + 0.22 * w, l.y / len);
}

void main() {
    vec2 c = qt_TexCoord0 * size - size * 0.5;
    float hw = size.x * 0.5 - margin, hh = size.y * 0.5 - margin;
    float ax = abs(c.x), side = c.x < 0.0 ? -1.0 : 1.0;
    // The plate, a little above the folded ends.
    float pw = hw - 15.0, ph = hh - 3.0;
    vec2 p = vec2(c.x, c.y + 3.0);
    vec2 q = vec2(ax, c.y - 7.0);
    float th = hh - 7.0;
    float open1 = smoothstep(words + 1.0, words + 9.0, ax);
    vec2 e = vec2(ax - (pw - 15.0), p.y);
    float v = p.y / ph;
    vec4 o = vec4(0.0);

    // ── The folded ends. Inside is negative from here on.
    float cut = 8.0;
    float tail = max(abs(q.y) - th, (q.x - hw + cut * (1.0 - min(1.0, abs(q.y) / th))) * 0.85);
    tail = max(tail, pw - 9.0 - ax);
    // The fold's shadow side, where the end goes back under the plate.
    float fold = max(max(pw - 9.0 - ax, ax - pw), abs(q.y) - th);
    float shade = 1.0 - 0.62 * exp(-max(0.0, ax - pw) / 5.0);
    // The plate: corners scooped out in gold, cut in ice.
    float plate = box(p, vec2(pw, ph));
    vec2 corner = vec2(pw, ph) - abs(p);
    plate = max(plate, ryoku > 0.5 ? 5.0 - length(corner) : (6.0 - corner.x - corner.y) * 0.7071);
    float d = -plate;
    float at = (fract(t / 7.0) * 2.4 - 0.7) * hw * 1.5;

    if (ryoku > 0.5) {
        vec3 gold = vec3(0.93, 0.70, 0.30), pale = vec3(1.0, 0.91, 0.64), dark = vec3(0.11, 0.045, 0.03);
        // Red lacquer, waves on it in gold.
        vec3 lac = mix(vec3(0.70, 0.10, 0.07), vec3(0.34, 0.03, 0.03), 0.5 + 0.5 * q.y / th);
        lac = mix(lac, gold, min(1.0, waves(q + vec2(0.0, 0.6 * sin(t * 0.8 + ax * 0.1)))) * 0.62) * shade;
        lac = mix(lac, gold * (0.55 + 0.45 * shade), smoothstep(1.7, 0.9, -tail));
        over(o, lac, cov(tail));
        over(o, vec3(0.16, 0.02, 0.02), cov(fold));

        // Leaf laid sheet by sheet, each a little other.
        float bend = noise(p * 0.16 + 3.0);
        float sheet = hash2(vec2(floor((p.x + 200.0 + 2.0 * bend) / 12.0), floor((p.y + 40.0) / 12.0)));
        float grain = noise(p * vec2(0.55, 0.9)) * 0.6 + noise(p * 1.7 + 9.0) * 0.4;
        float lit = 0.60 + 0.30 * (1.0 - sq(v + 0.35)) + 0.12 * (sheet - 0.5) + 0.18 * (grain - 0.5) + 0.32 * exp(-sq((p.x + p.y * 0.7 - at) / 13.0));
        vec3 col = mix(vec3(0.40, 0.23, 0.07), vec3(0.88, 0.64, 0.25), smoothstep(0.25, 0.75, lit));
        col = mix(col, pale, smoothstep(0.75, 1.20, lit));
        // Bands of mist, drawn as on a folding screen.
        for (int i = 0; i < 4; i++) {
            float f = float(i);
            float up = i < 2 ? -1.0 : 1.0;
            float far = i == 0 || i == 2 ? 0.0 : 1.0;
            float drift = 2.5 * sin(t * 0.22 + f * 1.9);
            vec2 m = vec2(p.x * up + drift - (far > 0.5 ? words * 0.62 + 4.0 : -words * 0.35), p.y - up * (ph - 4.4 - 3.2 * far));
            float len = far > 0.5 ? words * 0.35 + 5.0 : words * 0.55 + 8.0;
            float md = length(vec2(max(0.0, abs(m.x) - len), m.y)) - 1.7;
            col = mix(col, pale, cov(md) * 0.55);
            col = mix(col, vec3(0.45, 0.24, 0.08), smoothstep(0.75, 0.1, abs(md)) * 0.45);
        }
        // The sun, a gate before it, and the water it stands in.
        float r = length(e), R = 11.0;
        float rays = smoothstep(0.25, 0.75, abs(fract(atan(e.y, e.x) * 3.8197 + t * 0.05) - 0.5) * 2.0);
        col = mix(col, vec3(0.62, 0.30, 0.09), rays * smoothstep(R + 7.0, R + 1.0, r) * open1 * 0.55);
        col = mix(col, dark, cov(r - R - 1.0));
        vec3 sun = mix(vec3(0.97, 0.30, 0.17), vec3(0.62, 0.05, 0.05), clamp(0.5 + e.y / (2.0 * R), 0.0, 1.0));
        sun += vec3(0.30, 0.14, 0.05) * exp(-dot(e - vec2(-3.0, -4.0), e - vec2(-3.0, -4.0)) / 22.0);
        float sea = e.y - 5.4;
        float rip = sea + 0.35 * sin(e.x * 1.3 + t * 1.6);
        sun = mix(sun, vec3(0.99, 0.76, 0.36), step(0.0, sea) * smoothstep(0.30, 0.62, abs(fract(rip / 2.0) - 0.5) * 2.0) * 0.85);
        sun = mix(sun, dark, cov(gate(e - vec2(0.0, 0.2))));
        col = mix(col, sun, cov(r - R));
        // Its moulding: gold, a line of lacquer, a thread of gold.
        col = mix(col, dark, smoothstep(0.75, 0.25, abs(d - 2.4)));
        col = mix(col, pale, smoothstep(1.6, 0.7, d) * (0.75 + 0.25 * sin(p.x * 0.09 - t * 0.9)));
        // A shadow of the plate on its ends, then the plate.
        over(o, vec3(0.05, 0.01, 0.01), 0.55 * exp(-max(0.0, plate) / 2.0) * o.a);
        over(o, col, cov(plate));
        // Blossom at the lower corners, stirring.
        for (int i = 0; i < 3; i++) {
            float f = float(i);
            vec2 b = vec2(ax, p.y) - vec2(pw - 2.0 - (i == 1 ? 8.5 : i == 2 ? -4.5 : 0.0), ph - 1.0 + (i == 1 ? 2.6 : i == 2 ? -7.5 : 0.0));
            float br = i == 0 ? 5.6 : 3.8;
            vec2 bl = blossom(b, br, 0.35 * f + 0.14 * sin(t * 0.9 + f * 2.0 + side));
            over(o, vec3(0.28, 0.03, 0.05), cov(bl.x - 0.8) * 0.8);
            vec3 pet = mix(vec3(1.0, 0.90, 0.90), vec3(0.95, 0.45, 0.52), clamp(bl.y * 0.75, 0.0, 1.0));
            over(o, pet, cov(bl.x));
            over(o, vec3(0.99, 0.80, 0.34), cov(length(b) - br * 0.20));
        }
        // Petals and specks of leaf come loose under it.
        for (int i = 0; i < 6; i++) {
            float f = float(i), h = hash2(vec2(f, 4.0)), clock = t * (0.09 + 0.05 * h) + h * 7.0, life = fract(clock);
            vec2 s = c - vec2((hash2(vec2(f, floor(clock))) * 2.0 - 1.0) * hw * 0.92 + 6.0 * life + 2.0 * sin(t * 1.4 + f), hh - 4.0 + life * (margin + 2.0));
            float a = clamp(1.5 - length(s * vec2(0.75, 1.2 + 0.5 * sin(t * 2.3 + f))), 0.0, 1.0) * max(0.0, sin(life * 3.1415)) * (1.0 - cov(plate));
            over(o, i < 3 ? vec3(1.0, 0.66, 0.70) : gold, a);
        }
    } else {
        vec3 ice = vec3(0.70, 0.93, 1.0);
        // Blue ice, cut in planes.
        float plane = abs(fract(q.x * 0.075 + q.y * 0.045) - 0.5) + abs(fract(q.x * 0.050 - q.y * 0.085) - 0.5);
        vec3 cold = mix(vec3(0.05, 0.20, 0.33), vec3(0.36, 0.74, 0.88), smoothstep(0.15, 0.95, plane)) * shade;
        cold += ice * smoothstep(0.045, 0.0, abs(fract(q.x * 0.075 + q.y * 0.045) - 0.5)) * 0.35 * shade;
        cold = mix(cold, ice, smoothstep(1.6, 0.6, -tail) * (0.45 + 0.5 * shade));
        over(o, cold, cov(tail) * 0.96);
        over(o, vec3(0.015, 0.06, 0.12), cov(fold));

        // The night, lighter to the horizon.
        vec3 col = mix(vec3(0.016, 0.034, 0.095), vec3(0.030, 0.150, 0.215), 0.5 + 0.5 * v);
        // Curtains of light hung from three folds, their strands apart.
        for (int i = 0; i < 3; i++) {
            float f = float(i);
            float way = noise(vec2(p.x * 0.028 + f * 9.0 + t * 0.09, t * 0.08 + f * 4.0));
            float foot = ph * (0.66 - 0.34 * f) - 15.0 * way + 1.6 * sin(p.x * 0.13 + t * 0.6 + f * 2.0);
            float up = foot - p.y;
            float strand = 0.25 + 0.75 * noise(vec2(p.x * 0.34 + 6.0 * way, t * 0.32 + f * 7.0)) + 0.45 * noise(vec2(p.x * 1.15 + 9.0 * way, t * 0.5 + f));
            float glow = up > 0.0 ? exp(-up / (6.0 + 8.0 * way)) * smoothstep(0.0, 1.4, up) : 0.0;
            vec3 hue = mix(vec3(0.14, 1.0, 0.64), vec3(0.64, 0.32, 1.0), clamp(up / 15.0 + 0.14 * f, 0.0, 1.0));
            hue = mix(hue, vec3(1.0, 0.45, 0.70), 0.35 * smoothstep(2.4, 0.4, up));
            col += hue * glow * strand * (0.78 - 0.15 * f) * mix(0.42, 1.0, open1);
        }
        // Stars, each at its own beat; the brighter ones with rays.
        vec2 g = p + 200.0;
        vec2 id = floor(g / 6.5);
        float h = hash2(id);
        vec2 s = (fract(g / 6.5) - 0.5) * 6.5 - (vec2(hash2(id + 3.0), hash2(id + 8.0)) - 0.5) * 3.6;
        float tw = 0.5 + 0.5 * sin(t * (0.9 + 2.0 * h) + h * 60.0);
        float star = exp(-dot(s, s) * (3.6 - 1.8 * h)) + (h > 0.86 ? 0.8 * spark(s, 2.6) * open1 : 0.0);
        col += mix(vec3(0.80, 0.93, 1.0), vec3(1.0, 0.90, 0.72), step(0.7, fract(h * 9.0))) * step(0.38, h) * star * (0.30 + 0.75 * tw) * mix(0.30, 1.0, open1);
        // Peaks far and near, snow on the side the light comes from.
        for (int i = 0; i < 2; i++) {
            float f = float(i);
            float w1 = 21.0 - 4.0 * f, x = p.x + 7.0 * f + 200.0;
            float k = fract(x / w1) - 0.5, n = floor(x / w1);
            float tall = 7.5 + 4.5 * hash2(vec2(n, 3.0 + f)) - 3.0 * f;
            float top = ph * (0.80 + 0.12 * f) - tall * (1.0 - 2.0 * abs(k)) - 1.3 * noise(vec2(x * 0.5, 7.0));
            float under = p.y - top;
            float ridge = k + 0.05 * (noise(vec2(under * 0.9, n)) - 0.5) - 0.012 * under;
            vec3 snow = ridge < 0.0 ? vec3(0.66, 0.90, 0.96) : vec3(0.20, 0.42, 0.54);
            snow = mix(snow, vec3(0.05, 0.14, 0.21), clamp(under / 9.0 + 0.45 * (noise(vec2(p.x * 0.9, p.y * 0.5)) - 0.4), 0.0, 1.0));
            col = mix(col, snow * (0.62 + 0.38 * f), clamp(under + 0.5, 0.0, 1.0));
        }
        // The shell's star at each end.
        float beat = 0.86 + 0.14 * sin(t * 1.4 + side);
        float st = clamp(spark(e - vec2(1.0, -3.5), 12.0) * beat, 0.0, 1.3);
        col += mix(vec3(0.98, 0.82, 0.50), vec3(1.0), clamp(st, 0.0, 1.0)) * st * 1.25;
        // The edge: ice, and a thread of gold inside it.
        float run = exp(-sq((p.x - at) / 15.0));
        col += ice * 0.22 * exp(-max(0.0, d) / 2.2);
        col = mix(col, vec3(0.95, 0.78, 0.44), smoothstep(0.7, 0.2, abs(d - 3.0)) * 0.55);
        col = mix(col, ice * (0.74 + 0.26 * noise(p * 0.6)), smoothstep(1.7, 0.6, d) * (0.74 + 0.26 * run));

        // Icicles under the plate, before its ends.
        float cell = 4.4, n = floor((p.x + 200.0) / cell), hi = hash2(vec2(n, 21.0));
        float drop = (1.5 + 7.0 * hi * hi) * step(ax, pw - 6.0);
        float below = p.y - ph;
        float ix = (fract((p.x + 200.0) / cell) - 0.5) * cell + (hi - 0.5);
        float iw = 1.55 * (1.0 - below / max(drop, 0.1));
        over(o, vec3(0.02, 0.07, 0.13), 0.50 * exp(-max(0.0, plate) / 2.0) * o.a);
        float hung = ax < pw - 6.0 && below > -1.0 && below < drop ? clamp(iw - abs(ix) + 0.5, 0.0, 1.0) : 0.0;
        over(o, mix(vec3(0.42, 0.74, 0.90), vec3(0.95, 1.0, 1.0), clamp(0.5 - ix * 0.7, 0.0, 1.0)), hung * 0.92);
        over(o, min(col, vec3(1.0)), cov(plate));
        // Snow lying along the top, deeper here and there.
        float deep = 1.1 + 2.3 * noise(vec2(p.x * 0.13, 5.0)) + 0.8 * noise(vec2(p.x * 0.6, 9.0));
        deep *= smoothstep(pw - 3.0, pw - 12.0, ax);
        float bank = max(-ph - deep * 0.75 - p.y, p.y + ph - deep * 0.55);
        over(o, mix(vec3(0.97, 1.0, 1.0), vec3(0.55, 0.78, 0.90), clamp((p.y + ph + deep * 0.75) / (deep * 1.3 + 0.1), 0.0, 1.0)), cov(bank) * step(0.4, deep));

        // Crystals grown at the lower corners.
        for (int i = 0; i < 4; i++) {
            float f = float(i);
            float lean = i == 0 ? 0.10 : i == 1 ? 0.62 : i == 2 ? -0.52 : 1.15;
            float len = i == 0 ? 19.0 : i == 1 ? 14.5 : i == 2 ? 11.0 : 9.0;
            float wd = i == 0 ? 2.9 : i == 1 ? 2.3 : 1.9;
            vec3 k = crystal(vec2(ax, p.y), vec2(pw - 2.5 + (i == 2 ? -2.0 : 0.0), ph + 3.5), lean, len, wd);
            vec3 face = k.y < 0.0 ? mix(vec3(0.42, 0.78, 0.92), vec3(0.93, 1.0, 1.0), clamp(k.z, 0.0, 1.0)) : mix(vec3(0.06, 0.24, 0.40), vec3(0.26, 0.62, 0.80), clamp(k.z, 0.0, 1.0));
            face += ice * smoothstep(0.55, 0.0, abs(k.y)) * 0.45;
            face += vec3(1.0) * 0.55 * exp(-sq((k.z - fract(t * 0.13 + f * 0.27) * 1.8 + 0.4) * 7.0));
            over(o, vec3(0.02, 0.09, 0.16), cov(k.x - 0.6) * 0.75);
            over(o, min(face, vec3(1.0)), cov(k.x));
        }
        // Its light on the air, gone before the drawing's own edge.
        vec2 rim = size * 0.5 - abs(c);
        float air = exp(-max(0.0, min(plate, tail)) / 2.6) * smoothstep(0.0, margin * 0.8, min(rim.x, rim.y)) * (1.0 - o.a);
        vec3 dyed = mix(vec3(0.20, 0.95, 0.72), vec3(0.58, 0.40, 1.0), 0.5 + 0.5 * sin(c.x * 0.035 + t * 0.5));
        o += vec4(dyed, 0.5) * air * 0.40;
    }
    fragColor = o * qt_Opacity;
}
