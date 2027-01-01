// SPDX-License-Identifier: GPL-3.0-only
// PS2 15-colour icon quantiser: pixelates any desktop/tray icon and maps its
// luminance + chroma into the strict Pyromaniac ink/char/bone/fire palette
// using 4x4 ordered Bayer dithering and hard alpha cutouts (no soft blur).
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;
    float pixel;      // block size in px (e.g. 2.0)
    float accent;     // 0 = neutral bone/ink + warm pop, 1 = fiery selected mode
    vec4 ink;
    vec4 char2;
    vec4 smoke;
    vec4 ash;
    vec4 bone2;
    vec4 bone;
    vec4 blood;
    vec4 ember;
    vec4 flame;
    vec4 core;
};

layout(binding = 1) uniform sampler2D source;

float bayer(vec2 p) {
    int x = int(mod(p.x, 4.0));
    int y = int(mod(p.y, 4.0));
    float m[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0,
                            3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
    return (m[x + y * 4] + 0.5) / 16.0;
}

void main() {
    vec2 b = floor(qt_TexCoord0 * size / max(pixel, 1.0));
    vec2 uv = (b + 0.5) * max(pixel, 1.0) / max(size, vec2(1.0));
    vec4 src = texture(source, uv);

    // Hard PS2 alpha cutout (no blurry half-alpha fringe)
    if (src.a < 0.35) {
        fragColor = vec4(0.0);
        return;
    }

    vec3 rgb = src.rgb / max(src.a, 0.001);
    float rawLum = dot(rgb, vec3(0.299, 0.587, 0.114));
    float maxC = max(rgb.r, max(rgb.g, rgb.b));
    float minC = min(rgb.r, min(rgb.g, rgb.b));
    float sat = maxC > 0.001 ? (maxC - minC) / maxC : 0.0;
    // Lift dark-icon floor so dark green/blue/charcoal icons never crush into the ink well
    float lum = clamp(0.24 + pow(rawLum, 0.78) * 0.76, 0.0, 1.0);
    float warmth = clamp((rgb.r - max(rgb.b, rgb.g * 0.85)) * 1.8, 0.0, 1.0);
    float d = bayer(b) - 0.5;

    vec3 outCol;
    if (accent > 0.5) {
        // High-contrast ink/blood/ember/bone2/bone ramp for selected tiles (on bone well)
        float lv = clamp(rawLum * 4.4 + d * 0.85, 0.0, 4.0);
        int idx = int(floor(lv));
        if (sat > 0.40 && rawLum > 0.14 && rawLum < 0.80) {
            outCol = rawLum > 0.44 ? ember.rgb : blood.rgb;
        } else {
            outCol = idx == 0 ? ink.rgb : idx == 1 ? char2.rgb : idx == 2 ? blood.rgb : idx == 3 ? bone2.rgb : bone.rgb;
        }
    } else if (sat > 0.36 && (warmth > 0.18 || (rawLum > 0.16 && rawLum < 0.76))) {
        // Preserve vivid icon landmarks using the fire ramp (blood -> ember -> flame -> core)
        float fl = clamp((0.18 + rawLum * 0.82) * 3.5 + d * 0.8, 0.0, 3.0);
        int fi = int(floor(fl));
        outCol = fi == 0 ? blood.rgb : fi == 1 ? ember.rgb : fi == 2 ? flame.rgb : core.rgb;
    } else {
        // Monochrome warm-char/smoke/ash/bone ramp lifted off pure black
        float ml = clamp(lum * 4.6 + d * 0.85, 0.0, 4.0);
        int mi = int(floor(ml));
        outCol = mi == 0 ? char2.rgb : mi == 1 ? smoke.rgb : mi == 2 ? ash.rgb : mi == 3 ? bone2.rgb : bone.rgb;
    }

    fragColor = vec4(outCol, 1.0) * qt_Opacity;
}
