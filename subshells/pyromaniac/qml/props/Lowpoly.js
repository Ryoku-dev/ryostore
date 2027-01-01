// SPDX-License-Identifier: GPL-3.0-only
// Flat-shaded low-poly mesh builder for ProceduralMesh. Every triangle gets
// its own three vertices, its face normal and a per-face colour jittered by
// a few percent, so the PS2 look comes from the geometry itself.
.pragma library

function _hash(n) {
    var x = Math.sin(n * 127.1 + 311.7) * 43758.5453;
    return x - Math.floor(x);
}

function _hex(c) {
    if (typeof c !== "string") return c;
    var s = c.replace("#", "");
    return [parseInt(s.substr(0, 2), 16) / 255, parseInt(s.substr(2, 2), 16) / 255, parseInt(s.substr(4, 2), 16) / 255];
}

function sub(a, b) { return [a[0] - b[0], a[1] - b[1], a[2] - b[2]]; }
function add(a, b) { return [a[0] + b[0], a[1] + b[1], a[2] + b[2]]; }
function scale(a, s) { return [a[0] * s, a[1] * s, a[2] * s]; }
function cross(a, b) { return [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]]; }
function dot(a, b) { return a[0] * b[0] + a[1] * b[1] + a[2] * b[2]; }
function norm(a) { var l = Math.sqrt(dot(a, a)) || 1; return [a[0] / l, a[1] / l, a[2] / l]; }

function Builder(seed) {
    this.p = [];
    this.n = [];
    this.c = [];
    this.seed = seed || 1;
    this.faces = 0;
    this.jitter = 0.04;
}

// a, b, c: [x,y,z]. col: "#rrggbb" or [r,g,b]. ref: a point inside the solid;
// the winding is flipped if the face would point toward it.
Builder.prototype.tri = function(a, b, c, col, ref) {
    var nn = norm(cross(sub(b, a), sub(c, a)));
    if (ref) {
        var ctr = scale(add(add(a, b), c), 1 / 3);
        if (dot(nn, sub(ctr, ref)) < 0) { var t = b; b = c; c = t; nn = scale(nn, -1); }
    }
    var rgb = _hex(col);
    var j = 1 + (_hash(this.seed * 13.7 + this.faces * 1.618) - 0.5) * 2 * this.jitter;
    var v = [Math.min(1, rgb[0] * j), Math.min(1, rgb[1] * j), Math.min(1, rgb[2] * j)];
    var pts = [a, b, c];
    for (var i = 0; i < 3; i++) {
        this.p.push(pts[i]);
        this.n.push(nn);
        this.c.push(v);
    }
    this.faces++;
};

Builder.prototype.quad = function(a, b, c, d, col, ref) {
    this.tri(a, b, c, col, ref);
    this.tri(a, c, d, col, ref);
};

// Fan-cap a convex polygon of 3D points.
Builder.prototype.cap = function(ring, col, ref) {
    for (var i = 1; i + 1 < ring.length; i++) this.tri(ring[0], ring[i], ring[i + 1], col, ref);
};

// Vertical prism from a convex XZ profile (array of [x, z]) between y0 and y1.
// colors: { side, top, bottom } (null skips a cap); sideColors may be an array
// per edge for two-tone bands.
Builder.prototype.prism = function(profile, y0, y1, colors, offset) {
    var o = offset || [0, 0, 0];
    var ref = [o[0], o[1] + (y0 + y1) / 2, o[2]];
    var bot = [], top = [];
    for (var i = 0; i < profile.length; i++) {
        bot.push([o[0] + profile[i][0], o[1] + y0, o[2] + profile[i][1]]);
        top.push([o[0] + profile[i][0], o[1] + y1, o[2] + profile[i][1]]);
    }
    for (i = 0; i < profile.length; i++) {
        var k = (i + 1) % profile.length;
        var sc = Array.isArray(colors.sides) ? colors.sides[i % colors.sides.length] : colors.side;
        this.quad(bot[i], bot[k], top[k], top[i], sc, ref);
    }
    if (colors.top) this.cap(top, colors.top, ref);
    if (colors.bottom) this.cap(bot, colors.bottom, ref);
};

