// What the three clocks on the desktop share (deskdial, deskday, deskplate):
// the marks of the bar's clock drawn large, and what the hour, the season and
// the weather do around them. Two editions: `ink` 0 is a night sky with the
// aurora, 1 the engraved sun over the sea. Every colour is given, so a theme
// or a wallpaper paints all of it. Lengths are px of the item, `fine` of the
// screen's in one. Premultiplied.

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float ink;
    vec2 size;
    vec4 accent;
    vec4 gold;
    vec4 bone;      // lines and the unlit
    vec4 deep;      // the ground
    vec4 low;       // the aurora's foot
    vec4 high;      // and its heads
    vec4 season;    // spring, summer, autumn, winter
    vec4 air;       // cloud, rain, snow, storm
    vec2 up;        // sun, moon: 0 set, 1 risen
    vec2 span;      // sunrise, sunset, 0..1 of the day
    float fog;
    float gone;     // the way the wind has gone
    float t;
    float minute;   // 0..60
    float now;      // 0..1 of the day
    float day;      // the plate: which of the seven
    float roll;     // 0..1, it has come: even, each thing takes its own part
    float fine;
    float beat;     // 0..1 as a minute turns, 1 at rest
    float second;   // 0..60
};

#include "engrave.glsl"
#include "flora.glsl"

vec4 o;
// 0..1: the disc of the Ryoku edition is the moon, not the sun.
float moonly = 0.0;
void lay(vec3 c, float a) { a = clamp(a, 0.0, 1.0); o = vec4(c * a, a) + o * (1.0 - a); }
void glow(vec3 c) { o.rgb += c; o.a = clamp(max(o.a, max(c.r, max(c.g, c.b))), 0.0, 1.0); }
float in_(float d) { return clamp(0.5 - d * fine, 0.0, 1.0); }
float line(float d, float w) { return clamp((w * 0.5 - abs(d)) * fine + 0.5, 0.0, 1.0); }
float sq(float x) { return x * x; }
// What of the coming falls to one thing.
float part(float a, float b) { float x = clamp((roll - a) / (b - a), 0.0, 1.0); return x * x * (3.0 - 2.0 * x); }
// The light a new minute sends out: `d` px from where it starts.
float wave(float d, float reach) { return beat < 1.0 ? exp(-sq((d - beat * reach) / (14.0 + 34.0 * beat))) * (1.0 - beat) : 0.0; }
float jump() { return sin(3.14159 * clamp(beat * 2.6, 0.0, 1.0)); }
// The second runs over the minutes' marks, a few glowing behind it.
float spark(float m) { return exp(-mod(second - m, 60.0) * 0.75) * part(0.75, 1.0); }
float gem(vec2 p, float r) { return (abs(p.x) + abs(p.y) - r) * 0.7071; }

void star(vec2 p, float r) {
    vec2 q = abs(p) / r;
    glow(gold.rgb * (0.50 * exp(-dot(p, p) / (r * r * 0.5)) + 0.11 * exp(-dot(p, p) / (r * r * 3.0))));
    float facet = (p.x * p.y > 0.0 ? 0.74 : 1.05) + (p.y < 0.0 ? 0.12 : -0.06);
    lay(mix(gold.rgb * 1.05, vec3(1.0, 0.97, 0.88), exp(-length(p) / (r * 0.32))) * facet, in_((pow(q.x, 0.58) + pow(q.y, 0.58) - 1.0) * r * 0.5));
}
void crescentMoon(vec2 p, float r) {
    float d = length(p);
    glow(bone.rgb * 0.22 * exp(-max(d - r, 0.0) / (r * 0.6)));
    lay(mix(bone.rgb, vec3(1.0, 0.98, 0.93), 0.5) * (0.88 + 0.12 * eNoise(p * 0.5)), in_(max(d - r, r * 0.86 - length(p - vec2(r * 0.56, -r * 0.22)))));
}
// Where the hour is now: the bar's own star, the moon after sunset.
void stand(vec2 p, float r) {
    if (r < 0.5) return;
    r *= 1.0 + 0.20 * jump();
    glow(gold.rgb * 0.5 * jump() * exp(-max(length(p) - r, 0.0) / 9.0));
    lay(deep.rgb, in_(length(p) - r));
    lay(gold.rgb, line(length(p) - r, 1.2));
    if (up.x > 0.5) star(p, r * 0.76); else crescentMoon(p, r * 0.46);
}

