#version 440
#extension GL_GOOGLE_include_directive : require
// What the power menu lays over the desktop. kind 0: frost grows in from the
// edges and stars hang in the dark. kind 1: ink runs in from above and below,
// over engraved circles. `shut` closes it to the middle, for good night.
// The same left and right.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;
    float kind;
    float come;
    float shut;
    float dim;
    float t;
    float level;    // where the row of seals is, 0..1 from the top
    vec4 accent;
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
float veins(vec2 p) { return 1.0 - abs(2.0 * noise(p) - 1.0); }

// Cells round scattered points: .x how far to the nearest seam (in cells),
// .y how far to the point, .zw the point itself.
vec4 plates(vec2 x) {
    vec2 n = floor(x), f = fract(x), mg = vec2(0.0), mr = vec2(0.0);
    float md = 8.0;
    for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) {
        vec2 g = vec2(float(i), float(j)), o = vec2(hash1(n + g), hash1(n + g + 17.0)), r = g + o - f;
        float d = dot(r, r);
        if (d < md) { md = d; mr = r; mg = g; }
    }
    float seam = 8.0;
    for (int j = -2; j <= 2; j++) for (int i = -2; i <= 2; i++) {
        vec2 g = mg + vec2(float(i), float(j)), o = vec2(hash1(n + g), hash1(n + g + 17.0)), r = g + o - f;
        if (dot(mr - r, mr - r) > 0.00001) seam = min(seam, dot(0.5 * (mr + r), normalize(r - mr)));
    }
    return vec4(seam, sqrt(md), x + mr);
}

