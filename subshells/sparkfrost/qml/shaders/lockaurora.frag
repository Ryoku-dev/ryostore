#version 440
// The aurora over the lock screen, drawn small (it is soft anyway) and laid
// into the sky and into the lake. Curtains stand on a winding line far
// overhead; the eye goes up through them, so they fold over each other.
// Light only.

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float wide;     // the screen's width for a height of 1
    float t;
    float grown;
    float bad;
    vec4 accent;
    vec4 place;     // from here to units off the clock's middle: start, span
};

float sq(float x) { return x * x; }
float hash21(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}
float noise(vec2 p) {
    vec2 i = floor(p), f = fract(p);
    vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
    return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), u.x),
               mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), u.x), u.y);
}
float fbm(vec2 p) {
    float v = 0.0, a = 0.5;
    for (int i = 0; i < 4; i++) {
        v += a * noise(p);
        p = p * 2.03 + vec2(17.1, 9.2);
        a *= 0.5;
    }
    return v;
}
// How near a place of the sky's floor is to a curtain's foot.
float curtain(vec2 p, float k) {
    vec2 w = vec2(noise(p * 0.55 + vec2(t * 0.021, k)), noise(p * 0.55 + vec2(k + 5.2, -t * 0.017))) * 2.0 - 1.0;
    p += w * 1.35;
    float n = noise(p * vec2(0.42, 0.95) + vec2(k * 3.0, t * 0.030));
    float line = abs(n - 0.5) * 2.0;
    return pow(max(0.0, 1.0 - line * 5.6), 1.7);
}

void main() {
    // v: 1 at the horizon, 0 at the top of the picture.
    float x = (qt_TexCoord0.x - 0.5) * wide, up = 1.0 - qt_TexCoord0.y;
    vec3 rd = normalize(vec3(x, 0.16 + up * 0.95, 1.0));
    vec3 c = vec3(0.0);
    vec3 low = mix(vec3(0.16, 0.95, 0.62), accent.rgb, 0.22), mid = mix(vec3(0.12, 0.62, 0.86), accent.rgb, 0.30), high = vec3(0.52, 0.28, 0.92);
    low = mix(low, vec3(0.95, 0.18, 0.22), bad);
    mid = mix(mid, vec3(0.75, 0.10, 0.25), bad);
    // Neighbours in a square of four look between each other's steps, and are
    // averaged where this is shown: no grain is left.
    vec2 cell = mod(floor(gl_FragCoord.xy), 2.0);
    float jitter = (cell.x * 2.0 + abs(cell.x - cell.y)) * 0.25 + 0.125;
    for (int i = 0; i < 56; i++) {
        float h = (float(i) + jitter) / 56.0;
        // Where the eye crosses this height.
        float d = (1.20 + h * 0.62) / rd.y;
        vec2 p = rd.xz * d;
        float veil = curtain(p, 0.0) + 0.55 * curtain(p * 0.8 + vec2(3.7, 1.9), 4.0);
        if (veil < 0.002)
            continue;
        // Fine threads in it, that run along the curtain.
        // Far ones are finer than this small picture can hold: they melt together.
        float thread = mix(1.0, 0.62 + 0.76 * noise(vec2(p.x * 58.0 + p.y * 17.0, t * 0.8 + 9.0)), smoothstep(3.6, 1.8, d));
        float fine = mix(0.5, noise(vec2(p.x * 26.0 + p.y * 7.0, t * 0.45 + 3.0)), smoothstep(6.0, 3.0, d));
        float ray = 0.16 + 1.30 * thread * noise(vec2(p.x * 8.0 + p.y * 2.6, t * 0.20)) * (0.45 + 0.9 * fine);
        float foot = smoothstep(0.0, 0.05, h) * exp(-h * 2.5);
        vec3 hue = mix(mix(low, mid, smoothstep(0.05, 0.34, h)), high, smoothstep(0.30, 0.85, h));
        c += hue * veil * ray * foot * exp(-d * 0.085);
    }
    c *= 0.33 * grown * smoothstep(0.0, 0.10, up + 0.06);
    c *= 0.72 + 0.28 * noise(vec2(x * 1.4 - t * 0.06, t * 0.11));
    // Bright, never white: a curtain keeps its colour.
    c = c / (1.0 + 0.55 * c + 0.45 * max(c.r, max(c.g, c.b)));
    // The milky way, aslant, how much of it: what draws the sky gives it colour.
    vec2 q = place.xy + qt_TexCoord0 * place.zw;
    vec2 mw = vec2(q.x * 0.86 + q.y * 0.50, -q.x * 0.50 + q.y * 0.86);
    float cloud = fbm(mw * vec2(2.6, 5.5) + 11.0);
    float lane = exp(-sq((mw.y + 0.13 + (cloud - 0.5) * 0.16) * 5.2));
    float dust = smoothstep(0.42, 0.72, fbm(mw * vec2(4.0, 9.0) + 4.0));
    fragColor = vec4(c, lane * (1.0 - 0.75 * dust) * (0.7 + 0.6 * cloud));
}
