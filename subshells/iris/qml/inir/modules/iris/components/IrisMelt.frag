#version 440
// The picture settled into its page: drawn toward the page's own hue, then dissolved into its ground, or into nothing
// where a side opens on something else. A grain finer than a step of colour keeps the long fade free of bands.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float from;
    float to;
    float wash;
    float mute;
    float side;
    float tall;
    float film; // the picture's own grain, gone with it
    float open;
    float hem;
    float bar;
    float lead;
    float far;
    float over; // how far the picture has come over the one before it
    vec4 ground;
};
layout(binding = 1) uniform sampler2D source;
layout(binding = 2) uniform sampler2D under;

float luma(vec3 c) { return dot(c, vec3(0.2126, 0.7152, 0.0722)); }

void main() {
    // The page goes on under the picture: `tall` pictures high in all.
    float y = qt_TexCoord0.y * tall;
    vec2 at = vec2(qt_TexCoord0.x, min(y, 0.999));
    vec3 c = texture(source, at).rgb;
    if (over < 1.0) c = mix(texture(under, at).rgb, c, over);
    // One hue: the ground's own at the picture's lightness.
    float l = luma(c);
    float g = max(luma(ground.rgb), 0.02);
    vec3 tinge = ground.rgb / g;
    vec3 toned = l * mix(tinge, vec3(1.0), l * 0.6);
    c = mix(c, toned, mute);
    float t = smoothstep(from, to, y);
    float seed = fract(sin(dot(floor(gl_FragCoord.xy), vec2(12.9898, 78.233))) * 43758.5453);
    c += (seed - 0.5) * film * (0.35 + 0.65 * (1.0 - abs(l * 2.0 - 1.0)));
    // On glass the page is what lies under it, so the picture gives way by thinning.
    // Both add up smoothly: where the larger simply won, the slope broke and read as a band of light.
    float gone = wash + t - wash * t;
    c = mix(c, ground.rgb, gone * (1.0 - open));
    c += (fract(52.9829189 * fract(dot(gl_FragCoord.xy, vec2(0.06711056, 0.00583715)))) - 0.5) / 255.0;
    float alpha = side > 0.0 ? smoothstep(0.0, side, qt_TexCoord0.x) : 1.0;
    if (far > 0.0) alpha *= smoothstep(0.0, far, 1.0 - qt_TexCoord0.x);
    float away = hem > 2.5 ? 1.0 - qt_TexCoord0.x : hem > 1.5 ? qt_TexCoord0.x : hem > 0.5 ? 1.0 - qt_TexCoord0.y : qt_TexCoord0.y;
    if (lead > bar) alpha *= smoothstep(bar, lead, away);
    alpha *= mix(1.0, 1.0 - gone, open);
    fragColor = vec4(clamp(c, 0.0, 1.0) * alpha, alpha) * qt_Opacity;
}
