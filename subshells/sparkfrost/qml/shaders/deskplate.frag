#version 440
#extension GL_GOOGLE_include_directive : require
// The clock on the desktop, "Plate": the dock's sister, with the week on a
// line. Over it the aurora rises past the edge, or a gate's lintel lies.
#include "deskclock.glsl"

void main() {
    vec2 px = qt_TexCoord0 * size, p = px - vec2(268.0, 160.0);
    o = vec4(0.0);
    const vec2 h = vec2(236.0, 96.0);
    float ax = abs(p.x), ay = abs(p.y);
    float d = max(max(ax - h.x, ay - h.y), (ax + ay - (h.x + h.y - 22.0)) * 0.7071), body = in_(max(d, ax - (h.x + 2.0) * part(0.0, 0.42)));
    vec2 q = (p - vec2(0.0, -20.0)) / vec2(142.0, 60.0);
    float calm = 1.0 - 0.82 * exp(-pow(dot(q, q), 2.0));
    if (ink < 0.5) {
        // What rises over the upper edge.
        float side = 1.0 - smoothstep(h.x * 0.62, h.x - 14.0, ax);
        if (p.y < -h.y + 2.0) glow((curtain(p, -h.y + 3.0, 58.0, 2.0, 0.9) + 0.5 * curtain(p * vec2(0.7, 1.0), -h.y + 3.0, 70.0, 2.0, 2.6)) * side * part(0.40, 0.95) * (1.0 + 2.0 * wave(ax, 330.0)) * clear() * smoothstep(0.0, 14.0, px.y));
        if (body > 0.0) lay(lake(p, 72.0, 172.0, calm, vec2(4.0, 34.0), 0.0), body * 0.95);
    } else if (body > 0.0) {
        lay(mix(deep.rgb + accent.rgb * 0.045, deep.rgb, clamp(0.5 + p.y / 184.0, 0.0, 1.0)), body * 0.96);
        sea(p, 72.0, 76.0, 230.0, body, 0.50);
    }
    // The week keeps a ground of its own.
    vec2 w = (p - vec2(0.0, 44.0)) / vec2(150.0, 24.0);
    if (body > 0.0) {
        lay(deep.rgb, 0.42 * exp(-pow(dot(w, w), 1.5)) * body);
        vec2 b = (vec2(ax, p.y) - vec2(170.0, -42.0)) / vec2(62.0, 36.0);
        falling(px, body * calm * (1.0 - 0.85 * exp(-dot(w, w))) * (1.0 - 0.9 * exp(-pow(dot(b, b), 1.5))));
    }
    float drawn = in_(ax - (h.x + 2.0) * part(0.0, 0.42)), edge = abs(ax - (h.x + 2.0) * part(0.0, 0.42)), opens = (1.0 - part(0.32, 0.46)) * min(1.0, roll * 12.0);
    lay(bone.rgb, line(d + 1.0, 1.4) * 0.78 * drawn);
    lay(gold.rgb, line(d + 7.0, 1.0) * 0.55 * drawn);
    // The two edges it opens by, and the second along its foot.
    glow(mix(accent.rgb, vec3(1.0), 0.4) * opens * exp(-edge / 3.0) * in_(ay - h.y + 1.0));
    glow(mix(gold.rgb, vec3(1.0), 0.35) * part(0.75, 1.0) * exp(-abs(p.y - h.y + 7.0) / 1.8) * exp(-abs(p.x + 210.0 - 7.0 * second) / 13.0) * body);
    if (ink > 0.5) {
        float reach = sq(ax / h.x), lift = 13.0 * pow(ax / h.x, 3.2), y = p.y + h.y + 3.0 + lift + 26.0 * (1.0 - part(0.40, 0.70)), th = 7.0 + 5.0 * reach;
        lay(accent.rgb * 0.55, in_(max(abs(ax - h.x + 46.0) - 6.0, max(-y - 2.0, p.y + h.y + 1.0))) * part(0.35, 0.55));
        float beam = in_(max(max(y, -y - th), ax - h.x - 14.0 + 0.5 * y));
        lay(accent.rgb * mix(0.94, 0.52, smoothstep(-2.6, -1.8, y)), beam * part(0.40, 0.55));
        float cap = y + th, hat = 5.0 + 2.0 * reach;
        lay(mix(deep.rgb + 0.15, deep.rgb + 0.04, clamp((cap + 5.0) / 5.0, 0.0, 1.0)), in_(max(max(cap, -cap - hat), ax - h.x - 20.0 + 0.6 * cap)) * part(0.40, 0.55));
        lay(gold.rgb, line(cap + 0.3, 1.1) * in_(ax - h.x - 15.0) * part(0.40, 0.55));
        // Snow lies on it while it snows.
        float deepSnow = 8.0 * air.z * (0.45 + 0.8 * eNoise(vec2(p.x * 0.045, 3.0)) + 0.2 * eNoise(vec2(p.x * 0.17, 8.0))) * (1.0 - smoothstep(h.x - 14.0, h.x + 20.0, ax));
        float top = cap + hat;
        if (deepSnow > 0.2) lay(mix(vec3(1.0), vec3(0.70, 0.78, 0.86), clamp((top + 1.0) / 3.0, 0.0, 1.0)), in_(max(top - 1.0, -top - deepSnow)) * part(0.65, 0.95));
    }
    // ── The week
    vec2 s = p - vec2(0.0, 32.0);
    float i = clamp(floor(s.x / 38.0 + 3.5), 0.0, 6.0), at = (day * part(0.35, 0.85) - 3.0) * 38.0;
    vec2 e = s - vec2((i - 3.0) * 38.0, 0.0);
    lay(gold.rgb, line(s.y, 1.2) * in_(abs(s.x) - 114.0 * part(0.25, 0.60)) * step(7.0, abs(e.x)) * mix(1.0, 0.5, step(at, s.x)));
    glow(mix(gold.rgb, vec3(1.0), 0.4) * wave(abs(s.x - at), 230.0) * exp(-abs(s.y) / 4.0) * step(abs(s.x), 114.0));
    if (abs(e.x + (i - 3.0) * 38.0 - at) > 16.0 || abs(i - day) > 0.5) {
        float g = gem(e, 5.0 * part(0.25 + 0.05 * abs(i - 3.0), 0.45 + 0.05 * abs(i - 3.0)) + 0.01);
        lay(deep.rgb, in_(g));
        lay(mix(bone.rgb, gold.rgb, 0.4), line(g, 1.1) * mix(1.0, 0.65, step(day, i)));
    }
    s.x -= at;
    if (dot(s, s) < 500.0) stand(s, 12.0 * part(0.30, 0.45));
    fragColor = o * qt_Opacity * min(1.0, roll * 12.0);
}