// One curtain of the aurora: it hangs in folds, rays stand in it, brightest at
// its hem and where it turns. `foot` px down, `tall` px, `loose` how far the
// hem wanders.
vec3 curtain(vec2 p, float foot, float tall, float loose, float seed) {
    float x = p.x / 100.0 + seed * 3.7;
    float bend = 0.52 * sin(x * 1.25 + t * 0.050 + seed) + 0.30 * sin(x * 2.7 - t * 0.071 + seed * 2.0) + 0.36 * (eNoise(vec2(x * 1.6, t * 0.04 + seed)) - 0.5);
    float turnX = 0.65 * cos(x * 1.25 + t * 0.050 + seed) + 0.81 * cos(x * 2.7 - t * 0.071 + seed * 2.0);
    float h = (foot + bend * loose - p.y) / tall;
    if (h < -0.12 || h > 1.6) return vec3(0.0);
    float along = x * 7.0 + bend * 3.4;
    float ray = 0.55 * eNoise(vec2(along, t * 0.10 + seed * 5.0)) + 0.45 * eNoise(vec2(along * 2.9, t * 0.17 + seed));
    ray = 0.22 + 1.25 * ray * ray + 0.35 * exp(-turnX * turnX * 5.0);
    float len = 0.42 + 0.62 * eNoise(vec2(along * 0.42, seed * 9.0 + t * 0.03));
    float body = smoothstep(-0.07, 0.015, h) * exp(-max(h, 0.0) * 2.5 / len) * (1.0 - smoothstep(0.9, 1.6, h));
    float hem = exp(-abs(h - 0.02) * 24.0);
    vec3 c = mix(low.rgb, high.rgb, smoothstep(0.10, 0.62, h / (len + 0.35)));
    return (c * body * 0.95 + mix(low.rgb, vec3(1.0), 0.40) * hem * 0.42) * ray;
}
// How much of the sky the weather leaves to be seen.
float clear() { return (1.0 - 0.32 * air.x) * (1.0 - 0.35 * fog); }

