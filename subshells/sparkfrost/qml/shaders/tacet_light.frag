#version 440
#extension GL_GOOGLE_include_directive : require
// The Redare bar's playhead: light only, added to the scene (the
// reference's "lighter"), no dot. As in sunet-waveform-reference.html,
// with its sizes in the reference's px times k:
//   bloom   radial, radius 34 + 34 bass + 10 flash
//   flare   anamorphic, a 1.4 px band 2 (90 + 120 mid) long
//   pillar  vertical, 2 (30 + 45 rms) tall, 1.4 + 1.6 rms wide
//   rays    four, turning, 12 + 26 treble long
//   core    soft white-hot radial, 8 + 4 rms + 3 flash
//   rings   an ellipse per beat, a bigger one per click or seek
//   motes   twinkling gold specks the playhead sheds
// br is the light's strength, worked out per frame by the bar. A ring or a
// mote is sent once, when it is born; here it grows, drifts and fades on
// the clock as the reference moves it each frame (at 60 frames a second:
// x += vx dt, y += vy dt, vy *= 0.985, life -= 0.8 dt).

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;   // px
    float k;     // the reference's px in ours
    float head;  // px from the left
    float cy;    // the line, px from the top
    float br;
    float bass;
    float mid;
    float treb;
    float rms;
    float flash; // the beat flash, 1 at a beat and fading
    float now;   // the light's clock, s
    float tt;    // the playing clock, s (stands still in a pause)
    vec4 r0;    // rings: born (s on the clock, < 0 none), big (1) or a beat's (0)
    vec4 r1;
    vec4 r2;
    vec4 r3;
    vec4 r4;
    vec4 r5;
    vec4 r6;
    vec4 r7;
    vec4 m0;    // motes: where born (px), speed (px/s)
    vec4 m1;
    vec4 m2;
    vec4 m3;
    vec4 m4;
    vec4 m5;
    vec4 m6;
    vec4 m7;
    vec4 m8;
    vec4 m9;
    vec4 m10;
    vec4 m11;
    vec4 m12;
    vec4 m13;
    vec4 m14;
    vec4 m15;
    vec4 m16;
    vec4 m17;
    vec4 m18;
    vec4 m19;
    vec4 m20;
    vec4 m21;
    vec4 m22;
    vec4 m23;
    vec4 m24;
    vec4 m25;
    vec4 m26;
    vec4 m27;
    vec4 m28;
    vec4 m29;
    vec4 m30;
    vec4 m31;
    vec4 m32;
    vec4 m33;
    vec4 m34;
    vec4 m35;
    vec4 m36;
    vec4 m37;
    vec4 m38;
    vec4 m39;
    vec4 m40;
    vec4 m41;
    vec4 m42;
    vec4 m43;
    vec4 m44;
    vec4 m45;
    vec4 m46;
    vec4 m47;
    vec4 m48;
    vec4 m49;
    vec4 m50;
    vec4 m51;
    vec4 m52;
    vec4 m53;
    vec4 m54;
    vec4 m55;
    vec4 m56;
    vec4 m57;
    vec4 m58;
    vec4 m59;
    vec4 m60;
    vec4 m61;
    vec4 m62;
    vec4 m63;
    vec4 n0;    // motes: born (s, < 0 none), size, twinkle phase
    vec4 n1;
    vec4 n2;
    vec4 n3;
    vec4 n4;
    vec4 n5;
    vec4 n6;
    vec4 n7;
    vec4 n8;
    vec4 n9;
    vec4 n10;
    vec4 n11;
    vec4 n12;
    vec4 n13;
    vec4 n14;
    vec4 n15;
    vec4 n16;
    vec4 n17;
    vec4 n18;
    vec4 n19;
    vec4 n20;
    vec4 n21;
    vec4 n22;
    vec4 n23;
    vec4 n24;
    vec4 n25;
    vec4 n26;
    vec4 n27;
    vec4 n28;
    vec4 n29;
    vec4 n30;
    vec4 n31;
    vec4 n32;
    vec4 n33;
    vec4 n34;
    vec4 n35;
    vec4 n36;
    vec4 n37;
    vec4 n38;
    vec4 n39;
    vec4 n40;
    vec4 n41;
    vec4 n42;
    vec4 n43;
    vec4 n44;
    vec4 n45;
    vec4 n46;
    vec4 n47;
    vec4 n48;
    vec4 n49;
    vec4 n50;
    vec4 n51;
    vec4 n52;
    vec4 n53;
    vec4 n54;
    vec4 n55;
    vec4 n56;
    vec4 n57;
    vec4 n58;
    vec4 n59;
    vec4 n60;
    vec4 n61;
    vec4 n62;
    vec4 n63;
    float day;      // 1: on a light ground
};
#include "daylight.glsl"

