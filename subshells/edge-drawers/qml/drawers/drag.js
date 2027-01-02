.pragma library
.import "layout.js" as Layout
// A drawer dragged in the Arrange view: where it is, and the layout it would
// leave if let go now. No I/O; ArrangeView.qml draws it.
//
// On an edge it slides along it like a browser tab: it follows the pointer
// over its neighbours, which step aside. Pulled away from the edge it is in
// the hand, and follows the pointer anywhere; its place is then on the edge
// nearest to the pointer. Close to an edge it clicks on and slides there.
//
// drag: {
//   id, start,       the drawer, and the layout the drag began with
//   w, h, fit,       the window's size, and layout.js's `fit`
//   on,              the edge it slides along, "" = in the hand
//   shape,           the edge whose shape it has: the last it was on, "" = none
//   target,          the edge it lands on, "" = off
//   layout,          with the drawer landed
//   along, across,   the point it is gripped by, as shares of its length and depth
//   index,           its place among the others on the target edge
//   entered,         the place it came to that edge at; -1 = not there yet
//   gripDepth,       how far from its edge the pointer was when it got on it
//   offEdge, rejoin  the edge it was just pulled off, and how near the pointer
//                    must get to put it back; "" once it is well away
// }

var DEPTH = 56;      // of a drawer in the Arrange view, and how near an edge it clicks on
var PULL = 24;       // px away from the edge that take it off
var REJOIN = 16;     // px back that put it on again
var EDGE_SLACK = 32; // px another edge must be nearer before the place moves there
var SWAP_SLACK = 6;  // px past a neighbour's middle before it steps aside
var GAP = 8;         // kept to a neighbour that has to make room
var CHIP = { w: 120, h: 36 };   // a drawer that is off

// start dragging `id` at x, y of a w-by-h window. box: where it is drawn now.
// inHand: take it off its edge at once. loose: it is not on its edge yet, but
// on the way there from another drag.
function begin(layout, id, x, y, box, w, h, fit, inHand, loose) {
    const edge = Layout.edgeOf(layout, id);
    const share = (v, from, size) => Math.max(0, Math.min(1, (v - from) / size));
    const sx = share(x, box.x, box.width), sy = share(y, box.y, box.height);
    const upright = Layout.vertical(edge);
    const d = {
        id: id, start: layout, layout: layout, w: w, h: h, fit: fit,
        on: inHand || loose ? "" : edge, shape: edge, target: edge,
        along: upright ? sy : sx, across: upright ? sx : sy,
        index: -1, entered: -1, gripDepth: 0, offEdge: "", rejoin: 0
    };
    if (edge) d.gripDepth = _depth(d, edge, x, y);
    if (inHand) { d.offEdge = edge; d.rejoin = -1; }
    return d;
}

// the drag with the pointer at x, y. overOff: on the card that turns it off.
// fit: as it is now, a drawer can change length meanwhile
function move(drag, x, y, overOff, fit) {
    const d = Object.assign({}, drag, { fit: fit });
    if (d.on && _depth(d, d.on, x, y) > d.gripDepth + PULL) {
        d.offEdge = d.on;
        d.rejoin = d.gripDepth + PULL - REJOIN;
        d.on = "";
    }
    if (d.offEdge && _depth(d, d.offEdge, x, y) > DEPTH + PULL) d.offEdge = "";
    if (!d.on && !overOff) {
        const near = Layout.EDGES.filter(e => _depth(d, e, x, y) <= (e === d.offEdge ? d.rejoin : DEPTH));
        if (near.length > 0) {
            d.on = d.shape = near.reduce((a, b) => _depth(d, b, x, y) < _depth(d, a, x, y) ? b : a);
            d.gripDepth = _depth(d, d.on, x, y);
            d.offEdge = "";
            d.entered = -1;    // where it clicks on
        }
    }
    const target = d.on || (overOff ? "" : _nearest(d, x, y));
    if (target !== d.target) d.index = d.entered = -1;
    d.target = target;
    _land(d, target === "" ? 0 : Layout.vertical(target) ? y : x);
    return d;
}

