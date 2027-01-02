.pragma library
// The edge layout (ADR-0004). No I/O: Main.qml holds the layout, Drawer.qml
// and ArrangeView.qml ask it where things go.
//
// layout: { top|right|bottom|left: { anchor, items, separators, stretches? } }
//   anchor: "start" (top or left end) | "center" | "end" (bottom or right end)
//   items:  drawer ids, from the start of the edge to its end
//   separators:   the N+1 separators in px: before, between and after the drawers.
//           The stretching one(s) keep a value but it plays no part.
//   stretches: set while a drawer is held at an end the anchor is not at: the
//           separator that stretches instead of the anchor's (move)
// A drawer is on at most one edge; on none, it is off. `last` has the edge each
// one that is off was on: { <id>: edge }.
//
// Edits return a new layout. `fit` bounds how far separators may grow:
//   { length: { <edge>: px }, sizes: { <edge>: { <id>: length } } }

var EDGES = ["top", "right", "bottom", "left"];
var ANCHORS = ["start", "center", "end"];
var JOIN_SEPARATOR = 8;    // before a drawer that joins an edge
var EDGE_SEPARATOR = 24;   // an edge's outer separators when nothing says otherwise

function _sum(a) { return a.reduce((x, y) => x + y, 0); }
function _copy(layout) { return JSON.parse(JSON.stringify(layout)); }
function _separator(v) { const n = Number(v); return isFinite(n) && n > 0 ? Math.round(n) : 0; }

// the separators of an edge that stretch
function stretching(edge) { return _held(edge) ? [edge.stretches] : _byAnchor(edge); }
function _byAnchor(edge) {
    const n = edge.items.length;
    return edge.anchor === "start" ? [n] : edge.anchor === "center" ? [0, n] : [0];
}
function _held(edge) { return edge.stretches !== undefined; }

// separator k stretches from now on; the anchor's own needs no mention
function _stretch(edge, k) {
    delete edge.stretches;
    const own = _byAnchor(edge);
    if (own.length > 1 || own[0] !== k) edge.stretches = k;
}

// the end of its edge a drawer holds to: the anchor, or the end on its side
// of the separator that stretches instead
function holdsTo(edge, id) {
    return !_held(edge) ? edge.anchor : edge.items.indexOf(id) < edge.stretches ? "start" : "end";
}

function edgeOf(layout, id) {
    for (const e of EDGES) if (layout[e].items.indexOf(id) >= 0) return e;
    return "";
}

// a stored layout made whole: every edge, valid anchors and separators, each
// known drawer at most once, unknown ones gone (with the separator after them)
function normalize(stored, ids) {
    const seen = {};
    const out = {};
    for (const e of EDGES) {
        const s = stored && stored[e] && typeof stored[e] === "object" ? stored[e] : {};
        const raw = Array.isArray(s.items) ? s.items : [];
        const rawSeparators = Array.isArray(s.separators) && s.separators.length === raw.length + 1 ? s.separators : null;
        const items = [], separators = [rawSeparators ? _separator(rawSeparators[0]) : EDGE_SEPARATOR];
        raw.forEach((id, i) => {
            if (ids.indexOf(id) < 0 || seen[id]) return;
            seen[id] = true;
            items.push(id);
            separators.push(rawSeparators ? _separator(rawSeparators[i + 1]) : JOIN_SEPARATOR);
        });
        if (!rawSeparators && items.length > 0) separators[separators.length - 1] = EDGE_SEPARATOR;
        out[e] = { anchor: ANCHORS.indexOf(s.anchor) >= 0 ? s.anchor : "end", items: items, separators: separators };
        // it counts separators, so it means nothing once some are gone
        const k = s.stretches;
        if (rawSeparators && items.length === raw.length && items.length > 0
            && typeof k === "number" && k % 1 === 0 && k >= 0 && k <= items.length) _stretch(out[e], k);
    }
    const last = {};
    for (const id of ids) if (!seen[id] && stored && stored.last && EDGES.indexOf(stored.last[id]) >= 0) last[id] = stored.last[id];
    if (Object.keys(last).length > 0) out.last = last;
    return out;
}

