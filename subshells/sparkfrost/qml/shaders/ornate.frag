#version 440
#extension GL_GOOGLE_include_directive : require
// The sculpted frames of the frame workshop (Settings → Identity). Their
// pieces are modelled and lit from five sides (tools/art/frames.py); here they
// are bent along any outline, the light wanders over them, and what is alive
// is added: fire, aurora, moons on their ring, pipes that follow the sound.
// style 0 gilt, 1 frost, 2 ember, 3 aurora, 4 orbit, 5 blades, 6 resonance.
// Output is premultiplied.
#ifndef SQ_
#define SQ_
float sq(float x) { return x * x; }
#endif

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;
    vec4 box;       // the banner: x, y, w, h
    vec3 face;      // the portrait: middle, radius
    float cutBox;   // 0 arch, 1 round, 2 cut corners, 3 gate, 4 shield, 5 plate, 6 card
    float cutFace;  // 0 circle, 1 diamond, 2 hexagon, 3 rounded square
    float style;
    float t;
    float wide;     // 0..1, how heavy the rail is
    float reach;    // px it may grow outward
    float glow;     // 0..1
    float gems;     // 0..1, the crown, the sides and the feet
    float bass;
    float beat;     // 0..1 as it runs, below 0 none
    float act;
    vec4 l0; vec4 l1; vec4 l2; vec4 l3;
    vec4 deep;
    vec4 light;
};
layout(binding = 1) uniform sampler2D art;

const float PI = 3.14159265;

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
float pick(vec4 v, float i) { return dot(v, step(abs(vec4(0.0, 1.0, 2.0, 3.0) - i), vec4(0.5))); }
float band(float i) { return pick(l0, i) + pick(l1, i - 4.0) + pick(l2, i - 8.0) + pick(l3, i - 12.0); }

#include "frameshapes.glsl"

void over(inout vec4 o, vec4 c) { o = c + o * (1.0 - c.a); }
void add(inout vec4 o, vec3 c, float a) { a = max(a, 0.0); o.rgb += c * a; o.a = max(o.a, clamp(a * 0.7, 0.0, 1.0)); }

#include "framerun.glsl"
#include "ornate.glsl"
// The same light, its hue turned by `a`: the frame's second colour.
vec3 turned(vec3 c, float a) {
    float y = dot(c, vec3(0.299, 0.587, 0.114)), i = dot(c, vec3(0.596, -0.274, -0.322)), q = dot(c, vec3(0.211, -0.523, 0.312));
    float i2 = i * cos(a) - q * sin(a), q2 = i * sin(a) + q * cos(a);
    return clamp(vec3(y + 0.956 * i2 + 0.621 * q2, y - 0.272 * i2 - 0.647 * q2, y - 1.106 * i2 + 1.703 * q2), 0.0, 1.0);
}
// The two colours travel along the outline and trade places.
void paint(float s) {
    float a = style < 0.5 ? 0.38 : style < 1.5 ? -1.00 : style < 2.5 ? -0.50 : style < 3.5 ? 0.0 : style < 4.5 ? 0.50 : style < 5.5 ? 1.35 : -1.30;
    vec3 two = turned(light.rgb, a);
    two = mix(vec3(dot(two, vec3(0.3, 0.55, 0.15))), two, 1.30);
    cold = mix(light.rgb, clamp(two, 0.0, 1.0), smoothstep(0.18, 0.82, 0.5 + 0.5 * sin(s * 0.021 - t * 0.55)));
    white = mix(cold, vec3(1.0), 0.72);
}

// A loose piece at its place, with the shadow it throws on what it lies on.
void lay(inout vec4 o, vec2 q, vec2 at, vec4 cell, float k, vec2 along, vec2 outw, float near) {
    vec2 u = q / k + at;
    if (u.x < cell.x - 3.0 || u.x > cell.z + 3.0 || u.y < cell.y - 3.0 || u.y > cell.w + 3.0)
        return;
    vec2 sh = clamp(u - vec2(dot(along, -lamp), dot(outw, -lamp)) * 1.6, cell.xy, cell.zw);
    float shade = peek(sh, k * 0.45).b.b * smoothstep(0.0, 0.15, o.a);
    over(o, vec4(0.0, 0.0, 0.0, 0.55 * shade * gems));
    u = clamp(u, cell.xy, cell.zw);
    over(o, lit(peek(u, k), along, outw, near, 1.35) * min(1.0, gems * 4.0));
}