vec3 stars(vec2 p) {
    vec2 id = floor(p / 15.0);
    float h = eHash(id + 50.0);
    if (h > 0.42) return vec3(0.0);
    vec2 e = abs(p - (id + 0.2 + 0.6 * vec2(eHash(id + 3.0), eHash(id + 7.0))) * 15.0);
    float big = step(h, 0.035), tw = 0.60 + 0.40 * sin(t * (0.5 + h * 5.0) + h * 90.0);
    return mix(bone.rgb, vec3(1.0), 0.5) * tw * (exp(-dot(e, e) * 2.2) * (0.35 + 0.65 * big) + big * 0.5 * exp(-min(e.x, e.y) * 3.0) * exp(-max(e.x, e.y) * 0.7));
}
float peaks(float x, float seed, float step_) {
    float u = x / step_ + seed * 17.0;
    return abs(eNoise(vec2(u, seed)) - 0.5) * 1.3 + 0.35 * eNoise(vec2(u * 2.7, seed + 4.0)) + 0.12 * eNoise(vec2(u * 8.0, seed + 9.0));
}
// The Frost edition's place: night over a lake between mountains, the shore at
// `shore` px. What stands above it is seen again in the water.
// `arch` bends the aurora over what is written, down on either side of it.
vec3 lake(vec2 p, float shore, float sky, float calm, vec2 hem, float arch) {
    float under = step(shore, p.y), gap = abs(p.y - shore);
    float ripple = under * (eNoise(vec2(p.x * 0.05, p.y * 0.55 - t * 0.5)) - 0.5);
    vec2 q = vec2(p.x + ripple * (4.0 + gap * 0.25), shore - gap * mix(1.0, 1.9, under));
    float y = clamp((shore - q.y) / sky, 0.0, 1.0);
    float dusk = up.x * (1.0 - up.x) * 4.0;
    vec3 c = mix(deep.rgb * 1.9 + accent.rgb * (0.035 + 0.20 * up.x), deep.rgb * 0.75, y);
    c += gold.rgb * (0.10 * up.x + 0.22 * dusk) * exp(-sq(q.x / (sky * 0.62))) * exp(-y * 5.0);
    c = mix(c, vec3(dot(c, vec3(0.33))) * 1.25 + accent.rgb * 0.02, 0.6 * air.x);
    c += stars(q) * (1.0 - 0.75 * up.x) * (1.0 - air.x) * step(0.10, y) * calm;
    float bow = arch * sq(q.x / (sky * 0.6));
    // It grows out of its hem, and a new minute runs through it.
    float grown = part(0.30, 0.95), lift = 0.25 + 0.75 * grown;
    vec3 a = curtain(q, hem.x + bow, sky * 0.62 * lift, sky * 0.12, 0.3) + 0.55 * curtain(q * vec2(0.8, 1.0), hem.y + bow, sky * 0.40 * lift, sky * 0.08, 1.7);
    c += a * clear() * (1.0 - 0.15 * up.x) * calm * grown * (1.0 + 2.2 * wave(abs(q.x), sky * 1.5));
    // Clouds, thin banks lit from under by the aurora.
    float bank = smoothstep(0.52, 0.86, eNoise(vec2(q.x * 0.012 - gone * 0.05 - t * 0.006, q.y * 0.050)) * 0.7 + 0.3 * eNoise(vec2(q.x * 0.040 - gone * 0.09, q.y * 0.12)) + 0.22 * air.x);
    c = mix(c, deep.rgb * 2.2 + low.rgb * 0.07 + 0.03, bank * air.x * 0.55);
    float far = shore - (6.0 + 0.20 * sky * peaks(q.x, 1.0, 62.0)), near = shore - (1.0 + 0.13 * sky * peaks(q.x, 2.0, 38.0) * smoothstep(0.0, 1.0, abs(q.x) / (sky * 0.75)));
    // The aurora lies on the snow of the far ones.
    float ridge = in_(far - q.y);
    vec3 rock = deep.rgb * 1.5 + mix(low.rgb, bone.rgb, 0.35) * (0.04 + 0.30 * exp(-(q.y - far) / 5.0) * (0.35 + 0.65 * eNoise(vec2(q.x * 0.33, q.y * 0.16))));
    c = mix(c, rock, ridge);
    c = mix(c, deep.rgb * 0.55, in_(near - q.y));
    c = mix(c, c * 0.62 + deep.rgb * 0.35 + low.rgb * 0.045 * smoothstep(0.25, 0.5, ripple + 0.5 * eNoise(vec2(p.x * 0.09, p.y * 0.9 - t * 0.7))), under);
    c += mix(low.rgb, vec3(1.0), 0.4) * 0.38 * line(p.y - shore, 1.0) * exp(-sq(p.x / (sky * 0.85)));
    c = mix(c, deep.rgb * 1.6 + bone.rgb * 0.16, fog * 0.55 * smoothstep(0.2, 0.8, eNoise(vec2(q.x * 0.018 - t * 0.02 - gone * 0.1, q.y * 0.05)) * 0.6 + 0.6 * exp(-gap / (sky * 0.35))));
    return c;
}

