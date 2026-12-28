#version 440
// A widget of Album as a cover: the picture behind it, sharp where the card begins and further out of focus as it falls,
// melts into the page the words stand on. Cut by its own rounded corner; dithered, for a long ramp bands.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float radius;
    float veil;     // the least of the page over the picture, at its head
    float melt;     // where the page has taken over, in shares of the height
    float sharp;    // 0: out of focus from its first line
    float pictured; // 0: no picture under it
    float lit;      // the page's own light at its head
    float strength; // how solid the whole card is
    float whole;    // 1: the picture stays to the foot, under the page's veil
    float film;     // its grain, gone with it
    vec4 box;       // width, height
    vec4 cut;       // where the card stands in `wall`: x, y, w, h in shares
    vec4 ground;
    vec4 lamp;
};
layout(binding = 1) uniform sampler2D frost;
layout(binding = 2) uniform sampler2D wall;

float edge(vec2 p, vec2 b, float r) {
    vec2 q = abs(p) - b + r;
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}
float noise(vec2 p) { return fract(52.9829189 * fract(dot(p, vec2(0.06711056, 0.00583715)))); }

void main() {
    vec2 uv = qt_TexCoord0;
    vec2 px = uv * box.xy;
    float grain = noise(px);
    vec3 page = mix(ground.rgb, lamp.rgb, lit * pow(1.0 - uv.y, 1.6));
    vec3 colour = page;
    if (pictured > 0.5) {
        vec3 soft = texture(frost, uv).rgb;
        vec3 picture = soft;
        float k = whole > 0.5 ? 0.0 : smoothstep(0.0, 0.42, uv.y);
        if (sharp > 0.5 && k < 1.0) {
            float reach = mix(3.0, 20.0, sqrt(k));
            vec3 sum = vec3(0.0);
            float turn = grain * 6.2831853;
            for (int i = 0; i < 14; ++i) {
                float t = (float(i) + 0.5) / 14.0;
                float a = turn + float(i) * 2.39996323;
                vec2 at = (px + vec2(cos(a), sin(a)) * sqrt(t) * reach) / box.xy;
                sum += texture(wall, cut.xy + at * cut.zw).rgb;
            }
            picture = mix(sum / 14.0, soft, smoothstep(0.35, 1.0, k));
        }
        float seed = fract(sin(dot(floor(gl_FragCoord.xy), vec2(12.9898, 78.233))) * 43758.5453);
        picture += (seed - 0.5) * film;
        float t = whole > 0.5 ? uv.y * uv.y : smoothstep(max(-0.2, melt - 0.72), melt, uv.y);
        colour = mix(picture, page, mix(veil, whole > 0.5 ? max(veil, 0.62) : 0.965, t));
    }
    colour += (grain - 0.5) / 160.0;
    float d = edge(px - box.xy * 0.5, box.xy * 0.5, min(radius, min(box.x, box.y) * 0.5));
    float a = clamp(0.5 - d, 0.0, 1.0) * strength * qt_Opacity;
    fragColor = vec4(clamp(colour, 0.0, 1.0) * a, a);
}
