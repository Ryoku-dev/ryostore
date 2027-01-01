// The modelled pieces (tools/art/frames.py) under a light that moves, shared by
// ornate.frag and tag.frag. Who includes it has `style`, a sampler `art`, and
// sets what stands here before the first look.
const vec2 SHEET = vec2(160.0, 88.0);
vec3 cold, dark, white;
vec2 lamp;
float texels;      // the sheet has five for each of its units
float heat;

struct Look { vec3 a, b, c; };
// A point of the sheet, in its own units, y up; k is how large one is here.
Look peek(vec2 q, float k) {
    vec2 uv = vec2(q.x / SHEET.x, (SHEET.y - q.y) / (SHEET.y * 3.0));
    float lod = max(0.0, log2(texels / max(k, 0.05)) - 0.35);
    Look l;
    l.a = textureLod(art, uv, lod).rgb;
    l.b = textureLod(art, uv + vec2(0.0, 1.0 / 3.0), lod).rgb;
    l.c = textureLod(art, uv + vec2(0.0, 2.0 / 3.0), lod).rgb;
    return l;
}
// The piece under the light as it stands now. along, outw: where the sheet's
// own right and up point on the screen; near: a light that passes close by.
vec4 lit(Look l, vec2 along, vec2 outw, float near, float gain) {
    float a = smoothstep(0.06, 0.94, l.b.b);
    if (a < 0.004)
        return vec4(0.0);
    vec3 A = l.a * l.a, B = l.b * l.b;
    vec2 o = -lamp * 0.9 + vec2(0.25, 0.0);
    float key = max(dot(along, lamp), 0.0) * A.r + max(-dot(along, lamp), 0.0) * A.g + max(dot(outw, lamp), 0.0) * A.b + max(-dot(outw, lamp), 0.0) * B.r;
    float back = max(dot(along, o), 0.0) * A.r + max(-dot(along, o), 0.0) * A.g + max(dot(outw, o), 0.0) * A.b + max(-dot(outw, o), 0.0) * B.r;
    float all = A.r + A.g + A.b + B.r;
    float x = (0.07 * B.g + 0.95 * key + 0.20 * back + near * (0.06 + 0.45 * all)) * gain / max(a, 0.2);
    // Silver is brighter than the night it hangs in; brass and dials are darker.
    x *= style > 2.5 && style < 3.5 ? 1.75 : style > 3.5 && style < 4.5 ? 0.66 : 1.0;
    float gem = l.c.r / max(a, 0.2), own = l.c.g / max(a, 0.2);

    // Metal: dark where nothing shines into it, then its colour, then the lamp's.
    float plain = style > 4.5 ? 0.62 : style > 2.5 && style < 3.5 ? 0.70 : 0.0;
    vec3 body = mix(cold, vec3(dot(cold, vec3(0.35, 0.5, 0.15))) * 1.15 + 0.10, plain);
    vec3 c = mix(dark * 0.10, mix(dark * 0.9, body, 0.30), smoothstep(0.02, 0.22, x));
    c = mix(c, body, smoothstep(0.18, 0.62, x));
    c = mix(c, white, smoothstep(0.62, 1.30, x));
    if (style > 1.5 && style < 2.5) {
        // Rock, with the fire's light on what faces it.
        c = mix(vec3(0.020, 0.018, 0.022), vec3(0.30, 0.27, 0.27), smoothstep(0.0, 0.55, x)) + cold * (0.10 * B.g + 0.30 * B.r);
        float burn = own * (1.0 - 0.75 * gem);
        vec3 melt = mix(dark * 0.10, dark * vec3(1.35, 0.95, 0.8), smoothstep(0.28, 0.58, heat));
        melt = mix(melt, cold * vec3(1.0, 0.72, 0.45), smoothstep(0.52, 0.76, heat));
        melt = mix(melt, mix(cold, white, 0.6), smoothstep(0.76, 0.98, heat));
        c = mix(c, melt, smoothstep(0.10, 0.80, burn) * smoothstep(0.0, 0.10, B.g + 0.02));
    }
    // Stone and ice: deep inside, their colour in the faces, white at the edges.
    vec3 g = mix(dark * 0.38, cold, smoothstep(0.04, 0.55, x + 0.22 * B.g));
    g = mix(g, white, smoothstep(0.46, 1.0, x + 0.10 * B.g) * smoothstep(0.55, 1.0, gem));
    if (style > 0.5 && style < 1.5)
        g = mix(g, mix(cold, vec3(1.0), 0.90) * (0.45 + 0.75 * smoothstep(0.0, 0.5, x + 0.3 * B.g)), smoothstep(0.60, 0.35, gem) + 0.34 * smoothstep(0.45, 0.8, heat));
    c = mix(c, g, smoothstep(0.25, 0.75, gem + step(0.5, style) * step(style, 1.5)));
    c += cold * own * gem * 0.25;
    return vec4(min(c, vec3(1.0)) * a, a * mix(1.0, 0.90, gem * step(0.5, style) * step(style, 1.5)));
}
