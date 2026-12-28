#version 440
// The chassis on a card: cut to the card's own corners, and the frame's band dissolved by `amount` so the desktop melts
// into its page. What stands on the frame (the Dock, a welded Island) keeps the band it grows from, which thins out to its sides.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;
    float corner;
    float edge;
    float band;
    float inner;
    float amount;
    float fuse;
    float reach;
    // Bodies on the frame: x, y, width, height; no width, no body. A negative height: beside the band, not standing on it.
    vec4 bodyA;
    vec4 bodyB;
    vec4 bodyC;
    vec4 bodyD;
};
layout(binding = 1) uniform sampler2D source;

float roundBox(vec2 p, vec2 halfSize, float r) {
    vec2 q = abs(p - size * 0.5) - (halfSize - vec2(r));
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}
float held(vec2 p, vec4 body) {
    if (body.z <= 0.0) return 0.0;
    vec2 span = vec2(body.z, abs(body.w)) * 0.5;
    vec2 q = abs(p - body.xy - span) - span;
    // One that only comes near keeps itself, round as it is.
    if (body.w < 0.0) {
        float r = min(span.x, span.y);
        return clamp(1.0 - (length(max(q + r, 0.0)) - r) / edge, 0.0, 1.0);
    }
    // Whole under its shoulders, then thinning out along the edge, no further than the body's own size asks for.
    return 1.0 - smoothstep(fuse, fuse + min(reach, 1.5 * max(span.x, span.y)), length(max(q, 0.0)));
}
void main() {
    vec2 p = qt_TexCoord0 * size;
    float cut = corner <= 0.0 ? 1.0 : clamp(0.5 - roundBox(p, size * 0.5, corner) / edge, 0.0, 1.0);
    // Its inner line goes with it.
    float onBand = smoothstep(-4.5 * edge, -2.5 * edge, roundBox(p, size * 0.5 - band, inner));
    float keep = max(max(held(p, bodyA), held(p, bodyB)), max(held(p, bodyC), held(p, bodyD)));
    fragColor = texture(source, qt_TexCoord0) * (cut * (1.0 - onBand * (1.0 - keep) * amount) * qt_Opacity);
}