// where each drawer's strip on one edge goes: { <id>: { pos, len } }, pos measured
// from the start of the edge. sizes: each strip's length, in item order.
// Too long to fit: the set separators shrink by the same share, then the
// drawers; nothing leaves the edge.
function segments(edge, sizes, length) {
    const st = stretching(edge);
    let g = edge.separators.map((v, i) => st.indexOf(i) >= 0 ? 0 : v);
    let s = sizes.slice();
    const gs = _sum(g), ss = _sum(s);
    if (gs + ss > length) {
        const over = gs + ss - length;
        if (over <= gs) g = g.map(v => v * (gs - over) / gs);
        else { g = g.map(() => 0); s = s.map(v => v * length / ss); }
    }
    const free = length - _sum(g) - _sum(s);
    for (const i of st) g[i] += free / st.length;
    const out = {};
    let pos = 0;
    edge.items.forEach((id, i) => {
        pos += g[i];
        out[id] = { pos: pos, len: s[i] };
        pos += s[i];
    });
    return out;
}

// how much the set separators of `edge` may still grow. A drawer that grows
// later makes them shrink (segments), so no room is kept for that.
function _room(layout, edge, fit) {
    const e = layout[edge];
    const st = stretching(e);
    const set = _sum(e.separators.filter((v, i) => st.indexOf(i) < 0));
    const taken = _sum(e.items.map(id => fit.sizes[edge][id] || 0));
    return Math.max(0, fit.length[edge] - taken - set);
}

// the anchor's separator stretches again, and nothing moves: the one that did
// keeps its size
function _letGo(layout, edge, fit) {
    if (!_held(layout[edge])) return layout;
    const out = _copy(layout);
    out[edge].separators[layout[edge].stretches] = _room(layout, edge, fit);
    delete out[edge].stretches;
    return out;
}

// whether moving drawer i by d takes it off an end that only holding keeps it at
function _leavesEnd(e, i, d) {
    const n = e.items.length;
    return _held(e) && (d > 0 && i === 0 && e.anchor !== "start" && e.separators[0] === 0
                     || d < 0 && i === n - 1 && e.anchor !== "end" && e.separators[n] === 0);
}

// move drawer `id` by `delta` px toward the end of its edge: the separators
// on either side trade, so nothing else moves. Beside the stretching one, the
// other alone changes.
// Pushed until the stretching one has nothing left, the drawer is held there:
// the separator on its other side stretches instead, so it stays when another
// drawer changes length. Moved off the end again, it is let go.
function move(layout, id, delta, fit) {
    const edge = edgeOf(layout, id);
    if (!edge) return layout;
    const i = layout[edge].items.indexOf(id);
    const out = _copy(_leavesEnd(layout[edge], i, delta) ? _letGo(layout, edge, fit) : layout);
    const e = out[edge];
    const st = stretching(e);
    const before = st.indexOf(i) < 0, after = st.indexOf(i + 1) < 0;
    if (!before && !after) return layout;
    let d = delta;
    if (before) d = Math.max(d, -e.separators[i]);
    if (after) d = Math.min(d, e.separators[i + 1]);
    const room = _room(out, edge, fit);
    if (!before) d = Math.max(d, -room);
    if (!after) d = Math.min(d, room);
    // within half a px: lengths are fractions on a scaled screen
    const hold = !before && delta < 0 && d < 0.5 - room || !after && delta > 0 && d > room - 0.5;
    if (d === 0 && !hold) return layout;
    if (before) e.separators[i] += d;
    if (after) e.separators[i + 1] -= d;
    if (hold) {
        for (const k of st) e.separators[k] = 0;
        _stretch(e, before ? i : i + 1);
    }
    return out;
}

// One end of drawer `id`'s strip (side -1: toward the start of the edge, 1: the end)
// pulled out by `by` px: { layout, length }. It takes the space from the separator
// there, so nothing else moves, and stops at the neighbour or at `least`. On a
// centered edge the outer ends move alike, to stay balanced.
function stretchStrip(layout, id, side, by, least, fit) {
    const edge = edgeOf(layout, id), e = layout[edge], len = fit.sizes[edge][id];
    const k = e.items.indexOf(id) + (side > 0 ? 1 : 0), st = stretching(e), gives = st.indexOf(k) >= 0;
    const free = gives ? _room(layout, edge, fit) : e.separators[k];
    const d = Math.round(Math.max(Math.min(0, least - len), Math.min(free, gives ? by * st.length : by)));
    if (gives || d === 0) return { layout: layout, length: len + d };
    const out = _copy(layout);
    out[edge].separators[k] -= d;
    return { layout: out, length: len + d };
}