float ridge(float x) { return 1.0 - abs(2.0 * noise(vec2(x, 3.7)) - 1.0); }

// What lives behind the metal: d px out from the edge, s along it.
void alive(inout vec4 o, vec2 px, float d, float s, float far, float k, float weak) {
    if (d < -4.0 || d > far + 22.0)
        return;
    float out1 = max(d, 0.0), from = smoothstep(-3.0, 2.0, d) * smoothstep(far + 21.0, far * 0.7, d);
    add(o, cold, from * exp(-out1 / (3.0 + 9.0 * glow)) * glow * (style > 2.5 && style < 3.5 ? 0.5 : 1.0) * (0.27 + 0.26 * bass * act + 0.03 * sin(t * 1.3 + s * 0.02)));
    if (style < 1.5 && style > 0.5) {
        // Cold breath that rolls off the ice, and dust of it in the light.
        float m = noise(vec2(s * 0.035 + t * 0.10, d * 0.06 - t * 0.22)) * 0.6 + noise(px * 0.10 + vec2(t * 0.25, -t * 0.14)) * 0.4;
        add(o, mix(cold, white, 0.35), from * smoothstep(0.42, 0.85, m) * exp(-out1 / (far * 0.8)) * 0.42 * (0.4 + glow));
    } else if (style > 1.5 && style < 2.5) {
        // Fire climbs, whichever side it starts from.
        float up = out1 / (far * 1.15), s1 = t * 1.5;
        vec2 q = px * vec2(0.085, 0.050) + vec2(0.0, s1);
        q.x += 0.55 * (noise(q * 1.7 + 4.0) - 0.5);
        float n = noise(q) * 0.55 + noise(q * 2.3 + vec2(1.7, s1 * 0.6)) * 0.30 + noise(q * 4.9 + vec2(0.0, s1 * 1.3)) * 0.15;
        // Tongues: thin where the noise is thin, and see-through at the tips.
        float f = (n - 0.5) * 1.9 + 0.62 + 0.25 * bass * act - 0.95 * up;
        float body = smoothstep(0.18, 0.62, f) * from;
        vec3 c = mix(dark * 0.75, dark * vec3(1.55, 1.05, 0.8), smoothstep(0.20, 0.45, f));
        c = mix(c, cold * vec3(1.0, 0.82, 0.62), smoothstep(0.45, 0.78, f));
        c = mix(c, white, smoothstep(0.84, 1.10, f) * 0.8);
        over(o, vec4(min(c, vec3(1.0)) * body, body * 0.55) * (0.45 + 0.55 * glow) * weak);
        vec2 g = (px + vec2(6.0 * sin(t * 0.9 + px.y * 0.05), t * 17.0)) / vec2(17.0, 21.0), id = floor(g);
        float h = hash2(id);
        vec2 r = (fract(g) - 0.2 - 0.6 * vec2(hash2(id + 3.1), hash2(id + 8.7))) * vec2(17.0, 21.0);
        add(o, mix(cold, white, 0.6), step(h, 0.42) * exp(-dot(r, r) / 0.55) * from * smoothstep(far * 1.9, far * 0.5, d) * (0.5 + 0.5 * sin(t * 6.0 + h * 40.0)));
    } else if (style > 2.5 && style < 3.5) {
        // Curtains: a hem that folds, and rays that stand on it.
        vec3 other = mix(dark * 1.9, cold.gbr, 0.25);
        for (int i = 0; i < 3; i++) {
            float f = float(i), tt = t * (0.16 + 0.05 * f);
            float x = s * (0.017 + 0.005 * f) + f * 5.3;
            float fold = noise(vec2(x + tt, f * 3.0)) * 0.65 + noise(vec2(x * 2.6 - tt * 1.4, f + 9.0)) * 0.35;
            float hem = far * (0.02 + 0.20 * f + 0.45 * (fold - 0.4)) + 2.0 * k;
            float y = (d - hem) / (far * (0.75 + 0.50 * noise(vec2(x * 1.3 - tt, 7.0 + f))));
            float rays = 0.10 + 1.15 * sq(noise(vec2(s * 0.42 + 11.0 * fold, tt * 2.0 + f))) * (0.35 + 1.1 * noise(vec2(s * 0.060 - tt * 3.0, f + 2.0)));
            float a = smoothstep(-0.10, 0.05, y) * exp(-max(y, 0.0) * 2.1) * rays * (0.50 + 0.5 * bass * act) * smoothstep(far + 21.0, far * 0.6, d);
            add(o, mix(cold, other, smoothstep(0.0, 1.1, y + 0.25 * f)), a * (0.30 + 0.75 * glow) * weak);
            add(o, white, exp(-sq(y * far / 1.1)) * 0.14 * rays * weak);
        }
    }
}
// What moves over the metal.
void above(inout vec4 o, float d, float s, float side, float k, float comet, float room) {
    float u = s / k, v = d / k;
    if (style > 3.5 && style < 4.5) {
        for (int i = 0; i < 3; i++) {
            float f = float(i);
            float at = mod(t * (7.0 + 3.0 * f) * (i == 1 ? -1.0 : 1.0) + f * 130.0 + side * 47.0, 460.0);
            vec2 q = vec2(s - at, d - 13.1 * k);
            float R = (2.5 - 0.5 * f) * k, r = length(q) / R;
            add(o, cold, exp(-r * r / 5.0) * 0.45 * (0.4 + glow));
            if (r < 1.15) {
                vec3 n = vec3(q / R, sqrt(max(0.0, 1.0 - r * r)));
                float df = max(0.0, dot(n, normalize(vec3(0.5, 0.45, 0.72))));
                float a = clamp((1.0 - r) * R * 1.6 + 0.5, 0.0, 1.0);
                vec3 c = mix(dark * 0.4, mix(cold, white, 0.35 * f), df) + white * pow(df, 14.0) * 0.8;
                over(o, vec4(min(c, vec3(1.0)) * a, a));
            }
        }
    } else if (style > 5.5) {
        // Pipes of crystal on the rail: three faces each, a hot tip.
        float pitch = 3.2, c = floor(u / pitch), i = mod(floor(c * 0.64), 30.0);
        i = i > 15.0 ? 30.0 - i : i;
        // At rest a slow wave of its own walks along them.
        float rest = 0.04 + 0.92 * pow(0.5 + 0.5 * sin(c * 0.19 - t * 0.9), 1.8) * (0.35 + 0.65 * (0.5 + 0.5 * sin(c * 0.83 + t * 1.6))) * (0.6 + 0.4 * sin(c * 0.071 + t * 0.3));
        float l = max(rest, band(min(15.0, i)) * act * (0.30 + 0.70 * pow(0.5 + 0.5 * sin(c * 0.37 + t * 1.3 + 1.7 * sin(c * 0.13)), 1.3))), x = u - (c + 0.5) * pitch;
        float top = 5.6 + 17.0 * l, w = 1.08 * clamp((top - v) / 1.6, 0.0, 1.0);
        float a = clamp((w - abs(x)) * k * 1.6 + 0.4, 0.0, 1.0) * clamp((v - 4.6) * k + 0.5, 0.0, 1.0) * step(v, top);
        float fc = 0.62 - 0.30 * x;
        fc += 0.45 * clamp((v - 5.0) / 15.0, 0.0, 1.0) + comet * 0.5;
        vec3 col = mix(mix(dark * 0.7, cold, min(1.0, fc * 1.5)), white, smoothstep(0.7, 1.3, fc));
        a *= room;
        over(o, vec4(col * a, a * 0.92));
        add(o, mix(cold, white, 0.5), exp(-sq((v - top + 1.0) * 0.55) - x * x * 0.35) * room * l * 0.75 * step(4.0, v));
    }
}
// Small four-armed glints, each in its own place and time.
float glints(vec2 p, float cell, float keep) {
    vec2 id = floor(p / cell);
    float h = hash2(id + 17.0), k = pow(max(0.0, sin(t * (0.5 + h) + h * 40.0)), 24.0) * step(h, keep);
    vec2 q = (fract(p / cell) - 0.3 - 0.4 * vec2(hash2(id + 2.0), hash2(id + 5.0))) * cell;
    return k * (exp(-dot(q, q) / 0.5) + 0.55 * exp(-abs(q.x) / 1.7 - q.y * q.y / 0.20) + 0.55 * exp(-abs(q.y) / 1.7 - q.x * q.x / 0.20));
}

