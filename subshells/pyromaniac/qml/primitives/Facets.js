// SPDX-License-Identifier: GPL-3.0-only
// Low-poly outlines for slabs and clouds.
.pragma library

function _h(n) {
    var x = Math.sin(n * 91.37 + 17.17) * 43758.5453;
    return x - Math.floor(x);
}

// A billowing low-poly cloud hugging a w x h box: `lobes` bumps per long side,
// each bump a 3-vertex facet arc. `t` (seconds) breathes the bumps a little.
// Returns an array of Qt.point, closed (last == first).
function cloud(w, h, seed, t, lobes, depth) {
    if (!w || !h || w <= 0 || h <= 0) return [Qt.point(0, 0)];
    var pts = [];
    var cx = w / 2, cy = h / 2;
    var n = lobes || 7;
    var bump = depth || Math.min(w, h) * 0.07;
    var perim = [];
    // walk the box perimeter clockwise in `segs` steps
    var segsX = n, segsY = Math.max(3, Math.round(n * h / w));
    var i, s, k = 0;
    var push = function(x, y, nx, ny, idx) { perim.push({ x: x, y: y, nx: nx, ny: ny, i: idx }); };
    for (i = 0; i < segsX; i++) push(w * i / segsX, 0, 0, -1, k++);
    for (i = 0; i < segsY; i++) push(w, h * i / segsY, 1, 0, k++);
    for (i = 0; i < segsX; i++) push(w - w * i / segsX, h, 0, 1, k++);
    for (i = 0; i < segsY; i++) push(0, h - h * i / segsY, -1, 0, k++);
    var total = perim.length;
    for (s = 0; s < total; s++) {
        var a = perim[s], b = perim[(s + 1) % total];
        var breathe = Math.sin(t * 0.9 + s * 1.7 + seed) * 0.12;
        var amp = bump * (0.75 + _h(seed + s) * 0.6 + breathe);
        // three facet points per lobe: rise, crest, fall
        for (var f = 0; f < 3; f++) {
            var u = f / 3;
            var x = a.x + (b.x - a.x) * u, y = a.y + (b.y - a.y) * u;
            // corner lobes push diagonally
            var nx = a.nx, ny = a.ny;
            var lift = f === 0 ? 0.25 : f === 1 ? 1.0 : 0.85;
            x += nx * amp * lift + (_h(seed * 3 + s * 7 + f) - 0.5) * bump * 0.25;
            y += ny * amp * lift + (_h(seed * 5 + s * 11 + f) - 0.5) * bump * 0.25;
            pts.push(Qt.point(Math.round(x), Math.round(y)));
        }
    }
    pts.push(pts[0]);
    return pts;
}
