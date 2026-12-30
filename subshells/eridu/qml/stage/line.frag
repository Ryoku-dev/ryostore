VARYING vec2 uv;
VARYING vec3 nrm;
VARYING vec3 wpos;
VARYING float headShare;

void MAIN()
{
    vec4 c = texture(skin, uv) * tint;
    if (c.a < cut)
        discard;
    vec3 dark = c.rgb * c.rgb * 0.35;
    FRAGCOLOR = vec4(mix(mix(dark, ink.rgb, 0.35), flash.rgb, flash.a), 1.0);
}