void main() {
    vec2 px = qt_TexCoord0 * size;
    float fine = 1.0 / max(0.02, fwidth(px.x));
    texels = 5.0 / fine;
    cold = light.rgb;
    dark = deep.rgb;
    white = mix(cold, vec3(1.0), 0.72);
    // Over the left shoulder, as a lamp would hang, and never quite still.
    float sway = -2.05 + 0.75 * sin(t * 0.31) + 0.20 * sin(t * 0.83);
    lamp = vec2(cos(sway), sin(sway));
    heat = noise(px * 0.055 + vec2(t * 0.16, -t * 0.10)) * 0.62 + noise(px * 0.16 + vec2(-t * 0.22, t * 0.17)) * 0.38 + 0.18 * bass * act;

    float db = bannerAt(px, box, cutBox), df = faceAt(px, face, cutFace);
    float side = px.x < box.x + box.z * 0.5 ? -1.0 : 1.0;
    bannerRun(px);
    float s = runS;
    paint(s);
    vec2 T = runT, N = vec2(T.y, -T.x) * side;
    float k = reach / 20.0, heavy = 0.72 + 0.56 * wide;
    vec4 o = vec4(0.0);
    float run = mod(t * 34.0, 620.0) - s;
    float comet = (run > 0.0 ? exp(-run / 70.0) : exp(run * 0.16));
    float wave = beat < 0.0 ? 0.0 : (1.0 - beat) * min(1.0, beat * 11.0) * act * exp(-sq((db - beat * reach) / 3.5));

    // The edge of the picture goes under the frame.
    add(o, vec3(0.0), 0.0);
    if (db > -12.0 && db < 1.0)
        over(o, vec4(0.0, 0.0, 0.0, 0.60 * sq(smoothstep(-11.0, 0.0, db))));
    alive(o, px, db, s, reach, k, 1.0);
    // The rail. Its heavy part keeps its own thickness, what grows on it the rest.
    float v = db / (k * heavy);
    v = mix(v, db / k, smoothstep(0.0, 9.0, db / k));
    if (db < (style > 5.5 ? 5.2 : 24.0) * k && db > -4.5 * k * heavy)
        over(o, lit(peek(vec2(mod(s / k, 160.0), clamp(62.0 + v, 57.0, 87.0)), k), T, N, comet * 0.9 + wave, 0.84));
    // No pipes where a piece of its own stands: whole ones only.
    float free = 1.0;
    if (gems > 0.0 && style > 5.5) {
        float own = (floor(s / k / 3.2) + 0.5) * 3.2 * k, ys = box.y + box.w * (cutBox > 5.5 ? 0.5 : cutBox > 3.5 && cutBox < 4.5 ? 0.42 : 0.54);
        free = step(55.0 * (0.45 + 0.55 * k), own) * (abs(T.x) > 0.7 ? 1.0 : step(25.0 * (0.45 + 0.55 * k), abs(own - s + px.y - ys)));
    }
    above(o, db, s, side, k, comet, free);
    add(o, mix(cold, white, 0.5), wave * 0.35);
    add(o, mix(cold, white, 0.35), comet * (0.55 * exp(-abs(db - 2.0 * k) / (2.2 * k)) + 0.20 * exp(-abs(db - 2.0 * k) / (9.0 * k))) * (0.5 + 0.5 * glow) * smoothstep(-6.0, 0.0, db));
    // Motes that leave it and go out.
    if (db > 0.0 && style != 2.0) {
        vec2 g = vec2(s / 13.0, (db - t * 5.0) / 15.0), id = floor(g);
        float h = hash2(id + side * 40.0);
        vec2 m = (fract(g) - 0.25 - 0.5 * vec2(hash2(id + 3.1), hash2(id + 8.7))) * vec2(13.0, 15.0);
        add(o, white, step(h, 0.40) * (exp(-dot(m, m) / 0.45) + 0.30 * exp(-dot(m, m) / 3.5)) * smoothstep(reach + 20.0, reach * 0.3, db) * smoothstep(0.0, 4.0, db) * (0.45 + 0.55 * sin(t * 2.6 + h * 50.0)) * (0.4 + 0.6 * glow));
    }

    vec2 mid = box.xy + vec2(box.z * 0.5, 0.0);
    if (gems > 0.0) {
        float kp = (0.45 + 0.55 * k) * 0.98, hx = abs(px.x - mid.x), b = box.z * 0.5;
        vec2 R = vec2(side, 0.0), U = vec2(0.0, -1.0);
        bool card = cutBox > 5.5;
        bool under = card && face.y < box.y + box.w * 0.5;
        // The sides, half way down; on a card only when the portrait is not there.
        float ys = box.y + box.w * (card ? 0.5 : cutBox > 3.5 && cutBox < 4.5 ? 0.42 : 0.54);
        if (!card || abs(face.x - mid.x) < b * 0.8)
            lay(o, vec2(hx - b, ys - px.y), vec2(66.0, 27.0), vec4(58.0, 0.5, 90.0, 53.5), kp, R, U, comet);
        // The feet, out of the lower corners.
        if (!card && style < 5.5) {
            float c = cutBox < 0.5 ? 3.5 : cutBox < 1.5 ? 6.4 : cutBox < 2.5 ? (side > 0.0 ? 15.0 : 6.0) : cutBox < 3.5 ? 6.0 : 5.5;
            vec2 at = cutBox > 3.5 && cutBox < 4.5 ? vec2(b - 1.0, box.w - 0.62 * b + 1.0) : vec2(b - c, box.w - c);
            lay(o, vec2(hx - at.x, box.y + at.y - px.y), vec2(120.0, 30.0), vec4(92.0, 0.5, 159.5, 54.5), kp, R, U, comet);
        }
        // The crown follows the roof it stands on.
        float roof = cutBox < 0.5 ? b - sqrt(max(0.0, b * b - min(hx * hx, b * b * 0.9))) : cutBox > 2.5 && cutBox < 3.5 ? 0.62 * max(0.0, sqrt(hx * hx + 25.0) - 5.0) : 0.0;
        if (!card || abs(face.x - mid.x) < 4.0) {
            float y = under ? px.y - box.y - box.w : box.y - px.y + roof;
            lay(o, vec2(hx, y), vec2(0.0, 14.0), vec4(0.0, 0.5, 56.5, 54.5), kp, R, under ? -U : U, comet + 0.25 * bass * act);
        }
    }
    add(o, white, glints(px, style > 0.5 && style < 1.5 ? 15.0 : 21.0, 0.5) * smoothstep(0.55, 0.95, o.a) * 0.95);

    // The portrait's own, over the banner's: what lies under it goes.
    float small = k * 0.60, far = reach * 0.60;
    o *= clamp(df - 1.0, 0.0, 1.0);
    if (df > 0.0 && df < 9.0)
        over(o, vec4(0.0, 0.0, 0.0, 0.50 * sq(1.0 - df / 9.0) * smoothstep(0.0, 0.3, o.a + step(db, 0.0))));
    vec2 q = px - face.xy;
    float an = atan(abs(q.x), -q.y), fs = an * face.z;
    paint(fs * 1.6 + 130.0);
    vec2 fT = vec2(cos(an) * sign(q.x), sin(an)), fN = vec2(sin(an) * sign(q.x), -cos(an));
    float fc = exp(-sq((fs - mod(t * 30.0 + 60.0, 420.0)) / 16.0));
    vec4 f = vec4(0.0);
    alive(f, px, df, fs + 300.0, far, small, 0.45);
    if (df < (style > 5.5 ? 5.2 : 24.0) * small && df > -4.5 * small)
        over(f, lit(peek(vec2(mod(fs / small, 160.0), clamp(62.0 + df / small, 57.0, 87.0)), small), fT, fN, fc * 0.9, 1.0));
    above(f, df, fs, q.x < 0.0 ? -1.0 : 1.0, small, fc, 1.0);
    if (df < 0.0)
        f *= clamp(df + 2.5, 0.0, 1.0);
    over(o, f);
    fragColor = vec4(min(o.rgb, vec3(1.0)), min(o.a, 1.0)) * qt_Opacity;
}
