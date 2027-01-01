#version 440
#extension GL_GOOGLE_include_directive : require
// What the bar wears in the editions of ice, over the plate it shares with the
// Ryoku edition (Landscape.qml): curtains of aurora that stand on the sea and
// rise with the sound, the bass by the clock; an eave with icicles and stands
// of crystal, modelled and rendered once (tools/art/player.py, "bar") and lit
// here by that aurora. Left and right are one another's mirror. Premultiplied.

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;
    vec2 ends;      // how far the left and the right group reach, px
    vec2 box;       // the clock's, x from and to
    float foot;     // where the snow lies, px
    float t;
    float strength; // 0..1.5, of the ice
    float sky;      // 0..1, of the aurora
    float melt;     // 0 hard frost .. 1 summer or rain: shorter
    vec4 parts;     // eave, crystals, 0..1 each
    float act;      // how much of the sound there is, 0..1
    float beat;     // 0..1 as it runs, below 0 none
    float day;      // 1 the light mode
    vec4 l0; vec4 l1; vec4 l2; vec4 l3;
    vec4 paper;
    vec4 accent;
    vec4 shift;     // shift.glsl
};
layout(binding = 1) uniform sampler2D ice;
#include "shift.glsl"
#include "engrave.glsl"

float sq(float x) { return x * x; }
vec4 on(vec4 o, vec4 c) { return c + o * (1.0 - c.a); }
float pick(vec4 v, float i) { return dot(v, step(abs(vec4(0.0, 1.0, 2.0, 3.0) - i), vec4(0.5))); }
float band(float i) { return pick(l0, i) + pick(l1, i - 4.0) + pick(l2, i - 8.0) + pick(l3, i - 12.0); }
float level(float u) {
    float f = clamp(u, 0.0, 1.0) * 15.0, i = floor(f), k = fract(f);
    return mix(band(i), band(min(15.0, i + 1.0)), k * k * (3.0 - 2.0 * k));
}

// The picture is 480 x 112 px of a 1080 screen.
const vec2 SHEET = vec2(480.0, 112.0);
vec2 gx, gy;
vec4 art(vec2 at, float k) { return textureGrad(ice, at / SHEET, gx / (k * SHEET), gy / (k * SHEET)); }

// A stand of crystals with its foot at p = 0, `k` its size: from the sheet,
// where its middle is at `mid` and it is `wide` to either side.
vec4 stand(vec2 p, float mid, float wide, float k) {
    vec2 q = p / k;
    if (abs(q.x) > wide || q.y > 1.5 || q.y < -60.0) return vec4(0.0);
    return art(vec2(mid + q.x, 110.0 + q.y), k) * smoothstep(wide, wide - 6.0, abs(q.x));
}

