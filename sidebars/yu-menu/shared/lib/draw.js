.pragma library

// SVG path data for the sliders, the ink shapes and the icons. Pure geometry.

function n(v) {
    return Math.round(v * 100) / 100;
}

function polygon(points) {
    var out = "";
    for (var i = 0; i < points.length; i++)
        out += (i ? "L" : "M") + n(points[i][0]) + " " + n(points[i][1]);
    return out + "Z";
}

// Segments of a slider between x = from and x = to: upright blocks (skew 0) or
// leaning shards. `width` is the whole track; blocks are cut at `to`.
function segments(width, from, to, top, height, size, gap, skew) {
    var out = "";
    for (var x = 0; x + size <= width + 0.01; x += size + gap) {
        var a = Math.max(x, from), b = Math.min(x + size, to);
        if (b - a < 0.5)
            continue;
        out += polygon([[a + skew, top], [b + skew, top], [b, top + height], [a, top + height]]);
    }
    return out;
}

// Small marks every `step` pixels, under the shard slider.
function ticks(width, step, top, height) {
    var out = "";
    for (var x = 0; x <= width; x += step)
        out += polygon([[x, top], [x + 1.4, top], [x + 1.4, top + height], [x, top + height]]);
    return out;
}

// A cut gem centred on (cx, cy): its outline and its facet lines.
function crystal(cx, cy, w, h) {
    var l = cx - w / 2, r = cx + w / 2, t = cy - h / 2, b = cy + h / 2;
    return {
        body: polygon([[cx, t], [r, cy - h * 0.18], [r - w * 0.14, cy + h * 0.3], [cx + w * 0.04, b],
            [l + w * 0.14, cy + h * 0.28], [l, cy - h * 0.16]]),
        facets: "M" + n(cx) + " " + n(t) + "L" + n(cx - w * 0.06) + " " + n(cy - h * 0.08)
            + "L" + n(cx + w * 0.04) + " " + n(b)
            + "M" + n(l) + " " + n(cy - h * 0.16) + "L" + n(cx - w * 0.06) + " " + n(cy - h * 0.08)
            + "L" + n(r) + " " + n(cy - h * 0.18)
    };
}

// A repeatable 0..1 sequence, so a brush stroke keeps its shape between frames.
function noise(seed, i) {
    var v = Math.sin(seed * 12.9898 + i * 78.233) * 43758.5453;
    return v - Math.floor(v);
}

// A brush stroke from x0 to x1 around the line y: thick at the start, thinner
// and uneven towards the end.
function stroke(x0, x1, y, head, tail, seed) {
    var length = x1 - x0;
    if (length < 1)
        return "";
    var steps = Math.max(2, Math.round(length / 18));
    var top = [], bottom = [];
    for (var i = 0; i <= steps; i++) {
        var t = i / steps;
        var half = (head + (tail - head) * t) / 2;
        var x = x0 + length * t;
        var wobble = (noise(seed, i) - 0.5) * 1.6;
        top.push([x, y - half + wobble]);
        bottom.unshift([x, y + half + (noise(seed + 3, i) - 0.5) * 1.4]);
    }
    top.unshift([x0 - head * 0.45, y + head * 0.1]);
    return polygon(top.concat(bottom));
}

// An irregular drop of ink around (cx, cy), drawn with smooth curves.
function blob(cx, cy, r, seed, roughness) {
    var count = 9, points = [];
    var rough = roughness === undefined ? 0.34 : roughness;
    for (var i = 0; i < count; i++) {
        var angle = i / count * Math.PI * 2;
        var radius = r * (1 - rough / 2 + noise(seed, i) * rough);
        points.push([cx + Math.cos(angle) * radius, cy + Math.sin(angle) * radius]);
    }
    var mid = function(a, b) { return [(a[0] + b[0]) / 2, (a[1] + b[1]) / 2]; };
    var start = mid(points[count - 1], points[0]);
    var out = "M" + n(start[0]) + " " + n(start[1]);
    for (var j = 0; j < count; j++) {
        var end = mid(points[j], points[(j + 1) % count]);
        out += "Q" + n(points[j][0]) + " " + n(points[j][1]) + " " + n(end[0]) + " " + n(end[1]);
    }
    return out + "Z";
}

