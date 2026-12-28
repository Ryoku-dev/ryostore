#version 440
// The desktop's own picture as the cover of the page it stands on. Past the card it goes on, mirrored at each edge and
// further out of focus the further it is, so the desktop is the part in focus and needs no border; on its way down it
// blurs and dissolves into the page. `inside`: the same dissolve laid over the desktop's own wallpaper, under its
// widgets. Both sides melt by the same `amount` at every moment, so the card's edge never shows, on the way in or out.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    // The card's corner in this item, its size, this item's size and the picture's own, px.
    vec4 card;
    vec2 size;
    vec2 texels;
    float corner;
    // How far the desktop has melted, and how much of its foot an option page keeps whole, 0..1.
    float amount;
    float lift;
    float inside;
    // The longest blur, px.
    float reach;
    vec4 ground;
};
layout(binding = 1) uniform sampler2D source;

vec2 mirrored(vec2 q) { return clamp(1.0 - abs(mod(q, 2.0) - 1.0), 0.001, 0.999); }

void main() {
    vec2 q = (qt_TexCoord0 * size - card.xy) / card.zw;
    vec2 past = max(max(-q, q - 1.0), 0.0) * card.zw;
    float melted = amount * (1.0 - lift);
    float foot = smoothstep(0.6, 0.99, q.y);
    float level = inside > 0.5 ? foot : foot * melted;
    vec2 within = min(q, 1.0 - q) * card.zw;
    // Nothing to work out under the desktop itself, nor where only the page is left.
    if (level >= 1.0 || (inside < 0.5 && min(within.x, within.y) > corner + 2.0)) {
        float solid = inside > 0.5 ? melted : 1.0;
        fragColor = vec4(ground.rgb, 1.0) * solid * qt_Opacity;
        return;
    }
    float veil = smoothstep(0.5, 0.66, q.y) * melted;
    if (inside > 0.5 && veil <= 0.0) {
        fragColor = vec4(0.0);
        return;
    }
    float radius = max(min(reach, length(past) * 0.3), level * reach) + 0.75;
    vec2 span = radius / card.zw;
    float lod = max(0.0, log2(max(1.0, radius * texels.x / card.z * 0.42)));
    vec3 sum = vec3(0.0);
    float weight = 0.0;
    for (int i = 0; i < 20; i++) {
        float r = sqrt((float(i) + 0.5) / 20.0);
        float a = float(i) * 2.39996323;
        float w = exp(-1.8 * r * r);
        sum += w * textureLod(source, mirrored(q + r * span * vec2(cos(a), sin(a))), lod).rgb;
        weight += w;
    }
    vec3 c = sum / weight;
    float t = level;
    if (inside < 0.5) {
        // The mirror is air round the desktop, never a second picture.
        float far = 0.62 * smoothstep(0.0, 0.42, past.x / card.z);
        // Under a desktop kept whole the page begins where it ends.
        float under = q.y > 1.0 ? smoothstep(0.0, 0.17, past.y / card.w) : 0.0;
        t = max(t, max(far, under));
    }
    c = mix(c, ground.rgb, t);
    c += (fract(52.9829189 * fract(dot(gl_FragCoord.xy, vec2(0.06711056, 0.00583715)))) - 0.5) / 255.0;
    float alpha = inside > 0.5 ? veil : 1.0;
    fragColor = vec4(clamp(c, 0.0, 1.0) * alpha, alpha) * qt_Opacity;
}
