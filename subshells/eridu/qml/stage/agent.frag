VARYING vec2 uv;
VARYING vec3 nrm;
VARYING vec3 wpos;
VARYING float headShare;

void MAIN()
{
    vec4 c = texture(skin, uv) * tint;
    if (c.a < cut)
        discard;
    vec3 n = normalize(nrm);
    vec3 v = normalize(CAMERA_POSITION - wpos);
    if (dot(n, v) < 0.0)
        n = -n;
    vec3 l = normalize(sun);
    float d = dot(n, l) * 0.5 + 0.5;
    // faces are drawn, not lit: only a hint of the light may cross them
    d = mix(d, 0.86 + 0.10 * d, flatness);
    vec3 ramp = hasToon ? texture(toon, vec2(0.5, d)).rgb : vec3(1.0);
    float band = smoothstep(0.40, 0.46, d);
    vec3 shade = mix(shadeTint.rgb, vec3(1.0), band);
    vec3 col = c.rgb * min(ramp, vec3(1.0)) * mix(vec3(1.0), shade, 0.75 * (1.0 - flatness));
    if (sphereMode > 0) {
        vec3 vn = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
        vec3 s = texture(sphere, vn.xy * 0.5 + 0.5).rgb;
        col = sphereMode == 1 ? col * s : col + s * c.a * 0.5;
    }
    // hair and cloth catch a soft streak and a hard edge light in the agent's colour
    vec3 h = normalize(l + v);
    float gloss = smoothstep(0.90, 0.97, dot(n, h)) * shine;
    col += gloss * vec3(1.0, 0.98, 0.95) * band * 0.22;
    float edge = pow(1.0 - max(dot(n, v), 0.0), 3.0);
    float side = smoothstep(0.1, 0.9, dot(n, normalize(back)) * 0.5 + 0.5);
    col += glow.rgb * smoothstep(0.35, 0.6, edge) * side * glow.a * (1.0 - flatness * 0.7);
    col = mix(col, flash.rgb, flash.a);
    FRAGCOLOR = vec4(col * c.a, c.a);
}