// swap drawer `id` with its neighbour toward the start (-1) or end (+1); the
// separators stay where they are
function swap(layout, id, dir) {
    const edge = edgeOf(layout, id);
    if (!edge) return layout;
    const items = layout[edge].items;
    const i = items.indexOf(id), j = i + dir;
    if (j < 0 || j >= items.length) return layout;
    const out = _copy(layout);
    out[edge].items[i] = items[j];
    out[edge].items[j] = id;
    return out;
}

// drawer `id` leaves edge `e`: its two separators merge, so the drawers on the
// anchor side stay put
function _takeOff(e, id) {
    const i = e.items.indexOf(id);
    const st = stretching(e);
    const a = e.separators[i], b = e.separators[i + 1];
    e.items.splice(i, 1);
    e.separators.splice(i, 2, st.indexOf(i) >= 0 ? b : st.indexOf(i + 1) >= 0 ? a : a + b);
    if (e.items.length === 0) delete e.stretches;
    else if (_held(e)) _stretch(e, e.stretches > i ? e.stretches - 1 : e.stretches);
}

// drawer `id` to edge `to` ("" = off). It joins at the end away from the
// anchor, JOIN_SEPARATOR from its neighbour, as far as there is room; a held
// drawer keeps its end, so it joins before that one.
function send(layout, id, to, fit) {
    const from = edgeOf(layout, id);
    if (from === to) return layout;
    const out = _copy(layout);
    if (from) _takeOff(out[from], id);
    const last = Object.assign({}, out.last);
    delete last[id];
    if (!to) last[id] = from;
    if (Object.keys(last).length > 0) out.last = last; else delete out.last;
    if (!to) return out;
    const e = out[to];
    const n = e.items.length;
    if (n === 0) {
        // an empty edge's one separator becomes the distance from the anchor end
        e.items = [id];
        e.separators = [e.separators[0], e.separators[0]];
        return out;
    }
    // it goes on the anchor's side of the separator that stretches, with a new
    // separator on its own anchor side
    const atEnd = e.anchor === "end";
    const i = _held(e) ? e.stretches : atEnd ? 0 : n;
    const k = atEnd ? i + 1 : i;
    const gap = i === (atEnd ? n : 0) ? EDGE_SEPARATOR : JOIN_SEPARATOR;
    e.items.splice(i, 0, id);
    e.separators.splice(k, 0, 0);
    if (_held(e)) _stretch(e, atEnd ? i : i + 1);
    e.separators[k] = Math.min(gap, _room(out, to, fit));
    return out;
}

// drawer `id` on or off. On puts it back on the edge it was last on, or the first
// one with room for its strip; with room on none, on the one it was on.
function turn(layout, id, on, fit) {
    if (on === (edgeOf(layout, id) !== "")) return layout;
    if (!on) return send(layout, id, "", fit);
    const was = layout.last && layout.last[id] || "right";
    const holds = e => _sum(layout[e].items.concat([id]).map(d => fit.sizes[e][d] || 0)) <= fit.length[e];
    return send(layout, id, [was, "right", "left", "top", "bottom"].find(holds) || was, fit);
}

// `edge` with its drawers at the given places, in that order, `length` long:
// placed: [{ id, pos, len }]. `id` ("" = none) was put there by hand, so at an
// end the anchor is not at it is held; drawers held before stay so while they
// touch that end.
// A center anchor keeps the drawers balanced: the others move to let `id` have
// its place.
function withPlaces(layout, edge, placed, id, length) {
    const out = _copy(layout);
    const was = layout[edge], e = out[edge], n = placed.length;
    delete e.stretches;
    e.items = placed.map(o => o.id);
    if (n === 0) { e.separators = [EDGE_SEPARATOR]; return out; }
    const ends = placed.map(o => o.pos + o.len);
    e.separators = placed.map((o, i) => Math.max(0, o.pos - (i > 0 ? ends[i - 1] : 0)));
    e.separators.push(Math.max(0, length - ends[n - 1]));
    const touches = k => e.separators[k] <= 0.5;
    if (e.anchor === "center") {
        const i = e.items.indexOf(id);
        if (n < 2 || i > 0 && i < n - 1 || i < 0) return out;
        // both outer separators are as long as the one on its own side
        const k = i === 0 ? 1 : n - 1, side = e.separators[i === 0 ? 0 : n];
        const taken = _sum(placed.map(o => o.len)) + _sum(e.separators.slice(1, n)) - e.separators[k];
        e.separators[k] = Math.max(0, length - 2 * side - taken);
        if (side <= 0.5) { e.separators[0] = e.separators[n] = 0; _stretch(e, k); }
        return out;
    }
    const held = i => e.items[i] === id || _held(was) && was.items.indexOf(e.items[i]) >= 0 && holdsTo(was, e.items[i]) !== was.anchor;
    let k = e.anchor === "end" ? 0 : n;
    if (e.anchor === "end") while (k < n && held(k) && touches(k)) k++;
    else while (k > 0 && held(k - 1) && touches(k)) k--;
    _stretch(e, k);
    return out;
}