// Cylinder along +X from x0 to x1, `segs` sides, radius r (or [r0, r1] taper).
Builder.prototype.cylX = function(x0, x1, r, segs, colors, offset, phase) {
    var o = offset || [0, 0, 0];
    var r0 = Array.isArray(r) ? r[0] : r, r1 = Array.isArray(r) ? r[1] : r;
    var ph = phase === undefined ? Math.PI / segs : phase;
    var ref = [o[0] + (x0 + x1) / 2, o[1], o[2]];
    var a = [], b = [];
    for (var i = 0; i < segs; i++) {
        var t = ph + i * 2 * Math.PI / segs;
        a.push([o[0] + x0, o[1] + Math.cos(t) * r0, o[2] + Math.sin(t) * r0]);
        b.push([o[0] + x1, o[1] + Math.cos(t) * r1, o[2] + Math.sin(t) * r1]);
    }
    for (i = 0; i < segs; i++) {
        var k = (i + 1) % segs;
        var sc = Array.isArray(colors.sides) ? colors.sides[i % colors.sides.length] : colors.side;
        this.quad(a[i], a[k], b[k], b[i], sc, ref);
    }
    if (colors.start) this.cap(a, colors.start, ref);
    if (colors.end) this.cap(b, colors.end, ref);
};

// Cylinder along +Z (wheels, rivets).
Builder.prototype.cylZ = function(z0, z1, r, segs, colors, offset) {
    var o = offset || [0, 0, 0];
    var ref = [o[0], o[1], o[2] + (z0 + z1) / 2];
    var a = [], b = [];
    for (var i = 0; i < segs; i++) {
        var t = Math.PI / segs + i * 2 * Math.PI / segs;
        a.push([o[0] + Math.cos(t) * r, o[1] + Math.sin(t) * r, o[2] + z0]);
        b.push([o[0] + Math.cos(t) * r, o[1] + Math.sin(t) * r, o[2] + z1]);
    }
    for (i = 0; i < segs; i++) {
        var k = (i + 1) % segs;
        var sc = Array.isArray(colors.sides) ? colors.sides[i % colors.sides.length] : colors.side;
        this.quad(a[i], a[k], b[k], b[i], sc, ref);
    }
    if (colors.start) this.cap(a, colors.start, ref);
    if (colors.end) this.cap(b, colors.end, ref);
};

Builder.prototype.box = function(x0, y0, z0, x1, y1, z1, colors) {
    this.prism([[x0, z0], [x1, z0], [x1, z1], [x0, z1]], y0, y1, colors, [0, 0, 0]);
};

Builder.prototype.positions = function() {
    return this.p.map(function(v) { return Qt.vector3d(v[0], v[1], v[2]); });
};
Builder.prototype.normals = function() {
    return this.n.map(function(v) { return Qt.vector3d(v[0], v[1], v[2]); });
};
Builder.prototype.colors = function() {
    return this.c.map(function(v) { return Qt.vector4d(v[0], v[1], v[2], 1); });
};

// Smoothed normals: the average of the face normals sharing each position.
// The ink pass extrudes along these in clip space.
Builder.prototype.smoothNormals = function() {
    var acc = {};
    var key = function(v) { return v[0].toFixed(3) + "," + v[1].toFixed(3) + "," + v[2].toFixed(3); };
    for (var i = 0; i < this.p.length; i++) {
        var k = key(this.p[i]);
        acc[k] = acc[k] ? add(acc[k], this.n[i]) : this.n[i].slice();
    }
    var out = [];
    for (i = 0; i < this.p.length; i++) {
        var d = norm(acc[key(this.p[i])]);
        out.push(Qt.vector3d(d[0], d[1], d[2]));
    }
    return out;
};

// Inverted-hull outline: every vertex pushed out along the average of the
// face normals that share its position. Pair with front-face culling.
Builder.prototype.hull = function(amount) {
    var acc = {};
    var key = function(v) { return v[0].toFixed(3) + "," + v[1].toFixed(3) + "," + v[2].toFixed(3); };
    for (var i = 0; i < this.p.length; i++) {
        var k = key(this.p[i]);
        acc[k] = acc[k] ? add(acc[k], this.n[i]) : this.n[i].slice();
    }
    var out = [];
    for (i = 0; i < this.p.length; i++) {
        var d = norm(acc[key(this.p[i])]);
        var q = add(this.p[i], scale(d, amount));
        out.push(Qt.vector3d(q[0], q[1], q[2]));
    }
    return out;
};

// Profile helpers -------------------------------------------------------

// Rectangle w x d with 45 degree chamfered corners of size k, centred.
function chamferRect(w, d, k) {
    var x = w / 2, z = d / 2;
    return [[-x + k, -z], [x - k, -z], [x, -z + k], [x, z - k], [x - k, z], [-x + k, z], [-x, z - k], [-x, -z + k]];
}

// Same, but translated so the profile's right edge sits at x = 0 (for a hinge).
function chamferRectRight(w, d, k) {
    return chamferRect(w, d, k).map(function(p) { return [p[0] - w / 2, p[1]]; });
}