// the layout with drawer `id` on `edge`, at the corner where that starts (end -1) or ends (1)
function around(layout, id, edge, end, w, h, fit) {
    const d = { id: id, start: layout, w: w, h: h, fit: fit, on: "", target: edge, along: 0.5, index: -1, entered: -1 };
    _land(d, end < 0 ? 0 : fit.length[edge]);
    return Layout.move(d.layout, id, -end * Layout.EDGE_SEPARATOR, fit);
}

function _depth(d, edge, x, y) {
    return edge === "left" ? x : edge === "right" ? d.w - x : edge === "top" ? y : d.h - y;
}
function _nearest(d, x, y) {
    const far = e => _depth(d, e, x, y) - (e === d.target ? EDGE_SLACK : 0);
    return Layout.EDGES.reduce((a, b) => far(b) < far(a) ? b : a);
}

// sets d.layout, d.index and d.entered; at: the pointer, along the target edge
function _land(d, at) {
    const from = Layout.edgeOf(d.start, d.id);
    let out = d.start;
    if (from && from !== d.target) out = Layout.withPlaces(out, from, _home(d, from).filter(o => o.id !== d.id), "", d.fit.length[from]);
    if (d.target) {
        const T = d.fit.length[d.target], len = d.fit.sizes[d.target][d.id] || 0;
        const s = Math.max(0, Math.min(T - len, Math.round(at - d.along * len)));
        const placed = _place(d, from, s, at + (0.5 - d.along) * len, len, T);
        out = Layout.withPlaces(out, d.target, placed, d.id, T);
    }
    d.layout = out;
}

// where an edge's drawers were when the drag began
function _home(d, edge) {
    const items = d.start[edge].items, sizes = items.map(id => d.fit.sizes[edge][id] || 0);
    const seg = Layout.segments(d.start[edge], sizes, d.fit.length[edge]);
    return items.map((id, i) => ({ id: id, pos: seg[id].pos, len: sizes[i] }));
}
function _middle(o) { return o.pos + o.len / 2; }
function _end(o) { return o.pos + o.len; }

// Everything on the target edge with the drawer at `s`, or as near as fits.
// On the edge it slides past the others: one steps aside, by the drawer's
// length, once the drawer's front edge is over that one's middle, and back
// again likewise. In the hand over another edge it only looks for the nearest
// place, so the others stay; `middle` is its own, which may be off the edge.
function _place(d, from, s, middle, len, T) {
    const all = _home(d, d.target);
    const began = all.findIndex(o => o.id === d.id);
    const rest = all.filter(o => o.id !== d.id);
    const n = rest.length;
    let back = len + GAP, forth = len + GAP;    // how far the passed ones step
    if (began >= 0) {
        // it leaves its own space here, so no more than that and the gap kept
        const own = all[began];
        back = len + Math.min(GAP, Math.max(0, (began < n ? rest[began].pos : T) - _end(own)));
        forth = len + Math.min(GAP, Math.max(0, own.pos - (began > 0 ? _end(rest[began - 1]) : 0)));
        d.entered = began;
    } else if (!d.on || d.entered < 0) {
        let i = d.index < 0 ? rest.filter(o => _middle(o) < middle).length : d.index;
        while (i < n && middle > _middle(rest[i]) + SWAP_SLACK) i++;
        while (i > 0 && middle < _middle(rest[i - 1]) - SWAP_SLACK) i--;
        d.index = d.entered = i;
        return _fit(rest, i, d.id, s, len, T);
    }
    const passed = i => {
        const out = rest.map(o => Object.assign({}, o));
        for (let j = d.entered; j < i; j++) out[j].pos = Math.max(out[j].pos - back, j > 0 ? _end(out[j - 1]) : 0);
        for (let j = d.entered - 1; j >= i; j--) out[j].pos = Math.min(out[j].pos + forth, (j < n - 1 ? out[j + 1].pos : T) - out[j].len);
        return out;
    };
    // a drawer that could step only part of the way comes back later, never at
    // the point where it stepped aside
    const wentBack = j => j >= d.entered ? Math.min(_middle(passed(j + 1)[j]), _middle(rest[j]) - len) : _middle(rest[j]);
    const wentOn = j => j < d.entered ? Math.max(_middle(passed(j)[j]), _middle(rest[j]) + len) : _middle(rest[j]);
    let i = d.index < 0 ? d.entered : d.index;
    while (i < n && s + len > wentOn(i) + SWAP_SLACK) i++;
    while (i > 0 && s < wentBack(i - 1) - SWAP_SLACK) i--;
    d.index = i;
    return _fit(passed(i), i, d.id, s, len, T);
}

