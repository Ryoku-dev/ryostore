// SPDX-License-Identifier: GPL-3.0-only
// Screen-space inverted hull: extrude along the smoothed normal by a fixed
// number of render pixels, so the ink line has the same weight at any depth.
void MAIN()
{
    vec4 clip = MODELVIEWPROJECTION_MATRIX * vec4(VERTEX, 1.0);
    vec3 wn = normalize(NORMAL_MATRIX * NORMAL);
    vec4 cn = VIEWPROJECTION_MATRIX * vec4(wn, 0.0);
    vec2 dir = cn.xy;
    float l = length(dir);
    dir = l > 1e-5 ? dir / l : vec2(0.0);
    clip.xy += dir * (outlinePx * 2.0 / viewport) * clip.w;
    clip.z += depthBias * clip.w;
    POSITION = clip;
}
