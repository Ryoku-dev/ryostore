// SPDX-License-Identifier: GPL-3.0-only
// Pyromaniac retro fire: blocky noise flame, six posterised palette bands,
// 4x4 Bayer dither between bands. Stepped time, no blur, no glow.
//  shape 0: a column rising from `source`.
//  shape 1: a frame. The item is the target rect grown by `edge` px on every
//           side; the fuel is the target's border, tongues lick outward and
//           rise (longer above, short below). The target itself stays clear.
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float time;       // seconds, already stepped by the caller
    float intensity;  // 0..1.5 overall heat
    float pixel;      // block size in px
    float seed;
    vec2 size;        // item size in px
    vec2 source;      // column origin in uv; y = 1 is the bottom edge
    float spread;     // column base half-width, uv
    float shape;
    float edge;       // frame margin in px
    float pad0;
    vec4 c0; vec4 c1; vec4 c2; vec4 c3; vec4 c4; vec4 c5;
    vec2 worldPos;    // optional anchor offset so a gliding frame rearranges tongues
};

float hash(vec2 p) {
    p = fract(p * vec2(123.34, 456.21) + seed * 17.0);
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

float noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1, 0)), u.x),
               mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), u.x), u.y);
}

float fbm(vec2 p) {
    float v = 0.0;
    float a = 0.5;
    for (int i = 0; i < 4; i++) {
        v += a * noise(p);
        p = p * 2.07 + vec2(1.7, -3.1);
        a *= 0.5;
    }
    return v / 0.9375;
}

float bayer(vec2 p) {
    int x = int(mod(p.x, 4.0));
    int y = int(mod(p.y, 4.0));
    float m[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0,
                            3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
    return (m[x + y * 4] + 0.5) / 16.0;
}

void main() {
    vec2 b = floor(qt_TexCoord0 * size / pixel);   // block coords
    vec2 bp = b * pixel;                            // block origin in px
    // world-space noise scrolling upward: every tongue rises; adding worldPos
    // keeps tongues anchored in grid space while a unified focus frame glides
    vec2 wbp = bp + worldPos;
    float n = fbm(vec2(wbp.x * 0.022, wbp.y * 0.016 + time * 1.9));
    float n2 = noise(vec2(wbp.x * 0.06, wbp.y * 0.05 + time * 3.4));

    float heat;
    if (shape < 0.5) {
        vec2 uv = bp / size;
        float up = clamp((source.y - uv.y) / max(source.y, 0.001), 0.0, 1.0);
        float sway = (fbm(vec2(time * 0.55, up * 2.2 + seed)) - 0.5) * 0.9 * up * spread;
        float w = spread * (1.0 - 0.78 * up) * (0.75 + 0.5 * n);
        float dx = abs(uv.x - source.x - sway) / max(w, 0.0005);
        float body = clamp(1.0 - dx * dx, 0.0, 1.0);
        heat = body * (1.15 - up * 1.1) * (0.55 + 0.75 * n) + body * (n2 - 0.5) * 0.25;
        heat *= step(uv.y, source.y + 0.5 * pixel / size.y);
    } else {
        vec2 lo = vec2(edge);
        vec2 hi = size - vec2(edge);
        vec2 c = bp + pixel * 0.5;
        bool inside = c.x > lo.x && c.x < hi.x && c.y > lo.y && c.y < hi.y;
        if (inside) { fragColor = vec4(0.0); return; }
        // Signed distance to the chamfered-ish inner slab border (rounded corners soften 90-deg fire boxes)
        vec2 q = max(max(lo - c, c - hi), vec2(0.0));
        float out_ = length(q);
        float dT = lo.y - c.y, dB = c.y - hi.y, dL = lo.x - c.x, dR = c.x - hi.x;
        bool isTop = (dT >= dB && dT >= dL && dT >= dR);
        bool isBot = (dB > dT && dB >= dL && dB >= dR);
        float along = (isTop || isBot) ? (c.x + worldPos.x) : (c.y + worldPos.y + out_ * 0.55);
        float rise = isTop ? 0.92 : isBot ? 0.34 : 0.60;
        float phase = isBot ? 31.0 : (dL > dR ? 57.0 : (isTop ? 0.0 : 89.0));
        // Multi-frequency flame tongues strictly bounded below edge so tips taper naturally
        float t1 = fbm(vec2(along * 0.042 + phase, time * 1.55 - out_ * 0.025));
        float t2 = noise(vec2(along * 0.11 + phase * 1.7, time * 3.1));
        float tongue = edge * rise * (0.24 + 0.72 * pow(t1, 1.35) + 0.18 * t2);
        tongue = min(tongue, edge * 0.94);
        float core = clamp(1.0 - out_ / max(tongue, 1.0), 0.0, 1.0);
        // Valid GLSL smoothstep (edge0 < edge1!) so flames taper organically well before outer rect
        float ceilFade = 1.0 - smoothstep(edge * 0.55, edge * 0.96, out_);
        heat = (pow(core, 0.78) * (0.72 + 0.42 * n) + (n2 - 0.5) * 0.24 * core) * ceilFade;
        if (isBot) heat *= 0.58;
        // Fuel line hugging the slab border stays lit
        heat = max(heat, step(out_, pixel * 1.15) * (isBot ? 0.30 : 0.54));
    }

    heat = clamp(heat * intensity, 0.0, 1.0);
    // push the distribution cool: hot white only in the very heart
    float lv = pow(heat, 1.25) * 6.0 + (bayer(b) - 0.5) * 0.95;
    if (lv < 0.55) { fragColor = vec4(0.0); return; }
    int band = int(clamp(floor(lv), 0.0, 5.0));
    vec4 col = band == 0 ? c0 : band == 1 ? c1 : band == 2 ? c2 : band == 3 ? c3 : band == 4 ? c4 : c5;
    fragColor = vec4(col.rgb, 1.0) * qt_Opacity;
}
