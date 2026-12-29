#version 440
#extension GL_GOOGLE_include_directive : require
// The place the wallpaper page is set in, over the desktop. kind 0: a frozen
// lake at night, aurora above it and in it. kind 1: a red sun going down
// behind the chosen scroll, a beam they hang from, and an engraved sea.
// `see` 0 lets the desktop through, to look at a wallpaper on it.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;
    float kind;
    float come;
    float see;
    float t;
    float ground;   // y of the ice or the water, px
    float beam;     // y of the beam, px
    float disc;     // how large the sun is, px
    float drift;    // the row's own place: what is far moves less
    vec4 accent;
    vec4 bone;
    vec4 deep;
    vec4 shift;     // shift.glsl
};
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
float seam(vec2 x) {
    vec2 n = floor(x), f = fract(x);
    float a = 8.0, b = 8.0;
    for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) {
        vec2 g = vec2(float(i), float(j)), r = g + vec2(hash1(n + g), hash1(n + g + 17.0)) - f;
        float d = dot(r, r);
        if (d < a) { b = a; a = d; } else if (d < b) b = d;
    }
    return sqrt(b) - sqrt(a);
}
// Aurora at x (heights of the screen from the middle), v 0 at its foot .. 1.
vec3 aurora(float x, float v, vec3 low, vec3 high) {
    float fold = noise(vec2(x * 1.7 + t * 0.020, 3.0)) * 0.8 + noise(vec2(x * 4.1 - t * 0.032, 8.0)) * 0.3;
    float foot = 0.10 + 0.42 * fold, u = v - foot;
    float rays = 0.55 + 0.45 * noise(vec2(x * 26.0 + fold * 9.0, t * 0.12)) + 0.25 * noise(vec2(x * 71.0, 2.0));
    float body = smoothstep(-0.03, 0.05, u) * exp(-max(u, 0.0) * 3.6) * rays;
    return mix(low, high, smoothstep(0.05, 0.6, u)) * body;
}

