// The outlines a frame can have, shared by frame.frag and framemask.frag.
float roundBox(vec2 p, vec2 b, float r) {
    vec2 q = abs(p) - b + r;
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}
// Px outside the banner; below 0 inside.
float bannerAt(vec2 px, vec4 box, float cutBox) {
    vec2 b = box.zw * 0.5, p = px - box.xy - b;
    if (cutBox < 0.5)
        return roundBox(p, b, p.y < 0.0 ? b.x : 12.0);
    if (cutBox < 1.5)
        return roundBox(p, b, 22.0);
    vec2 a = abs(p);
    float d = max(a.x - b.x, a.y - b.y);
    if (cutBox < 2.5) {
        float c = p.x * p.y > 0.0 ? 30.0 : 12.0;
        return max(d, (a.x + a.y - b.x - b.y + c) * 0.7071);
    }
    // A card of the desktop: its plate's two cut corners.
    if (cutBox > 5.5)
        return max(d, (a.x + a.y - b.x - b.y + (p.x * p.y > 0.0 ? 14.0 : 0.0)) * 0.7071);
    vec2 n = normalize(vec2(0.62, 1.0));
    if (cutBox > 4.5)
        return max(d, (a.x + a.y - b.x - b.y + 11.0) * 0.7071);
    if (cutBox < 3.5)
        return max(d, p.y < 0.0 ? dot(vec2(a.x, -p.y) - vec2(0.0, b.y), n) : (a.x + a.y - b.x - b.y + 12.0) * 0.7071);
    return max(d, p.y > 0.0 ? dot(vec2(a.x, p.y) - vec2(0.0, b.y), n) : (a.x + a.y - b.x - b.y + 16.0) * 0.7071);
}
float faceAt(vec2 px, vec3 face, float cutFace) {
    vec2 p = px - face.xy, a = abs(p);
    float R = face.z;
    if (cutFace < 0.5)
        return length(p) - R;
    if (cutFace < 1.5) {
        vec2 q = vec2(p.x + p.y, p.y - p.x) * 0.7071;
        return roundBox(q, vec2((R + 2.9) * 0.7071), 7.0);
    }
    if (cutFace < 2.5)
        return max(a.x * 0.866 + a.y * 0.5, a.y) - R * 0.95;
    return roundBox(p, vec2(R * 0.92), R * 0.36);
}
