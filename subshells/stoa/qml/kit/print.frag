#version 440
// A photograph as print: smear, torn slices, grain, scan lines or dots, in two inks.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float mode;      // 0 photo, 1 grain, 2 scan lines, 3 dots
    float smear;     // how far from the left the picture is dragged out, 0 to 1
    float tear;      // slices knocked sideways, 0 to 1
    float seed;
    float shown;     // 0 to 1, slice by slice
    float part;      // below this height it is printed in full, above it only faintly
    float colour;    // 1 shows the picture's own colours
    vec2 size;
    vec4 crop;
    vec4 light;
    vec4 dark;
};
layout(binding = 1) uniform sampler2D source;
layout(binding = 2) uniform sampler2D wear;

float hash(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }

void main()
{
    vec2 uv = qt_TexCoord0, dot_ = uv * size;
    float fade = 1.0, bite = 0.0;
    float grain = texture(wear, fract(floor(dot_) / 768.0 + 0.0006)).g;
    if (tear > 0.0) {
        float row = floor(uv.y * 34.0 + hash(vec2(seed, 1.0)) * 5.0);
        uv.x += step(0.55, hash(vec2(row, seed))) * (hash(vec2(row, seed + 3.0)) - 0.5) * tear * 0.55;
        uv.x += (hash(vec2(floor(dot_.y / 2.0), seed)) - 0.5) * tear * 0.07;
    }
    if (smear > 0.0) {
        float e = smear * (0.88 + 0.20 * hash(vec2(floor(dot_.y / 3.0), 4.0))) ;
        float t = e - uv.x;
        if (t > 0.0) { uv.x = e - t * 0.16; fade = 1.0 - smoothstep(0.0, 1.0, t / e); bite = 0.75 * smoothstep(0.0, 0.35, t / e); }
    }
    vec4 c;
    // read first and cut after: a read inside the branch lets the card guess a far too small copy along the edge
    c = texture(source, crop.xy + uv * crop.zw) * step(0.0, uv.x) * step(uv.x, 1.0);
    vec3 own = c.a > 0.001 ? c.rgb / c.a : vec3(0.0);
    float l = dot(own, vec3(0.299, 0.587, 0.114)), a = c.a, o = l;
    if (mode < 0.5) o = l + (grain - 0.5) * 0.16 * smoothstep(0.02, 0.2, l);
    else if (mode < 1.5) o = mix(l, step(grain, pow(l, 0.92)), 0.72);
    else if (mode < 2.5) { float y = fract(dot_.y / 3.0); o = l * (0.42 + 0.9 * step(0.36, y)) + (grain - 0.5) * 0.12 * l; }
    else {
        vec2 q = mat2(0.7071, -0.7071, 0.7071, 0.7071) * dot_ / 3.4;
        float r = sqrt(l) * 0.74, w = fwidth(q.x) * 0.9;
        o = l < 0.02 ? 0.0 : 1.0 - smoothstep(r - w, r + w, length(fract(q) - 0.5));
    }
    if (bite > 0.0) { o = mix(o, step(grain, l * fade * 1.15), bite); a *= mix(1.0, step(grain, fade * 1.1), bite); }
    a *= step(hash(vec2(floor(qt_TexCoord0.y * 46.0), 9.0)), shown * 1.001);
    if (1.0 - qt_TexCoord0.y > part) o *= 0.20;
    vec3 rgb = mix(mix(dark.rgb, light.rgb, clamp(o, 0.0, 1.0)), own, colour);
    fragColor = vec4(rgb * a, a) * qt_Opacity;
}
