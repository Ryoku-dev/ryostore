#version 440
// Big type after a hundred pulls: ink missing in flakes and scratches, and slices that can be knocked sideways.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float amount;
    float tear;
    float seed;
    float shown;
    vec2 size;
};
layout(binding = 1) uniform sampler2D source;
layout(binding = 2) uniform sampler2D wear;

float hash(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }

void main()
{
    vec2 uv = qt_TexCoord0, d = uv * size;
    if (tear > 0.0) {
        float row = floor(uv.y * 22.0);
        uv.x += step(0.5, hash(vec2(row, seed))) * (hash(vec2(row, seed + 3.0)) - 0.5) * tear * 0.22;
        uv.x += (hash(vec2(floor(d.y / 2.0), seed)) - 0.5) * tear * 0.03;
    }
    vec4 c = texture(source, uv);
    float gone = texture(wear, fract((d + vec2(120.0, 60.0)) / 620.0)).r;
    c *= 1.0 - clamp(gone * amount, 0.0, 0.94);
    c *= step(hash(vec2(floor(qt_TexCoord0.y * 30.0), 5.0)), shown * 1.001);
    fragColor = c * qt_Opacity;
}
