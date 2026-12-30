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
    vec3 whole = n;
    float cloth = 1.0 - max(flatness, step(0.9, shine));
    float light = dot(c.rgb, vec3(0.3, 0.6, 0.1));
    if (cloth > 0.9) {
        // folds and seams are only drawn on the cloth: let them stand up and catch the light
        vec2 du = dFdx(uv), dv = dFdy(uv);
        vec3 px = dFdx(wpos), py = dFdy(wpos);
        vec3 lum = vec3(0.3, 0.6, 0.1);
        float here = dot(texture(skin, uv, 1.0).rgb, lum);
        float hx = clamp(dot(texture(skin, uv + du, 1.0).rgb, lum) - here, -0.035, 0.035);
        float hy = clamp(dot(texture(skin, uv + dv, 1.0).rgb, lum) - here, -0.035, 0.035);
        vec3 ra = cross(py, n), rb = cross(n, px);
        float det = dot(px, ra);
        float deep = fold * smoothstep(0.15, 0.6, dot(n, v));      // seen from the side a print would turn into creases
        n = normalize(abs(det) * n - deep * sign(det) * (hx * ra + hy * rb) + n * 1e-6);
    }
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
    if (cloth > 0.9) {
        // black leather is deep and cool with a wide sheen, brass goes from dark to bright with what it mirrors
        float black = 1.0 - smoothstep(0.16, 0.38, light);
        float brass = leather * leather * smoothstep(0.22, 0.34, c.r - c.b) * smoothstep(0.55, 0.64, c.g / max(c.r, 0.01)) * (1.0 - smoothstep(0.86, 0.94, c.g / max(c.r, 0.01))) * smoothstep(0.36, 0.44, light);
        float nh = max(dot(n, h), 0.0);
        col *= mix(vec3(1.0), vec3(0.66, 0.66, 0.80), black);
        col += black * leather * (0.16 * pow(nh, 9.0) + 0.30 * smoothstep(0.955, 0.99, nh)) * vec3(0.82, 0.88, 1.0) * (0.35 + 0.65 * band);
        float up = reflect(-v, n).y;
        col *= mix(1.0, 0.66 + 0.62 * smoothstep(-0.45, 0.75, up), brass);
        col += brass * 0.45 * smoothstep(0.94, 0.985, nh) * vec3(1.0, 0.9, 0.66);
    }
    float edge = pow(1.0 - max(dot(whole, v), 0.0), 3.0);
    float side = smoothstep(0.1, 0.9, dot(whole, normalize(back)) * 0.5 + 0.5);
    col += glow.rgb * smoothstep(0.35, 0.6, edge) * side * glow.a * (1.0 - flatness * 0.7);
    col = mix(col, flash.rgb, flash.a);
    FRAGCOLOR = vec4(col * c.a, c.a);
}