function circle(cx, cy, r) {
    return "M" + n(cx - r) + " " + n(cy)
        + "a" + n(r) + " " + n(r) + " 0 1 0 " + n(r * 2) + " 0"
        + "a" + n(r) + " " + n(r) + " 0 1 0 " + n(-r * 2) + " 0Z";
}

// An open brush circle (enso) as a filled ring: from `start` degrees, `sweep`
// long, `thick` at the start and thinning out.
function enso(cx, cy, r, start, sweep, thick) {
    var steps = 24, outer = [], inner = [];
    for (var i = 0; i <= steps; i++) {
        var t = i / steps;
        var angle = (start + sweep * t) * Math.PI / 180;
        var half = thick * (1 - 0.75 * t) / 2;
        outer.push([cx + Math.cos(angle) * (r + half), cy + Math.sin(angle) * (r + half)]);
        inner.unshift([cx + Math.cos(angle) * (r - half), cy + Math.sin(angle) * (r - half)]);
    }
    return polygon(outer.concat(inner));
}

// A line through the values (0..1) of a history, filling the box.
function line(values, width, height) {
    if (!values || values.length === 0)
        return "";
    var list = values.length === 1 ? [values[0], values[0]] : values;
    var out = "";
    for (var i = 0; i < list.length; i++)
        out += (i ? "L" : "M") + n(i / (list.length - 1) * width) + " "
            + n(height - Math.max(0, Math.min(1, list[i])) * height);
    return out;
}

