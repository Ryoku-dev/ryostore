#version 440
// SparkFrost's ice plate: a rectangle with the top-left and bottom-right
// corners cut, a cooler lighter top fading into the glass, a hairline edge,
// a frost rim where the top edge and the cut catch the light, fine grain,
// frost that grows in from the edges and corners, two points of light that
// run round the outline when it opens, a passing beam and an optional line
// of light along the bottom. One pass, no offscreen layers.

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;        // px
    float cut;        // px cut off two corners
    float grain;      // 0..~0.55
    float beam;       // 0..1 position of the passing beam; < 0 none
    float glowEdge;   // 1 draws the accent line along the bottom
    float growth;     // 0..1 how far the frost has grown in; 0 none
    float runner;     // 0..1 progress of the two rim lights; < 0 none
    float anchor;     // 0..1 where on the top edge the runners start
    float beamStrength; // 1 as designed; 0..2
    vec4 beamColor;   // a = 0: white
    vec4 tint;        // all colours premultiplied
    vec4 tintTop;
    vec4 hair;
    vec4 rim;
    vec4 accent;
};

float hash21(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}

float noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), u.x),
               mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), u.x), u.y);
}

float fbm(vec2 p) {
    float v = 0.0;
    float a = 0.5;
    for (int i = 0; i < 4; i++) {
        v += a * noise(p);
        p = p * 2.03 + vec2(17.1, 9.2);
        a *= 0.5;
    }
    return v;
}

vec4 over(vec4 dst, vec4 src) {
    return src + dst * (1.0 - src.a);
}

void main() {
    vec2 p = qt_TexCoord0 * size;
    float w = size.x;
    float h = size.y;

    // Signed distance to the plate, negative inside.
    vec2 q = abs(p - size * 0.5) - size * 0.5;
    float box = max(q.x, q.y);
    float topLeft = (cut - (p.x + p.y)) * 0.70710678;
    float bottomRight = (cut - ((w - p.x) + (h - p.y))) * 0.70710678;
    float d = max(box, max(topLeft, bottomRight));
    float fill = clamp(0.5 - d, 0.0, 1.0);
    if (fill <= 0.0) {
        fragColor = vec4(0.0);
        return;
    }

    vec4 col = mix(tintTop, tint, smoothstep(0.0, 0.55, p.y / h));

    if (grain > 0.0) {
        float n = hash21(floor(p)) * 0.6 + hash21(floor(p * 0.5) + 17.0) * 0.4;
        col.rgb += vec3((n - 0.5) * grain * 0.3) * col.a;
    }

    // Frost: grows in from the edges, furthest at the corners, and reads as
    // fine crystals with a few brighter dendrites at 60 degrees.
    if (growth > 0.0 && grain > 0.0) {
        float inside = -d;
        float corner = min(min(length(p), length(p - vec2(w, 0.0))), min(length(p - vec2(0.0, h)), length(p - size)));
        float reach = growth * (10.0 + 24.0 * fbm(p * 0.045)) * (1.0 + 1.4 * exp(-corner / 46.0));
        float band = smoothstep(reach, reach * 0.35, inside);
        if (band > 0.0) {
            float speck = smoothstep(0.55, 0.95, fbm(p * 0.42));
            vec2 dir = vec2(0.5, 0.8660254);
            float warp = 4.0 * fbm(p * 0.05);
            float fern = smoothstep(0.86, 1.0, abs(sin(dot(p, dir) * 0.33 + warp)))
                       + smoothstep(0.88, 1.0, abs(sin(dot(p, vec2(dir.x, -dir.y)) * 0.29 - warp)));
            float a = band * (0.10 + 0.16 * speck + 0.16 * fern) * min(1.0, grain * 4.0);
            col = over(col, vec4(0.88, 0.96, 1.0, 1.0) * a);
        }
    }

    if (beam >= 0.0) {
        float x0 = mix(-60.0, w + 60.0, beam);
        float across = (p.x - x0) * 0.927 + (p.y - h * 0.5) * 0.375;
        vec4 bc = beamColor.a > 0.0 ? beamColor : vec4(1.0);
        col = over(col, bc * clamp(0.16 * beamStrength * exp(-across * across / 162.0), 0.0, 1.0));
    }

    float stroke = clamp(1.0 - abs(d + 0.5), 0.0, 1.0);
    col = over(col, hair * stroke);

    float rimDist = p.x > cut ? p.y : (p.x + p.y - cut) * 0.70710678;
    float rimLine = clamp(1.0 - abs(rimDist - 1.0), 0.0, 1.0) * step(p.x, w - 1.0);
    col = over(col, rim * rimLine * mix(1.0, 0.55, p.x / w));

    // Two points of light running round the outline from the anchor.
    if (runner >= 0.0) {
        float onRim = exp(-(d + 1.0) * (d + 1.0) / 2.5);
        vec2 c = size * 0.5;
        float u = fract(atan(p.y - c.y, p.x - c.x) / 6.2831853 + 1.0);
        float ua = fract(atan(-c.y, anchor * w - c.x) / 6.2831853 + 1.0);
        float k = runner * 0.5;
        float d1 = abs(fract(u - (ua + k) + 0.5) - 0.5);
        float d2 = abs(fract(u - (ua - k) + 0.5) - 0.5);
        float glow = exp(-d1 * d1 / 0.0006) + exp(-d2 * d2 / 0.0006);
        float fade = 1.0 - runner * runner;
        col = over(col, vec4(0.9, 0.98, 1.0, 1.0) * clamp(onRim * glow * fade, 0.0, 1.0));
    }

    if (glowEdge > 0.5) {
        float onEdge = clamp(1.0 - abs(p.y - (h - 1.0)), 0.0, 1.0)
                     * step(w * 0.18, p.x) * step(p.x, w - cut - 2.0);
        col = over(col, accent * 0.55 * onEdge);
    }

    fragColor = col * fill * qt_Opacity;
}
