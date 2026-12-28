#version 440
// Small moving pictures for TPicture to write in cells: one point is half a cell across and a quarter of one down. They go
// from the ground to the ink, so a light desktop gets them drawn on paper.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float scene;      // 0 rain, 1 fire, 2 stars, 3 plasma, 4 ring, 5 globe, 6 lava, 7 sea, 8 the moon at `time` of its month
    float time;
    vec2 box;
    float tall;       // a point's height against its width
    vec4 back;
    vec4 ink;
    vec4 light;
    vec4 red;
    vec4 yellow;
    vec4 blue;
    vec4 cyan;
};

float hash(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float noise(vec2 p) {
    vec2 i = floor(p), f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
float cloud(vec2 p) { return noise(p) * 0.5 + noise(p * 2.03 + 7.1) * 0.27 + noise(p * 4.1 + 3.7) * 0.15 + noise(p * 8.3) * 0.08; }
mat2 turn(float a) { float c = cos(a), s = sin(a); return mat2(c, -s, s, c); }
vec3 ramp(float t, vec3 low, vec3 high) {
    t = clamp(t, 0.0, 1.0) * 3.0;
    return t < 1.0 ? mix(back.rgb, low, t) : t < 2.0 ? mix(low, high, t - 1.0) : mix(high, light.rgb, (t - 2.0) * 0.8);
}

void main() {
    vec2 px = floor(qt_TexCoord0 * box) + 0.5;
    vec2 room = box * vec2(1.0, tall);
    vec2 p = (px - box * 0.5) * vec2(1.0, tall) / min(room.x, room.y) * 2.0;   // -1..1 on the short side
    vec3 col = back.rgb;

    if (scene < 0.5) {
        vec2 at = floor(px / vec2(2.0, 4.0));
        float rows = ceil(box.y / 4.0);
        float lane = hash(vec2(at.x, 3.0));
        float length_ = mix(6.0, 20.0, hash(vec2(at.x, 7.0)));
        float span = rows + length_ + lane * 14.0;
        float behind = mod(floor(time * mix(5.0, 15.0, hash(vec2(at.x, 11.0))) + lane * span) - at.y, span);
        if (behind < length_) {
            float trail = 1.0 - behind / length_;
            float grain_ = 0.55 + 0.45 * hash(at + floor(time * 3.0 + lane * 5.0));
            col = behind < 1.0 ? light.rgb : mix(back.rgb, ink.rgb, trail * grain_ * step(0.25, hash(px + floor(time * 4.0))));
        }
    } else if (scene < 1.5) {
        vec2 q = vec2(px.x / 26.0, px.y / 34.0 + time * 1.5);
        float up = 1.0 - px.y / box.y;
        float heat = cloud(q + vec2(cloud(q * 1.7 + time * 0.4) * 1.2, 0.0));
        heat = heat * 1.75 - up * 1.35 + 0.12;
        col = ramp(heat, red.rgb, yellow.rgb);
    } else if (scene < 2.5) {
        for (int i = 0; i < 5; i++) {
            float depth = fract(time * 0.09 + float(i) * 0.2);
            vec2 q = p * mix(9.0, 0.5, depth) + float(i) * 17.3;
            vec2 id = floor(q);
            vec2 off = vec2(hash(id), hash(id + 5.1)) * 0.7 + 0.15;
            float near = length(fract(q) - off) / mix(9.0, 0.5, depth) * min(box.x, box.y) * 0.5;
            float lit = step(0.62, hash(id + 9.7)) * step(near, mix(0.5, 1.5, depth)) * smoothstep(0.0, 0.35, depth) * smoothstep(1.0, 0.92, depth);
            col = mix(col, hash(id + 2.3) > 0.75 ? ink.rgb : light.rgb, lit);
        }
    } else if (scene < 3.5) {
        float v = sin(p.x * 3.0 + time) + sin(p.y * 4.0 - time * 0.8) + sin((p.x + p.y) * 2.6 + time * 0.6) + sin(length(p + vec2(sin(time * 0.4), cos(time * 0.3))) * 6.0 - time);
        v = v * 0.125 + 0.5;
        float band = floor(v * 9.0) / 9.0;
        col = band < 0.33 ? mix(back.rgb, blue.rgb, band * 2.4) : band < 0.66 ? mix(blue.rgb, ink.rgb, (band - 0.33) * 3.0) : mix(ink.rgb, light.rgb, (band - 0.66) * 1.6);
    } else if (scene < 4.5) {
        // A ring, marched.
        vec3 eye = vec3(0.0, 0.0, -3.2);
        vec3 ray = normalize(vec3(p * 0.62, 1.0));
        float gone = 0.0;
        mat2 a = turn(time * 0.8), b = turn(time * 0.5);
        for (int i = 0; i < 40; i++) {
            vec3 q = eye + ray * gone;
            q.yz *= a; q.xy *= b;
            float d = length(vec2(length(q.xz) - 1.0, q.y)) - 0.46;
            if (d < 0.004) {
                vec3 n = normalize(q - vec3(normalize(q.xz).x, 0.0, normalize(q.xz).y));
                vec3 lamp = normalize(vec3(0.5, -0.8, -0.7));
                lamp.yz *= a; lamp.xy *= b;
                float l = max(0.0, dot(n, lamp));
                col = ramp(0.1 + l * l * 0.9, ink.rgb * 0.75 + back.rgb * 0.25, ink.rgb);
                break;
            }
            gone += d;
            if (gone > 6.0) break;
        }
    } else if (scene < 5.5) {
        float r = length(p) / 0.86;
        if (r < 1.0) {
            vec3 n = vec3(p / 0.86, sqrt(1.0 - r * r));
            n.xy *= turn(0.38);
            float around = atan(n.x, n.z) + time * 0.35;
            vec2 q = vec2(around * 1.55, n.y * 2.3);
            // The seam where the turn closes is hidden by walking the noise around a circle.
            float land = cloud(vec2(cos(around), sin(around)) * 1.5 + n.y * vec2(1.9, -1.3) + 11.0);
            float day = clamp(n.z * 0.75 + n.x * 0.55 - n.y * 0.2 + 0.12, 0.0, 1.0);
            col = land > 0.51 ? mix(back.rgb, ink.rgb, 0.25 + 0.75 * day) : mix(back.rgb, blue.rgb, 0.12 + 0.4 * day);
            if (abs(n.y) > 0.88) col = mix(back.rgb, light.rgb, 0.3 + 0.7 * day);
        } else if (hash(px) > 0.994) col = mix(back.rgb, light.rgb, 0.3 + 0.5 * hash(px + 3.0) * abs(sin(time * 0.7 + hash(px + 1.0) * 6.28)));
    } else if (scene < 6.5) {
        float sum = 0.0;
        vec2 wide = room / min(room.x, room.y);
        for (int i = 0; i < 9; i++) {
            float s = float(i);
            vec2 at = vec2(sin(time * (0.13 + 0.05 * hash(vec2(s, 1.0))) + s * 2.4) * 0.8, sin(time * (0.21 + 0.11 * hash(vec2(s, 2.0))) + s * 1.7)) * wide;
            sum += (0.05 + 0.07 * hash(vec2(s, 4.0))) / max(0.004, dot(p - at, p - at));
        }
        sum += 0.35 * exp(-(wide.y - p.y) * 5.0) + 0.35 * exp(-(wide.y + p.y) * 5.0);
        float body = smoothstep(0.75, 0.85, sum);
        col = mix(back.rgb, mix(red.rgb, yellow.rgb, clamp((sum - 0.8) * 0.35, 0.0, 1.0)), body);
    } else if (scene > 7.5) {
        float r = length(p) / 0.9;
        if (r < 1.0) {
            vec3 n = vec3(p / 0.9, sqrt(1.0 - r * r));
            float turned = time * 6.2832;
            float day = dot(n, vec3(sin(turned), 0.0, -cos(turned)));
            float worn = cloud(n.xy * 2.6 + 4.0) * 0.55 + 0.45 * smoothstep(0.35, 0.6, cloud(n.xy * 1.3 + 9.0));
            col = mix(back.rgb, ink.rgb, day > 0.0 ? 0.35 + 0.65 * worn : 0.1);
        }
    } else {
        float across = px.x / box.y;
        float down = px.y / box.y;
        vec2 moon = vec2(box.x / box.y * 0.74, 0.24);
        float disc = length(vec2(across, down) - moon);
        if (disc < 0.11) col = mix(back.rgb, light.rgb, 0.9);
        else if (hash(px * 1.3) > 0.993 && down < 0.5) col = mix(back.rgb, light.rgb, 0.2 + 0.6 * abs(sin(time * 0.5 + hash(px) * 6.28)));
        for (int i = 0; i < 5; i++) {
            float s = float(i);
            float line = 0.5 + s * 0.1 + 0.028 * sin(across * (7.0 - s) + time * (0.5 + s * 0.22) + s * 1.9) + 0.012 * sin(across * 17.0 - time * (0.9 + s * 0.1) + s);
            if (down > line) {
                col = mix(back.rgb, mix(blue.rgb, cyan.rgb, s * 0.25), 0.22 + s * 0.13);
                if (down < line + 1.6 / box.y) col = mix(col, light.rgb, 0.5);
                if (abs(across - moon.x) < 0.05 + s * 0.016 && hash(floor(vec2(px.x * 0.25, px.y)) + floor(time * 2.0)) > 0.72) col = mix(col, light.rgb, 0.6);
            }
        }
    }
    fragColor = vec4(col, 1.0) * qt_Opacity;
}
