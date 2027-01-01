// SPDX-License-Identifier: GPL-3.0-only
// Pyromaniac lockscreen logo burn shader:
// Renders the Ryoku logo as a chunky 4x4 Bayer-dithered silhouette in cold
// monochrome ash/smoke tones while `burn == 0`. As the user types their
// password (`burn` 0..1), a stepped organic burn front eats upward through
// the logo leaving charred coal/ember cracks below, a posterised 6-band fire
// rim along the active front, and rising Bayer-dithered flames above.
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float time;        // stepped 15 fps clock in seconds
    float burn;        // 0 = bland cold logo, 1 = fully engulfed burning logo
    float pixel;       // chunky pixel block size in px
    float flash;       // 0..1 brief red/ember flash on wrong password or white-hot on unlock
    vec2 size;         // item size in px
    vec4 ink;          // #0B0807
    vec4 char1;        // #1C1614
    vec4 smoke;        // #5E554D
    vec4 ash;          // #9A8F82
    vec4 bone2;        // #D6C8AC
    vec4 c0;           // coal
    vec4 c1;           // blood
    vec4 c2;           // ember
    vec4 c3;           // flame
    vec4 c4;           // core
    vec4 c5;           // hot
};

float hash(vec2 p) {
    p = fract(p * vec2(127.1, 311.7));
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
    for (int i = 0; i < 4; i++) {
        v += a * noise(p);
        p = p * 2.05 + vec2(2.3, -1.7);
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

layout(binding = 1) uniform sampler2D src;

void main() {
    vec2 b = floor(qt_TexCoord0 * size / pixel);
    vec2 uv = (b + 0.5) * pixel / size;
    vec4 tex = texture(src, uv);
    float dth = bayer(b) - 0.5;

    // Animated rising flame noise anchored in chunky block space
    float n1 = fbm(vec2(b.x * 0.09, b.y * 0.065 + time * 1.8));
    float n2 = fbm(vec2(b.x * 0.19 + 4.1, b.y * 0.14 + time * 3.1));

    // Hard cutout logo mask
    float mask = step(0.32, tex.a);
    float lum = dot(tex.rgb, vec3(0.299, 0.587, 0.114));
    // Invert dark logos softly or keep contrast readable against dark CharMesh
    float shaped = clamp(lum * 1.15 + 0.08, 0.0, 1.0);

    // Organic jagged burn front rising from bottom (1.0) toward top (0.0)
    float edgeJagged = (fbm(vec2(b.x * 0.085, 1.7 + time * 0.25)) - 0.5) * 0.26
                     + (n2 - 0.5) * 0.10;
    // Slight V-shaped sweep so edges catch slightly earlier like burning paper
    float sideBoost = abs(uv.x - 0.5) * 0.14;
    float frontY = 1.06 - burn * 1.24 + edgeJagged - sideBoost * burn;
    float signedDist = uv.y - frontY; // > 0 below front (burned), < 0 above front (unburned)

    // Exterior flame tongues licking tightly upward off active logo pixels
    if (mask < 0.5) {
        if (burn <= 0.015) {
            fragColor = vec4(0.0);
            return;
        }
        float tongueHeat = 0.0;
        for (int k = 1; k <= 7; k++) {
            float offY = float(k) * pixel * 1.25 / size.y;
            float belowA = texture(src, uv + vec2(0.0, offY)).a;
            if (belowA > 0.35) {
                float reach = pow(1.0 - float(k) / 8.0, 1.35);
                float belowDist = (uv.y + offY) - frontY;
                float lit = smoothstep(-0.10, 0.06, belowDist) * step(0.02, burn);
                float flick = smoothstep(0.28, 0.85, n1 * 0.8 + n2 * 0.35);
                tongueHeat = max(tongueHeat, reach * lit * flick * (0.45 + burn * 0.62));
            }
        }
        float lv = pow(clamp(tongueHeat, 0.0, 1.0), 1.15) * 5.8 + dth * 0.9;
        if (lv < 0.85) {
            fragColor = vec4(0.0);
            return;
        }
        int band = int(clamp(floor(lv), 0.0, 5.0));
        vec4 fcol = band == 0 ? c0 : band == 1 ? c1 : band == 2 ? c2 : band == 3 ? c3 : band == 4 ? c4 : c5;
        fragColor = vec4(fcol.rgb, 1.0) * qt_Opacity;
        return;
    }

    // 1. Bland cold Bayer-dithered logo tones (char1 / smoke / ash / muted bone2)
    float toneLv = shaped * 3.0 + dth * 0.85;
    vec3 coldCol = toneLv < 0.75 ? char1.rgb
                 : toneLv < 1.65 ? smoke.rgb
                 : toneLv < 2.45 ? ash.rgb
                 : bone2.rgb;
    // Mute the highlight slightly when burn is 0 so it reads unmistakably bland & cold
    coldCol = mix(coldCol, smoke.rgb, 0.25 * (1.0 - burn));

    // Wrong-password flash or unlock ignition surge
    if (flash > 0.01) {
        vec3 flCol = mix(c1.rgb, c4.rgb, step(0.5, dth + flash * 0.6));
        coldCol = mix(coldCol, flCol, clamp(flash, 0.0, 1.0));
    }

    if (burn <= 0.01) {
        // Subtle 1-pixel ink edge around interior dark areas
        fragColor = vec4(coldCol, 1.0) * qt_Opacity;
        return;
    }

    // 2. Heat along the burn front + charred glowing ember interior below the front
    float frontBand = 1.0 - clamp(abs(signedDist) / (0.10 + burn * 0.06), 0.0, 1.0);
    float scorchAhead = smoothstep(-0.18, -0.02, signedDist) * (1.0 - step(0.0, signedDist));

    vec3 outCol = coldCol;

    // Pre-heat browning just ahead of the flame rim
    if (scorchAhead > 0.01) {
        float scLv = scorchAhead + dth * 0.4;
        if (scLv > 0.35) outCol = mix(outCol, c0.rgb, 0.65);
        if (scLv > 0.72) outCol = c1.rgb;
    }

    // Below the burn front: charred coal body pulsing with molten ember cracks!
    if (signedDist > 0.0) {
        float depth = clamp(signedDist / 0.55, 0.0, 1.0);
        float crack = smoothstep(0.52, 0.80, n2 * 0.75 + n1 * 0.35);
        float emberHeat = clamp((1.0 - depth * 0.48) * (0.42 + 0.58 * burn) + crack * 0.62, 0.0, 1.0);
        float eLv = emberHeat * 5.2 + dth * 0.95;
        int eBand = int(clamp(floor(eLv), 0.0, 5.0));
        outCol = eBand == 0 ? ink.rgb
               : eBand == 1 ? c0.rgb
               : eBand == 2 ? c1.rgb
               : eBand == 3 ? c2.rgb
               : eBand == 4 ? c3.rgb
               : c4.rgb;
    }

    // Active blazing rim right on the burn front
    float rimHeat = frontBand * (0.78 + 0.48 * n1 + burn * 0.25);
    if (rimHeat > 0.38) {
        float rLv = clamp(rimHeat, 0.0, 1.0) * 6.0 + dth * 0.85;
        int rBand = int(clamp(floor(rLv), 0.0, 5.0));
        outCol = rBand == 0 ? c0.rgb
               : rBand == 1 ? c1.rgb
               : rBand == 2 ? c2.rgb
               : rBand == 3 ? c3.rgb
               : rBand == 4 ? c4.rgb
               : c5.rgb;
    }

    // At near-full burn, pulse glowing ember/flame tongues through the logo
    // while keeping its charred silhouette crisp and readable.
    if (burn > 0.90) {
        float pulse = clamp((burn - 0.90) * 10.0, 0.0, 1.0);
        float hotMask = clamp(0.35 + 0.55 * n1 + 0.25 * n2, 0.0, 1.0) * pulse;
        float fullLv = max(0.0, hotMask) * 5.6 + dth * 0.85;
        int fBand = int(clamp(floor(fullLv), 0.0, 5.0));
        vec3 pulseCol = fBand == 0 ? c0.rgb
                      : fBand == 1 ? c1.rgb
                      : fBand == 2 ? c2.rgb
                      : fBand == 3 ? c3.rgb
                      : fBand == 4 ? c4.rgb
                      : c5.rgb;
        outCol = mix(outCol, pulseCol, step(0.42, hotMask));
    }

    fragColor = vec4(outCol, 1.0) * qt_Opacity;
}
