#version 440
// One figure of the desktop clock as it changes. Ice: the old one splits into
// splinters that drift off, the new one freezes from its foot up. Ink: a cut
// parts the old one, and the new one soaks in, red before it dries. Either may
// be empty. Drawn only while it turns. Premultiplied.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;
    float k;        // 0..1
    float kind;     // 0 ice, 1 ink
    float seed;
    vec4 accent;
};
layout(binding = 1) uniform sampler2D was;
layout(binding = 2) uniform sampler2D now;

float hash1(vec2 p) {
    vec3 q = fract(vec3(p.xyx) * 0.1031);
    q += dot(q, q.yzx + 33.33);
    return fract((q.x + q.y) * q.z);
}
float noise(vec2 p) {
    vec2 i = floor(p), f = fract(p), u = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash1(i), hash1(i + vec2(1.0, 0.0)), u.x), mix(hash1(i + vec2(0.0, 1.0)), hash1(i + vec2(1.0, 1.0)), u.x), u.y);
}
float ease(float a, float b, float x) { x = clamp((x - a) / (b - a), 0.0, 1.0); return x * x * (3.0 - 2.0 * x); }
vec4 pick(sampler2D s, vec2 px) {
    vec2 q = px / size;
    return q.x < 0.0 || q.y < 0.0 || q.x > 1.0 || q.y > 1.0 ? vec4(0.0) : texture(s, q);
}

void main() {
    vec2 px = qt_TexCoord0 * size;
    vec4 c;
    if (kind < 0.5) {
        // Splinters, taller than wide.
        vec2 g = px / (size.y * vec2(0.075, 0.13)) + seed, id = vec2(0.0);
        float near = 9.0, next = 9.0;
        for (int y = -1; y < 2; y++) for (int x = -1; x < 2; x++) {
            vec2 n = floor(g) + vec2(x, y), at = n + 0.15 + 0.7 * vec2(hash1(n + 3.0), hash1(n + 17.0));
            float d = length(g - at);
            if (d < near) { next = near; near = d; id = n; } else next = min(next, d);
        }
        float h = hash1(id + 41.0), foot = clamp(1.25 - 1.5 * qt_TexCoord0.y, 0.0, 1.0), th = 0.10 + 0.56 * foot + 0.16 * h, w = k * 1.25;
        float go = ease(0.0, 0.30, w - th * 0.85), come = ease(0.0, 0.16, w - th - 0.12), near_ = (w - th - 0.12) / 0.10, front = exp(-near_ * near_);
        vec4 a = pick(was, px - vec2((h - 0.5) * 26.0, -22.0 * (0.4 + h)) * go * go) * (1.0 - go), b = pick(now, px) * come;
        float body = max(max(a.a, b.a), max(pick(now, px).a, pick(was, px).a) * front);
        c = a + b * (1.0 - a.a);
        vec3 cold = mix(accent.rgb, vec3(1.0), 0.45);
        float edge = 1.0 - smoothstep(0.0, 0.16, next - near);
        c.rgb += cold * body * front * (0.55 + 0.9 * edge) + cold * a.a * edge * ease(0.0, 0.10, go) * 0.8;
        c.a = clamp(max(c.a, body * front * 0.8), 0.0, 1.0);
    } else {
        vec2 mid = size * vec2(0.5, 0.52), dir = normalize(vec2(0.62, -0.78)), side_ = vec2(-dir.y, dir.x);
        float off = dot(px - mid, side_), s = off < 0.0 ? -1.0 : 1.0, part_ = ease(0.08, 0.62, k);
        vec2 slid = px - (dir * s * 24.0 + side_ * s * 7.0) * part_;
        vec4 a = pick(was, slid) * step(0.0, dot(slid - mid, side_) * s) * (1.0 - ease(0.26, 0.60, k));
        // The blade's light, gone at once.
        float along = dot(px - mid, dir) / (size.y * 0.52), head = mix(-1.3, 1.3, ease(0.0, 0.20, k));
        float cut = exp(-abs(off) / 1.1) * step(along, head) * exp(-max(head - along, 0.0) * 1.2) * (1.0 - ease(0.14, 0.34, k)) * (1.0 - smoothstep(0.75, 1.05, abs(along)));
        cut *= step(0.004, texture(was, vec2(0.5, 0.5)).a + textureLod(was, vec2(0.5, 0.35), 0.0).a + textureLod(was, vec2(0.3, 0.5), 0.0).a + textureLod(was, vec2(0.7, 0.5), 0.0).a + textureLod(was, vec2(0.5, 0.7), 0.0).a + textureLod(was, vec2(0.62, 0.62), 0.0).a);
        float soak = 0.5 * noise(px * 0.10 + seed) + 0.3 * noise(px * 0.31 + seed) + 0.35 * qt_TexCoord0.y;
        float wet = k * 1.75 - 0.42 - soak * 0.80, come = ease(0.0, 0.10, wet), dry = ease(0.12, 0.62, wet);
        vec4 b = pick(now, px) * come;
        b.rgb = mix(accent.rgb * b.a, b.rgb, dry);
        c = a + b * (1.0 - a.a);
        c.rgb = c.rgb * (1.0 - cut) + mix(accent.rgb, vec3(1.0), 0.75) * cut;
        c.a = max(c.a, cut);
    }
    fragColor = c * qt_Opacity;
}