void main() {
    vec2 px = qt_TexCoord0 * size;
    gx = vec2(dFdx(px.x), 0.0);
    gy = vec2(0.0, dFdy(px.y));
    bool left = px.x < size.x * 0.5;
    float x = left ? px.x : size.x - px.x, W = left ? ends.x : ends.y, y = px.y;
    float clock_ = left ? box.x - px.x : px.x - box.y;      // px short of the clock
    float room = max(60.0, (left ? box.x : size.x - box.y) - W), u = clamp(clock_ / room, 0.0, 1.0);
    float s = min(strength, 1.0);

    // ── The aurora. Free between the groups and the clock, a breath of it
    // behind them, where words are.
    float open_ = smoothstep(W - 60.0, W + 70.0, x) * smoothstep(-16.0, 30.0, clock_);
    float here = mix(0.16, 1.0, open_);
    float lvl = act > 0.0 ? level(pow(u, 0.8)) * act : 0.0;
    vec4 o = vec4(0.0);
    vec3 green = mix(vec3(0.10, 0.84, 0.64), accent.rgb, 0.42), violet = mix(vec3(0.44, 0.28, 0.90), accent.rgb, 0.18);
    float glow = 0.0;
    if (sky > 0.01) for (int n = 0; n < 2; n++) {
        float f = float(n), w = clock_ * (1.0 - 0.16 * f);
        w += 11.0 * sin(w * 0.019 + t * (0.26 - 0.44 * f) + f * 2.0) + 5.0 * sin(w * 0.052 - t * 0.37 + f);
        // The hem hangs in folds and lifts where its tone sounds.
        float hem = foot - 7.0 - 9.0 * f + 3.4 * sin(w * 0.031 - t * 0.33 + f * 2.6) + 1.7 * sin(w * 0.083 + t * 0.5) - 8.0 * lvl * (0.6 + 0.4 * f);
        float tall = (15.0 + 7.0 * f) * (0.75 + 0.35 * eNoise(vec2(w * 0.017, t * 0.10 + f * 9.0))) + 30.0 * lvl;
        float up = (hem - y) / tall;
        float ray = 0.34 + 0.66 * eNoise(vec2(w * 0.17 + f * 31.0, t * 0.30)) * (0.5 + 1.0 * eNoise(vec2(w * 0.55 + f * 17.0, t * 0.55)));
        float veil = smoothstep(-0.05, 0.05, up) * exp(-max(up, 0.0) * (2.2 - 0.9 * ray)) * ray;
        float seam = exp(-sq((hem - y - 0.6) / 1.1)) * (0.45 + 0.55 * ray);
        float force = (0.34 + 0.20 * eNoise(vec2(w * 0.010 + t * 0.06, f * 5.0)) + 0.62 * lvl) * here * sky;
        vec3 c = mix(mix(green, vec3(0.90, 1.0, 0.97), 0.55 * seam), violet, smoothstep(0.15, 1.05, up + 0.22 * f));
        float a = clamp(veil + seam * 0.6, 0.0, 1.0) * force * (1.0 - 0.25 * f);
        if (day > 0.5) { c *= 0.72; a *= 0.75; }
        o = on(o, vec4(c, 0.55 + 0.45 * day) * a);
        glow += force * 0.5;
    }
    // Its light lies on the water, and each beat runs out along it.
    float low = exp(-sq((y - foot + 2.0) / 5.0));
    o.rgb += green * low * (0.10 + 0.30 * lvl) * here * sky * (1.0 - day);
    if (beat >= 0.0) o.rgb += mix(green, vec3(1.0), 0.35) * exp(-sq((clock_ - beat * room) / 18.0)) * exp(-abs(y - foot + 1.5) / 1.8) * (1.0 - beat) * min(1.0, beat * 11.0) * act * open_ * 0.8 * sky;

    // ── The ice. Its light comes from the aurora beside it.
    if (s > 0.01) {
        float lamp = mix(0.74, 1.0, day) + 0.30 * clamp(glow, 0.0, 1.0) + 0.40 * lvl;
        vec4 e = vec4(0.0);
        if (parts.y > 0.01) {
            float k = mix(0.86, 1.0, s) * max(1.0, 0.8 + 0.2 * strength);
            // Where a group ends, and the clock's own, smaller.
            vec4 c = stand(vec2(x - W - 40.0, y - foot), 66.0, 60.0, 0.64 * k);
            c = on(c, stand(vec2(x - W - 84.0, y - foot), 292.0, 40.0, 0.62 * k));
            if (room > 190.0) c = on(c, stand(vec2(24.0 - clock_, y - foot), 372.0, 44.0, 0.66 * k));
            if (room > 420.0) c = on(c, stand(vec2(clock_ - 70.0, y - foot), 440.0, 28.0, 0.66 * k));
            // The light comes through them from behind, most near the top.
            float thin = c.a * smoothstep(0.0, -26.0, y - foot);
            c.rgb = c.rgb * lamp + green * thin * (0.10 + 0.30 * lvl) * (1.0 - day) * sky;
            // A gleam goes over each, now and then.
            float sweep = exp(-sq((x + y * 0.5 - W + 60.0 - 260.0 * fract(t * 0.045)) / 7.0));
            c.rgb += vec3(0.75, 0.95, 1.0) * sweep * c.a * dot(c.rgb, vec3(0.5)) * 0.8;
            e = c * s * parts.y * step(y, foot);
        }
        if (parts.x > 0.01) {
            // Short over the words and signs, so none hangs into them.
            float deep = mix(0.34, 0.66, smoothstep(W - 34.0, W + 40.0, x)) * mix(0.5, 1.0, smoothstep(-20.0, 50.0, clock_)) * (1.0 - 0.45 * melt) * max(1.0, 0.7 + 0.3 * strength);
            // End to mirrored end: no seam.
            float m = mod(x + 37.0, 2.0 * SHEET.x);
            m = SHEET.x - abs(m - SHEET.x);
            if (y / deep < 38.0) {
                gy /= deep;
                vec4 c = art(vec2(clamp(m, 1.0, SHEET.x - 1.0), y / deep + 0.4), 1.0);
                float tip = clamp(y / (22.0 * deep), 0.0, 1.0);
                c.rgb = c.rgb * lamp + green * c.a * tip * (0.06 + 0.34 * lvl) * (1.0 - day) * sky;
                float gleam = exp(-sq((fract(x / 190.0 - t * 0.021) - 0.5) * 24.0));
                c.rgb += vec3(0.8, 0.96, 1.0) * gleam * c.a * 0.22;
                e = on(e, c * s * parts.x);
            }
        }
        o = on(o, e);
    }
    vec3 c = clamp(o.rgb, 0.0, 1.0);
    fragColor = vec4(shifted(c, shift), clamp(max(o.a, 0.0), 0.0, 1.0)) * qt_Opacity;
}
