// SPDX-License-Identifier: GPL-3.0-only
// Pyromaniac burning wallpaper card shader:
// `burn = 0.0` (focused card): razor-sharp unburned wallpaper!
// `burn = 0.01..1.0` (unfocused cards scrolling past): ragged Bayer-dithered
// scorch & fire eats inward from all four card edges while turning the card
// interior into charred smoky ash/coal with flickering ember cracks.
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float time;        // stepped 15 fps seconds
    float burn;        // 0 = crisp focused card, 1 = heavily burned card
    float pixel;       // chunky pixel block size in px
    float seed;        // per-card unique seed
    float blurAmt;     // 0..1 directional horizontal motion blur while scrolling
    vec2 size;         // item size in px
    vec4 ink;
    vec4 char1;
    vec4 smoke;
    vec4 c0;           // coal
    vec4 c1;           // blood
    vec4 c2;           // ember
    vec4 c3;           // flame
    vec4 c4;           // core
    vec4 c5;           // hot
};

layout(binding = 1) uniform sampler2D src;

float hash(vec2 p) {
    p = fract(p * vec2(127.1, 311.7) + seed * 19.3);
    p += dot(p, p + 34.5);
    return fract(p.x * p.y);
}

float noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x),
               mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

float fbm(vec2 p) {
    float v = 0.0;
    float a = 0.5;
    for (int i = 0; i < 3; i++) {
        v += a * noise(p);
        p = p * 2.07 + vec2(1.9, -2.3);
        a *= 0.5;
    }
    return v / 0.875;
}

float bayer(vec2 p) {
    int x = int(mod(p.x, 4.0));
    int y = int(mod(p.y, 4.0));
    float m[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0,
                            3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
    return (m[x + y * 4] + 0.5) / 16.0;
}

void main() {
    vec2 uv = qt_TexCoord0;

    // Directional horizontal motion blur while scrolling rapidly through the deck
    vec4 tex;
    if (blurAmt > 0.02) {
        float span = clamp(blurAmt, 0.0, 1.0) * 0.048;
        tex = texture(src, uv) * 0.28
            + texture(src, clamp(uv + vec2(span * 0.45, 0.0), 0.0, 1.0)) * 0.20
            + texture(src, clamp(uv - vec2(span * 0.45, 0.0), 0.0, 1.0)) * 0.20
            + texture(src, clamp(uv + vec2(span, 0.0), 0.0, 1.0)) * 0.16
            + texture(src, clamp(uv - vec2(span, 0.0), 0.0, 1.0)) * 0.16;
    } else {
        tex = texture(src, uv);
    }

    // Focused card stays 100% crisp & unburned once scroll settles!
    if (burn <= 0.01) {
        fragColor = tex * qt_Opacity;
        return;
    }

    vec2 b = floor(uv * size / pixel);
    float dth = (bayer(b) - 0.5) * 1.35;

    // Distance to nearest card edge (0 at border, ~0.5 at center)
    float edgeDist = min(min(uv.x, 1.0 - uv.x), min(uv.y, 1.0 - uv.y));
    float topBias = (1.0 - uv.y) * 0.14; // top burns slightly deeper!

    float n1 = fbm(vec2(b.x * 0.11, b.y * 0.09 + time * 1.9));
    float n2 = noise(vec2(b.x * 0.22 + 3.1, b.y * 0.19 + time * 3.1));
    float jag = (n1 - 0.5) * 0.16 + (n2 - 0.5) * 0.08;

    // How far inward the burn has eaten (0..0.52)
    float burnDepth = burn * 0.42 + topBias * burn;
    float d = (edgeDist - jag) - burnDepth; // < 0 burned/charred, > 0 still image

    // Interior image progressively darkens toward warm charred smoke as burn grows
    float lum = dot(tex.rgb, vec3(0.299, 0.587, 0.114));
    vec3 muted = mix(tex.rgb, vec3(lum) * smoke.rgb * 1.45, clamp(burn * 0.72, 0.0, 0.85));
    muted = mix(muted, char1.rgb, clamp(burn * 0.42, 0.0, 0.55));

    if (d > 0.10) {
        // Still intact card face, slightly smoked
        fragColor = vec4(muted, tex.a) * qt_Opacity;
        return;
    }

    if (d > 0.0) {
        // Pre-heat scorched brown edge just inside the fire rim
        float k = 1.0 - (d / 0.10);
        vec3 sc = (k + dth * 0.5 > 0.55) ? c0.rgb : mix(muted, ink.rgb, k * 0.75);
        fragColor = vec4(sc, tex.a) * qt_Opacity;
        return;
    }

    // Active flaming rim around the burn edge
    if (d > -0.095) {
        float rim = (1.0 - clamp(-d / 0.095, 0.0, 1.0));
        float lv = (0.35 + rim * 0.72) * (0.65 + 0.55 * n1) * 5.8 + dth * 0.9;
        int band = int(clamp(floor(lv), 0.0, 5.0));
        vec4 fcol = band == 0 ? c0 : band == 1 ? c1 : band == 2 ? c2 : band == 3 ? c3 : band == 4 ? c4 : c5;
        fragColor = vec4(fcol.rgb, 1.0) * qt_Opacity;
        return;
    }

    // Deeply burned outer border: charred coal silhouette with subtle ember veins
    float crack = smoothstep(0.56, 0.82, n1 * 0.7 + n2 * 0.4);
    float cLv = (crack * 0.72 + (1.0 - edgeDist * 3.0) * 0.25) * 4.5 + dth * 0.85;
    if (d < -0.19 && cLv < 1.2) {
        // Eat small jagged chunks away from outer card border
        fragColor = vec4(0.0);
        return;
    }
    int cBand = int(clamp(floor(cLv), 0.0, 4.0));
    vec3 cc = cBand == 0 ? ink.rgb
            : cBand == 1 ? c0.rgb
            : cBand == 2 ? c1.rgb
            : cBand == 3 ? c2.rgb
            : c3.rgb;
    fragColor = vec4(cc, 1.0) * qt_Opacity;
}