// Rows cut by the graver, that run as water does.
float swell(vec2 p, float pitch, float bright) {
    float y = p.y + 2.6 * sin(p.x * 0.035 + p.y * 0.09 + t * 0.16) + 1.4 * sin(p.x * 0.083 - p.y * 0.05 - t * 0.11);
    float d = abs(fract(y / pitch) - 0.5) * pitch;
    return clamp((clamp(bright, 0.0, 1.0) * pitch * 0.5 - d) * fine + 0.5, 0.0, 1.0) * smoothstep(0.02, 0.14, bright);
}
// The sun cut by the horizon's bars; at night the moon in its place.
void disc(vec2 p, float r, float strength) {
    float h = p.y / r, g = (h + 1.0) * 6.0;
    float bar = clamp((abs(fract(g) - 0.5) * 2.0 - (0.08 + 0.34 * (h * 0.5 + 0.5))) * r / 12.0 * fine + 0.5, 0.0, 1.0);
    float a = in_(length(p) - r) * (h > -0.05 ? bar : 1.0) * strength;
    lay(accent.rgb * mix(0.74, 1.0, up.x), a * (1.0 - moonly));
    float sea = 0.80 + 0.20 * smoothstep(0.35, 0.65, eNoise(p * 4.2 / r + 3.0));
    lay(bone.rgb * 0.92 * sea, a * moonly);
}
vec3 lamp() { return mix(accent.rgb * mix(0.70, 1.0, up.x), mix(bone.rgb, accent.rgb, 0.45) * 0.70, moonly); }
// The Ryoku edition's place: that disc behind a sea of engraved lines.
void sea(vec2 p, float shore, float r, float reach, float mask, float strength) {
    float cloud = air.x * smoothstep(0.38, 0.75, eNoise(vec2(p.x * 0.013 - gone * 0.05 - t * 0.006, p.y * 0.055)));
    float lit = 0.30 * clamp(1.0 - length((p - vec2(0.0, shore)) * vec2(0.8, 1.0)) / reach, 0.0, 1.0) * (1.0 - 0.45 * air.x);
    lay(mix(lamp() * 0.66, bone.rgb * 0.5, cloud), swell(p * vec2(0.6, 1.0), 4.2, lit + 0.24 * cloud) * mask * 0.75 * step(p.y, shore));
    vec2 s = p - vec2(0.0, shore);
    glow(lamp() * vec3(0.30, 0.22, 0.20) * strength * exp(-max(length(s) - r, 0.0) / (r * 0.75)) * mask * step(p.y, shore) * (1.0 - 0.5 * fog));
    // It rises from behind the sea.
    if (p.y < shore) disc(s - vec2(0.0, (1.0 - part(0.20, 0.90)) * r * 1.3), r, mask * strength * min(1.0, roll * 5.0) * (1.0 - 0.55 * fog));
    float water = in_(shore - p.y) * mask;
    lay(deep.rgb, water * 0.92);
    float shine = exp(-sq(p.x / (r * 1.25)));
    lay(mix(bone.rgb * 0.86, mix(accent.rgb * 1.1, vec3(1.0), moonly), shine), swell(p, 5.2, (0.18 + 0.32 * shine + 0.40 * wave(length(s * vec2(1.0, 2.0)), r * 6.0)) * (1.15 - 0.012 * (p.y - shore))) * water);
}