vec3 rgb(float r, float g, float b) {
    return vec3(r, g, b) / 255.0;
}

// Three stops at 0, mid, 1, interpolated unpremultiplied as a canvas
// gradient is; premultiplied out.
vec3 stops(float t, vec3 c0, float a0, float s1, vec3 c1, float a1, vec3 c2, float a2) {
    vec4 g = t < s1 ? mix(vec4(c0, a0), vec4(c1, a1), t / s1) : mix(vec4(c1, a1), vec4(c2, a2), (t - s1) / (1.0 - s1));
    return g.rgb * g.a;
}

float overlap(float a, float b, float lo, float hi) {
    return max(0.0, min(b, hi) - max(a, lo));
}

vec3 ring(vec2 d, vec4 r) {
    float age = now - r.x;
    if (r.x < 0.0 || age < 0.0)
        return vec3(0.0);
    bool big = r.y > 0.5;
    float life = 1.0 - age * (big ? 1.1 : 1.6);
    if (life <= 0.0)
        return vec3(0.0);
    vec2 axes = vec2(1.25, 0.8) * (3.0 + age * (big ? 70.0 : 45.0)) * k;
    vec2 q = d / axes;
    float lq = length(q);
    if (lq < 1e-4)
        return vec3(0.0);
    float grad = length(d / (axes * axes)) / lq;
    float dist = (lq - 1.0) / max(1e-4, grad);
    float w = (big ? 1.4 : 1.0) * k;
    return rgb(255.0, 215.0, 150.0) * min(1.0, 0.7 * life) * overlap(dist - 0.5, dist + 0.5, -0.5 * w, 0.5 * w);
}

vec3 mote(vec2 p, vec4 m, vec4 n) {
    float age = now - n.x;
    if (n.x < 0.0 || age < 0.0 || age >= 1.25)
        return vec3(0.0);
    float frames = age * 60.0;
    vec2 at = vec2(m.x + m.z * age, m.y + m.w * (1.0 - pow(0.985, frames)) / 0.9);
    float radius = n.y * 3.0 * k;
    float dd = length(p - at);
    if (dd >= radius)
        return vec3(0.0);
    float a = (1.0 - 0.8 * age) * (0.55 + 0.45 * sin(tt * 12.0 + n.z));
    vec4 g = mix(vec4(rgb(255.0, 240.0, 210.0), a), vec4(rgb(255.0, 190.0, 110.0), 0.0), dd / radius);
    return g.rgb * g.a;
}

#define RING(r) col += ring(d, r);
#define MOTE(i) col += mote(p, m##i, n##i);

