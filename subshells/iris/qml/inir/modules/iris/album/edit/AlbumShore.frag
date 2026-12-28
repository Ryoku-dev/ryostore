#version 440
// The page closing over a run that goes on past its end, eased so it never starts in a line; `side` leaves the page's open
// side open, as the picture over it does (IrisMelt).
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float across; // 1: along the width
    float far;    // 1: it closes at the end, 0: at the start
    float side;
    vec4 ground;
};

void main() {
    float t = across > 0.5 ? qt_TexCoord0.x : qt_TexCoord0.y;
    // Closed before its end, so a line cut by the end is already gone.
    float a = smoothstep(0.0, 0.84, far > 0.5 ? t : 1.0 - t);
    if (side > 0.0) a *= smoothstep(0.0, side, qt_TexCoord0.x);
    fragColor = vec4(ground.rgb * a, a) * qt_Opacity;
}
