.pragma library

// Outline geometry for yu-dock: chamfered polygons, half-plane clipping for the
// facet wipe and light bar, and the deterministic ink shapes. No Math.random:
// the same seed always draws the same shape, so a repaint never moves an edge.

// Polygon of a w x h box with 45-degree cuts of c px. "diagonal" cuts only the
// top right and bottom left corners, otherwise all four.
function chamfer(w, h, c, diagonal) {
    if (c <= 0)
        return [[0, 0], [w, 0], [w, h], [0, h]];
    var p = [];
    if (diagonal)
        p.push([0, 0]);
    else
        p.push([0, c], [c, 0]);
    p.push([w - c, 0], [w, c]);
    if (diagonal)
        p.push([w, h]);
    else
        p.push([w, h - c], [w - c, h]);
    p.push([c, h], [0, h - c]);
    return p;
}

// Keep the part of a convex polygon where a*x + b*y <= k.
function clip(points, a, b, k) {
    var out = [];
    for (var i = 0; i < points.length; i++) {
        var p = points[i];
        var q = points[(i + 1) % points.length];
        var dp = a * p[0] + b * p[1] - k;
        var dq = a * q[0] + b * q[1] - k;
        if (dp <= 0)
            out.push(p);
        if ((dp < 0 && dq > 0) || (dp > 0 && dq < 0)) {
            var t = dp / (dp - dq);
            out.push([p[0] + (q[0] - p[0]) * t, p[1] + (q[1] - p[1]) * t]);
        }
    }
    return out;
}

// Distance along the 45-degree front: runs along the dock's long axis.
function front(horizontal, w, h) {
    // d = a*x + b*y + c0, from 0 to w + h
    return horizontal ? { a: 1, b: -1, c0: h } : { a: -1, b: 1, c0: w };
}

// The polygon swept up to distance `to` (facet wipe).
function wiped(points, horizontal, w, h, to) {
    var f = front(horizontal, w, h);
    return clip(points, f.a, f.b, to - f.c0);
}

// The slice of the polygon between two distances (the light bar).
function band(points, horizontal, w, h, from, to) {
    var f = front(horizontal, w, h);
    return clip(clip(points, f.a, f.b, to - f.c0), -f.a, -f.b, -(from - f.c0));
}

// SVG path of a polygon. A degenerate polygon draws nothing.
function path(points) {
    if (points.length < 3)
        return "M 0 0";
    var d = "";
    for (var i = 0; i < points.length; i++)
        d += (i === 0 ? "M " : " L ") + points[i][0].toFixed(2) + " " + points[i][1].toFixed(2);
    return d + " Z";
}

function hash01(i, seed) {
    var s = Math.sin(i * 127.1 + seed * 311.7) * 43758.5453;
    return s - Math.floor(s);
}

function noise(u, seed) {
    var a = u / 17, i = Math.floor(a), t0 = a - i, t = t0 * t0 * (3 - 2 * t0);
    var n1 = hash01(i, seed) * (1 - t) + hash01(i + 1, seed) * t;
    var b = u / 5.3, j = Math.floor(b), g0 = b - j, g = g0 * g0 * (3 - 2 * g0);
    var n2 = hash01(j, seed + 9) * (1 - g) + hash01(j + 1, seed + 9) * g;
    return n1 * 0.7 + n2 * 0.3;
}

function seedFrom(text) {
    var h = 7;
    for (var i = 0; i < text.length; i++)
        h = (h * 31 + text.charCodeAt(i)) % 9973;
    return h;
}

// Irregular closed patch around (cx, cy). Radius factor is lo + span * noise.
// The sampled points are joined by curves, so the edge bleeds and never facets.
function blob(cx, cy, rx, ry, seed, lo, span) {
    var pts = [];
    var n = 28;
    for (var i = 0; i < n; i++) {
        var a = i / n * Math.PI * 2;
        var k = lo + span * noise(i * 7, seed);
        pts.push([cx + rx * k * Math.cos(a), cy + ry * k * Math.sin(a)]);
    }
    function mid(p, q) { return ((p[0] + q[0]) / 2).toFixed(2) + " " + ((p[1] + q[1]) / 2).toFixed(2); }
    var d = "M " + mid(pts[n - 1], pts[0]);
    for (var j = 0; j < n; j++)
        d += " Q " + pts[j][0].toFixed(2) + " " + pts[j][1].toFixed(2) + " " + mid(pts[j], pts[(j + 1) % n]);
    return d + " Z";
}

// n small irregular dots scattered inside a w x h box, m px from its edges.
function speckles(w, h, n, seed, m, unit) {
    var d = "";
    for (var i = 0; i < n; i++) {
        var x = m + hash01(i * 3 + 1, seed) * Math.max(1, w - 2 * m);
        var y = m + hash01(i * 3 + 2, seed) * Math.max(1, h - 2 * m);
        var r = (0.6 + 1.7 * Math.pow(hash01(i * 3 + 3, seed), 2.2)) * unit;
        for (var j = 0; j < 7; j++) {
            var a = j / 7 * Math.PI * 2;
            var rr = r * (0.8 + 0.4 * hash01(i * 11 + j, seed + 5));
            d += (j === 0 ? "M " : " L ") + (x + rr * Math.cos(a)).toFixed(2) + " " + (y + rr * Math.sin(a)).toFixed(2);
        }
        d += " Z ";
    }
    return d === "" ? "M 0 0" : d;
}

// An ink brush stroke from x0 to x1 around cy, swelling and thinning with the
// noise and lighter where it starts. The noise follows x, so a growing stroke
// keeps the edge it already has.
function brush(x0, x1, cy, thick, seed) {
    if (x1 - x0 < 1)
        return "M 0 0";
    var top = [], low = [];
    for (var x = x0; ; x += 5) {
        var at = Math.min(x, x1);
        var taper = 0.4 + 0.6 * Math.min(1, (at - x0) / 30);
        top.push([at, cy - thick * taper * (0.28 + 0.5 * noise(at * 1.4, seed))]);
        low.unshift([at, cy + thick * taper * (0.28 + 0.5 * noise(at * 1.4, seed + 3))]);
        if (x >= x1)
            break;
    }
    return path(top.concat(low));
}
