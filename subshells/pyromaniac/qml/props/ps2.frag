// SPDX-License-Identifier: GPL-3.0-only
// One warm point light (the flame), one dim key from the camera side and a
// cold-ish ambient, summed and posterised to four steps. Vertex colours are
// the albedo; `glow` adds the emissive colour on top (cigarette tip).
VARYING vec3 vWorld;
VARYING vec3 vNormal;
VARYING vec4 vColor;

void MAIN()
{
    vec3 n = normalize(vNormal);
    vec3 toL = lightPos - vWorld;
    float d = max(length(toL), 0.001);
    float lam = max(dot(n, toL / d), 0.0);
    float att = clamp(1.0 - d / lightRange, 0.0, 1.0);
    float warm = lam * att * att * lightPower;
    float key = max(dot(n, normalize(keyDir)), 0.0) * keyPower;
    float l = ambient + key + warm;
    l = floor(l * steps + 0.5) / steps;
    float w = floor(clamp(warm * 1.6, 0.0, 1.0) * steps + 0.5) / steps;
    vec3 tintW = mix(vec3(1.0), lightColor.rgb * 1.25, w * 0.85);
    vec3 col = vColor.rgb * l * tintW + emissive.rgb * glow;
    FRAGCOLOR = vec4(clamp(col, 0.0, 1.0), 1.0);
}
