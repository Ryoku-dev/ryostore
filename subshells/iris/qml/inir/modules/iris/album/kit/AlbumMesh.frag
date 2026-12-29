#version 440
// A cover dissolved into the air of its page: the picture read tiny, folded over itself by three slow turns, then held to
// the light the words on it need. Grain finer than a step of colour keeps it free of bands.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float drift;
    float strength;
    float day;
    float aspect;
    float open; // over glass: how much of it stays, 0 for a page of its own
    float hem;
    float bar;
    float lead;
    vec4 ground;
};
layout(binding = 1) uniform sampler2D source;

float luma(vec3 c) { return dot(c, vec3(0.2126, 0.7152, 0.0722)); }
vec2 turned(vec2 p, float a) { float s = sin(a), c = cos(a); return vec2(c * p.x - s * p.y, s * p.x + c * p.y); }

vec3 fold(vec2 p, float turn, float zoom, vec2 off) {
    vec2 q = turned(p, turn) * zoom + off;
    q += 0.12 * vec2(sin(q.y * 4.0 + drift), cos(q.x * 3.4 - drift * 0.8));
    // Mirrored past its edges: the picture never ends in a line.
    q = abs(mod(q + 1.0, 2.0) - 1.0);
    vec3 c = vec3(0.0);
    for (int i = 0; i < 5; ++i) {
        float a = 1.2566 * float(i) + 0.4;
        c += texture(source, clamp(q + 0.09 * vec2(cos(a), sin(a)), 0.03, 0.97)).rgb;
    }
    return c / 5.0;
}

void main() {
    vec2 p = (qt_TexCoord0 - 0.5) * vec2(aspect, 1.0);
    vec3 a = fold(p, 0.35 * sin(drift * 0.31), 0.72, vec2(0.5, 0.42));
    vec3 b = fold(p, 2.1 + drift * 0.11, 0.9, vec2(0.42, 0.55));
    vec3 d = fold(p, -1.3 - drift * 0.07, 0.6, vec2(0.6, 0.5));
    float w1 = smoothstep(-0.55, 0.5, p.x + 0.32 * sin(drift * 0.4 + p.y * 2.6));
    float w2 = smoothstep(-0.4, 0.55, p.y + 0.26 * cos(drift * 0.33 + p.x * 2.2));
    vec3 c = mix(mix(a, b, w1), d, w2 * 0.6);
    float l = luma(c);
    // More of its colour, less of its light.
    c = max(vec3(0.0), mix(vec3(l), c, 1.35 + 0.3 * (1.0 - day)));
    float g = luma(ground.rgb);
    // At night the cover is a light over the page: full where its head is, and back to black toward the foot.
    float hang = 1.0 - 0.7 * smoothstep(0.15, 1.0, qt_TexCoord0.y);
    float want = mix(clamp((0.11 + l * 0.62) * hang, 0.05, 0.34), clamp(g * 0.9 + l * 0.12, 0.62, 0.95), day);
    vec3 night = c * (want / max(l, 0.02));
    vec3 paper = mix(vec3(1.0), c / max(max(c.r, max(c.g, c.b)), 0.05), 0.34) * want;
    c = mix(ground.rgb, mix(night, paper, day), strength);
    float grain = fract(52.9829189 * fract(dot(gl_FragCoord.xy, vec2(0.06711056, 0.00583715)))) - 0.5;
    c += grain / 160.0;
    float alpha = open > 0.0 ? open : 1.0;
    float away = hem > 2.5 ? 1.0 - qt_TexCoord0.x : hem > 1.5 ? qt_TexCoord0.x : hem > 0.5 ? 1.0 - qt_TexCoord0.y : qt_TexCoord0.y;
    if (lead > bar) alpha *= smoothstep(bar, lead, away);
    fragColor = vec4(clamp(c, 0.0, 1.0) * alpha, alpha) * qt_Opacity;
}