// the drawer at `i` among the others, as near to `s` as its neighbours allow;
// where the space is too short they move over
function _fit(others, i, id, s, len, T) {
    const clamp = (v, lo, hi) => Math.max(lo, Math.min(hi, v));
    const out = others.slice(0, i).concat([{ id: id, pos: s, len: len }], others.slice(i)).map(o => Object.assign({}, o));
    const lo = i > 0 ? _end(out[i - 1]) : 0, hi = (i < others.length ? out[i + 1].pos : T) - len;
    if (hi >= lo - 0.5) { out[i].pos = clamp(s, lo, Math.max(lo, hi)); return out; }
    const total = list => list.reduce((sum, o) => sum + o.len, 0);
    const gaps = (i > 0 ? 1 : 0) + (i < others.length ? 1 : 0);
    const gap = total(out) + gaps * GAP <= T ? GAP : 0;
    const a = i > 0 ? lo + gap : 0, b = i < others.length ? hi - gap : hi;
    const first = total(out.slice(0, i)) + (i > 0 ? gap : 0);
    const last = T - len - total(out.slice(i + 1)) - (i < others.length ? gap : 0);
    out[i].pos = clamp(clamp(s, Math.min(a, b), Math.max(a, b)), first, Math.max(first, last));
    let limit = out[i].pos - gap;
    for (let j = i - 1; j >= 0; j--) { out[j].pos = Math.min(out[j].pos, limit - out[j].len); limit = out[j].pos; }
    limit = _end(out[i]) + gap;
    for (let j = i + 1; j < out.length; j++) { out[j].pos = Math.max(out[j].pos, limit); limit = _end(out[j]); }
    return out;
}

// ── how it is drawn while dragged ──

// its size: as on the edge it was last on; one from the tray is a small chip
function size(d) {
    if (!d.shape) return CHIP;
    const len = d.fit.sizes[d.shape][d.id] || 0;
    return Layout.vertical(d.shape) ? { w: DEPTH, h: len } : { w: len, h: DEPTH };
}
// the point it is gripped by, as shares of its width and height
function grip(d) {
    return Layout.vertical(d.shape) ? { x: d.across, y: d.along } : { x: d.along, y: d.across };
}
// its top left corner with the pointer at x, y, drawn w by h and
// gripped at gx, gy. loose: 0 on its edge .. 1 in the hand
function corner(d, x, y, w, h, gx, gy, loose) {
    const hand = { x: x - gx * w, y: y - gy * h };
    if (!d.shape || loose >= 1) return hand;
    const up = Layout.vertical(d.shape);
    const len = up ? h : w;
    const pos = Math.max(0, Math.min((up ? d.h : d.w) - len, up ? hand.y : hand.x));
    const rail = Layout.box(d.shape, pos, len, 0, up ? w : h, d.w, d.h);
    return { x: rail.x + (hand.x - rail.x) * loose, y: rail.y + (hand.y - rail.y) * loose };
}
