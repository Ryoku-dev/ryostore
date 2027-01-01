#version 440
// The engraved frame round a picture (panels/ArtEdge.qml): nested lines with
// cut corners, as the Ryoku edition frames its portrait. What plays pushes
// the inner lines into the picture, low sounds by the sun at the top and
// high ones at the foot; each beat runs down both sides.
// Output is premultiplied.
#ifndef SQ_
#define SQ_
// pow() of a negative number is undefined, and some cards take that at its word.
float sq(float x) { return x * x; }
float qu(float x) { x *= x; return x * x; }
#endif
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;
    float cut;    // the corner's
    float gap;    // between the lines, px
    float reach;  // how far the sound pushes, px
    float act;
    float bass;
    float beat;   // -1, or 0..1 on its way
    float disc;   // the sun's radius, 0 = none
    vec4 l0; vec4 l1; vec4 l2; vec4 l3;
    vec4 paper;
    vec4 ink;
    vec4 accent;
};

float level(int i) {
    // Whole numbers have no clamp() in the oldest GLSL, and NVIDIA minds.
    int k = int(clamp(float(i), 0.0, 15.0));
    vec4 v = k < 4 ? l0 : (k < 8 ? l1 : (k < 12 ? l2 : l3));
    int m = k - (k / 4) * 4;
    return m == 0 ? v.x : (m == 1 ? v.y : (m == 2 ? v.z : v.w));
}
vec4 over(vec4 o, vec3 c, float a) {
    return vec4(c * a, a) + o * (1.0 - a);
}

void main() {
    vec2 px = qt_TexCoord0 * size, half_ = size * 0.5;
    vec2 c = abs(px - half_), q = c - half_;
    // How deep inside the cut box.
    float d = -max(max(q.x, q.y), (q.x + q.y + cut) * 0.70711);
    // The way from the middle of the top round to the middle of the foot.
    float around = size.x + size.y, way;
    if (-q.x < -q.y) way = half_.x + px.y;
    else way = px.y < half_.y ? c.x : around - c.x;
    float u = clamp(way / around, 0.0, 1.0);
    float at = u * 15.0, fr = fract(at);
    float lv = mix(level(int(at)), level(int(at) + 1), fr * fr * (3.0 - 2.0 * fr)) * act;
    // Fine teeth on the swell, as a burin leaves them.
    float push = reach * lv * (0.78 + 0.22 * cos(way * 0.55));
    float run = beat < 0.0 ? 0.0 : exp(-sq((u - beat) * 9.0)) * (1.0 - beat) * min(1.0, beat * 11.0);
    const float N = 5.0;
    float inner = 1.5 + (N - 1.0) * gap + push;
    vec4 o = vec4(0.0);
    // The ground of the frame, and its shade on the picture.
    float shade = 1.0 - smoothstep(inner, inner + 16.0, d);
    o = over(o, paper.rgb, 0.55 * shade);
    o = over(o, paper.rgb, 0.9 * clamp(inner - d + 0.5, 0.0, 1.0));
    for (float i = 0.0; i < N; i += 1.0) {
        float k = i / (N - 1.0);
        float line = clamp(1.0 - abs(d - (1.5 + i * gap + push * k * k)) * 1.05, 0.0, 1.0);
        float lit = clamp(0.34 + 0.40 * abs(k - 0.5) + 0.45 * lv * k + 0.8 * run, 0.0, 1.0);
        o = over(o, mix(ink.rgb, accent.rgb, clamp(k * k * (0.9 * lv) + 0.9 * run, 0.0, 1.0)), line * lit);
    }
    if (disc > 0.0) {
        float r = disc * (1.0 + 0.14 * bass * act);
        vec2 p = px - vec2(half_.x, disc + 3.0);
        float e = length(p);
        o = over(o, paper.rgb, clamp(r + 3.5 - e, 0.0, 1.0));
        float slit = p.y > -r * 0.25 ? clamp(abs(fract((p.y + r) / 3.4) - 0.5) * 3.4 - 0.45, 0.0, 1.0) : 1.0;
        o = over(o, accent.rgb, clamp(r - e + 0.5, 0.0, 1.0) * slit);
    }
    fragColor = o * qt_Opacity;
}
