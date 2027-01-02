import QtQuick
import QtTest
import "../qml/drawers"
import "../qml/drawers/layout.js" as Layout

// The Arrange view driven with the mouse: a drawer slid along its edge, and one
// pulled off it and carried to another. 1920 x 1080; every drawer 100 long on
// the side edges and 200 on the top and bottom ones.
Item {
    id: root
    width: 10; height: 10

    component FakeDrawer: QtObject {
        id: fake
        required property string drawerId
        readonly property string label: fake.drawerId.toUpperCase()
        readonly property real stripLeast: 40
        property real own: 0                // its strip's length, once changed
        readonly property var cfg: ({ stripLength: fake.own })
        function set(key, value) { fake.own = value; }
        property string page: "main"
        property string opened: ""
        function open(screen, how) { fake.opened = screen + " " + how; }
    }
    FakeDrawer { id: drawerA; drawerId: "a" }
    FakeDrawer { id: drawerB; drawerId: "b" }
    FakeDrawer { id: drawerC; drawerId: "c" }
    FakeDrawer { id: drawerD; drawerId: "d" }
    FakeDrawer { id: drawerE; drawerId: "e" }
    QtObject {
        id: fakeSvc
        property var layout
        readonly property var cfg: ({ shared: { stripStyle: "cyber" } })
        property var sizes: ({ side: 100, flat: 200 })
        property var drawers: [drawerA, drawerB, drawerC]
        function drawer(id) { return fakeSvc.drawers.find(d => d.drawerId === id); }
        function setLayout(l) { fakeSvc.layout = Layout.normalize(l, fakeSvc.drawers.map(d => d.drawerId)); }
        function size(edge, id) { return fakeSvc.drawer(id).own || (Layout.vertical(edge) ? fakeSvc.sizes.side : fakeSvc.sizes.flat); }
        function segmentsOn(edge, length) {
            const e = fakeSvc.layout[edge];
            return Layout.segments(e, e.items.map(id => fakeSvc.size(edge, id)), length);
        }
        function fit(w, h) {
            const f = { length: {}, sizes: {} };
            for (const e of Layout.EDGES) {
                f.length[e] = Layout.vertical(e) ? h : w;
                f.sizes[e] = {};
                for (const d of fakeSvc.drawers) f.sizes[e][d.drawerId] = fakeSvc.size(e, d.drawerId);
            }
            return f;
        }
        property int ended: 0
        function endArrange() { fakeSvc.ended++; }
        property int hub: 0
        function openPane() { fakeSvc.hub++; }
    }
    Component { id: viewC; ArrangeView { svc: fakeSvc; modelData: ({ name: "TEST-1" }); width: 1920; height: 1080 } }

    TestCase {
        name: "Arrange"
        when: windowShown
        property var win: null
        function edge(anchor, items, separators) { return { anchor: anchor, items: items, separators: separators }; }
        function start(edges) {
            fakeSvc.ended = 0;
            for (const d of fakeSvc.drawers) d.own = 0;
            fakeSvc.sizes = { side: 100, flat: 200 };
            fakeSvc.setLayout(edges);
            win = viewC.createObject(null);
            win.visible = true;
            waitForRendering(win.contentItem);
        }
        function cleanup() { if (win) win.destroy(); win = null; fakeSvc.setLayout({}); fakeSvc.drawers = [drawerA, drawerB, drawerC]; wait(0); }
        function at(e) {
            const s = fakeSvc.segmentsOn(e, Layout.vertical(e) ? 1080 : 1920);
            return fakeSvc.layout[e].items.map(id => id + Math.round(s[id].pos)).join(" ");
        }
        function press(x, y, button) { mousePress(win.contentItem, x, y, button); }
        function go(x, y, x2, y2, button) {
            for (let i = 1; i <= 12; i++) mouseMove(win.contentItem, x + (x2 - x) * i / 12, y + (y2 - y) * i / 12, -1, button);
        }
        function drag(x, y, x2, y2, button) {
            press(x, y, button); go(x, y, x2, y2, button); mouseRelease(win.contentItem, x2, y2, button);
        }
        function rect(id) { const r = findChild(win.contentItem, "drawer:" + id); return [r.x, r.y, r.width, r.height].map(Math.round); }
        function release(x, y, button) { mouseRelease(win.contentItem, x, y, button === undefined ? Qt.LeftButton : button); }
        // a 400-500, b 600-700, c 800-900 on the right edge
        readonly property var three: ({ right: edge("end", ["a", "b", "c"], [24, 100, 100, 180]) })

        // ── a strip's length ──
        function test_either_end_can_be_dragged_data() {
            // b is 600-700, with a up to 500 and c from 800
            return [
                { tag: "its start", y: 605, to: 555, at: "a400 b550 c800", len: 150 },
                { tag: "its end", y: 695, to: 735, at: "a400 b600 c800", len: 140 },
                { tag: "shorter", y: 605, to: 635, at: "a400 b630 c800", len: 70 },
                { tag: "it stops at its neighbour", y: 605, to: 100, at: "a400 b500 c800", len: 200 },
                { tag: "and at 40 px", y: 695, to: 300, at: "a400 b600 c800", len: 40 },
            ];
        }
        function test_either_end_can_be_dragged(data) {
            start(three); drag(1890, data.y, 1890, data.to, Qt.LeftButton);
            compare(at("right"), data.at); compare(drawerB.own, data.len); compare(rect("b")[3], data.len);
            compare(drawerA.own, 0); compare(drawerC.own, 0);
        }
        // the space between drawers is what they leave; it can't be picked or dragged
        function test_a_gap_is_nothing_to_grab_data() { return [{ tag: "between two", y: 550 }, { tag: "at the end", y: 990 }]; }
        function test_a_gap_is_nothing_to_grab(data) {
            start(three); mouseClick(win.contentItem, 1890, 650);
            const was = JSON.stringify(fakeSvc.layout);
            mouseClick(win.contentItem, 1900, data.y); compare(win.selected.id, "b");
            drag(1900, data.y, 1900, data.y + 40, Qt.LeftButton);
            compare(JSON.stringify(fakeSvc.layout), was); compare(win.selected.id, "b");
        }
        function test_the_keys_every_drawer_has() {
            start(three); const card = findChild(win.contentItem, "card"), low = card.height;
            for (const [k, m] of [[Qt.Key_Slash, Qt.ControlModifier], [Qt.Key_F1, Qt.NoModifier]]) {
                keyClick(k, m); verify(card.height > low); keyClick(k, m); compare(card.height, low);
            }
            compare(fakeSvc.ended, 0);
            fakeSvc.hub = 0; keyClick(Qt.Key_Comma, Qt.ControlModifier); compare([fakeSvc.ended, fakeSvc.hub], [1, 1]);
        }
        // ── the keys that go by the drawers' own convention ──
        readonly property int ctrl: Qt.ControlModifier
        readonly property int ctrlShift: Qt.ControlModifier | Qt.ShiftModifier
        readonly property var spread: ({ right: edge("end", ["a", "b"], [24, 24, 24]), left: edge("start", ["c"], [24, 24]) })
        function pick(name) { const p = findChild(win.contentItem, "pick-" + name); verify(p, name); mouseClick(p); wait(20); }
        function on() { return Layout.EDGES.map(e => fakeSvc.layout[e].items.join("")).join("|"); }
        // types what a Vim user would: "l" looks right, "L" carries right
        function type(text) {
            for (const c of text) keyClick(c === "?" ? Qt.Key_Question : c.toLowerCase(), c !== c.toLowerCase() ? Qt.ShiftModifier : Qt.NoModifier);
        }
        // a and b down the right edge, c left, d at the bottom, e off
        readonly property var around: ({ right: edge("end", ["a", "b"], [24, 24, 24]), left: edge("start", ["c"], [24, 24]), bottom: edge("center", ["d"], [24, 24]) })
        function five(edges) { fakeSvc.drawers = [drawerA, drawerB, drawerC, drawerD, drawerE]; start(edges); }
        function test_a_direction_selects_what_lies_there_data() {
            return [
                { tag: "along the edge", from: "a", type: "j", to: "b" }, { tag: "and back", from: "b", type: "k", to: "a" },
                { tag: "around the corner", from: "b", type: "j", to: "d" }, { tag: "nothing around it", from: "a", type: "k", to: "a" },
                { tag: "to the middle", from: "a", type: "h", to: "e" }, { tag: "and on across", from: "a", type: "hh", to: "c" },
                { tag: "from the middle", from: "e", type: "j", to: "d" }, { tag: "to an empty edge", from: "e", type: "k", to: "e" },
                { tag: "out of the screen", from: "a", type: "l", to: "a" }, { tag: "up from the bottom", from: "d", type: "k", to: "e" },
            ];
        }
        function test_a_direction_selects_what_lies_there(row) {
            const arrows = { h: Qt.Key_Left, j: Qt.Key_Down, k: Qt.Key_Up, l: Qt.Key_Right };
            five(around); const was = JSON.stringify(fakeSvc.layout);
            win.selKey = "d:" + row.from; type(row.type); compare(win.selected.id, row.to);
            win.selKey = "d:" + row.from; for (const c of row.type) keyClick(arrows[c]); compare(win.selected.id, row.to);
            compare(JSON.stringify(fakeSvc.layout), was);
        }
        // several in the middle lie side by side; with none there it goes straight across
        function test_through_a_full_middle_and_an_empty_one() {
            five({ right: edge("end", ["a"], [24, 24]), left: edge("start", ["b"], [24, 24]) }); const seen = [];
            for (const c of "hhhhlllll") { type(c); seen.push(win.selected.id); }
            compare(seen.join(""), "edcbcdeaa");
            five({ right: edge("end", ["a", "d", "e"], [24, 24, 24, 24]), left: edge("start", ["b", "c"], [24, 24, 24]) });
            win.selKey = "d:a"; type("h"); compare(win.selected.edge, "left"); type("l"); compare(win.selected.edge, "right");
        }
        function test_shift_carries_it_data() {
            return [
                { tag: "past its neighbour", from: "a", type: "J", want: "|ba|d|c" }, { tag: "around the corner", from: "b", type: "J", want: "|a|db|c" },
                { tag: "and back", from: "b", type: "JK", want: "|a|d|c" , back: true }, { tag: "to an empty edge", from: "a", type: "K", want: "a|b|d|c" },
                { tag: "off", from: "a", type: "H", want: "|b|d|c" }, { tag: "off and across", from: "a", type: "HH", want: "|b|d|", left: "a" },
                { tag: "on", from: "e", type: "K", want: "e|ab|d|c" }, { tag: "out of the screen", from: "a", type: "L", want: "|ab|d|c" },
                { tag: "up off the bottom", from: "d", type: "K", want: "|ab||c" },
            ];
        }
        function test_shift_carries_it(row) {
            five(around); win.selKey = "d:" + row.from; type(row.type); compare(win.selected.id, row.from);
            if (row.left) { compare(fakeSvc.layout.left.items.slice().sort().join(""), "ac"); return; }
            compare(on(), row.want);
        }
        // it lands beside the corner it came around, whatever the edge's anchor
        function test_around_a_corner_it_lands_beside_it_data() {
            const out = [];
            for (const a of Layout.ANCHORS) for (const from of ["left", "right"]) for (const others of [[], ["b"]]) out.push({ tag: [a, from, others.length].join(" "), anchor: a, from: from, others: others });
            return out;
        }
        function test_around_a_corner_it_lands_beside_it(row) {
            start({ [row.from]: edge("start", ["a"], [24, 24]), top: edge(row.anchor, row.others, row.others.length ? [300, 300] : [24]) });
            win.selKey = "d:a"; type("K"); const items = fakeSvc.layout.top.items;
            compare(items[row.from === "left" ? 0 : items.length - 1], "a");
            const s = fakeSvc.segmentsOn("top", 1920).a, away = Math.round(row.from === "left" ? s.pos : 1920 - s.pos - s.len); if (row.anchor === "center" && !row.others.length) compare(away, 860);      // alone, it is in the middle
            else verify(away <= 24, away);
            type(row.from === "left" ? "H" : "L"); compare(Layout.edgeOf(fakeSvc.layout, "a"), row.from);
        }
        function test_ctrl_nudges_it() {
            start(three); win.selKey = "d:b"; keyClick(Qt.Key_J, ctrl); compare(at("right"), "a400 b608 c800");
            keyClick(Qt.Key_Up, ctrl); compare(at("right"), "a400 b600 c800"); keyClick(Qt.Key_J, ctrlShift); compare(at("right"), "a400 b601 c800");
            keyClick(Qt.Key_H, ctrl); compare(at("right"), "a400 b601 c800"); compare(win.selected.id, "b");
        }

        function test_turning_off() {
            start(spread); const card = findChild(win.contentItem, "sure");
            type("d"); compare(on(), "|ab||c"); compare(card.text, "Press d again to turn off A"); type("jk"); verify(!card.text.startsWith("Press")); type("d"); compare(on(), "|ab||c");
            type("d"); compare(on(), "|b||c"); compare(win.selected.id, "a"); verify(card.text.startsWith("Shift + arrow puts A on that edge"), card.text);
            type("dd"); compare(on(), "|b||c"); type("L"); compare(on().length, 6); compare(Layout.edgeOf(fakeSvc.layout, "a"), "right");
            type("x"); compare(on(), "|b||c"); win.selKey = "d:b"; keyClick(Qt.Key_Delete); compare(on(), "|||c");
        }
        function test_undo_takes_back_every_change() {
            start(three); const card = findChild(win.contentItem, "sure"), seen = []; win.selKey = "d:b"; verify(card.text.indexOf("undo") < 0);
            const now = () => at("right") + " " + drawerB.own + fakeSvc.layout.right.anchor;
            for (const act of [() => { for (let i = 0; i < 3; i++) keyClick(Qt.Key_J, ctrl); }, () => { type("--"); }, () => type("K"), () => type("a"), () => type("x"), () => type("H"),
                () => { const r = rect("c"); drag(r[0] + 20, r[1] + 50, 960, 540, Qt.LeftButton); wait(500); }, () => { const r = rect("a"); drag(r[0] + 20, r[1] + 5, r[0] + 20, r[1] - 40, Qt.LeftButton); }]) {
                seen.push(JSON.stringify(fakeSvc.layout) + now()); act(); verify(JSON.stringify(fakeSvc.layout) + now() !== seen[seen.length - 1], seen.length);
            }
            verify(card.text.indexOf("u to undo") >= 0);
            while (seen.length) { type("u"); compare(JSON.stringify(fakeSvc.layout) + now(), seen.pop()); }
            verify(card.text.indexOf("undo") < 0); type("u"); compare(at("right"), "a400 b600 c800");
        }
        function test_undo_passes_over_what_came_to_nothing() {
            start(three); win.selKey = "d:b"; type("x"); wait(20); press(1890, 850); go(1890, 850, 1000, 700, Qt.LeftButton); keyClick(Qt.Key_Escape); release(1000, 700); wait(500);
            compare(on(), "|ac||"); type("u"); compare(at("right"), "a400 b600 c800");
        }
        function test_the_keys_that_leave_and_help() {
            start(three); const card = findChild(win.contentItem, "card"), low = card.height; type("?"); verify(card.height > low); type("?"); compare(card.height, low);
            for (const [k, m] of [[Qt.Key_N, ctrl], [Qt.Key_D, ctrl], [Qt.Key_Z, ctrl], [Qt.Key_J, Qt.AltModifier]]) keyClick(k, m);
            compare(on(), "|abc||"); compare(fakeSvc.ended, 0); type("q"); compare(fakeSvc.ended, 1); fakeSvc.hub = 0; type(","); compare(fakeSvc.hub, 1);
        }
        function test_the_menu_moves_with_the_same_letters() {
            start(spread); keyClick(Qt.Key_Return); wait(20); const m = findChild(win.contentItem, "arrange-menu"); verify(m.visible); compare(fakeSvc.ended, 0);
            type("jjk"); keyClick(Qt.Key_Return); compare(on(), "|b|a|c");      // top, bottom, left: the second
        }
        function test_the_menu_of_a_drawer_data() { return [{ tag: "right click" }, { tag: "Ctrl+M", mods: ctrl }, { tag: "m", mods: 0 }]; }
        function test_the_menu_of_a_drawer(row) {
            start(spread); const m = findChild(win.contentItem, "arrange-menu");
            const ask = id => { win.selKey = "d:" + id; if (row.mods !== undefined) keyClick(Qt.Key_M, row.mods); else { const r = rect(id); mouseClick(win.contentItem, r[0] + r[2] / 2, r[1] + r[3] / 2, Qt.RightButton); } wait(20); verify(m.visible); };
            ask("a"); pick("Move to the top edge"); compare(on(), "a|b||c"); compare(win.selected.id, "a");
            ask("a"); pick("Turn off"); compare(on(), "|b||c"); ask("a"); pick("Turn on, bottom edge"); compare(on(), "|b|a|c");
            ask("b"); keyClick(Qt.Key_Escape); verify(!m.visible); compare(fakeSvc.ended, 0);
            ask("b"); pick("Settings…"); compare([fakeSvc.ended, drawerB.page, drawerB.opened], [1, "settings", "TEST-1 key"]);
        }
        function test_the_menu_of_an_edge() {
            start(spread); type("M"); wait(20); pick("Down"); compare(fakeSvc.layout.right.anchor, "start");
            keyClick(Qt.Key_M, ctrlShift); wait(20); pick("Turn its 2 drawers off"); compare(on(), "|||c");
            win.selKey = "d:a"; keyClick(Qt.Key_M, ctrlShift); verify(!findChild(win.contentItem, "arrange-menu").visible);    // on no edge
        }
        function test_the_card_fits_a_low_screen() {
            start(three); win.height = 700; click("more"); wait(20); const c = findChild(win.contentItem, "card"); verify(c.y >= 0 && c.y + c.height <= 700, c.y + " " + c.height);
        }
        function test_tab_goes_from_drawer_to_drawer() {
            start({ right: edge("end", ["a", "b"], [24, 24, 24]) }); const seen = [win.selected.id];
            for (let i = 0; i < 3; i++) { keyClick(Qt.Key_Tab); seen.push(win.selected.id); }
            compare(seen, ["a", "b", "c", "a"]);
        }
        function test_there_and_back_in_one_drag_changes_nothing() {
            start(three); press(1890, 605); go(1890, 605, 1890, 100, Qt.LeftButton); go(1890, 100, 1890, 605, Qt.LeftButton); release(1890, 605);
            compare(at("right"), "a400 b600 c800"); compare(drawerB.own, 100);
        }
        function test_alone_it_can_take_the_whole_edge() {
            start({ top: edge("center", ["a"], [24, 24]) });
            drag(1055, 20, 1919, 20, Qt.LeftButton); compare(at("top"), "a0"); compare(drawerA.own, 1920);
        }
        function test_plus_and_minus_change_the_selected_one() {
            start({ right: edge("end", ["a"], [100, 100]) });
            keyClick(Qt.Key_Minus); compare(drawerA.own, 92);
            keyClick(Qt.Key_Minus, Qt.ControlModifier); compare(drawerA.own, 91);
            keyClick(Qt.Key_Plus); compare(drawerA.own, 99);
        }
        // with no space left at one end, the other
        function test_plus_grows_where_there_is_space() {
            start({ right: Object.assign(edge("end", ["a"], [0, 100]), { stretches: 1 }) }); compare(at("right"), "a0");
            keyClick(Qt.Key_Plus); compare(drawerA.own, 108); compare(at("right"), "a0");
        }

        // ── along its edge, like a browser tab ──
        function test_along_the_edge_data() {
            return [
                { tag: "into free space", from: 650, to: 680, at: "a400 b630 c800" },
                { tag: "stops short of a neighbour it covers less than half", from: 650, to: 790, at: "a400 b700 c800" },
                // c steps back by b's length and 8 px, b lands where it is
                { tag: "past one: its front edge is over the middle", from: 650, to: 860, at: "a400 c692 b810" },
                { tag: "past one, upward", from: 650, to: 440, at: "b390 a508 c800" },
                { tag: "past several at once", from: 850, to: 430, at: "c380 a508 b708" },
                { tag: "all the way to the top", from: 850, to: 0, at: "c0 a508 b708" },
                { tag: "all the way to the bottom", from: 450, to: 1079, at: "b492 c692 a980" },
                { tag: "a little off its edge", from: 650, to: 680, x2: 1870, at: "a400 b630 c800" },
            ];
        }
        function test_along_the_edge(data) {
            start(three);
            drag(1890, data.from, data.x2 || 1890, data.to, Qt.LeftButton);
            compare(at("right"), data.at);
        }
        // wherever it is grabbed, the drawer decides, not the pointer
        function test_swap_does_not_depend_on_where_it_is_grabbed() {
            for (const grab of [15, 50, 85]) {
                start(three);
                drag(1890, 600 + grab, 1890, 600 + grab + 150, Qt.LeftButton);
                compare(at("right"), "a400 b700 c800");
                cleanup();
                start(three);
                drag(1890, 600 + grab, 1890, 600 + grab + 160, Qt.LeftButton);
                compare(fakeSvc.layout.right.items, ["a", "c", "b"]);
                cleanup();
            }
        }
        function test_it_follows_the_pointer_over_its_neighbour() {
            start(three);
            press(1890, 650, Qt.LeftButton);
            for (const y of [660, 700, 745, 780, 850, 1000]) {
                mouseMove(win.contentItem, 1890, y, -1, Qt.LeftButton);
                compare(rect("b"), [1864, y - 50, 56, 100]);
            }
            release(1890, 1000);
        }
        function test_shaking_at_the_swap_changes_nothing() {
            start(three);
            press(1890, 650, Qt.LeftButton);
            go(1890, 650, 1890, 810, Qt.LeftButton);
            const order = JSON.stringify(fakeSvc.layout.right.items);
            for (const y of [807, 811, 806, 810]) {
                mouseMove(win.contentItem, 1890, y, -1, Qt.LeftButton);
                compare(JSON.stringify(fakeSvc.layout.right.items), order);
            }
            go(1890, 806, 1890, 650, Qt.LeftButton);
            compare(at("right"), "a400 b600 c800");     // back where it was, all of it
            release(1890, 650);
        }
        function test_into_a_corner_stays_on_the_edge() {
            start(three);
            drag(1890, 450, 1900, 1, Qt.LeftButton);
            compare(at("right"), "a0 b600 c800");
            compare(at("top"), "");
        }

        // ── off its edge, in the hand ──
        readonly property var both: ({
            right: edge("end", ["c"], [24, 480]),                // c 500-600
            top: edge("end", ["a", "b"], [24, 400, 300])          // a 820-1020, b 1420-1620
        })
        function test_a_short_pull_takes_it_off_data() {
            return [
                { tag: "20 px: still on", dx: 20, button: Qt.LeftButton, x: 1864 },
                { tag: "30 px: in the hand", dx: 30, button: Qt.LeftButton, x: 1834 },
                { tag: "right button: at once", dx: 10, button: Qt.RightButton, x: 1854 },
            ];
        }
        function test_a_short_pull_takes_it_off(data) {
            start(both);
            press(1890, 550, data.button);
            mouseMove(win.contentItem, 1890 - data.dx, 550, -1, data.button);
            wait(300);
            compare(rect("c"), [data.x, 500, 56, 100]);
            release(1890 - data.dx, 550, data.button);
        }
        function test_in_the_hand_it_follows_everywhere_and_keeps_its_shape() {
            start(both);
            press(1890, 550, Qt.LeftButton);
            go(1890, 550, 1500, 700, Qt.LeftButton); wait(300);
            for (const p of [[1500, 700], [600, 800], [400, 300], [700, 200]]) {
                mouseMove(win.contentItem, p[0], p[1], -1, Qt.LeftButton);
                compare(rect("c"), [p[0] - 26, p[1] - 50, 56, 100]);
            }
            release(700, 200);
        }
        function test_near_an_edge_it_turns_and_clicks_on() {
            start(both);
            press(1890, 550, Qt.LeftButton);
            go(1890, 550, 1200, 30, Qt.LeftButton); wait(300);
            compare(rect("c"), [1100, 0, 200, 56]);
            compare(findChild(win.contentItem, "landing").visible, false);       // it is where it lands
            // and there it slides like on its own edge
            mouseMove(win.contentItem, 1210, 40, -1, Qt.LeftButton);
            compare(rect("c"), [1110, 0, 200, 56]);
            release(1210, 40);
            compare(at("top"), "a820 c1110 b1420");
        }
        function test_let_go_it_snaps_to_the_closest_edge_data() {
            return [
                { tag: "top, before the others", x: 400, y: 200, top: "c300 a820 b1420" },
                { tag: "top, between them", x: 1200, y: 200, top: "a820 c1100 b1420" },
                { tag: "top, after them", x: 1800, y: 20, top: "a820 b1420 c1700" },
                { tag: "bottom", x: 300, y: 1000, bottom: "c200" },
                { tag: "left", x: 200, y: 700, left: "c650" },
                { tag: "back to its own", x: 1600, y: 400, right: "c350" },
            ];
        }
        function test_let_go_it_snaps_to_the_closest_edge(data) {
            start(both);
            press(1890, 550, Qt.LeftButton);
            go(1890, 550, 1400, 760, Qt.LeftButton);
            go(1400, 760, data.x, data.y, Qt.LeftButton);
            wait(300);
            const l = findChild(win.contentItem, "landing"), e = ["top", "bottom", "left", "right"].find(e => data[e]);
            if (data.y !== 20) verify(l.visible);
            const shown = [l.x, l.y, l.width, l.height].map(Math.round);
            release(data.x, data.y);
            compare(at(e), data[e]);
            // it was shown where it lands, and glides there
            wait(500);
            compare(rect("c"), shown);
        }
        function test_the_others_keep_their_places_when_it_leaves() {
            start(three);
            drag(1890, 650, 300, 1000, Qt.LeftButton);
            compare(at("right"), "a400 c800");
            compare(at("bottom"), "b200");
        }
        function test_a_tight_spot_makes_room() {
            start({ right: edge("end", ["c"], [24, 480]), top: edge("end", ["a", "b"], [24, 20, 300]) });  // a 1200, b 1420
            drag(1890, 550, 1410, 20, Qt.LeftButton);
            compare(at("top"), "a1102 c1310 b1518");
        }
        function test_a_quick_flick_counts() {
            start(both);
            press(1890, 550, Qt.LeftButton);
            mouseMove(win.contentItem, 300, 1070, -1, Qt.LeftButton);
            release(300, 1070);
            compare(at("bottom"), "c200");
        }
        function test_with_any_anchor_data() {
            const held = Object.assign(edge("end", ["a", "b"], [0, 0, 300]), { stretches: 1 });   // a 0, b 1420
            const heldEnd = Object.assign(edge("start", ["a", "b"], [300, 0, 0]), { stretches: 1 }); // a 300, b 1720
            const start = edge("start", ["a", "b"], [300, 400, 24]);                                 // a 300, b 900
            const center = edge("center", ["a", "b"], [24, 400, 24]);                                // a 560, b 1160
            return [
                { tag: "start, before", top: start, x: 150, at: "c50 a300 b900" },
                { tag: "start, between", top: start, x: 700, at: "a300 c600 b900" },
                { tag: "start, to the end", top: start, x: 1850, at: "a300 b900 c1720" },
                { tag: "held at the start, after it", top: held, x: 700, at: "a0 c600 b1420" },
                { tag: "held at the end, before it", top: heldEnd, x: 1200, at: "a300 c1100 b1720" },
                { tag: "center, between", top: center, x: 960, at: "a560 c860 b1160" },
                { tag: "center, before: the rest balances it", top: center, x: 300, at: "c200 a920 b1520" },
                { tag: "a lone drawer, held at the far end", top: edge("end", [], [24]), x: 60, at: "c0" },
            ];
        }
        function test_with_any_anchor(data) {
            start({ right: edge("end", ["c"], [24, 480]), top: data.top });
            drag(1890, 550, data.x, 10, Qt.LeftButton);
            compare(at("top"), data.at);
        }
        // what is held at an end stays held when another drawer is dragged
        function test_held_drawers_stay_held() {
            start({ right: Object.assign(edge("end", ["a", "b"], [0, 0, 300]), { stretches: 1 }) });   // a 0, b 680
            drag(1890, 730, 1890, 700, Qt.LeftButton);
            compare(at("right"), "a0 b650");
            fakeSvc.sizes = { side: 80, flat: 200 };
            compare(at("right"), "a0 b670");
            fakeSvc.sizes = { side: 100, flat: 200 };
        }
        function test_pushed_to_the_far_end_it_is_held() {
            start(three);
            drag(1890, 450, 1890, 5, Qt.LeftButton);
            fakeSvc.sizes = { side: 80, flat: 200 };
            compare(at("right").split(" ")[0], "a0");
            fakeSvc.sizes = { side: 100, flat: 200 };
        }

        // ── found in review ──
        // brought from another edge it reaches both ends, past what is there
        function test_from_another_edge_to_the_very_end_data() {
            return [
                { tag: "end, neighbour near it", b: 24, x: 1910, at: ["b", "c"], c: 1720 },
                { tag: "end, neighbour at it", b: 0, x: 1910, at: ["b", "c"], c: 1720 },
                { tag: "start, neighbour at it", b: 1720, x: 5, at: ["c", "b"], c: 0 },
                { tag: "end, grabbed near its start", b: 0, x: 1910, at: ["b", "c"], c: 1720, grab: 513 },
                { tag: "start, grabbed near its end", b: 1720, x: 5, at: ["c", "b"], c: 0, grab: 587 },
            ];
        }
        function test_from_another_edge_to_the_very_end(data) {
            start({ right: edge("end", ["c"], [24, 480]), top: edge("end", ["b"], [24, data.b]) });
            const y = data.grab || 550;
            press(1890, y, Qt.LeftButton);
            go(1890, y, 960, 200, Qt.LeftButton);
            go(960, 200, data.x, 5, Qt.LeftButton);
            release(data.x, 5);
            compare(fakeSvc.layout.top.items, data.at);
            const s = fakeSvc.segmentsOn("top", 1920);
            compare(Math.round(s.c.pos), data.c);
        }
        // clicked onto another edge, neighbours step aside by the same rule
        function test_swaps_alike_on_another_edge() {
            start({ right: edge("end", ["c"], [24, 480]), top: edge("end", ["b"], [24, 300]) });    // b 1420-1620
            press(1890, 550, Qt.LeftButton);
            go(1890, 550, 1000, 300, Qt.LeftButton);
            go(1000, 300, 1000, 20, Qt.LeftButton);
            go(1000, 20, 1420, 20, Qt.LeftButton);          // front edge at 1520, b's middle
            compare(fakeSvc.layout.top.items, ["c", "b"]);
            go(1420, 20, 1430, 20, Qt.LeftButton);
            compare(fakeSvc.layout.top.items, ["b", "c"]);
            for (const x of [1426, 1431, 1424]) {           // no flicker
                mouseMove(win.contentItem, x, 20, -1, Qt.LeftButton);
                compare(fakeSvc.layout.top.items, ["b", "c"]);
            }
            go(1424, 20, 1000, 20, Qt.LeftButton);
            compare(at("top"), "c900 b1420");
            release(1000, 20);
        }
        function test_caught_while_it_glides_it_stays_in_the_hand() {
            start(both);
            press(1890, 550, Qt.LeftButton);
            go(1890, 550, 1300, 800, Qt.LeftButton); wait(300);
            keyClick(Qt.Key_Escape);
            release(1300, 800);
            const r = findChild(win.contentItem, "drawer:c");
            const x = r.x + r.width / 2, y = r.y + r.height / 2;
            verify(x < 1800);
            press(x, y, Qt.LeftButton);
            mouseMove(win.contentItem, x + 6, y, -1, Qt.LeftButton);
            verify(Math.abs(r.x + r.width / 2 - x) < 120, "jumped to " + r.x);
            release(x + 6, y);
        }
        function test_the_other_button_does_not_drop_it_data() {
            return [{ tag: "left first", a: Qt.LeftButton, b: Qt.RightButton }, { tag: "right first", a: Qt.RightButton, b: Qt.LeftButton }];
        }
        function test_the_other_button_does_not_drop_it(data) {
            start(both);
            press(1890, 550, data.a);
            go(1890, 550, 1200, 700, data.a);
            mousePress(win.contentItem, 1200, 700, data.b);
            verify(win.drag !== null);
            // letting go of the second one can't be played here: QtTest reports
            // every button up
            go(1200, 700, 300, 1000, data.a | data.b);
            release(300, 1000, data.a);
            verify(win.drag === null);
            compare(at("bottom"), "c200");
        }
        function test_a_drawer_that_grows_while_dragged() {
            start(three);
            press(1890, 850, Qt.LeftButton);
            go(1890, 850, 1890, 1000, Qt.LeftButton);
            fakeSvc.sizes = { side: 90, flat: 200 };
            go(1890, 1000, 1890, 1079, Qt.LeftButton); wait(300);
            compare(rect("c"), [1864, 990, 56, 90]);
            compare(at("right").split(" ")[2], "c990");
            release(1890, 1079);
            fakeSvc.sizes = { side: 100, flat: 200 };
        }

        // ── the card in the middle ──
        // ── the card's buttons: all of it can be done with the mouse ──
        function middle(name) {
            const i = findChild(win.contentItem, name); verify(i, name); verify(i.visible, name);
            const p = i.mapToItem(win.contentItem, i.width / 2, i.height / 2);
            return { x: p.x, y: p.y, w: i.width, h: i.height };
        }
        function click(name) { const p = middle(name); mouseClick(win.contentItem, p.x, p.y); }
        function test_done_ends_it_data() {
            return [
                { tag: "every drawer on", edges: three },
                { tag: "some off", edges: { right: edge("end", ["a"], [24, 24]) } },
                { tag: "all off", edges: {} },
            ];
        }
        function test_done_ends_it(data) {
            start(data.edges); click("done"); compare(fakeSvc.ended, 1);
        }
        function test_done_is_clear_of_the_drawers_that_are_off() {
            start({}); const d = middle("done");
            for (const id of ["a", "b", "c"]) {
                const r = rect(id);
                verify(r[0] >= d.x + d.w / 2 || r[0] + r[2] <= d.x - d.w / 2 || r[1] >= d.y + d.h / 2 || r[1] + r[3] <= d.y - d.h / 2, id);
            }
        }
        // it is on the card, where a drawer is dropped to turn it off
        function test_a_drawer_dropped_on_done_is_only_turned_off() {
            start(three); const d = middle("done");
            drag(1890, 650, d.x, d.y, Qt.LeftButton);
            compare(fakeSvc.ended, 0); compare(at("right"), "a400 c800");
        }
        function test_the_anchor_can_be_clicked() {
            start(three); mouseClick(win.contentItem, 1890, 650); click("more");
            for (const a of ["start", "center", "end"]) { click("anchor-" + a); compare(fakeSvc.layout.right.anchor, a); }
            compare(fakeSvc.ended, 0);
        }
        function test_the_anchor_is_that_of_the_selected_edge() {
            start({ right: edge("end", ["a"], [24, 24]), top: edge("end", ["b"], [24, 24]) });
            const b = rect("b"); mouseClick(win.contentItem, b[0] + 100, b[1] + 20); click("more");
            click("anchor-center"); compare(fakeSvc.layout.top.anchor, "center"); compare(fakeSvc.layout.right.anchor, "end");
        }
        // a drawer that is off has no edge; the card keeps its size, so Done stays put
        function test_a_drawer_that_is_off_has_no_anchor() {
            start({ right: edge("end", ["a"], [24, 24]) }); mouseClick(win.contentItem, 1890, rect("a")[1] + 50); click("more");
            const was = middle("done"), r = rect("b"); mouseClick(win.contentItem, r[0] + 20, r[1] + 10);
            verify(!findChild(win.contentItem, "anchor-start").visible); compare(middle("done").y, was.y);
        }
        // every text that can be seen on the card
        function said(item) {
            if (!item.visible) return "";
            let out = typeof item.text === "string" ? item.text + "\n" : "";
            for (const c of item.children) out += said(c);
            return out;
        }
        function test_the_card_shows_the_mouse_and_More_the_rest() {
            start(three);
            const words = () => said(findChild(win.contentItem, "card")).split(/\s+/).filter(w => w).length;
            for (const t of ["Drag a drawer", "Drag its ends", "Drop it here"]) verify(said(findChild(win.contentItem, "card")).indexOf(t) >= 0, t);
            verify(words() <= 45, words() + " words: " + said(findChild(win.contentItem, "card")));
            verify(!findChild(win.contentItem, "anchor-start").visible);
            const at = middle("more"), done = middle("done"), before = words();
            click("more"); verify(words() > before); verify(said(findChild(win.contentItem, "card")).indexOf("Anchor") >= 0); verify(findChild(win.contentItem, "anchor-start").visible);
            // both buttons stay under the pointer
            compare(middle("more").y, at.y); compare(middle("done").y, done.y);
            click("more"); compare(words(), before);
        }
        // the choice says which way a drawer grows, and it does
        function test_a_drawer_grows_the_way_chosen_data() {
            return [{ tag: "start", a: 400 }, { tag: "center", a: 390 }, { tag: "end", a: 380 }];
        }
        function test_a_drawer_grows_the_way_chosen(data) {
            start({ right: edge("end", ["a"], [24, 580]) }); compare(at("right"), "a400");
            const r = rect("a"); mouseClick(win.contentItem, r[0] + 20, r[1] + 50);
            click("more"); click("anchor-" + data.tag);
            const was = fakeSvc.segmentsOn("right", 1080).a.pos;
            fakeSvc.sizes = { side: 120, flat: 200 };
            const now = fakeSvc.segmentsOn("right", 1080).a.pos;
            fakeSvc.sizes = { side: 100, flat: 200 };
            compare(Math.round(now - was), data.a - 400);
        }
        function test_the_ways_are_named_as_they_lie() {
            start({ right: edge("end", ["a"], [24, 24]), top: edge("end", ["b"], [24, 24]) }); click("more");
            const names = () => ["start", "center", "end"].map(a => findChild(win.contentItem, "anchor-" + a).text).join(" ");
            let r = rect("a"); mouseClick(win.contentItem, r[0] + 20, r[1] + 50); compare(names(), "Down Both ways Up");
            r = rect("b"); mouseClick(win.contentItem, r[0] + 100, r[1] + 20); compare(names(), "Right Both ways Left");
        }
        function test_every_drawer_that_is_off_fits_on_the_card() {
            fakeSvc.drawers = [drawerA, drawerB, drawerC, drawerD, drawerE];
            start({}); const c = findChild(win.contentItem, "card");
            for (const id of ["a", "b", "c", "d", "e"]) {
                const r = rect(id);
                verify(r[0] >= c.x && r[0] + r[2] <= c.x + c.width && r[1] >= c.y && r[1] + r[3] <= c.y + c.height, id);
            }
            fakeSvc.drawers = [drawerA, drawerB, drawerC];
        }
        function test_the_keys_work_after_a_click() {
            start(three); click("more"); click("anchor-center"); keyClick(Qt.Key_A); compare(fakeSvc.layout.right.anchor, "end");
            keyClick(Qt.Key_Escape); compare(fakeSvc.ended, 1);
        }

        function test_the_card_turns_it_off_and_it_comes_back() {
            start(both);
            drag(1890, 550, 960, 540, Qt.LeftButton);
            compare(Layout.edgeOf(fakeSvc.layout, "c"), "");
            wait(500);
            const r = win.trayRect("c");
            drag(r.x + r.w / 2, r.y + r.h / 2, 10, 300, Qt.LeftButton);
            compare(at("left"), "c250");
        }

        // ── Escape ──
        function test_escape_puts_it_back_and_stays() {
            start(both);
            const before = JSON.stringify(fakeSvc.layout);
            press(1890, 550, Qt.LeftButton);
            go(1890, 550, 300, 900, Qt.LeftButton);
            keyClick(Qt.Key_Escape);
            compare(JSON.stringify(fakeSvc.layout), before);
            compare(fakeSvc.ended, 0);
            go(300, 900, 400, 1000, Qt.LeftButton);     // the button is still down
            release(400, 1000);
            compare(JSON.stringify(fakeSvc.layout), before);
            wait(500);
            compare(rect("c"), [1864, 500, 56, 100]);
            keyClick(Qt.Key_Escape);
            compare(fakeSvc.ended, 1);
        }
    }
}
