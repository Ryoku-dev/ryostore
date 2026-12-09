.pragma library
.import "draw.js" as Draw

// SVG path data for the decorations behind the hover panels. Pure geometry.

function box(x, y, w, h) {
    return "M" + x + " " + y + "h" + w + "v" + h + "h" + (-w) + "z";
}

// equal dots on a grid
function dots(x, y, cols, rows, step) {
    var out = "";
    for (var i = 0; i < cols; i++)
        for (var j = 0; j < rows; j++)
            out += Draw.circle(x + i * step, y + j * step, 1.5);
    return out;
}

function rings(cx, cy, radii) {
    var out = "";
    for (var i = 0; i < radii.length; i++)
        out += Draw.circle(cx, cy, radii[i]);
    return out;
}

// one row of the wave pattern: nested half circles side by side
function waves(width, y, r, shift) {
    var out = "";
    var parts = [1, 0.68, 0.36];
    for (var cx = shift; cx - r < width; cx += 2 * r)
        for (var i = 0; i < parts.length; i++) {
            var q = r * parts[i];
            out += "M" + (cx - q) + " " + y + "A" + q + " " + q + " 0 0 1 " + (cx + q) + " " + y;
        }
    return out;
}

// leaning bars of a warning band, cut at both ends
function stripes(width, height) {
    var out = "";
    for (var x = 0; x + 8 + height <= width; x += 15)
        out += "M" + (x + height) + " 0h8l" + (-height) + " " + height + "h-8z";
    return out;
}

function ruler(x, bottom, count) {
    var out = "";
    for (var i = 0; i < count; i++) {
        var h = i % 5 === 0 ? 11 : 5;
        out += box(x + i * 7, bottom - h, 1.4, h);
    }
    return out;
}

function barcode(x, y, height) {
    var widths = [3, 1, 1, 4, 2, 1, 3, 1, 2, 4, 1, 1, 3, 2, 1, 4, 1, 2];
    var out = "", at = x;
    for (var i = 0; i < widths.length; i++) {
        if (i % 2 === 0)
            out += box(at, y, widths[i], height);
        at += widths[i] + 1.5;
    }
    return out;
}

// ── Galdr ───────────────────────────────────────────────────────────────
function diamond(x, y, r) {
    return "M" + x + " " + (y - r) + "L" + (x + r) + " " + y + "L" + x + " " + (y + r) + "L" + (x - r) + " " + y + "z";
}

function lattice(x, y, cols, rows, step) {
    var out = "";
    for (var i = 0; i < cols; i++)
        for (var j = 0; j < rows; j++)
            out += diamond(x + i * step, y + j * step, 2.2);
    return out;
}

// ticks hanging from `top`, every fourth one longer
function hanging(x, top, count) {
    var out = "";
    for (var i = 0; i < count; i++)
        out += box(x + i * 6, top, 1.1, i % 4 === 0 ? 9 : 4);
    return out;
}

// ticks climbing the side: `lit` of the eleven marks, from the bottom
function gauge(x, bottom, height, from, to) {
    var out = "";
    for (var k = from; k <= to; k++)
        out += box(x, bottom - k * height / 10, k % 5 === 0 ? 11 : 7, 1.4);
    return out;
}

// the six facets of a cut crystal around (cx, cy), `s` half its height
function facet(i, cx, cy, s) {
    var p = [[0, -1], [0.52, -0.46], [0.4, 0.62], [0.02, 1], [-0.46, 0.58], [-0.5, -0.42]];
    var a = p[i], b = p[(i + 1) % 6];
    return "M" + (cx + a[0] * s) + " " + (cy + a[1] * s) + "L" + (cx + b[0] * s) + " " + (cy + b[1] * s)
        + "L" + (cx - 0.06 * s) + " " + (cy - 0.16 * s) + "z";
}

// traces: [[x, y], [dx, dy], ...] each; the nodes are drawn apart
function traces(runs) {
    var out = "";
    for (var i = 0; i < runs.length; i++) {
        var x = runs[i][0][0], y = runs[i][0][1];
        out += "M" + x + " " + y;
        for (var j = 1; j < runs[i].length; j++) {
            x += runs[i][j][0];
            y += runs[i][j][1];
            out += "L" + x + " " + y;
        }
    }
    return out;
}

function nodes(runs) {
    var out = "";
    for (var i = 0; i < runs.length; i++) {
        var x = runs[i][0][0], y = runs[i][0][1];
        out += box(x - 3, y - 3, 6, 6);
        for (var j = 1; j < runs[i].length; j++) {
            x += runs[i][j][0];
            y += runs[i][j][1];
        }
        out += box(x - 3, y - 3, 6, 6);
    }
    return out;
}

// the engraved standing stone: its outline, then its cleft
function stone(x, y, w, h) {
    function at(a, b) { return (x + w * a) + " " + (y + h * b); }
    return "M" + at(0.2, 1) + "L" + at(0, 0.34) + "L" + at(0.3, 0.05) + "L" + at(0.7, 0) + "L" + at(1, 0.26)
        + "L" + at(0.86, 1) + "z";
}

function cleft(x, y, w, h) {
    function at(a, b) { return (x + w * a) + " " + (y + h * b); }
    return "M" + at(0.3, 0.05) + "L" + at(0.38, 0.5) + "L" + at(0.2, 1) + "M" + at(0.38, 0.5) + "L" + at(1, 0.26);
}
