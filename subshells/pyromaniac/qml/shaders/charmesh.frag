// SPDX-License-Identifier: GPL-3.0-only
// Char mesh: a near-black warm surface made of flat-shaded low-poly triangles.
// Each triangle gets a pseudo-normal from jittered vertices and is lit from
// the side of the active flame, posterised. Hard ink seams between faces.
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float cellSize;   // px per grid cell
    float seed;
    float seam;       // seam width in px (0 = none)
    vec2 size;
    vec2 light;       // flame position in px, item space
    float lightReach; // px
    float heat;       // 0..1 how much fire light reaches the mesh
    vec4 base;        // char1
    vec4 dark;        // char0
    vec4 lit;         // char3
    vec4 warm;        // blood, the fire tint
    vec4 seamCol;     // ink
};

float h(vec2 p) {
    return fract(sin(dot(p + seed, vec2(127.1, 311.7))) * 43758.5453);
}

vec2 vtx(vec2 g) {
    // jittered lattice vertex in cell units
    return g + (vec2(h(g), h(g + 17.3)) - 0.5) * 0.62;
}

float vz(vec2 g) { return h(g + 91.7) * 0.85; }

void main() {
    vec2 px = qt_TexCoord0 * size;
    vec2 p = px / cellSize;
    vec2 g = floor(p);

    // Each quad (q, q+x, q+y, q+xy) splits into triangles (q, q+x, q+y) and
    // (q+x, q+xy, q+y). The pixel belongs to the triangle whose smallest
    // signed edge distance is largest; that distance doubles as the seam test.
    vec3 A = vec3(0), B = vec3(0), C = vec3(0);
    float best = -1e9;
    for (int j = -1; j <= 1; j++) {
        for (int i = -1; i <= 1; i++) {
            vec2 q = g + vec2(i, j);
            for (int t = 0; t < 2; t++) {
                vec2 g0 = t == 0 ? q : q + vec2(1, 0);
                vec2 g1 = t == 0 ? q + vec2(1, 0) : q + vec2(1, 1);
                vec2 g2 = q + vec2(0, 1);
                vec2 t0 = vtx(g0), t1 = vtx(g1), t2 = vtx(g2);
                float area = (t1.x - t0.x) * (t2.y - t0.y) - (t1.y - t0.y) * (t2.x - t0.x);
                float sg = area >= 0.0 ? 1.0 : -1.0;
                vec2 e0 = t1 - t0, e1 = t2 - t1, e2 = t0 - t2;
                float s0 = sg * (e0.x * (p.y - t0.y) - e0.y * (p.x - t0.x)) / length(e0);
                float s1 = sg * (e1.x * (p.y - t1.y) - e1.y * (p.x - t1.x)) / length(e1);
                float s2 = sg * (e2.x * (p.y - t2.y) - e2.y * (p.x - t2.x)) / length(e2);
                float m = min(min(s0, s1), s2);
                if (m > best) {
                    best = m;
                    A = vec3(t0, vz(g0)); B = vec3(t1, vz(g1)); C = vec3(t2, vz(g2));
                }
            }
        }
    }

    vec3 n = normalize(cross(B - A, C - A));
    if (n.z < 0.0) n = -n;
    vec2 centre = (A.xy + B.xy + C.xy) / 3.0 * cellSize;
    vec2 toL = light - centre;
    float fall = clamp(1.0 - length(toL) / max(lightReach, 1.0), 0.0, 1.0);
    vec3 L = normalize(vec3(toL / max(length(toL), 1.0), 0.55));
    float lam = clamp(dot(n, L), 0.0, 1.0);
    float jitter = (h(floor(centre)) - 0.5) * 0.08;

    float v = clamp(0.35 + lam * 0.45 + jitter, 0.0, 1.0);
    float steps = floor(v * 4.0) / 3.0;
    vec4 col = mix(dark, base, clamp(steps * 1.4, 0.0, 1.0));
    col = mix(col, lit, clamp((steps - 0.66) * 2.0, 0.0, 1.0) * 0.6);
    float w = floor(fall * lam * heat * 4.0) / 4.0;
    col = mix(col, warm, w * 0.75);

    if (seam > 0.0 && best * cellSize < seam * 0.5) col = mix(col, seamCol, 0.85);
    fragColor = vec4(col.rgb, 1.0) * qt_Opacity;
}
