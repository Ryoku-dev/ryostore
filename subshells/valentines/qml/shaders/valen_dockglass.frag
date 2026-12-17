/* SPDX-License-Identifier: GPL-3.0-only */
#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 itemSize;
    vec2 glassSize;
    vec2 srcSize;
    vec2 srcOffset;
    float pad;
    float radius;
    float bezel;
    float thickness;
    float dispersion;
    float blurPx;
    float tintMix;
    float saturation;
    float rim;
    float grain;
    float magnify;
    vec4 tintColor;
    vec4 accentColor;
};

layout(binding = 1) uniform sampler2D src;

const int TAPS = 24;
const float GOLDEN = 2.39996323;

vec3 backdropLod(vec2 pItem, float lod)
{
    vec2 uv = (pItem + srcOffset) / max(srcSize, vec2(1.0));
    return textureLod(src, clamp(uv, vec2(0.001), vec2(0.999)), lod).rgb;
}

float ign(vec2 p)
{
    return fract(52.9829189 * fract(dot(p, vec2(0.06711056, 0.00583715))));
}

vec3 blurredDisp(vec2 pItem, vec2 disp, float disperse, float rad)
{
    float R   = max(rad, 0.5) * 1.5;
    float gap = R * sqrt(3.14159265 / float(TAPS));
    float lod = clamp(log2(max(gap, 1.0)) + 0.35, 0.0, 6.0);
    float rot = ign(gl_FragCoord.xy) * 6.2831853;
    vec3 acc  = vec3(0.0);
    float wsum = 0.0;
    for (int i = 0; i < TAPS; ++i) {
        float fi = float(i) + 0.5;
        float r  = sqrt(fi / float(TAPS));
        float a  = fi * GOLDEN + rot;
        float w  = exp(-2.2 * r * r);
        vec2  o  = vec2(cos(a), sin(a)) * r * R;
        vec3  c;
        c.r = backdropLod(pItem + o + disp * (1.0 + disperse), lod).r;
        c.g = backdropLod(pItem + o + disp,                    lod).g;
        c.b = backdropLod(pItem + o + disp * (1.0 - disperse), lod).b;
        acc  += c * w;
        wsum += w;
    }
    return acc / max(wsum, 1e-4);
}

float hash12(vec2 p)
{
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}

float roundBox(vec2 q, vec2 hs, float r)
{
    vec2 d = abs(q) - (hs - r);
    return length(max(d, 0.0)) + min(max(d.x, d.y), 0.0) - r;
}

void main()
{
    vec2 p  = qt_TexCoord0 * itemSize;
    vec2 hs = glassSize * 0.5;
    vec2 q  = p - vec2(pad) - hs;
    float r = min(radius, min(hs.x, hs.y));

    float sd  = roundBox(q, hs, r);
    float cov = clamp(0.5 - sd, 0.0, 1.0);
    if (cov <= 0.0) {
        fragColor = vec4(0.0);
        return;
    }

    float t  = max(-sd, 0.0);
    vec2 d2  = abs(q) - (hs - r);
    vec2 sg  = vec2(q.x >= 0.0 ? 1.0 : -1.0, q.y >= 0.0 ? 1.0 : -1.0);
    vec2 m   = max(d2, 0.0);
    vec2 g   = (length(m) > 1e-4) ? normalize(m) * sg
                                  : ((d2.x > d2.y) ? vec2(sg.x, 0.0) : vec2(0.0, sg.y));

    float bz    = max(bezel, 1.0) * 1.45;
    float u     = clamp(t / bz, 0.0, 1.0);
    float om    = 1.0 - u;
    float om4   = om * om * om * om;
    float slope = (om * om * om) / pow(max(1.0 - om4, 1e-3), 0.75);
    slope = min(slope, 7.0);
    vec3 n = normalize(vec3(g * slope, 1.0));

    vec3 rd   = refract(vec3(0.0, 0.0, -1.0), n, 1.0 / 1.5);
    vec2 disp = rd.xy / max(-rd.z, 0.2) * thickness * 1.38;

    vec2 ps   = vec2(p.x, (p.y - pad - hs.y) * (1.0 - magnify * 1.5) + pad + hs.y);
    float rad = blurPx * mix(0.45, 1.0, smoothstep(0.0, bz, t));

    vec3 col = blurredDisp(ps, disp, dispersion * 0.65, rad);

    float lum = dot(col, vec3(0.2126, 0.7152, 0.0722));
    col = mix(vec3(lum), col, saturation);
    float lw    = smoothstep(0.28, 0.80, lum);
    float adapt = mix(0.76, 1.30, lw);
    col = mix(col, tintColor.rgb, clamp(tintMix * adapt, 0.0, 0.86));
    col += 0.020;

    float ty = clamp((q.y + hs.y) / max(glassSize.y, 1.0), 0.0, 1.0);
    col += (1.0 - ty) * 0.036;

    float rs    = clamp(rim * 2.2, 0.0, 2.8);
    float aY    = pow(abs(g.y), 1.5);
    float wT    = smoothstep(-0.3, 0.3, -g.y);
    float lineA = 0.04 + aY * mix(0.28, 0.18, wT);
    float poolA = aY * mix(0.11, 0.06, wT);
    float kk    = (t - 0.7) / 0.55;
    float fE    = (lineA * exp(-(kk * kk)) + poolA * exp(-t / mix(3.0, 4.5, wT))) * rs;
    vec3 edgeCol = mix(vec3(1.0), clamp(accentColor.rgb * 1.2 + 0.2, 0.0, 1.0), clamp(accentColor.a, 0.0, 0.30));
    col = col * (1.0 + fE) + edgeCol * (fE * 0.12);

    float gn = hash12(gl_FragCoord.xy) + hash12(gl_FragCoord.xy * 1.7 + 17.0) - 1.0;
    col += gn * grain;
    col = clamp(col, 0.0, 1.0);

    fragColor = vec4(col * cov, cov) * qt_Opacity;
}
