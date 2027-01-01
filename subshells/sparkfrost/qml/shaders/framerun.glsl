// Where a point lies along an outline: px along it from the top's middle down
// its own side, and which way is along. Corners are mitred, as a joiner would.
float runS;
vec2 runT;
float runD;
void piece(vec2 p, vec2 a, vec2 b, float at) {
    vec2 e = b - a;
    float l = max(length(e), 1e-3);
    e /= l;
    float d = dot(p - a, vec2(e.y, -e.x));
    if (d > runD) {
        runD = d;
        runS = at + dot(p - a, e);
        runT = e;
    }
}
void corner(vec2 p, vec2 mid, float r, float at, float from) {
    // A quarter round its middle, as long as it is a little way out.
    vec2 q = p - mid;
    float a = atan(q.x, -q.y);
    runS = at + (a - from) * (r + reach * 0.4);
    runT = vec2(cos(a), sin(a));
}
void bannerRun(vec2 px) {
    vec2 b = box.zw * 0.5, c = px - box.xy - b;
    float side = c.x < 0.0 ? -1.0 : 1.0;
    vec2 p = vec2(abs(c.x), c.y);
    runD = -1e5;
    if (cutBox < 1.5) {
        float r = cutBox < 0.5 ? b.x : 22.0, f = cutBox < 0.5 ? 12.0 : 22.0, R = r + reach * 0.4, F = f + reach * 0.4;
        float down = (b.x - r) + R * PI * 0.5, foot = down + 2.0 * b.y - r - f;
        if (p.y < -b.y + r) {
            if (p.x > b.x - r)
                corner(p, vec2(b.x - r, -b.y + r), r, b.x - r, 0.0);
            else {
                runS = p.x;
                runT = vec2(1.0, 0.0);
            }
        } else if (p.y < b.y - f) {
            runS = down + p.y + b.y - r;
            runT = vec2(0.0, 1.0);
        } else if (p.x > b.x - f)
            corner(p, vec2(b.x - f, b.y - f), f, foot, PI * 0.5);
        else {
            runS = foot + F * PI * 0.5 + b.x - f - p.x;
            runT = vec2(-1.0, 0.0);
        }
    } else {
        // Cut or pointed: the corners each shape has on this side.
        float hi = 0.0, lo = 0.0;
        vec2 top = vec2(0.0, -b.y), end = vec2(0.0, b.y);
        if (cutBox < 2.5) {
            hi = side > 0.0 ? 12.0 : 30.0;
            lo = side > 0.0 ? 30.0 : 12.0;
        } else if (cutBox < 3.5)
            lo = 12.0;
        else if (cutBox < 4.5)
            hi = 16.0;
        else if (cutBox < 5.5)
            hi = lo = 11.0;
        else {
            hi = side > 0.0 ? 0.0 : 14.0;
            lo = side > 0.0 ? 14.0 : 0.0;
        }
        bool gate = cutBox > 2.5 && cutBox < 3.5, shield = cutBox > 3.5 && cutBox < 4.5;
        vec2 v1 = vec2(b.x - hi, -b.y), v2 = vec2(b.x, -b.y + (gate ? 0.62 * b.x : hi)), v3 = vec2(b.x, b.y - (shield ? 0.62 * b.x : lo)), v4 = vec2(b.x - lo, b.y);
        float s = 0.0;
        if (gate) {
            piece(p, top, v2, 0.0);
            s = length(v2 - top);
        } else {
            piece(p, top, v1, 0.0);
            s = v1.x;
            if (hi > 0.0)
                piece(p, v1, v2, s);
            s += length(v2 - v1);
        }
        piece(p, v2, v3, s);
        s += v3.y - v2.y;
        if (shield)
            piece(p, v3, end, s);
        else {
            if (lo > 0.0)
                piece(p, v3, v4, s);
            piece(p, v4, end, s + length(v4 - v3));
        }
    }
    runT.x *= side;
}
