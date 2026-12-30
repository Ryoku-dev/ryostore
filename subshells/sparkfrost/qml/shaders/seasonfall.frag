#version 440
#extension GL_GOOGLE_include_directive : require
// What the season and the weather outside shed through the launcher's plate:
// petals, leaves, red maple, snow, fireflies, rain; and what has gathered at
// its foot. Behind the words, thinner in the middle than at the sides, the
// same amount left and right. Output is premultiplied.

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;
    vec4 season;    // spring, summer, autumn, winter, 0..1
    vec4 air;       // cloud, rain, snow, storm, 0..1
    vec2 up;        // sun, moon
    float t;
    float gone;     // the way the wind has gone
    float strength; // 0..1
    float cut;
    vec4 paper;
    vec4 ink;
    vec4 accent;
    vec4 fire;
    vec4 calm;      // two rows of words, from and to: nothing drifts there
};

#include "engrave.glsl"
#include "flora.glsl"

float row(float y, vec2 r) { return smoothstep(r.x - 16.0, r.x, y) * (1.0 - smoothstep(r.y, r.y + 16.0, y)); }
float cover(float d) { return clamp(0.5 - d, 0.0, 1.0); }

void main() {
    vec2 px = qt_TexCoord0 * size;
    vec4 o = vec4(0.0);
    vec3 pink = mix(ink.rgb, accent.rgb, 0.42), amber = vec3(0.95, 0.76, 0.36);
    float side = abs(px.x / size.x - 0.5) * 2.0;
    float dim = mix(0.45, 1.0, smoothstep(0.35, 0.95, side)) * strength;
    dim *= 1.0 - 0.9 * max(row(px.y, calm.xy), row(px.y, calm.zw));
    float inside = cover(max(cut - px.x - px.y, cut - (size.x - px.x) - (size.y - px.y)) * 0.7071 + 1.0);

    // On the wind, near and far.
    for (int n = 0; n < 3; n++) {
        float f = float(n), z = 1.0 + 0.35 * f;
        vec2 c = vec2(118.0, 96.0) * z;
        vec2 q = px - vec2(gone * 16.0 * z + t * 3.0, t * (15.0 + 7.0 * f)) + vec2(41.0, 67.0) * f;
        vec2 j = floor(q / c);
        float a = eHash(j + 11.0 + f), b = eHash(j + 29.0 + f), k = eHash(j + 47.0 + f);
        vec2 m = (j + 0.5) * c + vec2(46.0 * (a - 0.5) + 13.0 * sin(t * (0.6 + 0.5 * a) + b * 30.0), 36.0 * (b - 0.5));
        if (k > 0.72) continue;
        vec2 p = q - m;
        if (length(p) > 22.0) continue;
        float lie = 0.42 + 0.58 * abs(sin(t * (0.7 + b) + a * 20.0));
        vec2 w = turn(p, t * (0.35 + 0.6 * a) * (b < 0.5 ? 1.0 : -1.0) + a * 6.28) * vec2(1.0, 1.0 / lie);
        float pe = petal(w, 4.6 * z) * lie, ma = maple(w, 8.0 * z) * lie, le = leaf(w, 5.6 * z) * lie;
        float far = (0.55 + 0.2 * f) * dim;
        o = over(o, mix(pink, ink.rgb, 0.15 + 0.3 * a + 0.25 * clamp(w.y / 5.0, -1.0, 1.0)), cover(pe) * season.x * far);
        o = over(o, mix(paper.rgb, ink.rgb, 0.45 + 0.3 * step(0.0, w.x)), cover(le) * season.y * step(k, 0.24) * far * 0.8);
        o = over(o, fire.rgb * (0.70 + 0.4 * b) * (1.0 - 0.4 * veins(w)), cover(ma) * season.z * far);
        // Snow: small round flakes and, near by, six-armed ones.
        float r = length(p), ang = atan(p.y, p.x) + t * 0.3 * (a - 0.5);
        float arm = abs(sin(ang * 3.0)) * r;
        float star = max(min(arm * 0.55 - 0.45, abs(r - 3.6 * z) + abs(sin(ang * 3.0)) * 3.0 - 0.8), r - 6.2 * z);
        float flake = n == 2 ? cover(star) : cover(r - 1.4 * z - 0.8 * b);
        o = over(o, vec3(0.96), flake * max(season.w * 0.8, air.z) * far);
        // Summer's nights: fireflies.
        float on = pow(0.5 + 0.5 * sin(t * (0.8 + a) + b * 40.0), 3.0) * season.y * up.y * dim;
        o += vec4(amber, 1.0) * on * (0.8 * cover(r - 1.5) + 0.35 * exp(-r / 4.5)) * (1.0 - o.a);
    }
    // More snow while it snows.
    if (air.z > 0.01) for (int n = 0; n < 2; n++) {
        float f = float(n);
        vec2 c = vec2(38.0 + 12.0 * f), q = px - vec2(gone * 18.0 + t * 2.0, t * (22.0 + 12.0 * f)), j = floor(q / c);
        float a = eHash(j + 71.0 + f), b = eHash(j + 83.0 + f);
        vec2 m = (j + 0.25 + 0.5 * vec2(a, b)) * c + vec2(3.0 * sin(t * (0.7 + a) + b * 40.0), 0.0);
        o = over(o, vec3(0.95), step(eHash(j + 97.0 + f), 0.35 + 0.4 * air.z) * cover(length(q - m) - 0.6 - 0.7 * a) * 0.7 * dim);
    }
    if (air.y > 0.01) {
        float x = px.x + px.y * (0.16 + 0.3 * air.w), w = 11.0, i = floor(x / w), r = eHash(vec2(i, 51.0));
        float run = fract((px.y - t * (260.0 + 130.0 * r)) / 210.0 + r * 9.0);
        float at = abs(x - (i + 0.2 + 0.6 * eHash(vec2(i, 77.0))) * w);
        o = over(o, ink.rgb, step(r, 0.2 + 0.5 * air.y) * clamp(1.0 - at, 0.0, 1.0) * smoothstep(0.72, 0.97, run) * step(run, 0.985) * 0.42 * dim);
    }

    // At the foot: what fell lies there; both halves mirror one another.
    float x = abs(px.x - size.x * 0.5), y = size.y - 1.0 - px.y;
    if (y < 34.0) {
        float corner = smoothstep(size.x * 0.12, size.x * 0.5, x);
        float hill = (2.0 + 7.0 * eNoise(vec2(x / 52.0, 3.0)) + 3.0 * eNoise(vec2(x / 13.0, 9.0))) * (0.35 + 1.1 * corner) * max(season.w, air.z);
        float deep = hill - y;
        float lines = burin(deep - 1.0, 2.6, clamp(0.95 - deep * 0.09, 0.25, 1.0));
        o = over(o, mix(mix(paper.rgb, ink.rgb, 0.14), vec3(0.94), max(lines, clamp(2.4 - deep, 0.0, 1.0))), cover(-deep) * strength * step(0.3, hill));
        for (int n = 0; n < 2; n++) {
            float f = float(n), c = 25.0 + 9.0 * f, j = floor((x + 11.0 * f) / c), a = eHash(vec2(j, 131.0 + f)), b = eHash(vec2(j, 137.0 + f));
            if (a > 0.30 + 0.62 * corner) continue;
            vec2 p = vec2(x + 11.0 * f - (j + 0.5 + 0.5 * (b - 0.5)) * c, y - 3.5 - 6.0 * a * corner);
            p = turn(p * vec2(1.0, 1.7), b * 6.28 + 0.05 * sin(t * 0.8 + a * 20.0));
            o = over(o, mix(pink, ink.rgb, 0.2 + 0.4 * b), cover(petal(p, 5.0)) * season.x * strength * 0.85);
            o = over(o, fire.rgb * (0.55 + 0.45 * b) * (1.0 - 0.4 * veins(p)), cover(maple(p, 8.5)) * season.z * strength * 0.9);
            o = over(o, mix(paper.rgb, ink.rgb, 0.4 + 0.25 * step(0.0, p.x)), cover(leaf(p, 6.0)) * season.y * strength * 0.6);
        }
    }
    fragColor = o * inside * qt_Opacity;
}