// another anchor decides, for held drawers too
function setAnchor(layout, edge, anchor, fit) {
    if (ANCHORS.indexOf(anchor) < 0 || layout[edge].anchor === anchor) return layout;
    const out = _copy(_letGo(layout, edge, fit));
    out[edge].anchor = anchor;
    return out;
}

// ── geometry on screen ──

// drawers stack on the left and right edges, sit side by side on the others
function vertical(edge) { return edge === "left" || edge === "right"; }

// How much of the space reserved along `edge` is only the rim of Ryoku's
// screen frame. A drawer reaches over it, so a pointer pushed against the
// screen edge is on the drawer. A bar's space is the bar's, down to the one
// pixel a hidden bar keeps to be hovered.
//
// reserved: px on the left, top, right and bottom; nothing if not known.
// rail: the bar Ryoku has set up for this edge, if any (its frameBars).
//
// The frame reserves the same on every edge without a bar: 1 px plus its
// thickness, which goes up to 24. A dock adds to that, so more than the
// least-reserved edge is not all rim. An edge with nothing reserved means
// there is no frame.
var RIM_MAX = 25;
function rim(reserved, edge, rail) {
    if (!reserved || reserved.some(v => !(v >= 1)) || _holdsBar(rail)) return 0;
    const px = reserved[["left", "top", "right", "bottom"].indexOf(edge)];
    // 1 px is an edge whose bar is hidden, or a frame with no thickness
    const thinnest = Math.min.apply(null, reserved.filter(v => v > 1).concat(RIM_MAX));
    return px <= thinnest ? px : 0;
}
function _holdsBar(rail) {
    return !!rail && rail.enabled === true
        && ["start", "top", "center", "end", "bottom"].some(zone => Array.isArray(rail[zone]) && rail[zone].length > 0);
}

// The shortest a strip can be: its name or face, and room at both ends for the
// slants, corners and marks of any style, so that another style moves nothing.
var STRIP_MIN = 40;
var TEXT_MAX = 16;     // characters of the user's own on it
function stripLeast(content, thickness) {
    return content > 0 ? Math.max(STRIP_MIN, Math.ceil(content + 2 * (10 + thickness))) : STRIP_MIN;
}

// where a drawer `len` long opens on an edge `length` long: at the middle of its
// strip, as far as the screen allows. `was`: how long it was when it opened; it
// grows from there, so that what is read or clicked in it stays.
function panel(strip, len, was, length) {
    const l = Math.min(len, length);
    const pos = Math.max(0, strip.pos + (strip.len - Math.min(was, length)) / 2);
    return { pos: Math.min(pos, length - l), len: l };
}

// whether two boxes { x, y, w, h } share any space
function overlap(a, b) {
    return !!a && !!b && a.x < b.x + b.w && b.x < a.x + a.w && a.y < b.y + b.h && b.y < a.y + a.h;
}

// the point `along` the edge and `off` px in from it, in a w-by-h window
function point(edge, along, off, w, h) {
    if (edge === "left") return { x: off, y: along };
    if (edge === "right") return { x: w - off, y: along };
    if (edge === "top") return { x: along, y: off };
    return { x: along, y: h - off };
}

// the rectangle { x, y, w, h } in a w-by-h window of a box `len` long at
// `pos` along `edge`, `size` deep, `from` px off the screen edge
function box(edge, pos, len, from, size, w, h) {
    if (edge === "left") return { x: from, y: pos, w: size, h: len };
    if (edge === "right") return { x: w - from - size, y: pos, w: size, h: len };
    if (edge === "top") return { x: pos, y: from, w: len, h: size };
    return { x: pos, y: h - from - size, w: len, h: size };
}