void main() {
    vec2 p = qt_TexCoord0 * size;
    vec2 d = p - vec2(head, cy);
    float r = length(d);
    vec3 col = vec3(0.0);

    // bloom <- bass
    float rb = (34.0 + 34.0 * bass + 10.0 * flash) * k;
    if (r < rb)
        col += stops(r / rb, rgb(255.0, 214.0, 150.0), min(1.0, 0.32 * br), 0.4, rgb(255.0, 180.0, 90.0), min(1.0, 0.12 * br), rgb(255.0, 160.0, 60.0), 0.0);

    // anamorphic flare <- mid
    float fw = (90.0 + 120.0 * mid) * k;
    float fx = overlap(p.x - 0.5, p.x + 0.5, head - fw, head + fw);
    float fy = overlap(p.y - 0.5, p.y + 0.5, cy - 0.7 * k, cy + 0.7 * k);
    if (fx > 0.0 && fy > 0.0)
        col += stops(clamp((p.x - head + fw) / (2.0 * fw), 0.0, 1.0), rgb(255.0, 220.0, 170.0), 0.0, 0.5, rgb(255.0, 245.0, 225.0), min(1.0, 0.7 * br), rgb(255.0, 220.0, 170.0), 0.0) * fx * fy;

    // light pillar <- rms
    float ph = (30.0 + 45.0 * rms) * k;
    float pw = (1.4 + 1.6 * rms) * k;
    float px = overlap(p.x - 0.5, p.x + 0.5, head - 0.5 * pw, head + 0.5 * pw);
    float py = overlap(p.y - 0.5, p.y + 0.5, cy - ph, cy + ph);
    if (px > 0.0 && py > 0.0)
        col += stops(clamp((p.y - cy + ph) / (2.0 * ph), 0.0, 1.0), rgb(255.0, 230.0, 190.0), 0.0, 0.5, rgb(255.0, 250.0, 235.0), min(1.0, 0.55 * br), rgb(255.0, 230.0, 190.0), 0.0) * px * py;

    // four turning rays <- treble
    float rl = (12.0 + 26.0 * treb) * k;
    float ra = min(1.0, 0.35 * br);
    for (int j = 1; j <= 4; j++) {
        float a = tt * 0.6 + float(j) * 1.5707963;
        vec2 dir = vec2(cos(a), sin(a));
        float along = dot(d, dir);
        float across = dot(d, vec2(-dir.y, dir.x));
        float cl = overlap(along - 0.5, along + 0.5, 0.0, rl);
        float ca = overlap(across - 0.5, across + 0.5, -0.4 * k, 0.4 * k);
        if (cl > 0.0 && ca > 0.0)
            col += rgb(255.0, 240.0, 210.0) * ra * (1.0 - clamp(along / rl, 0.0, 1.0)) * cl * ca;
    }

    // soft white-hot core <- rms, the beat flash
    float rc = (8.0 + 4.0 * rms + 3.0 * flash) * k;
    if (r < rc)
        col += stops(r / rc, rgb(255.0, 255.0, 252.0), min(1.0, 0.95 * br), 0.35, rgb(255.0, 236.0, 196.0), min(1.0, 0.6 * br), rgb(255.0, 200.0, 120.0), 0.0);

    // ripple rings <- beats, clicks
    RING(r0) RING(r1) RING(r2) RING(r3) RING(r4) RING(r5) RING(r6) RING(r7)

    // motes <- treble, rms, seek speed
    MOTE(0) MOTE(1) MOTE(2) MOTE(3) MOTE(4) MOTE(5) MOTE(6) MOTE(7)
    MOTE(8) MOTE(9) MOTE(10) MOTE(11) MOTE(12) MOTE(13) MOTE(14) MOTE(15)
    MOTE(16) MOTE(17) MOTE(18) MOTE(19) MOTE(20) MOTE(21) MOTE(22) MOTE(23)
    MOTE(24) MOTE(25) MOTE(26) MOTE(27) MOTE(28) MOTE(29) MOTE(30) MOTE(31)
    MOTE(32) MOTE(33) MOTE(34) MOTE(35) MOTE(36) MOTE(37) MOTE(38) MOTE(39)
    MOTE(40) MOTE(41) MOTE(42) MOTE(43) MOTE(44) MOTE(45) MOTE(46) MOTE(47)
    MOTE(48) MOTE(49) MOTE(50) MOTE(51) MOTE(52) MOTE(53) MOTE(54) MOTE(55)
    MOTE(56) MOTE(57) MOTE(58) MOTE(59) MOTE(60) MOTE(61) MOTE(62) MOTE(63)

    fragColor = vec4(col, 0.0) * qt_Opacity;
    if (day > 0.5)
        fragColor = inkOf(fragColor / max(qt_Opacity, 0.001), 0.8) * qt_Opacity;
}