// What the season and the weather let fall, through `mask`.
void falling(vec2 px, float mask) {
    if (mask < 0.01) return;
    vec3 white = mix(bone.rgb, vec3(1.0), 0.55);
    for (int n = 0; n < 2; n++) {
        float f = float(n), z = 0.72 + 0.34 * f;
        vec2 e = vec2(96.0, 82.0) * z;
        vec2 q = px - vec2(gone * 13.0 * z + t * 3.0, t * (10.0 + 6.0 * f)) + vec2(41.0, 67.0) * f;
        vec2 j = floor(q / e);
        float a = eHash(j + 11.0 + f), b = eHash(j + 29.0 + f), k = eHash(j + 47.0 + f);
        vec2 p = q - (j + 0.5) * e - vec2(30.0 * (a - 0.5) + 9.0 * sin(t * (0.6 + 0.5 * a) + b * 30.0), 24.0 * (b - 0.5));
        if (k > 0.70 || dot(p, p) > 256.0) continue;
        float lie = 0.42 + 0.58 * abs(sin(t * (0.7 + b) + a * 20.0)), far = (0.55 + 0.30 * f) * mask;
        vec2 w = turn(p, t * (0.35 + 0.6 * a) * (b < 0.5 ? 1.0 : -1.0) + a * 6.28) * vec2(1.0, 1.0 / lie);
        lay(vec3(0.97, 0.74, 0.80) * (0.80 + 0.25 * b), in_(petal(w, 4.6 * z) * lie) * season.x * far);
        lay(mix(vec3(0.94, 0.36, 0.14), gold.rgb, b * 0.7) * (1.0 - 0.35 * veins(w)), in_(maple(w, 7.4 * z) * lie) * season.z * far);
        lay(white, in_(length(p) - 1.2 * z - 0.7 * b) * season.w * 0.8 * far);
        // Summer: fireflies at night, seeds in the light by day.
        float on = pow(0.5 + 0.5 * sin(t * (0.8 + a) + b * 40.0), 3.0), r = length(p);
        glow(gold.rgb * season.y * mask * mix(0.35, on, up.y) * (0.9 * in_(r - 1.2) + 0.28 * exp(-r / 4.0)));
    }
    if (air.z > 0.01) for (int n = 0; n < 2; n++) {
        float f = float(n);
        vec2 e = vec2(27.0 + 9.0 * f), q = px - vec2(gone * 15.0 + t * 2.0, t * (20.0 + 11.0 * f)), j = floor(q / e);
        float a = eHash(j + 71.0 + f), b = eHash(j + 83.0 + f);
        vec2 m = (j + 0.25 + 0.5 * vec2(a, b)) * e + vec2(3.0 * sin(t * (0.7 + a) + b * 40.0), 0.0);
        lay(white, step(eHash(j + 97.0 + f), 0.35 + 0.45 * air.z) * in_(length(q - m) - 0.6 - 0.8 * a) * 0.85 * mask);
    }
    if (air.y > 0.01) for (int n = 0; n < 2; n++) {
        float f = float(n), x = px.x + px.y * (0.16 + 0.3 * air.w) + 31.0 * f, w = 9.0 - 3.0 * f, i = floor(x / w), h = eHash(vec2(i, 51.0 + f));
        float run = fract((px.y - t * (250.0 + 120.0 * h + 90.0 * f)) / 170.0 + h * 9.0);
        float at = abs(x - (i + 0.2 + 0.6 * eHash(vec2(i, 77.0 + f))) * w);
        lay(white, step(h, 0.18 + 0.5 * air.y) * clamp(1.0 - at, 0.0, 1.0) * smoothstep(0.70, 0.97, run) * step(run, 0.985) * 0.42 * mask);
    }
    if (air.w > 0.05) {
        float k = floor(t / 7.0), a = t - k * 7.0 - 4.5 * eHash(vec2(k, 3.0));
        glow(white * mask * 0.20 * air.w * (exp(-max(a, 0.0) * 9.0) * step(0.0, a) + 0.7 * exp(-max(a - 0.16, 0.0) * 7.0) * step(0.16, a)));
    }
}
// A minute's mark is gold once it has passed.
vec3 markHue(float on) { return mix(bone.rgb * 0.72, gold.rgb * 1.08, on); }
void bead(float d) { glow(vec3(1.0, 0.95, 0.80) * (exp(-d * d / 6.0) + 0.35 * exp(-d * d / 60.0)) * part(0.45, 0.65)); }
