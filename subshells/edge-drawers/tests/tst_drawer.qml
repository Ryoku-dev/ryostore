import QtQuick
import QtTest
import "../qml/drawers"

// One drawer's window: what opens it and what closes it, whatever the edge and
// strip style. How a style looks is not tested here.
Item {
    id: top
    width: 100; height: 100

    readonly property var settings: ({
        width: 300, gap: 8, opacity: 96,
        hoverThickness: 6, openDelay: 0, closeOnLeave: true, closeDelay: 0, pinOnClick: true,
        strip: true, stripStyle: "ryoku", stripClick: false, stripLabel: true, stripFill: true, stripThickness: 6,
        stripLength: 200, stripOpacity: 70
    })
    // its strip's stretch of a 1000 px edge
    readonly property var segment: ({ pos: 400, len: 200 })

    QtObject {
        id: fakeSvc
        property var rims: ({})
        property int frameOpened: 0
        property int asked: 0
        function askReserved() { fakeSvc.asked++; }
        function rimOn(screen, edge) { return fakeSvc.rims[edge] || 0; }
        property var reserved: null
        function reservedOn(screen) { return fakeSvc.reserved; }
        property var places: ({ todo: top.segment })
        readonly property var drawers: [fakeCtl]
        property var closed: []          // whom closeInUse was told to spare
        function closeInUse(except) { fakeSvc.closed.push(except); if (except !== "todo" && fakeCtl.inUse) fakeCtl.close(); }
        function segmentsOn() { return fakeSvc.places; }
    }
    QtObject {
        id: fakeCtl
        property var cfg: top.settings
        property string edge: "right"
        property Component face: null
        property string drawerId: "todo"
        property string label: "TODO"
        property real stripLeast
        property string mode: ""
        property string openScreen: ""
        property string peek: ""
        readonly property bool isOn: true
        readonly property bool inUse: mode === "key" || mode === "used"
        property real zoneDepth
        readonly property bool isOpen: mode !== ""
        function open(s, how) { openScreen = s; mode = how; }
        function close() { mode = ""; place = null; }
        property var place: null
        property bool covered: false
        property bool covers: false
        property int fronts: 0
        function toFront() { fronts++; }
        property string typed: ""
        property bool failed: false
        property string broken: ""
        function fill(loader) { if (fakeCtl.broken) loader.setSource(fakeCtl.broken); else loader.sourceComponent = fakeCtl.body; }
        property Component body: Component {
            FocusScope {
                id: page
                property bool live: false
                property bool busy: false
                property real restHeight: 172
                property real maxHeight: 172
                implicitHeight: 172
                function focusInput() { input.forceActiveFocus(); }
                TextInput { id: input; objectName: "input"; y: 80; width: 50; height: 20; onTextEdited: fakeCtl.typed = text }
                // a row with a name being changed, which goes away with it
                Loader { id: row; objectName: "row"; active: false; sourceComponent: Component { TextInput { Component.onCompleted: forceActiveFocus() } } }
                // keeps presses to itself, as buttons and fields do
                MouseArea { width: parent.width; height: 60; hoverEnabled: true }
            }
        }
    }
    // a live face, 40 px long, as a drawer may have
    Component {
        id: clock
        Item {
            id: face
            property string style
            property color ink
            property bool outlined
            property bool vertical
            implicitWidth: face.vertical ? 16 : 40
            implicitHeight: face.vertical ? 40 : 16
        }
    }
    Component { id: drawer; Drawer { ctl: fakeCtl; svc: fakeSvc; modelData: ({ name: "TEST-1", width: 1000, height: 1000 }) } }

    Component { id: holder; Window { width: 50; height: 50; visible: true } }

    TestCase {
        name: "Drawer"
        when: windowShown
        property var win: null

        function start(edge, cfg) {
            fakeCtl.close();
            fakeCtl.face = null;
            fakeCtl.edge = edge;
            fakeCtl.cfg = Object.assign({}, top.settings, cfg);
            win = drawer.createObject(null);
            waitForRendering(win.contentItem);
            mouseMove(win.contentItem, win.width / 2, win.height / 2);
        }
        function cleanup() { fakeSvc.rims = {}; fakeSvc.reserved = null; fakeSvc.places = { todo: top.segment }; fakeCtl.covered = fakeCtl.covers = false; fakeCtl.fronts = 0; if (win) win.destroy(); win = null; }

        // ── a preview ──
        function test_a_preview_slides_out_but_takes_no_pointer() {
            start("right", {}); fakeCtl.peek = "TEST-1"; tryCompare(win, "reveal", 1); compare(win.shown, false); compare(win.leaving, false);
            click("right", 450, 150); compare(fakeCtl.mode, ""); compare(fakeCtl.fronts, 0);
            fakeCtl.peek = ""; tryCompare(win, "reveal", 0);
        }

        // ── the keyboard ──
        // here the window that takes clicks elsewhere gets activated too, unlike on a desktop
        function activate() { win.requestActivate(); wait(150); }
        // opened by hovering, the drawer gets the keyboard with a click, wherever that is
        function test_one_that_cannot_be_loaded_says_so() {
            fakeCtl.broken = "Nope.qml"; ignoreWarning(/Nope.qml/); start("right"); const was = fakeCtl.failed;
            fakeCtl.broken = ""; fakeCtl.failed = false; compare(was, true);
        }
        function test_a_click_beside_the_field_still_types_in_it() {
            start("right", {}); fakeCtl.typed = ""; win.requestActivate(); fakeCtl.open("TEST-1", "hover"); wait(300);
            click("right", 450, 150); activate(); keyClick("x"); compare(fakeCtl.typed, "x");
        }
        function test_the_field_has_the_keyboard_after_what_had_it_is_gone() {
            start("right", {}); fakeCtl.typed = ""; win.requestActivate(); fakeCtl.open("TEST-1", "key"); wait(300);
            const row = findChild(win.contentItem, "row"); row.active = true; activate(); compare(findChild(win.contentItem, "input").activeFocus, false);
            row.active = false; wait(150); keyClick("y"); compare(fakeCtl.typed, "y");
        }
        // Hyprland can leave it with nobody when the window that had it closes
        function test_a_drawer_that_did_not_get_the_keyboard_asks_again() {
            start("right", {}); const other = holder.createObject(null); other.requestActivate(); wait(100);
            let asked = 0, was = false;
            fakeCtl.open("TEST-1", "key"); other.requestActivate();
            for (let i = 0; i < 80; i++) { other.requestActivate(); wait(10); if (win.letGo && !was) asked++; was = win.letGo; }
            verify(asked > 0); wait(1200); asked = 0; was = win.letGo;
            for (let i = 0; i < 40; i++) { wait(10); if (win.letGo) asked++; }
            compare(asked, 0);                    // later it may be another window's by right
            activate(); compare(win.letGo, false); other.destroy();
        }
        function test_a_drawer_rebuilt_while_open_can_be_typed_in() {
            start("right", {}); fakeCtl.typed = ""; fakeCtl.open("TEST-1", "key"); wait(300);
            win.destroy(); wait(0); win = drawer.createObject(null); waitForRendering(win.contentItem); win.requestActivate(); wait(300);
            keyClick("z"); compare(fakeCtl.typed, "z");
        }

        // the point `along` the edge, `off` px in from it
        function at(edge, along, off) {
            if (edge === "left") return Qt.point(off, along);
            if (edge === "right") return Qt.point(win.width - 1 - off, along);
            if (edge === "top") return Qt.point(along, off);
            return Qt.point(along, win.height - 1 - off);
        }
        function point(edge, along, off) { const p = at(edge, along, off); mouseMove(win.contentItem, p.x, p.y); }

        function test_hovering_anywhere_along_the_drawer_opens_it_data() {
            const out = [];
            for (const style of ["ryoku", "cyber"])
                for (const edge of ["top", "right", "bottom", "left"])
                    for (const along of [402, 500, 598])
                        out.push({ tag: style + " " + edge + " " + along, style: style, edge: edge, along: along });
            return out;
        }
        function test_hovering_anywhere_along_the_drawer_opens_it(data) {
            start(data.edge, { stripStyle: data.style });
            compare(fakeCtl.mode, "");
            point(data.edge, data.along, 1);
            tryCompare(fakeCtl, "mode", "hover", 1000);
        }

        // Ryoku's frame reserves a thin rim on every edge. A pointer pushed
        // against the screen edge is on it, so the window reaches over it; a
        // real bar is left alone.
        function test_window_reaches_the_screen_edge_over_a_thin_rim_data() {
            return [
                { tag: "right", edge: "right", margins: [0, 0, -2, 0] },
                { tag: "top", edge: "top", margins: [0, -2, 0, 0] },
                { tag: "bottom", edge: "bottom", margins: [0, 0, 0, -2] },
                { tag: "left, where a bar is", edge: "left", margins: [0, 0, 0, 0] },
            ];
        }
        function test_window_reaches_the_screen_edge_over_a_thin_rim(data) {
            fakeSvc.rims = { top: 2, right: 2, bottom: 2 };
            start(data.edge, { stripLabel: false, stripThickness: 6 });
            const m = win.margins;
            compare([m.left, m.top, m.right, m.bottom], data.margins);
            point(data.edge, 500, 0);
            tryCompare(fakeCtl, "mode", "hover", 1000);
        }
        // the strip starts past the rim, and all of it still reacts
        function test_strip_keeps_its_depth_past_the_rim() {
            fakeSvc.rims = { right: 2 };
            start("right", { stripLabel: false, stripThickness: 6 });
            point("right", 500, 9); wait(60);
            compare(fakeCtl.mode, "");
            point("right", 500, 7);
            tryCompare(fakeCtl, "mode", "hover", 1000);
        }

        // A frame that opens later lies on top and takes the edge's last
        // pixels, so the window is opened again, above it.
        SignalSpy { id: remaps; signalName: "visibleChanged" }
        function test_window_goes_back_above_a_frame_that_opened_later_data() {
            return [
                { tag: "on an edge with a rim", rims: { right: 2 }, open: false, want: 2 },
                { tag: "no rim: menus stay on top", rims: {}, open: false, want: 0 },
                { tag: "not while the drawer is out", rims: { right: 2 }, open: true, want: 0 },
            ];
        }
        function test_window_goes_back_above_a_frame_that_opened_later(data) {
            fakeSvc.rims = data.rims;
            start("right", {});
            if (data.open) { fakeCtl.open("TEST-1", "key"); wait(300); }
            remaps.target = win; remaps.clear();
            fakeSvc.frameOpened++;
            wait(100);
            compare(remaps.count, data.want);
            compare(win.visible, true);
            if (data.open) { fakeCtl.close(); tryCompare(remaps, "count", 2, 1500); }
            remaps.target = null;
        }

        // Saving a setting makes Ryoku rebuild the plugin, open drawers and
        // all. The new window never sees the pointer leave.
        function test_rebuilt_while_open_data() {
            return [
                { tag: "pointer gone: closes", mode: "hover", cfg: {}, want: "" },
                { tag: "pinned: stays", mode: "pinned", cfg: {}, want: "pinned" },
                { tag: "told to stay", mode: "hover", cfg: { closeOnLeave: false }, want: "hover" },
            ];
        }
        function test_rebuilt_while_open(data) {
            start("right", data.cfg);
            win.destroy(); wait(20);
            fakeCtl.openScreen = "TEST-1"; fakeCtl.mode = data.mode;
            win = drawer.createObject(null);
            wait(1500);
            compare(fakeCtl.mode, data.want);
        }
        function test_rebuilt_under_the_pointer_stays_open() {
            start("right", {});
            win.destroy(); wait(20);
            fakeCtl.openScreen = "TEST-1"; fakeCtl.mode = "hover";
            win = drawer.createObject(null);
            waitForRendering(win.contentItem);
            point("right", 500, 100);
            wait(1500);
            compare(fakeCtl.mode, "hover");
        }

        // the default thickness must not be the same as any thinner one
        function test_thickness_counts_with_names_on() {
            start("right", { stripThickness: 2 });
            point("right", 500, 16); wait(60);
            compare(fakeCtl.mode, "");
            cleanup();
            start("right", { stripThickness: 6 });
            point("right", 500, 16);
            tryCompare(fakeCtl, "mode", "hover", 1000);
        }

        function test_hovering_beside_the_drawer_does_nothing_data() {
            return ["ryoku", "cyber"].map(s => ({ tag: s, style: s }));
        }
        function test_hovering_beside_the_drawer_does_nothing(data) {
            start("right", { stripStyle: data.style });
            point("right", 390, 1); wait(60);
            compare(fakeCtl.mode, "");
            point("right", 610, 1); wait(60);
            compare(fakeCtl.mode, "");
        }

        // a thin strip is still easy to hit
        function test_every_style_reaches_at_least_6px_in_data() { return test_hovering_beside_the_drawer_does_nothing_data(); }
        function test_every_style_reaches_at_least_6px_in(data) {
            start("right", { stripStyle: data.style, stripLabel: false, stripThickness: 6 });
            point("right", 500, 5);
            tryCompare(fakeCtl, "mode", "hover", 1000);
        }

        // all of what a style draws takes the pointer, and no more
        function test_zone_is_as_deep_as_the_style_data() {
            return [
                { tag: "cyber: out to its circuit line", style: "cyber", inside: 21, outside: 26 },
                { tag: "cyber without names", style: "cyber", inside: 11, outside: 16, bare: true },
                { tag: "cyber, only its outline", style: "cyber", inside: 21, outside: 26, hollow: true },
                { tag: "ryoku: no further than its button", style: "ryoku", inside: 16, outside: 21 },
                { tag: "ryoku, only its outline", style: "ryoku", inside: 16, outside: 21, hollow: true },
            ];
        }
        function test_zone_is_as_deep_as_the_style(data) {
            start("right", { stripStyle: data.style, stripLabel: !data.bare, stripFill: !data.hollow, stripThickness: 6 });
            point("right", 500, data.outside); wait(60);
            compare(fakeCtl.mode, "");
            point("right", 500, data.inside);
            tryCompare(fakeCtl, "mode", "hover", 1000);
        }

        function test_open_on_click_waits_for_the_click_data() { return test_hovering_beside_the_drawer_does_nothing_data(); }
        function test_open_on_click_waits_for_the_click(data) {
            start("right", { stripStyle: data.style, stripClick: true });
            point("right", 402, 1); wait(60);
            compare(fakeCtl.mode, "");
            const p = at("right", 402, 1);
            mouseClick(win.contentItem, p.x, p.y);
            compare(fakeCtl.mode, "hover");
        }

        function test_open_delay() {
            start("right", { openDelay: 200 });
            point("right", 500, 1); wait(60);
            compare(fakeCtl.mode, "");
            tryCompare(fakeCtl, "mode", "hover", 1000);
        }
        function test_leaving_closes_after_the_delay_data() {
            return [
                { tag: "cyber closes", cfg: { closeDelay: 200, stripStyle: "cyber" }, want: "" },
                { tag: "ryoku closes", cfg: { closeDelay: 200, stripStyle: "ryoku" }, want: "" },
                { tag: "closes", cfg: { closeDelay: 200 }, want: "" },
                { tag: "stays when told to", cfg: { closeDelay: 0, closeOnLeave: false }, want: "hover" },
            ];
        }
        function test_leaving_closes_after_the_delay(data) {
            start("right", data.cfg);
            point("right", 500, 1);
            tryCompare(fakeCtl, "mode", "hover", 1000);
            point("right", 100, 200); wait(60);
            compare(fakeCtl.mode, "hover");
            wait(300);
            compare(fakeCtl.mode, data.want);
        }
        function test_no_strip_leaves_the_hover_zone() {
            start("right", { strip: false, hoverThickness: 6 });
            point("right", 500, 10); wait(60);
            compare(fakeCtl.mode, "");
            point("right", 500, 3);
            tryCompare(fakeCtl, "mode", "hover", 1000);
        }

        // ── using a drawer, and leaving it ──
        function click(edge, along, off) { const p = at(edge, along, off); mouseClick(win.contentItem, p.x, p.y); }
        // `off` 20 is on the content, which keeps the press; 100 is beside it
        function test_a_click_inside_keeps_it_until_a_click_elsewhere_data() {
            const out = [];
            for (const edge of ["top", "right", "bottom", "left"]) for (const off of [60, 150]) out.push({ tag: edge + " " + off, edge: edge, off: off });
            return out;
        }
        function test_a_click_inside_keeps_it_until_a_click_elsewhere(data) {
            start(data.edge, {});
            point(data.edge, 500, 1);
            tryCompare(fakeCtl, "mode", "hover", 1000);
            wait(300);
            compare(win.away.visible, false);
            click(data.edge, 450, data.off);
            compare(fakeCtl.mode, "used");
            point(data.edge, 100, 0); wait(60);
            compare(fakeCtl.mode, "used");
            tryCompare(win.away, "visible", true);
            // the unseen window leaves the drawer free
            const h = win.away.hole;
            compare(Math.round(win.vertical ? h.height : h.width), win.vertical ? 200 : 300);
            verify(win.away.width > 0);
            mouseClick(win.away.contentItem, 5, 5);
            compare(fakeCtl.mode, "");
            tryCompare(win.away, "visible", false);
        }
        function test_a_click_elsewhere_data() {
            return [{ tag: "opened by a key", mode: "key", away: true }, { tag: "pinned", mode: "pinned", away: false }, { tag: "only hovered", mode: "hover", away: false }];
        }
        function test_a_click_elsewhere(data) {
            start("right", { closeOnLeave: false });
            fakeCtl.open("TEST-1", data.mode); wait(50);
            compare(win.away.visible, data.away);
        }
        function test_told_not_to_keep_it_a_click_changes_nothing() {
            start("right", { pinOnClick: false });
            point("right", 500, 1);
            tryCompare(fakeCtl, "mode", "hover", 1000);
            wait(300); click("right", 450, 150);
            compare(fakeCtl.mode, "hover");
        }

        // ── the shortest strip ──
        // the same in every style, so that another style moves nothing
        function test_the_shortest_strip_fits_what_is_on_it() {
            const least = {};
            for (const style of ["ryoku", "cyber"]) {
                start("right", { stripStyle: style, stripLabel: false }); wait(20);
                const bare = fakeCtl.stripLeast; fakeCtl.face = clock; wait(20);
                const face = fakeCtl.stripLeast; cleanup();
                start("right", { stripStyle: style }); wait(20);
                least[style] = [bare, face, fakeCtl.stripLeast]; cleanup();
            }
            compare(least.cyber.slice(0, 2), [40, 72]);        // 40 px of face, and 16 at each end
            verify(least.cyber[2] > 40);
            for (const style in least) compare(least[style], least.cyber, style);
        }

        // ── a drawer larger than its strip ──
        function test_it_opens_at_the_middle_of_its_strip_data() {
            return [
                { tag: "side edge", edge: "right", strip: { pos: 460, len: 80 }, at: [400, 200] },
                { tag: "top edge", edge: "top", strip: { pos: 460, len: 80 }, at: [350, 300] },
                { tag: "in a corner", edge: "right", strip: { pos: 920, len: 80 }, at: [800, 200] },
            ];
        }
        function test_it_opens_at_the_middle_of_its_strip(data) {
            fakeSvc.places = { todo: data.strip };
            start(data.edge, {}); fakeCtl.open("TEST-1", "key"); wait(20);
            compare([win.panelSpan.pos, win.panelSpan.len], data.at);
            // beside the strip nothing opens it
            fakeCtl.close(); wait(300);
            point(data.edge, data.strip.pos - 20, 1); wait(60); compare(fakeCtl.mode, "");
        }
        function test_it_tells_where_it_is_on_the_screen_data() {
            // 8 px of gap, and the 28 px of a bar at the top
            return [
                { tag: "right", edge: "right", at: [692, 428, 308, 200] },
                { tag: "left", edge: "left", at: [0, 428, 308, 200] },
                { tag: "top", edge: "top", at: [350, 28, 300, 208] },
                { tag: "bottom", edge: "bottom", at: [350, 792, 300, 208] },
            ];
        }
        function test_it_tells_where_it_is_on_the_screen(data) {
            fakeSvc.reserved = [0, 28, 0, 0];
            start(data.edge, {}); compare(fakeCtl.place, null);
            fakeCtl.open("TEST-1", "key"); wait(20);
            const p = fakeCtl.place; compare([p.x, p.y, p.w, p.h].map(Math.round), data.at);
        }
        function test_opened_it_comes_forward() {
            start("right", {}); compare(win.forward, false);
            fakeCtl.open("TEST-1", "key"); compare(win.forward, true);
            fakeCtl.mode = "pinned"; compare(win.forward, false);
            fakeCtl.covers = true; compare(win.forward, true);
            fakeCtl.covered = true; compare(win.forward, false);
            fakeCtl.mode = "used"; compare(win.forward, false);
            fakeCtl.covered = fakeCtl.covers = false; compare(win.forward, true); fakeCtl.close(); tryCompare(win, "forward", false, 1000);
        }
        function test_a_press_inside_is_a_click_elsewhere_for_the_others() {
            start("right", {}); fakeCtl.open("TEST-1", "pinned"); wait(300);
            fakeSvc.closed = []; click("right", 450, 150); compare(fakeSvc.closed, ["todo"]); compare(fakeCtl.mode, "pinned");
        }
        function test_rebuilt_while_open_it_is_in_its_place() {
            start("right", {}); fakeCtl.open("TEST-1", "pinned"); wait(20); const p = JSON.stringify(fakeCtl.place), s = JSON.stringify(win.panelSpan);
            win.destroy(); wait(20); fakeCtl.place = null; win = drawer.createObject(null); wait(50);
            compare(JSON.stringify(fakeCtl.place), p); compare(JSON.stringify(win.panelSpan), s);
        }
        function test_a_click_in_one_that_is_covered_brings_it_forward() {
            start("right", {}); fakeCtl.open("TEST-1", "pinned"); wait(300);
            click("right", 450, 150); compare(fakeCtl.fronts, 0);
            fakeCtl.covered = true; click("right", 450, 150); compare(fakeCtl.fronts, 1);
        }
    }
}
