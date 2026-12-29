#version 440
// A picture of a card held in space: turned about its own middle with true
// perspective, a thin edge, a soft shadow, and what the light does to it -
// a sheen under the pointer, a foil that runs over its bright parts, and
// the picture's window seen as deeper than the frame. The picture itself is
// only bent and lit, never redrawn.
// Output is premultiplied.

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;      // px, the item: the card and the air about it
    vec2 card;      // px, the card at rest
    vec2 tilt;      // radians: about the upright axis, about the level one
    vec2 light;     // -1..1 across the card, where the light falls
    float lit;      // 0..1, how much light
    float t;
    vec4 tone;      // the foil's own colour
};
layout(binding = 1) uniform sampler2D source;

// Where a ray through this pixel meets the turned card, lifted by h px.
vec2 meet(vec2 p, float h) {
    float cy = cos(tilt.x), sy = sin(tilt.x), cx = cos(tilt.y), sx = sin(tilt.y);
    vec3 X = vec3(cy, 0.0, -sy);
    vec3 Y = vec3(sy * sx, cx, cy * sx);
    vec3 N = vec3(sy * cx, -sx, cy * cx);
    float D = card.y * 2.4;
    // Points q = eye + s * ray with dot(q, N) = h.
    float s = (D * N.z - h) / max(1.0, D * N.z - dot(p, N.xy));
    vec3 q = vec3(p * s, D * (1.0 - s));
    return vec2(dot(q, X), dot(q, Y));
}
float box(vec2 p, vec2 b, float r) {
    vec2 q = abs(p) - b + r;
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}
vec4 take(vec2 uv) {
    vec2 in01 = step(vec2(0.0), uv) * step(uv, vec2(1.0));
    return texture(source, clamp(uv, 0.0, 1.0)) * in01.x * in01.y;
}

void main() {
    vec2 p = (qt_TexCoord0 - 0.5) * size;
    vec2 uv = meet(p, 0.0) / card + 0.5;

    // The window with the figure: seen through the frame, so all of it moves
    // a little against it, dying out along its edges.
    vec2 w = clamp((uv - vec2(0.05, 0.12)) / vec2(0.90, 0.45), 0.0, 1.0);
    vec2 near = smoothstep(vec2(0.0), vec2(0.22), min(w, 1.0 - w));
    vec2 at = uv - vec2(tilt.x, -tilt.y) * 0.055 * near.x * near.y;
    vec4 face = take(at);

    // The edge: the same outline a hair behind, dark and catching light.
    float back = 0.0;
    back = max(back, take(meet(p, -1.0) / card + 0.5).a);
    back = max(back, take(meet(p, -2.0) / card + 0.5).a);
    back = max(back, take(meet(p, -3.0) / card + 0.5).a);

    // Its shadow falls away from the light.
    float far = box(p - vec2(-tilt.x, tilt.y) * 34.0 - vec2(0.0, card.y * 0.018), card * 0.485, card.x * 0.05);
    float shade = 0.42 * exp(-max(far + 6.0, 0.0) / (card.x * 0.035));
    vec2 rim = abs(p) - size * 0.5;
    shade *= clamp(-max(rim.x, rim.y) / 8.0, 0.0, 1.0);

    vec3 col = face.rgb;
    float grey = dot(face.rgb, vec3(0.299, 0.587, 0.114));

    // A sheen where the light falls, and a narrow band that crosses the card
    // as it turns.
    vec2 q = (uv - 0.5) * 2.0;
    vec2 off = (q - light) * vec2(1.0, card.y / card.x);
    float spot = exp(-dot(off, off) * 1.1);
    float across = (q.x + q.y * 0.55) * 0.5 - (tilt.x - tilt.y) * 3.2;
    float band = exp(-across * across * 26.0);
    // The foil: thin lines of colour that shift with the angle, only where
    // the card is bright.
    float run = across * 9.0 + sin(uv.y * 38.0) * 0.12 + t * 0.10;
    vec3 rain = 0.5 + 0.5 * cos(vec3(run, run + 2.1, run + 4.2));
    vec3 foil = mix(tone.rgb, rain, 0.45);
    col += face.a * lit * (vec3(1.0) * spot * (0.05 + 0.10 * grey) + vec3(1.0) * band * (0.03 + 0.12 * grey) + foil * (0.06 + 0.16 * grey) * grey * (0.35 + 0.65 * spot));
    // The far side of a turned card is a little darker.
    col *= 1.0 - 0.22 * clamp(dot(q, vec2(-tilt.x, tilt.y)) * 1.6, 0.0, 1.0);
    col = min(col, vec3(face.a));

    vec4 side = vec4(mix(vec3(0.05), tone.rgb, 0.30 + 0.35 * spot), 1.0) * back;
    vec4 outc = vec4(col, face.a);
    outc += side * (1.0 - outc.a);
    outc += vec4(0.0, 0.0, 0.0, shade) * (1.0 - outc.a);
    fragColor = outc * qt_Opacity;
}
