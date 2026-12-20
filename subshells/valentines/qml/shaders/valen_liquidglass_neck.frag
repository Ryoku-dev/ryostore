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
    float shadowAmt;
    float rimTint;
    float ringW;
    float flatInner;
    vec4 tintColor;
    vec4 accentColor;
    vec4 bodyBox;
    vec4 neckBox;
    float neckRadius;
    float filletR;
};

layout(binding = 1) uniform sampler2D src;

const int TAPS = 24;
const float GOLDEN = 2.39996323;

vec4 backdropLod(vec2 pItem, float lod)
{
    vec2 uv = (pItem + srcOffset) / max(srcSize, vec2(1.0));
    return textureLod(src, clamp(uv, vec2(0.001), vec2(0.999)), lod);
}

float ign(vec2 p)
{
    return fract(52.9829189 * fract(dot(p, vec2(0.06711056, 0.00583715))));
}

vec4 blurredDisp(vec2 pItem, vec2 disp, float disperse, float rad)
{
    float R   = max(rad, 0.5) * 1.5;
    float gap = R * sqrt(3.14159265 / float(TAPS));
    float lod = clamp(log2(max(gap, 1.0)) + 0.35, 0.0, 6.0);
    float rot = ign(gl_FragCoord.xy) * 6.2831853;
    vec4 acc  = vec4(0.0);
    float wsum = 0.0;
    for (int i = 0; i < TAPS; ++i) {
        float fi = float(i) + 0.5;
        float r  = sqrt(fi / float(TAPS));
        float a  = fi * GOLDEN + rot;
        float w  = exp(-2.2 * r * r);
        vec2  o  = vec2(cos(a), sin(a)) * r * R;
        vec4  c;
        c.r = backdropLod(pItem + o + disp * (1.0 + disperse), lod).r;
        c.g = backdropLod(pItem + o + disp,                    lod).g;
        c.b = backdropLod(pItem + o + disp * (1.0 - disperse), lod).b;
        acc  += c * w;
        wsum += w;
    }
    float alpha = backdropLod(pItem, lod).a;
    return vec4(acc.rgb / max(wsum, 1e-4), alpha);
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

float sdBoxRect(vec2 p, vec4 box, float rad)
{
    vec2 hs = box.zw * 0.5;
    return roundBox(p - (box.xy + hs), hs, min(rad, min(hs.x, hs.y)));
}

float sminC(float a, float b, float k)
{
    if (k <= 0.001) return min(a, b);
    k *= 1.0 / (1.0 - sqrt(0.5));
    float h = max(k - abs(a - b), 0.0) / k;
    return min(a, b) - k * 0.5 * (1.0 + h - sqrt(1.0 - h * (h - 2.0)));
}

float sdShape(vec2 p0)
{
    float db = sdBoxRect(p0, bodyBox, radius);
    float dn = sdBoxRect(p0, neckBox, neckRadius);
    return sminC(db, dn, filletR);
}

void main()
{
    vec2 p  = qt_TexCoord0 * itemSize;
    vec2 hs = glassSize * 0.5;
    vec2 q  = p - vec2(pad) - hs;
    vec2 p0 = p - vec2(pad);
    float r = min(radius, min(bodyBox.z, bodyBox.w) * 0.5);

    bool fromBottom = (neckBox.y > bodyBox.y);
    float barLine = fromBottom ? neckBox.y : (neckBox.y + neckBox.w);
    float distFromBar = fromBottom ? (barLine - p0.y) : (p0.y - barLine);

    float db  = sdBoxRect(p0, bodyBox, radius);
    float sd  = sdShape(p0);

    float barCut = smoothstep(-3.2, -0.2, distFromBar);
    float inThroat = 1.0 - smoothstep(filletR * 1.15, filletR * 1.65, db);
    float joinMask = mix(1.0, barCut * inThroat, 1.0 - smoothstep(-0.2, 1.2, distFromBar));

    float cov = clamp(0.5 - sd, 0.0, 1.0) * joinMask;

    float sds    = sdShape(p0 - vec2(0.0, 3.0));
    float shadow = 0.28 * shadowAmt * (1.0 - smoothstep(-2.0, 9.5, sds)) * smoothstep(0.0, 8.0, distFromBar);
    if (sd > 1.0 || (cov <= 0.001 && shadow <= 0.001)) {
        fragColor = vec4(0.0, 0.0, 0.0, shadow) * qt_Opacity;
        return;
    }

    float t  = max(-sd, 0.0);
    vec2 g   = vec2(sdShape(p0 + vec2(1.0, 0.0)) - sdShape(p0 - vec2(1.0, 0.0)),
                    sdShape(p0 + vec2(0.0, 1.0)) - sdShape(p0 - vec2(0.0, 1.0)));
    g = (length(g) > 1e-4) ? normalize(g) : vec2(0.0, 1.0);

    float bz    = max(bezel, 1.0) * 1.45;
    float u     = clamp(t / bz, 0.0, 1.0);
    float om    = 1.0 - u;
    float om4   = om * om * om * om;
    float slope = (om * om * om) / pow(max(1.0 - om4, 1e-3), 0.75);
    slope = min(slope, 7.0);
    vec3 n = normalize(vec3(g * slope, 1.0));

    vec3 rd   = refract(vec3(0.0, 0.0, -1.0), n, 1.0 / 1.5);
    vec2 disp = rd.xy / max(-rd.z, 0.2) * thickness * 1.35;

    vec2 ps   = vec2(p.x, (p.y - pad - hs.y) * (1.0 - magnify * 1.5) + pad + hs.y);
    float rad = blurPx * mix(0.42, 1.0, smoothstep(0.0, bz, t));

    vec4 b4     = blurredDisp(ps, disp, dispersion * 0.65, rad);
    float aBase = clamp(b4.a, 0.0, 1.0);
    vec3 bgRgb  = aBase > 1e-3 ? (b4.rgb / aBase) : tintColor.rgb;
    vec3 col    = mix(tintColor.rgb, bgRgb, aBase);

    float lum = dot(col, vec3(0.2126, 0.7152, 0.0722));
    col = mix(vec3(lum), col, saturation);
    float brightBg = smoothstep(0.26, 0.80, lum);
    float adaptTint = clamp(tintMix * mix(0.80, 1.34, brightBg), 0.0, 0.88);
    col = mix(col, tintColor.rgb, adaptTint);
    col += 0.018;

    float ty = clamp((q.y + hs.y) / max(glassSize.y, 1.0), 0.0, 1.0);
    col += (1.0 - ty) * 0.032;
    float innerK = 1.0 - clamp(flatInner, 0.0, 1.0);
    col *= 1.0 - 0.11 * exp(-t / 6.0) * clamp(g.y, 0.0, 1.0) * innerK;
    col *= 1.0 - 0.09 * exp(-t / (bz * 0.45)) * innerK;

    vec3 baseRim = mix(vec3(0.97, 0.98, 1.0), clamp(col * 1.55 + 0.14, 0.0, 1.0), rimTint);
    vec3 rimCol  = mix(baseRim, clamp(accentColor.rgb * 1.15 + 0.12, 0.0, 1.0), clamp(accentColor.a, 0.0, 0.35));

    vec2  L      = normalize(vec2(-0.55, -0.83));
    float facing = dot(g, L);
    float spec   = pow(max(facing, 0.0), 1.55) + 0.58 * pow(max(-facing, 0.0), 2.15);
    float hair   = exp(-t / 1.15);
    float wide   = exp(-t / 5.2);
    float edgeHi = (hair * (0.20 + 0.82 * spec) + wide * 0.11 * (0.30 + spec)) * rim;
    col += edgeHi * rimCol;

    float mx  = (t - bz * 0.48) / (bz * 0.22 + 1.0);
    float men = exp(-mx * mx);
    col += men * 0.075 * (0.35 + spec) * rim * rimCol;

    if (ringW > 0.0) {
        float ring = 1.0 - smoothstep(ringW * 0.5, ringW * 0.5 + 1.0, t);
        col = mix(col, rimCol, ring * (0.50 + 0.38 * clamp(facing * 0.5 + 0.5, 0.0, 1.0)));
    } else if (ringW < 0.0) {
        float rw   = -ringW;
        float ring = 1.0 - smoothstep(rw * 0.5, rw * 0.5 + 1.0, t);
        float glow = exp(-t / (rw * 2.2)) * 0.28;
        float fall = max(r * 3.0, 26.0);
        float wTR  = pow(clamp(1.0 - length(q - vec2( hs.x, -hs.y)) / fall, 0.0, 1.0), 1.2);
        float wBL  = pow(clamp(1.0 - length(q - vec2(-hs.x,  hs.y)) / fall, 0.0, 1.0), 1.2);
        float cw   = 1.0 - max(wTR, wBL);
        vec3  ringCol = mix(clamp(col * 2.0 + 0.18, 0.0, 1.0), rimCol, 0.35);
        col = mix(col, ringCol, clamp((ring + glow) * cw, 0.0, 1.0) * 0.90);
    }

    float gn = hash12(gl_FragCoord.xy) + hash12(gl_FragCoord.xy * 1.7 + 17.0) - 1.0;
    col += gn * grain;
    col = clamp(col, 0.0, 1.0);

    float outA = cov + (1.0 - cov) * shadow;
    vec3 outRgb = col * cov;
    fragColor = vec4(outRgb, outA) * qt_Opacity;
}
