VARYING vec2 uv;
VARYING vec3 nrm;
VARYING vec3 wpos;
VARYING float headShare;

vec4 cell(int bone, float row, int part)
{
    int y0 = int(row);
    float f = row - float(y0);
    vec4 a = texelFetch(moves, ivec2(bone * 2 + part, y0), 0);
    if (f < 0.001)
        return a;
    vec4 b = texelFetch(moves, ivec2(bone * 2 + part, y0 + 1), 0);
    if (part == 0 && dot(a, b) < 0.0)
        b = -b;
    if (part == 1 && abs(a.y - b.y) > 2000.0)     // put away or taken out: a cut, not a flight
        return f < 0.5 ? a : b;
    return mix(a, b, f);
}

vec3 turn(vec4 q, vec3 v)
{
    vec3 t = 2.0 * cross(q.xyz, v);
    return v + q.w * t + cross(q.xyz, t);
}

void pose(float row, ivec4 js, vec4 ws, vec3 p, vec3 n, out vec3 op, out vec3 on)
{
    op = vec3(0.0);
    on = vec3(0.0);
    for (int i = 0; i < 4; ++i) {
        float w = ws[i];
        if (w <= 0.0)
            continue;
        vec4 q = normalize(cell(js[i], row, 0));
        op += w * (turn(q, p) + cell(js[i], row, 1).xyz);
        on += w * turn(q, n);
    }
}

// the face travels with the move: the spare number of the first bones holds its shapes and where the eyes look
vec4 facing(float row, int from)
{
    return vec4(cell(from, row, 1).w, cell(from + 1, row, 1).w, cell(from + 2, row, 1).w, cell(from + 3, row, 1).w);
}

// soft flesh: how far this point goes, and how its normal tips, for each of a few shapes (bin/eridu/flesh.py)
void yield_(float place, inout vec3 p, inout vec3 n)
{
    int slot = int(place + 0.5) - 2;
    int many = int(soft.x + 0.5);
    if (slot < 0 || many == 0)
        return;
    int across = int(soft.y + 0.5), first = int(soft.z + 0.5);
    ivec2 at = ivec2(slot % across * many * 2, slot / across);
    for (int i = 0; i < many; ++i) {
        float c = cell(first + i, rowA, 1).w;
        if (mixB > 0.001)
            c = mix(c, cell(first + i, rowB, 1).w, mixB);
        c += sway[i / 4][i % 4];
        p += c * texelFetch(flesh, at + ivec2(i * 2, 0), 0).xyz;
        n += c * texelFetch(flesh, at + ivec2(i * 2 + 1, 0), 0).xyz;
    }
    n = normalize(n);
}

void MAIN()
{
    vec3 p = VERTEX;
    vec3 n = NORMAL;
    vec4 fa = faceA;
    vec4 fb = faceB;
    vec2 ey = eyes;
    if (COLOR.r > 0.5) {
        fa = clamp(fa + mix(facing(rowA, 0), facing(rowB, 0), mixB), 0.0, 1.0);
        fb = clamp(fb + mix(facing(rowA, 4), facing(rowB, 4), mixB), 0.0, 1.0);
        ey += mix(facing(rowA, 8), facing(rowB, 8), mixB).xy * (1.0 - heed);
    }
    fa.x = min(fa.x, 1.0 - fa.y);      // smiling eyes are shut already
    p += fa.x * (MORPH_POSITION(0) - VERTEX) + fa.y * (MORPH_POSITION(1) - VERTEX)
       + fa.z * (MORPH_POSITION(2) - VERTEX) + fa.w * (MORPH_POSITION(3) - VERTEX)
       + fb.x * (MORPH_POSITION(4) - VERTEX) + fb.y * (MORPH_POSITION(5) - VERTEX)
       + fb.z * (MORPH_POSITION(6) - VERTEX) + fb.w * (MORPH_POSITION(7) - VERTEX);
    yield_(COLOR.b, p, n);
    headShare = COLOR.r;
    // the eyes slide in their sockets, the head turns about its own joint
    p.xy += ey * COLOR.g;
    vec4 lk = normalize(mix(vec4(0.0, 0.0, 0.0, 1.0), look, COLOR.r));
    p = turn(lk, p - headAt) + headAt;
    n = turn(lk, n);

    vec3 a, an;
    pose(rowA, JOINTS, WEIGHTS, p, n, a, an);
    if (mixB > 0.001) {
        vec3 b, bn;
        pose(rowB, JOINTS, WEIGHTS, p, n, b, bn);
        a = mix(a, b, mixB);
        an = mix(an, bn, mixB);
    }
    an = normalize(an);
    if (rim > 0.0) {
        float far = length(CAMERA_POSITION - a);
        a += an * rim * COLOR.a * clamp(far / 600.0, 0.4, 1.6);
    }
    uv = UV0;
    nrm = normalize((MODEL_MATRIX * vec4(an, 0.0)).xyz);
    vec4 world = MODEL_MATRIX * vec4(a, 1.0);
    wpos = world.xyz;
    POSITION = VIEWPROJECTION_MATRIX * world;
}
