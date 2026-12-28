// The light look (Theme.light). What an effect says with light on a dark
// ground it says with ink on a light one: the same shapes and hues, as deep
// as they were bright. Premultiplied in and out; the dark parts of the
// effect, which stood for the ground, let the plate show.
#ifndef DAYLIGHT_
#define DAYLIGHT_
vec4 inkOf(vec4 o, float strength) {
    float l = clamp(max(o.r, max(o.g, o.b)), 0.0, 1.0);
    vec3 hue = o.rgb / max(max(o.r, max(o.g, o.b)), 0.001);
    float grey = dot(hue, vec3(0.30, 0.59, 0.11));
    // A pale light is still a colour: its hue drawn out, then deepened.
    vec3 c = clamp(grey + (hue - grey) * 2.1, 0.0, 1.0) * mix(0.62, 0.30, smoothstep(0.75, 1.0, grey));
    float a = clamp(l * strength, 0.0, 1.0);
    return vec4(c * a, a);
}
#endif
