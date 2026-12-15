/* SPDX-License-Identifier: GPL-3.0-only */
#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 uSize;
    float uReach;
};

layout(binding = 1) uniform sampler2D source;

float sdSquircle(vec2 p, vec2 halfSize, float reach) {
    vec2 ap = abs(p);
    float r = min(reach, min(halfSize.x, halfSize.y));
    if (r <= 0.5) {
        vec2 d = ap - halfSize;
        return max(d.x, d.y);
    }
    vec2 inner = halfSize - vec2(r);
    vec2 q = max(ap - inner, vec2(0.0));
    if (q.x <= 0.0 && q.y <= 0.0) {
        return max(ap.x - halfSize.x, ap.y - halfSize.y);
    }

    vec2 n = q / r;
    float p5 = pow(pow(n.x, 5.0) + pow(n.y, 5.0), 0.2);
    return (p5 - 1.0) * r;
}

void main() {
    vec2 size = max(uSize, vec2(1.0));
    vec2 p = (qt_TexCoord0 - 0.5) * size;
    float d = sdSquircle(p, size * 0.5, uReach);
    float alpha = 1.0 - smoothstep(-0.85, 0.65, d);
    vec4 src = texture(source, qt_TexCoord0);
    fragColor = src * (alpha * qt_Opacity);
}