void main() {
    vec2 px = qt_TexCoord0 * size;
    // In heights of the screen, from its middle; x mirrored.
    vec2 p = vec2(abs(px.x - size.x * 0.5), px.y - size.y * level) / size.y;
    float wide = size.x / size.y * 0.5;
    float edge = min(wide - p.x, min(qt_TexCoord0.y, 1.0 - qt_TexCoord0.y));
    vec3 cold = shifted(vec3(0.62, 0.90, 1.0), shift), bone = shifted(vec3(0.90, 0.87, 0.83), shift);
    vec4 c = vec4(deep.rgb, 1.0) * dim * smoothstep(0.0, 0.6, come);
    if (kind < 0.5) {
        // Plates of ice, cut straight, that set one after another from the
        // edges in; each stands to the light in its own way.
        float reach = 0.225 * come + 0.90 * shut;
        if (edge < reach + 0.22) {
            for (int n = 0; n < 2; n++) {
                float k = n == 0 ? 7.5 : 19.0;
                vec4 v = plates(p * k + float(n) * 5.0);
                vec2 mid = (v.zw - float(n) * 5.0) / k;
                float far = min(wide - mid.x, 0.5 - abs(mid.y + level - 0.5)), h = hash1(floor(v.zw * 16.0));
                // How long ago this one set.
                float age = clamp((reach * (n == 0 ? 0.92 : 1.12) - far - 0.11 * (h - 0.3)) * 7.0, 0.0, 1.0);
                if (age <= 0.0) continue;
                float line = v.x * size.y / k;     // px to the nearest seam
                float lit = 0.5 + 0.5 * cos(h * 6.283 + atan(mid.y, mid.x) * 2.0);
                float grain = noise(p * 90.0 + h * 40.0) * 0.5 + noise(p * vec2(30.0, 210.0)) * 0.5;
                float feather = pow(veins(p * k * 2.6 + h * 9.0), 9.0);
                float deepness = smoothstep(-0.02, 0.24, reach - far);
                // Each lies tilted: one side up to the light, the other in shade.
                vec2 lean = vec2(cos(h * 6.283), sin(h * 6.283)) * 0.5 + vec2(0.0, -0.6);
                float tilt = clamp(0.5 + dot(p * k + float(n) * 5.0 - v.zw, lean) * 0.95, 0.0, 1.0);
                vec3 body = mix(deep.rgb * 1.15, cold, 0.02 + 0.40 * tilt * tilt * (0.35 + 0.65 * lit) + 0.06 * grain + 0.24 * feather);
                float a = age * (n == 0 ? 0.40 + 0.34 * deepness : 0.14 + 0.24 * deepness * lit);
                c.rgb = mix(c.rgb, body * 0.9, a);
                c.a = max(c.a, a + c.a * (1.0 - a));
                // Seams: a bright hair, and the soft lip beside it.
                c.rgb += cold * age * (exp(-line / 0.8) * (n == 0 ? 0.42 : 0.16) + exp(-line / 7.0) * 0.07) * (0.35 + 0.65 * lit);
                // It flashes as it sets.
                c.rgb += cold * (age * (1.0 - age) * 4.0) * 0.12;
            }
        }
        // A cold light along the row, and stars that breathe.
        c.rgb += mix(cold, accent.rgb, 0.5) * 0.10 * come * exp(-abs(p.y) * 6.0) * exp(-p.x * 0.9);
        vec2 g = p * 26.0, i = floor(g), f = fract(g) - 0.5;
        float h = hash1(i + 3.0);
        if (h > 0.90) {
            vec2 o = f - (vec2(hash1(i), hash1(i + 7.0)) - 0.5) * 0.7;
            float s = 0.5 + 0.5 * sin(t * (0.5 + h) + h * 60.0);
            c.rgb += cold * come * s * (exp(-length(o) * 26.0) + 0.35 * exp(-abs(o.x) * 60.0 - abs(o.y) * 9.0));
        }
    } else {
        // Circles engraved round the row, a little darker toward the edges.
        float r = length(p), line = abs(fract(r * 34.0 - t * 0.012) - 0.5) * size.y / 34.0;
        float cut = 0.5 + 0.5 * noise(vec2(r * 9.0, atan(p.y, p.x + 0.001) * 5.0));
        c.rgb += bone * smoothstep(1.1, 0.1, line) * 0.085 * cut * smoothstep(1.0, 0.2, r) * smoothstep(r - 0.1, r + 0.2, come * 1.4);
        // Ink from above and below: slow swells, drops that hang from them,
        // and the hairs of the brush in it.
        float y = min(qt_TexCoord0.y, 1.0 - qt_TexCoord0.y), top = step(qt_TexCoord0.y, 0.5);
        float x = p.x * 9.0 + top * 31.0, drop = 0.0;
        for (int n = 0; n < 2; n++) {
            float k = n == 0 ? 1.0 : 2.7, i = floor(x * k), g = fract(x * k) - 0.5;
            float h = hash1(vec2(i, 5.0 + float(n))), w = 0.10 + 0.13 * h;
            float u = (g - (hash1(vec2(i, 9.0)) - 0.5) * 0.4) / w;
            // A drop: wide where it leaves the ink, round at its end.
            drop = max(drop, h * h * (n == 0 ? 1.0 : 0.45) * (0.72 * sqrt(max(0.0, 1.0 - u * u)) + 0.28 * exp(-u * u * 0.5)));
        }
        float swell = noise(vec2(p.x * 2.6, 1.0 + top * 5.0)) * 0.7 + noise(vec2(p.x * 7.0, 4.0 + top)) * 0.3;
        float reach = 0.15 * come + 0.62 * shut;
        float d = reach * (0.55 + 0.75 * swell) + drop * 0.11 * smoothstep(0.35, 1.0, come) - y;
        float in1 = smoothstep(0.0, 0.0022, d);
        float hair = noise(vec2(p.x * 210.0, y * 3.0 + top * 9.0)) * noise(vec2(p.x * 47.0, y * 2.0));
        c.rgb = mix(c.rgb, vec3(0.012, 0.010, 0.010), in1 * 0.96);
        c.a = max(c.a, in1 * 0.96);
        c.rgb += bone * in1 * smoothstep(0.42, 0.8, hair) * 0.07;
        // A wet lip, and the red under it. (Never exp() of a large number: it is
        // infinite, and nought times that is no colour at all.)
        c.rgb += bone * in1 * exp(-abs(d - 0.006) / 0.0016) * 0.10;
        c.rgb += accent.rgb * in1 * exp(-max(d, 0.0) / 0.0016) * 0.55 * smoothstep(0.0, 0.1, reach) * (1.0 - shut);
        c.rgb += accent.rgb * in1 * exp(-max(d, 0.0) / 0.022) * 0.07;
    }
    // Good night.
    float r = length(p * vec2(0.8, 1.0)), night = smoothstep(1.15, 0.75, shut * -1.9 + 2.0 - r * 0.45);
    c = mix(c, vec4(0.0, 0.0, 0.0, 1.0), night * smoothstep(0.0, 0.2, shut));
    fragColor = clamp(c, 0.0, 1.0) * qt_Opacity;
}