void main() {
    vec2 px = qt_TexCoord0 * size;
    float x = (px.x - size.x * 0.5) / size.y, y = px.y / size.y, line = ground / size.y;
    vec3 col = deep.rgb, add = vec3(0.0);
    if (kind < 0.5) {
        vec3 cold = shifted(vec3(0.62, 0.90, 1.0), shift), low = shifted(vec3(0.16, 0.86, 0.72), shift), high = shifted(vec3(0.40, 0.34, 0.92), shift);
        float w = x + drift * 0.012;
        if (y < line) {
            add += aurora(w, 1.0 - y / line, low, high) * 0.30;
            vec2 g = vec2(w, y) * 34.0, i = floor(g), f = fract(g) - 0.5;
            float h = hash1(i + 3.0);
            if (h > 0.86) {
                vec2 o = f - (vec2(hash1(i), hash1(i + 7.0)) - 0.5) * 0.7;
                float s = 0.35 + 0.65 * (0.5 + 0.5 * sin(t * (0.4 + h) + h * 60.0));
                add += cold * s * (exp(-length(o) * 30.0) + 0.3 * exp(-abs(o.x) * 60.0 - abs(o.y) * 9.0)) * 0.8 * smoothstep(line, line * 0.6, y);
            }
            // Low mist over the ice.
            add += cold * exp(-(line - y) * 26.0) * (0.04 + 0.08 * noise(vec2(w * 5.0 - t * 0.05, y * 14.0)));
        } else {
            // The lake, lying down: rows draw together toward the line.
            float z = 0.055 / (y - line + 0.012);
            vec2 g = vec2(w * z * 3.4, z * 2.3);
            float s = seam(g + 40.0), fade = smoothstep(4.6, 0.6, z);
            add += aurora(w + (noise(vec2(w * 30.0, y * 60.0)) - 0.5) * 0.02, (y - line) / (1.0 - line) * 1.3, low, high) * 0.12;
            add += cold * (exp(-s * 34.0) * 0.17 * (0.4 + 0.6 * noise(g * 1.7)) + 0.022 * noise(g * 5.0)) * fade;
            add += cold * exp(-(y - line) * 90.0) * 0.16;
            add += mix(cold, accent.rgb, 0.5) * exp(-abs(x) * 3.2) * exp(-(y - line) * 11.0) * 0.10;
        }
        // Snow, two depths.
        for (int n = 0; n < 2; n++) {
            float k = n == 0 ? 15.0 : 26.0;
            vec2 g = vec2(w * k + sin(t * 0.2 + y * 6.0) * 0.3, y * k - t * (n == 0 ? 0.55 : 0.35)), i = floor(g);
            float h = hash1(i + float(n) * 31.0);
            if (h > 0.80) add += cold * smoothstep(0.055, 0.012, length(fract(g) - 0.5 - (vec2(hash1(i + 5.0), hash1(i + 9.0)) - 0.5) * 0.7)) * (n == 0 ? 0.42 : 0.24);
        }
    } else {
        vec3 red = shifted(vec3(0.86, 0.11, 0.10), shift), hot = shifted(vec3(1.0, 0.36, 0.20), shift);
        vec2 q = vec2(px.x - size.x * 0.5, px.y - ground);
        // Dusk: slate above, warmer toward the water.
        col += mix(vec3(0.052, 0.056, 0.074), vec3(0.066, 0.042, 0.048), clamp(y / max(line, 0.01), 0.0, 1.0)) * (1.0 - 0.55 * smoothstep(0.0, 0.55, y - line));
        float r = length(q), w = x + drift * 0.010;
        if (y < line) {
            // The sun, printed: bands of paper show through its foot.
            float foot = clamp((q.y + disc * 0.62) / disc, 0.0, 1.0), band = abs(fract(q.y / 17.0) - 0.5) * 2.0;
            float body = smoothstep(disc + 0.7, disc - 0.7, r) * smoothstep(foot * 1.1 - 0.06, foot * 1.1 + 0.06, band);
            float wood = 0.86 + 0.22 * noise(vec2(q.x * 0.012, q.y * 0.16)) - 0.12 * noise(vec2(q.x * 0.05, q.y * 0.9));
            col = mix(col, mix(red, hot, smoothstep(0.4, -1.0, q.y / disc) * 0.55) * wood * 0.92, body * 0.92);
            add += red * exp(-max(r - disc, 0.0) / (disc * 0.30)) * 0.17 * (1.0 - body);
            // Clouds in flat strokes, drawn across it.
            for (int n = 0; n < 3; n++) {
                float f = float(n), cy = line * (0.34 + 0.20 * f), cx = w * (1.1 + 0.3 * f) + f * 3.7 - t * 0.006 * (1.0 + f);
                float lay = noise(vec2(cx * 1.6, f * 7.0)) - 0.42, thick = lay * 0.055;
                float e = abs(y - cy - (noise(vec2(cx * 5.0, f)) - 0.5) * 0.012) - max(thick, 0.0);
                float hair = 0.6 + 0.4 * noise(vec2(cx * 9.0, y * 420.0));
                col = mix(col, deep.rgb * 1.6 + red * 0.05, smoothstep(0.002, -0.002, e) * smoothstep(0.0, 0.06, lay) * 0.88 * hair);
                add += bone.rgb * smoothstep(0.0022, 0.0004, abs(e)) * smoothstep(0.0, 0.10, lay) * 0.17 * hair;
            }
            // Engraved sky.
            float rule = abs(fract(y * size.y / 9.0) - 0.5) * 9.0;
            add += bone.rgb * smoothstep(1.0, 0.2, rule) * 0.030 * noise(vec2(w * 3.0, y * 40.0));
        } else {
            // The sea in cut lines, closer toward the line, the sun lying on it.
            float dn = (y - line) * size.y, k = sqrt(dn) * 1.55;
            float roll = noise(vec2(w * 6.0 + t * 0.03, k * 0.8)) * 1.5 + noise(vec2(w * 19.0 - t * 0.05, k * 1.7)) * 0.5;
            float cut = abs(fract(k - t * 0.05 + roll) - 0.5), wide = 1.55 / max(2.0 * sqrt(dn + 0.5), 1.0);
            float ink = smoothstep(wide * 1.5, wide * 0.4, cut) * noise(vec2(w * 11.0, floor(k + roll) * 3.0));
            float path = exp(-pow(abs(x) * size.y / (disc * 0.55 + dn * 0.35), 2.0));
            // Calm water where the words and the buttons are.
            ink *= 1.0 - 0.80 * (1.0 - smoothstep(250.0, 400.0, abs(x) * size.y)) * smoothstep(16.0, 40.0, dn);
            add += (bone.rgb * 0.17 + red * path * 0.95) * ink * exp(-dn / (size.y * 0.30));
            add += red * path * 0.10 * exp(-dn / 90.0) + bone.rgb * exp(-dn / 1.6) * 0.25;
        }
        // The beam: old wood, pegged, across the whole width.
        float b = (px.y - beam) / 7.0;
        if (abs(b) < 1.6) {
            float g = noise(vec2(px.x * 0.010, px.y * 0.55)) * 0.6 + noise(vec2(px.x * 0.05, px.y * 1.7)) * 0.4;
            vec3 wood = vec3(0.155, 0.085, 0.055) * (0.55 + 0.9 * g) * (0.75 - 0.35 * b);
            wood += hot * 0.10 * smoothstep(0.55, 0.95, b) * exp(-abs(q.x) / disc);
            float in1 = smoothstep(1.06, 0.94, abs(b));
            col = mix(col * (1.0 - 0.5 * smoothstep(1.6, 1.0, b)), wood, in1);
            add = add * (1.0 - in1) + bone.rgb * exp(-abs(b + 0.92) * 9.0) * 0.16 * in1;
        }
    }
    // Nothing of the windows behind may show through the words.
    float a = see * come;
    add *= smoothstep(0.15, 1.0, come) * see;
    // Dithered, so the dark does not band.
    add += (hash1(px + fract(t) * 7.0) - 0.5) / 255.0 * see;
    fragColor = vec4(max(col * a + add, 0.0), clamp(a, 0.0, 1.0)) * qt_Opacity;
}
