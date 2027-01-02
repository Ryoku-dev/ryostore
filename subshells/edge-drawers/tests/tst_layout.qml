import QtQuick
import QtTest
import "../qml/drawers/layout.js" as Layout
import "../qml/drawers/drag.js" as Drag

// The edge layout (ADR-0004): where drawers sit, and what each edit does. An
// edge holds its drawers in order with N+1 separators; the anchor picks the
// one that stretches.
TestCase {
    name: "Layout"

    function edge(anchor, items, separators) { return { anchor: anchor, items: items, separators: separators }; }
    function at(seg, id) { return [seg[id].pos, seg[id].len]; }
    // every edge, empty unless given
    function layout(edges) {
        const out = {};
        for (const e of Layout.EDGES) out[e] = edges[e] || edge("end", [], [24]);
        return out;
    }
    // room for everything: a 1000 px edge, every drawer 300 long
    function fit(size) {
        const m = size || 300;
        const f = { length: {}, sizes: {} };
        for (const e of Layout.EDGES) { f.length[e] = 1000; f.sizes[e] = { a: m, b: m, c: m }; }
        return f;
    }

    // ── place ──
    function test_anchor_decides_which_separator_stretches_data() {
        return [
            // sizes a 300, b 200; set separators 24 (outer) and 8 (between)
            { tag: "end: the first stretches", anchor: "end", a: [468, 300], b: [776, 200] },     // 1000-24-200 = 776, 776-8-300
            { tag: "start: the last stretches", anchor: "start", a: [24, 300], b: [332, 200] },
            { tag: "center: both outer ones, equally", anchor: "center", a: [246, 300], b: [554, 200] }, // (1000-508)/2
        ];
    }
    function test_anchor_decides_which_separator_stretches(data) {
        const seg = Layout.segments(edge(data.anchor, ["a", "b"], [24, 8, 24]), [300, 200], 1000);
        compare(at(seg, "a"), data.a);
        compare(at(seg, "b"), data.b);
    }

    // the value kept for the stretching separator plays no part
    function test_stretching_separator_value_is_ignored() {
        const one = Layout.segments(edge("end", ["a"], [24, 40]), [300], 1000);
        const two = Layout.segments(edge("end", ["a"], [500, 40]), [300], 1000);
        compare(at(two, "a"), at(one, "a"));
    }

    // a drawer that grows pushes away from the anchor, never toward it
    function test_growth_moves_only_drawers_beyond_it_data() {
        return [
            { tag: "end anchor", anchor: "end", fixed: "b" },
            { tag: "start anchor", anchor: "start", fixed: "a" },
        ];
    }
    function test_growth_moves_only_drawers_beyond_it(data) {
        const e = edge(data.anchor, ["a", "b"], [24, 8, 24]);
        const before = Layout.segments(e, [300, 200], 1000);
        const after = Layout.segments(e, data.fixed === "b" ? [450, 200] : [300, 350], 1000);
        compare(at(after, data.fixed), at(before, data.fixed));
    }

    function test_too_long_shrinks_separators_first_then_drawers_data() {
        return [
            // 300 + 200 + 24 + 8 = 532 on 520: set separators (32) give 12, by the same share
            { tag: "separators give", length: 520, a: [15, 300], b: [320, 200] },
            // 500 drawers on 400: no separators, drawers by the same share
            { tag: "drawers give", length: 400, a: [0, 240], b: [240, 160] },
        ];
    }
    function test_too_long_shrinks_separators_first_then_drawers(data) {
        const seg = Layout.segments(edge("start", ["a", "b"], [24, 8, 999]), [300, 200], data.length);
        compare(at(seg, "a"), data.a);
        compare(at(seg, "b"), data.b);
    }

    // ── normalize ──
    function test_normalize_data() {
        return [
            { tag: "a drawer on two edges stays on the first",
              stored: { right: edge("end", ["a"], [24, 24]), left: edge("end", ["a", "b"], [24, 8, 24]) },
              right: ["a"], left: ["b"] },
            { tag: "unknown drawers are dropped, missing ones are off",
              stored: { top: edge("start", ["gone", "b"], [8, 8, 8]) }, top: ["b"], right: [], left: [] },
            { tag: "nothing stored: every edge empty", stored: null, right: [], left: [] },
        ];
    }
    function test_normalize(data) {
        const out = Layout.normalize(data.stored, ["a", "b", "c"]);
        for (const e of ["top", "right", "left"]) if (data[e]) compare(out[e].items, data[e], e);
        for (const e of Layout.EDGES) compare(out[e].separators.length, out[e].items.length + 1, e);
        compare(Layout.edgeOf(out, "c"), "");
    }

    function test_normalize_repairs_what_a_hand_edit_breaks() {
        const out = Layout.normalize({ right: { anchor: "sideways", items: ["a", "b"], separators: [24, "x", -5] } }, ["a", "b"]);
        compare(out.right.anchor, "end");
        compare(out.right.separators, [24, 0, 0]);
    }

    // ── move a drawer: its two separators trade, nothing else moves ──
    function test_move_trades_neighbouring_separators() {
        const l = layout({ right: edge("end", ["a", "b", "c"], [24, 40, 40, 24]) });
        const out = Layout.move(l, "b", 16, fit(100));
        compare(out.right.separators, [24, 56, 24, 24]);
        const before = Layout.segments(l.right, [100, 100, 100], 1000), after = Layout.segments(out.right, [100, 100, 100], 1000);
        compare(at(after, "a"), at(before, "a"));
        compare(at(after, "c"), at(before, "c"));
        compare(after.b.pos, before.b.pos + 16);
    }

    function test_move_stops_at_a_neighbour() {
        const l = layout({ right: edge("end", ["a", "b", "c"], [24, 40, 10, 24]) });
        compare(Layout.move(l, "b", 50, fit(100)).right.separators, [24, 50, 0, 24]);
    }

    // next to the stretching separator only the other one changes
    function test_move_beside_the_stretching_separator() {
        const l = layout({ right: edge("end", ["a", "b"], [24, 8, 24]) });
        compare(Layout.move(l, "a", -30, fit(100)).right.separators, [24, 38, 24]);
    }

    // separators can't grow past what fits beside the drawers
    function test_move_is_limited_by_the_room_left() {
        // 300 each: 1000 - 600 = 400 for set separators; 8 + 300 set now
        // (the first one stretches)
        const l = layout({ right: edge("end", ["a", "b"], [24, 8, 300]) });
        // it reached the end, so it is held there: the first is 0 from now on
        compare(Layout.move(l, "a", -200, fit(300)).right.separators, [0, 100, 300]);
    }

    // ── swap with a neighbour ──
    function test_swap() {
        const l = layout({ left: edge("start", ["a", "b", "c"], [8, 16, 32, 0]) });
        const out = Layout.swap(l, "b", 1);
        compare(out.left.items, ["a", "c", "b"]);
        compare(out.left.separators, [8, 16, 32, 0]);
        compare(Layout.swap(l, "a", -1).left.items, ["a", "b", "c"]);
    }

    // ── send to another edge, or off ──
    function test_send_joins_the_end_away_from_the_anchor_data() {
        return [
            { tag: "end anchor: first", anchor: "end", items: ["c", "a"], separators: [24, 8, 24] },
            { tag: "start anchor: last", anchor: "start", items: ["a", "c"], separators: [24, 8, 24] },
            { tag: "center: last", anchor: "center", items: ["a", "c"], separators: [24, 8, 24] },
        ];
    }
    function test_send_joins_the_end_away_from_the_anchor(data) {
        const l = layout({ top: edge(data.anchor, ["a"], [24, 24]), right: edge("end", ["c"], [24, 24]) });
        const out = Layout.send(l, "c", "top", fit(100));
        compare(out.top.items, data.items);
        compare(out.top.separators, data.separators);
        compare(out.right.items, []);
        compare(Layout.edgeOf(out, "c"), "top");
    }

    // an empty edge's one separator becomes the distance from the anchor end
    function test_send_to_an_empty_edge() {
        const l = layout({ right: edge("end", ["a"], [24, 24]), bottom: edge("end", [], [40]) });
        const out = Layout.send(l, "a", "bottom", fit(100));
        compare(out.bottom.items, ["a"]);
        compare(Layout.segments(out.bottom, [100], 1000).a.pos, 860);  // 1000 - 40 - 100
    }

    // leaving an edge keeps the drawers on its anchor side where they were
    function test_leaving_an_edge_keeps_the_anchor_side_still_data() {
        return [
            { tag: "end anchor", anchor: "end", leaves: "a", still: "c" },
            { tag: "start anchor", anchor: "start", leaves: "c", still: "a" },
            { tag: "from the middle, end anchor", anchor: "end", leaves: "b", still: "c" },
        ];
    }
    function test_leaving_an_edge_keeps_the_anchor_side_still(data) {
        const l = layout({ right: edge(data.anchor, ["a", "b", "c"], [24, 8, 16, 24]) });
        const out = Layout.send(l, data.leaves, "", fit(100));
        compare(Layout.edgeOf(out, data.leaves), "");
        compare(out.right.separators.length, 3);
        const sizes = items => items.map(() => 100);
        compare(at(Layout.segments(out.right, sizes(out.right.items), 1000), data.still),
                at(Layout.segments(l.right, sizes(l.right.items), 1000), data.still));
    }

    // an edge left empty keeps its distance from the anchor end for the next
    function test_an_emptied_edge_keeps_its_distance_from_the_anchor() {
        const l = layout({ right: edge("end", ["a"], [24, 40]) });
        const out = Layout.send(Layout.send(l, "a", "", fit(100)), "a", "right", fit(100));
        compare(Layout.segments(out.right, [100], 1000).a.pos, 860);  // 1000 - 40 - 100
    }

    // a drawer arriving where there is no room gets no separator to spare
    function test_send_is_limited_by_the_room_left() {
        const l = layout({ right: edge("end", ["a", "b"], [24, 8, 300]), left: edge("end", ["c"], [24, 24]) });
        const out = Layout.send(l, "c", "right", fit(300));     // 900 of drawers, 308 set already
        compare(out.right.items, ["c", "a", "b"]);
        compare(out.right.separators, [24, 0, 8, 300]);
    }

    // a drawer sent to its own edge stays put
    function test_send_to_its_own_edge_changes_nothing() {
        const l = layout({ right: edge("end", ["a", "b"], [24, 8, 24]) });
        compare(Layout.send(l, "b", "right", fit(100)), l);
    }

    // ── edits never leave a drawer on two edges ──
    function test_every_edit_keeps_each_drawer_in_one_place() {
        let seed = 7;
        const rnd = n => { seed = seed * 48271 % 2147483647; return seed % n; };
        let l = Layout.normalize(null, ["a", "b", "c"]);
        const ids = ["a", "b", "c"], targets = Layout.EDGES.concat([""]);
        for (let i = 0; i < 3000; i++) {
            const id = ids[rnd(3)];
            const e = Layout.edgeOf(l, id);
            const from = l, was = JSON.stringify(l);
            switch (rnd(6)) {
            case 5: {   // a drag of a few steps across the screen
                let d = Drag.begin(l, id, rnd(1000), rnd(1000), { x: 0, y: 0, width: 1000, height: 1000 }, 1000, 1000, fit(250), rnd(2) === 0);
                for (let s = 0; s < 4; s++) d = Drag.move(d, rnd(1000), rnd(1000), rnd(6) === 0, fit(250));
                l = d.layout;
                break;
            }
            case 0: l = Layout.send(l, id, targets[rnd(5)], fit(250)); break;
            case 1: if (e) l = Layout.move(l, id, rnd(601) - 300, fit(250)); break;
            case 2: if (e) l = Layout.swap(l, id, rnd(2) ? 1 : -1); break;
            case 3: l = Layout.setAnchor(l, Layout.EDGES[rnd(4)], ["start", "center", "end"][rnd(3)], fit(250)); break;
            }
            compare(JSON.stringify(from), was, "step " + i + ": changed the layout it was given");
            const seen = [];
            for (const x of Layout.EDGES) {
                compare(l[x].separators.length, l[x].items.length + 1, "step " + i);
                for (const g of l[x].separators) verify(g >= 0, "step " + i + ": negative separator");
                const n = l[x].items.length;
                for (const k of Layout.stretching(l[x])) verify(k >= 0 && k <= n, "step " + i + ": stretches " + k + " of " + n);
                let from = 0;
                const seg = Layout.segments(l[x], l[x].items.map(() => 250), 1000);
                for (const id of l[x].items) { verify(seg[id].pos >= from - 0.01, "step " + i + ": overlap"); from = seg[id].pos + seg[id].len; }
                verify(from <= 1000.01, "step " + i + ": off the edge");
                seen.push(...l[x].items);
            }
            compare(seen.length, new Set(seen).size, "step " + i + ": " + JSON.stringify(l));
        }
    }

    // ── the frame's rim ──
    // reserved: left, top, right, bottom, as Ryoku's Frame.qml adds it up:
    // the bar's size, or 1 px without one, plus the frame's thickness; just
    // 1 px where the bar is hidden
    function test_rim_data() {
        const bar = { enabled: true, top: [], center: ["clock"], bottom: [] };
        const none = { enabled: false, top: ["clock"], center: [], bottom: [] };
        const empty = { enabled: true, start: [], center: [], end: [] };
        return [
            { tag: "no bar, frame 1", reserved: [52, 2, 2, 2], rail: none, want: 2 },
            { tag: "a bar turned on with nothing in it", reserved: [52, 2, 2, 2], rail: empty, want: 2 },
            { tag: "no bar, frame at its thickest (24)", reserved: [76, 25, 25, 25], rail: none, want: 25 },
            { tag: "no bar, frame 0", reserved: [52, 1, 1, 1], rail: none, want: 1 },
            { tag: "no bar here, another edge's bar hidden", reserved: [1, 2, 2, 2], rail: none, want: 2 },
            { tag: "a bar", reserved: [2, 2, 52, 2], rail: bar, want: 0 },
            { tag: "a bar as thin as a frame", reserved: [2, 2, 14, 2], rail: bar, want: 0 },
            { tag: "a hidden bar keeps its pixel", reserved: [2, 2, 1, 2], rail: bar, want: 0 },
            { tag: "a dock on top of the frame", reserved: [52, 2, 22, 2], rail: none, want: 0 },
            { tag: "only docks and bars, no frame", reserved: [0, 42, 20, 0], rail: none, want: 0 },
            { tag: "nothing reserved", reserved: [0, 0, 0, 0], rail: none, want: 0 },
            { tag: "not known (niri)", reserved: undefined, rail: none, want: 0 },
            { tag: "no such rail", reserved: [2, 2, 2, 2], rail: undefined, want: 2 },
        ];
    }
    function test_rim(data) { compare(Layout.rim(data.reserved, "right", data.rail), data.want); }

    // ── a drawer pushed all the way to an end is held there ──
    // positions on a 1000 px edge
    function pos(l, sizes) {
        const s = Layout.segments(l.right, sizes, 1000);
        return l.right.items.map(id => Math.round(s[id].pos));
    }
    function pushed(anchor, id, by, separators) {
        return Layout.move(layout({ right: edge(anchor, ["a", "b"], separators || [24, 8, 100]) }), id, by, fit(100));
    }
    function test_held_drawer_stays_when_another_changes_length_data() {
        return [
            // 100 long each; then the other one 60, then 200
            { tag: "end anchor, first drawer", anchor: "end", id: "a", by: -2000, at: [0, 800], shrunk: [100, 60], small: [0, 840], grown: [100, 200], big: [0, 700] },
            { tag: "start anchor, last drawer", anchor: "start", id: "b", by: 2000, at: [24, 900], shrunk: [60, 100], small: [24, 900], grown: [200, 100], big: [24, 900] },
            { tag: "center anchor", anchor: "center", id: "a", by: -2000, at: [0, 900], shrunk: [100, 60], small: [0, 940], grown: [100, 200], big: [0, 800] },
        ];
    }
    function test_held_drawer_stays_when_another_changes_length(data) {
        const l = pushed(data.anchor, data.id, data.by);
        compare(pos(l, [100, 100]), data.at);
        compare(pos(l, data.shrunk), data.small);
        compare(pos(l, data.grown), data.big);
    }
    function test_one_px_short_is_not_held() {
        const l = pushed("end", "a", -691);     // 1000 - 100 - 200 - 8 = 692 to the end
        compare(pos(l, [100, 100]), [1, 800]);
        compare(pos(l, [100, 60]), [41, 840]);
    }
    function test_a_lone_drawer_is_held() {
        const l = Layout.move(layout({ right: edge("end", ["a"], [24, 40]) }), "a", -2000, fit(100));
        compare(pos(l, [100]), [0]);
        compare(pos(l, [60]), [0]);
    }
    // against a held drawer counts too
    function test_a_drawer_pushed_against_a_held_one_is_held() {
        let l = layout({ right: edge("end", ["a", "b", "c"], [24, 8, 8, 24]) });
        l = Layout.move(l, "a", -2000, fit(100));
        l = Layout.move(l, "b", -2000, fit(100));
        compare(pos(l, [100, 100, 100]), [0, 100, 876]);
        compare(pos(l, [100, 100, 50]), [0, 100, 926]);
    }
    function test_leaving_the_end_lets_go_data() {
        return [
            { tag: "moved", act: l => Layout.move(l, "a", 50, fit(100)) },
        ];
    }
    function test_leaving_the_end_lets_go(data) {
        const l = data.act(pushed("end", "a", -2000));
        compare(pos(l, [100, 100]), [50, 800]);
        compare(pos(l, [100, 60]), [90, 840]);   // holds to the anchor again
    }
    function test_other_edits_keep_it_held() {
        let l = pushed("end", "a", -2000);
        l = Layout.move(l, "b", 30, fit(100));
        compare(pos(l, [100, 100]), [0, 830]);
        l = Layout.move(l, "b", -20, fit(100));
        compare(pos(l, [100, 100]), [0, 810]);
        l = Layout.swap(l, "a", 1);
        compare(l.right.items, ["b", "a"]);
        compare(pos(l, [100, 60]), [0, 850]);
    }
    function test_changing_the_anchor_lets_go() {
        const l = Layout.setAnchor(pushed("end", "a", -2000), "right", "start", fit(100));
        compare(pos(l, [100, 100]), [0, 800]);
        compare(pos(l, [60, 100]), [0, 760]);
    }
    // a new drawer joins without moving the held one or the others
    function test_joining_beside_a_held_drawer_data() {
        return [
            { tag: "end anchor", anchor: "end", id: "a", by: -2000, items: ["a", "c", "b"], at: [0, 692, 800] },
            { tag: "start anchor", anchor: "start", id: "b", by: 2000, items: ["a", "c", "b"], at: [24, 132, 900] },
        ];
    }
    function test_joining_beside_a_held_drawer(data) {
        const l = Layout.send(pushed(data.anchor, data.id, data.by), "c", "right", fit(100));
        compare(l.right.items, data.items);
        compare(pos(l, [100, 100, 100]), data.at);
    }
    function test_joining_a_lone_held_drawer() {
        const l = Layout.move(layout({ right: edge("end", ["a"], [24, 40]) }), "a", -2000, fit(100));
        compare(pos(Layout.send(l, "c", "right", fit(100)), [100, 100]), [0, 876]);  // 24 from the anchor's end
    }
    function test_a_held_drawer_leaving_moves_no_other() {
        const l = Layout.send(pushed("end", "a", -2000), "a", "", fit(100));
        compare(pos(l, [100]), [800]);
        compare(pos(l, [60]), [840]);
    }
    function test_held_survives_saving() {
        const l = pushed("end", "a", -2000), ids = ["a", "b", "c"];
        const saved = Layout.normalize(JSON.parse(JSON.stringify(l)), ids);
        compare(pos(saved, [100, 60]), [0, 840]);
        compare(Layout.normalize(saved, ids), saved);
        // nonsense, or a drawer that no longer exists: the anchor decides
        for (const bad of [-1, 3, 0.5, "x", null]) {
            const e = Object.assign({}, l.right, { stretches: bad });
            compare(Layout.stretching(Layout.normalize({ right: e }, ids).right), [0]);
        }
        compare(Layout.stretching(Layout.normalize(l, ["b"]).right), [0]);
    }
    function test_end_a_drawer_holds_to() {
        const l = pushed("end", "a", -2000);
        compare(Layout.holdsTo(l.right, "a"), "start");
        compare(Layout.holdsTo(l.right, "b"), "end");
        compare(Layout.holdsTo(edge("center", ["a"], [24, 24]), "a"), "center");
    }

    // ── a strip's length ──
    // one end is dragged: it stops at the neighbour, and nothing else moves
    function test_stretch_a_strip_data() {
        const three = anchor => edge(anchor, ["a", "b", "c"], [50, 100, 150, 200]);   // 100 long each, on 1000
        return [
            { tag: "into the separator before it", e: three("end"), id: "b", side: -1, by: 60, at: { a: [250, 100], b: [390, 160], c: [700, 100] } },
            { tag: "into the one after it", e: three("end"), id: "b", side: 1, by: 60, at: { a: [250, 100], b: [450, 160], c: [700, 100] } },
            { tag: "no further than the neighbour", e: three("end"), id: "b", side: -1, by: 900, at: { a: [250, 100], b: [350, 200], c: [700, 100] } },
            { tag: "into the stretching one", e: three("end"), id: "a", side: -1, by: 60, at: { a: [190, 160], b: [450, 100], c: [700, 100] } },
            { tag: "to the end of the edge", e: three("end"), id: "a", side: -1, by: 900, at: { a: [0, 350], b: [450, 100], c: [700, 100] } },
            { tag: "shorter leaves a gap", e: three("end"), id: "b", side: 1, by: -40, at: { a: [250, 100], b: [450, 60], c: [700, 100] } },
            { tag: "not too short", e: three("end"), id: "b", side: 1, by: -90, at: { a: [250, 100], b: [450, 50], c: [700, 100] } },
            { tag: "start: the last one", e: three("start"), id: "c", side: 1, by: 900, at: { a: [50, 100], b: [250, 100], c: [500, 500] } },
            { tag: "alone it can fill the edge", e: edge("center", ["a"], [0, 0]), id: "a", side: 1, by: 900, at: { a: [0, 1000] } },
            { tag: "alone in the center: both ends", e: edge("center", ["a"], [0, 0]), id: "a", side: -1, by: 50, at: { a: [400, 200] } },
        ];
    }
    function test_stretch_a_strip(data) {
        const l = Layout.normalize({ right: data.e }, ["a", "b", "c"]), sizes = { a: 100, b: 100, c: 100 };
        const r = Layout.stretchStrip(l, data.id, data.side, data.by, 50, { length: { right: 1000 }, sizes: { right: sizes } });
        sizes[data.id] = r.length;
        const got = Layout.segments(r.layout.right, r.layout.right.items.map(id => sizes[id]), 1000), at = {};
        for (const id in got) at[id] = [Math.round(got[id].pos), Math.round(got[id].len)];
        compare(at, data.at);
    }

    // ── where a drawer opens ──
    function test_a_drawer_opens_at_the_middle_of_its_strip_data() {
        return [
            { tag: "taller than its strip", strip: [400, 100], len: 300, at: 300 },
            { tag: "shorter than its strip", strip: [400, 400], len: 200, at: 500 },
            { tag: "near an end it stays on the screen", strip: [900, 80], len: 300, at: 700 },
            { tag: "near the other", strip: [0, 80], len: 300, at: 0 },
            { tag: "it grew: its start stays", strip: [400, 100], len: 400, was: 300, at: 300 },
            { tag: "and moves only for the edge's end", strip: [700, 100], len: 500, was: 300, at: 500 },
            { tag: "longer than the edge", strip: [400, 100], len: 1200, at: 0 },
        ];
    }
    function test_a_drawer_opens_at_the_middle_of_its_strip(data) {
        const p = Layout.panel({ pos: data.strip[0], len: data.strip[1] }, data.len, data.was || data.len, 1000);
        compare(p.pos, data.at); compare(p.len, Math.min(1000, data.len));
    }
    function test_overlap() {
        const r = (x, y, w, h) => ({ x: x, y: y, w: w, h: h });
        compare(Layout.overlap(r(0, 0, 10, 10), r(9, 9, 10, 10)), true);
        compare(Layout.overlap(r(0, 0, 10, 10), r(10, 0, 10, 10)), false);     // side by side
        compare(Layout.overlap(r(0, 0, 10, 10), null), false);
    }
}