// Icons on a 24 x 24 box. "stroke" ones are outlines, the others are filled.
var ICONS = {
    bluetooth: { d: "M7 7.5L17 16.5L12 21V3L17 7.5L7 16.5", stroke: true },
    mic: { d: "M9 6a3 3 0 0 1 6 0v5a3 3 0 0 1-6 0zM5.5 11a6.5 6.5 0 0 0 13 0M12 17.5V21M8.5 21h7", stroke: true },
    headphones: { d: "M4 17v-4a8 8 0 0 1 16 0v4M4 14h3.500v6H4zM16.5 14H20v6h-3.500z", stroke: true },
    wifi: { d: "M3 9.5Q12 2 21 9.5M6.2 13Q12 8.4 17.8 13M9.4 16.4Q12 14.6 14.6 16.4M11.2 19.6a.8 .8 0 1 0 1.6 0a.8 .8 0 1 0 -1.6 0", stroke: true },
    wifiOff: { d: "M3 9.5Q12 2 21 9.5M11.2 19.6a.8 .8 0 1 0 1.6 0a.8 .8 0 1 0 -1.6 0M4 21L20 5", stroke: true },
    ethernet: { d: "M9 3h6v6H9zM3 15h6v6H3zM15 15h6v6h-6zM12 9v3M6 15v-3h12v3", stroke: true },
    speaker: { d: "M3 9h4l5-4.5v15L7 15H3zM15.5 9Q17.8 12 15.5 15M18.3 6.5Q22.4 12 18.3 17.5", stroke: true },
    speakerOff: { d: "M3 9h4l5-4.5v15L7 15H3zM16 9.5l5 5M21 9.5l-5 5", stroke: true },
    bell: { d: "M4 17.5h16M6 17.5V11a6 6 0 0 1 12 0v6.5M10 20.5h4", stroke: true },
    bellOff: { d: "M4 17.5h16M6 17.5V11a6 6 0 0 1 12 0v6.5M10 20.5h4M4 3l16 18", stroke: true },
    power: { d: "M12 3v9M7.5 6.2a8.2 8.2 0 1 0 9 0", stroke: true },
    lock: { d: "M5 10.5h14V20H5zM8 10.5V8a4 4 0 0 1 8 0v2.5", stroke: true },
    moon: { d: "M14 3.5a9 9 0 1 0 6.5 13A8 8 0 0 1 14 3.5z", stroke: true },
    restart: { d: "M19.5 12a7.5 7.5 0 1 1-2.6-5.7M18.5 2.8v4.4h-4.4", stroke: true },
    play: { d: "M7 4.5L19.5 12L7 19.5z", stroke: false },
    pause: { d: "M6.5 5h4v14h-4zM13.5 5h4v14h-4z", stroke: false },
    next: { d: "M5 5l11 7l-11 7zM17 5h2.4v14H17z", stroke: false },
    previous: { d: "M19 5L8 12l11 7zM4.6 5H7v14H4.6z", stroke: false },
    note: { d: "M12 3.5h2c.5 3 5 3.6 4.5 8.5c-.8-2.600-2.600-3.600-4.5-4v9.5a4 3.200 0 1 1-2-2.800z", stroke: false },
    check: { d: "M5 12.5l4.5 4.5L19 7", stroke: true },
    sliders: { d: "M3 7h11M18 7h3M14 4.5h4v5h-4zM3 17h3M10 17h11M6 14.500h4v5H6z", stroke: true },
    phone: { d: "M7 3h10v18H7zM10.5 18h3", stroke: true },
    phoneOff: { d: "M7 3h10v18H7zM10.5 18h3M3.5 4L20.5 20", stroke: true },
    ring: { d: "M8 16v-5a4 4 0 0 1 8 0v5zM10.5 19.5h3M4.500 7q-2 5 0 10M19.500 7q2 5 0 10", stroke: true },
    send: { d: "M12 15V4M7.500 8.500L12 4l4.500 4.500M5 15v5h14v-5", stroke: true },
    clipboard: { d: "M6 5h12v16H6zM9 3h6v4H9zM9 12h6M9 16h6", stroke: true },
    folder: { d: "M3 6h6.500l2.500 3h9v11H3z", stroke: true },
    logout: { d: "M10 4H4v16h6M10 12h10M16 8l4 4-4 4", stroke: true },
    chevronRight: { d: "M9 6l6 6-6 6", stroke: true },
    chevronDown: { d: "M6 9l6 6 6-6", stroke: true },
    micOff: { d: "M9 6a3 3 0 0 1 6 0v5a3 3 0 0 1-6 0zM5.5 11a6.5 6.5 0 0 0 13 0M12 17.5V21M8.5 21h7M4 3l16 18", stroke: true },
    sun: { d: "M8.5 12a3.5 3.5 0 1 0 7 0a3.5 3.5 0 1 0 -7 0M12 2.5v3M12 18.5v3M2.5 12h3M18.5 12h3M5.3 5.3l2.1 2.1M16.6 16.6l2.1 2.1M5.3 18.7l2.1-2.1M16.6 7.4l2.1-2.1", stroke: true },
    keyboard: { d: "M3 6.5h18v11H3zM6.5 10h.1M10 10h.1M14 10h.1M17.5 10h.1M8 14h8", stroke: true },
    cup: { d: "M5 9h11v5a5.5 5.5 0 0 1-11 0zM16 10.5h1.5a2.5 2.5 0 0 1 0 5H16M8.5 3.5v2.5M12.5 3.5v2.5", stroke: true },
    gamepad: { d: "M7.5 7h9a5 5 0 0 1 0 10h-9a5 5 0 0 1 0-10zM6.5 12h4M8.5 10v4M15.5 11h.1M17.5 13h.1", stroke: true },
    capture: { d: "M3.5 8V3.5H8M16 3.5h4.500V8M20.500 16v4.500H16M8 20.500H3.500V16M9 12a3 3 0 1 0 6 0a3 3 0 1 0-6 0", stroke: true },
    mouse: { d: "M6 9a6 6 0 0 1 12 0v6a6 6 0 0 1-12 0zM12 6.5v4", stroke: true },
    battery: { d: "M3 7.5h15v9H3zM21 10.5v3M6 10.5v3M9 10.5v3", stroke: true },
    grid: { d: "M4 4h6v6H4zM14 4h6v6h-6zM4 14h6v6H4zM14 14h6v6h-6z", stroke: true },
    window: { d: "M3.500 5h17v14h-17zM3.500 9h17", stroke: true }
};
