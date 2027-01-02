pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Wayland
import "kit"
import "layout.js" as Layout
import "drag.js" as Drag
import "look.js" as Look

// The Arrange view (ADR-0004): every edge's drawers drawn at
// their real places, and the drawers that are off. Edits go through layout.js
// and show at once in the drawers; leaving saves.
PanelWindow {
    id: view
    readonly property var me: view       // where a part's own `view` hides the name

    required property var modelData
    required property var svc

    screen: view.modelData
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 0
    color: Qt.rgba(0, 0, 0, 0.5)
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "edge-drawers-arrange"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    readonly property string style: view.svc.cfg.shared.stripStyle
    readonly property real corner: Math.min(6, Look.of(view.style).inner)
    readonly property var layout: view.svc.layout
    readonly property var fit: view.svc.fit(view.width, view.height)
    function lengthOf(edge) { return Layout.vertical(edge) ? view.height : view.width; }
    function apply(l) { if (l !== view.layout) view.svc.setLayout(l); }

    // a box `len` long at `pos` along `edge`, `size` deep from the screen edge
    function box(edge, pos, len, size) { return Layout.box(edge, pos, len, 0, size, view.width, view.height); }
    readonly property var segs: {
        const out = {};
        for (const e of Layout.EDGES) out[e] = view.svc.segmentsOn(e, view.lengthOf(e));
        return out;
    }

    // ── strips ──
    // one end (side) of a drawer's strip pulled out by `by` px, from how things
    // were at `from`
    function stretch(id, side, by, from) {
        const d = view.svc.drawer(id), r = Layout.stretchStrip(from.layout, id, side, by, d.stripLeast, from.fit);
        d.set("stripLength", r.length);
        view.apply(r.layout);
        return r.length !== from.fit.sizes[Layout.edgeOf(from.layout, id)][id];
    }
    // with the keys: at the end where the edge has space to give, or the other
    function grow(id, by) {
        const now = { layout: view.layout, fit: view.fit }, e = view.layout[Layout.edgeOf(view.layout, id)];
        const side = Layout.stretching(e).indexOf(e.items.indexOf(id)) >= 0 || e.anchor === "end" ? -1 : 1;
        if (!view.stretch(id, side, by, now)) view.stretch(id, -side, by, now);
    }

    // ── selection ──
    // every stop in Tab order: each edge's drawers from its start, then
    // those that are off. Kept by key: "d:<id>".
    readonly property var offIds: view.svc.drawers.map(d => d.drawerId).filter(id => Layout.edgeOf(view.layout, id) === "")
    readonly property var stops: {
        const out = [];
        for (const e of Layout.EDGES) {
            for (const id of view.layout[e].items) out.push({ key: "d:" + id, edge: e, id: id });
        }
        for (const id of view.offIds) out.push({ key: "d:" + id, edge: "", id: id });
        return out;
    }
    property string selKey: ""
    readonly property var selected: view.stops.find(s => s.key === view.selKey) || view.stops[0]
    function step(d) {
        const i = view.stops.indexOf(view.selected);
        view.selKey = view.stops[(i + d + view.stops.length) % view.stops.length].key;
    }

    // ── by direction: the edges lie around the middle, where those that are off are ──
    function rectOf(id) { return blocks.itemAt(view.svc.drawers.findIndex(d => d.drawerId === id)).rect; }
    // whether `to` leads along `edge`, and which way
    function runs(edge, to) { return edge !== "" && Layout.vertical(edge) !== Layout.vertical(to); }
    function sign(to) { return to === "right" || to === "bottom" ? 1 : -1; }
    // select the next drawer that way
    function look(to) {
        const s = view.selected, i = view.sign(to), side = Layout.vertical(to);
        const list = s.edge === "" ? view.offIds : view.layout[s.edge].items, beside = list[list.indexOf(s.id) + i];
        const there = view.layout[to].items;
        let id;
        if (view.runs(s.edge, to))       // past the last one, around the corner
            id = beside || there[s.edge === "left" || s.edge === "top" ? 0 : there.length - 1];
        else if (s.edge === "" && side && beside) id = beside;
        else if (to === s.edge) return;
        else if (s.edge !== "" && view.offIds.length > 0)
            id = side ? view.offIds[i > 0 ? 0 : view.offIds.length - 1] : view.nearest(view.offIds, false);
        else id = view.nearest(there, side);
        if (id) view.selKey = "d:" + id;
    }
    function nearest(ids, upright) {
        const middle = id => { const r = view.rectOf(id); return upright ? r.y + r.h / 2 : r.x + r.w / 2; }, from = middle(view.selected.id);
        return ids.slice().sort((a, b) => Math.abs(middle(a) - from) - Math.abs(middle(b) - from))[0];
    }
    // take the selected drawer that way: past its neighbour, around the corner,
    // off into the middle, or from there onto an edge
    function carry(to) {
        const s = view.selected, i = view.sign(to);
        if (to === s.edge) return;
        view.keep("");
        if (s.edge === "") view.apply(Layout.send(view.layout, s.id, to, view.fit));
        else if (!view.runs(s.edge, to)) view.apply(Layout.send(view.layout, s.id, "", view.fit));
        else if (view.layout[s.edge].items[view.layout[s.edge].items.indexOf(s.id) + i]) view.apply(Layout.swap(view.layout, s.id, i));
        else view.apply(Drag.around(view.layout, s.id, to, s.edge === "left" || s.edge === "top" ? -1 : 1, view.width, view.height, view.fit));
    }

    // ── undo ──
    // how things were before each change since the view opened; the same change
    // again and again, as with a key held down, is one
    property var past: []
    property string kept: ""
    readonly property string now: JSON.stringify({ layout: view.layout, lengths: view.svc.drawers.map(d => d.cfg.stripLength) })
    readonly property bool canUndo: view.past.some(p => p !== view.now)
    function keep(what) {
        if (what !== "" && what === view.kept) return;
        view.kept = what;
        view.past = view.past.concat(view.now);
    }
    function undo() {
        const past = view.past.slice();
        view.kept = "";
        // one that came to nothing, like a drag put back, is passed over
        while (past.length > 0 && past[past.length - 1] === view.now) past.pop();
        const was = past.length > 0 ? JSON.parse(past.pop()) : null;
        view.past = past;
        if (!was) return;
        view.svc.drawers.forEach((d, i) => { if (d.cfg.stripLength !== was.lengths[i]) d.set("stripLength", was.lengths[i]); });
        view.apply(was.layout);
    }

    function turnOff(ids) {
        view.keep("");
        let l = view.layout;
        for (const id of ids) l = Layout.send(l, id, "", view.fit);
        view.apply(l);
    }
    function send(id, edge) { view.selKey = "d:" + id; view.keep(""); view.apply(Layout.send(view.layout, id, edge, view.fit)); }
    function anchor(edge, a) { view.keep(""); view.apply(Layout.setAnchor(view.layout, edge, a, view.fit)); }

    // ── menus ──
    // beside the selected drawer
    function ask(rows) {
        const r = view.rectOf(view.selected.id), e = view.selected.edge;
        menu.open(rows, e === "right" ? r.x - 224 : e === "left" ? r.x + r.w + 4 : r.x,
            e === "bottom" ? r.y - rows.length * menu.rowH - 16 : e === "" || e === "top" ? r.y + r.h + 4 : r.y);
    }
    function askDrawer() {
        const s = view.selected, d = view.svc.drawer(s.id), on = s.edge !== "";
        view.ask([{ heading: d.label }]
            .concat(Layout.EDGES.filter(e => e !== s.edge).map(e => ({ name: (on ? "Move to the " : "Turn on, ") + e + " edge", run: () => view.send(s.id, e) })))
            .concat(on ? [{ name: "Settings…", run: () => view.openSettings(d) }, { name: "Turn off", run: () => view.turnOff([s.id]) }] : []));
    }
    function askEdge() {
        const e = view.selected.edge;
        if (e === "") return;
        const ids = view.layout[e].items.slice();
        view.ask([{ heading: "Drawers on the " + e + " edge grow" }]
            .concat(Layout.ANCHORS.map(a => ({ name: card.growsTo(e, a), on: view.layout[e].anchor === a, run: () => view.anchor(e, a) })))
            .concat([{ name: ids.length === 1 ? "Turn its drawer off" : "Turn its " + ids.length + " drawers off", run: () => view.turnOff(ids) }]));
    }
    function openSettings(d) {
        view.svc.endArrange();
        d.page = "settings";
        d.open(view.modelData.name, "key");
    }

    // ── dragging a drawer (drag.js) ──
    property var drag: null      // while there is one
    property point pointer       // where
    // how the dragged one is drawn: it turns, and comes off or clicks on, smoothly,
    // but never lags behind the pointer
    component Turn: NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
    QtObject {
        id: hand
        property bool smooth: false
        property real w; property real h
        property real gx; property real gy
        property real loose          // 0 on its edge .. 1 in the hand
        Behavior on w { enabled: hand.smooth; Turn {} }
        Behavior on h { enabled: hand.smooth; Turn {} }
        Behavior on gx { enabled: hand.smooth; Turn {} }
        Behavior on gy { enabled: hand.smooth; Turn {} }
        Behavior on loose { enabled: hand.smooth; Turn { duration: 120 } }
        function take(d) {
            const size = Drag.size(d), grip = Drag.grip(d);
            hand.w = size.w; hand.h = size.h;
            hand.gx = grip.x; hand.gy = grip.y;
            hand.loose = d.on ? 0 : 1;
        }
    }
    // (once let go, where it was: bindings may still ask while they catch up)
    readonly property var dragRect: {
        if (!view.drag) return settle.from;
        const p = Drag.corner(view.drag, view.pointer.x, view.pointer.y, hand.w, hand.h, hand.gx, hand.gy, hand.loose);
        return { x: p.x, y: p.y, width: hand.w, height: hand.h };
    }
    function beginDrag(id, press, box, inHand) {
        view.selKey = "d:" + id;
        view.keep("");
        // caught on its way from the last drag, it stays where it is
        const caught = settle.id === id && settle.away > 0.02;
        settle.finish();
        view.pointer = press;
        const d = Drag.begin(view.layout, id, press.x, press.y, box, view.width, view.height, view.fit, inHand, caught);
        hand.smooth = false;
        hand.take(d);
        if (caught) { hand.w = box.width; hand.h = box.height; }
        hand.smooth = true;
        view.drag = d;
    }
    function dragTo(p) {
        if (!view.drag) return;
        const d = Drag.move(view.drag, p.x, p.y, view.overCard(p), view.fit);
        // from one edge straight onto the next, as in a corner
        if (d.on && view.drag.on && d.on !== view.drag.on) { hand.smooth = false; hand.loose = 1; hand.smooth = true; }
        view.pointer = p;
        hand.take(d);
        view.drag = d;
        view.apply(d.layout);
    }
    // let go: it glides from the hand to its place
    function endDrag() {
        if (!view.drag) return;
        settle.id = view.drag.id;
        settle.from = view.dragRect;
        settle.away = 1;
        const to = landing.r || view.trayRect(settle.id);
        // longer for a longer way, so it is seen to go there
        glide.duration = Math.min(400, 220 + 0.2 * Math.hypot(to.x - settle.from.x, to.y - settle.from.y));
        view.drag = null;
        glide.restart();
    }
    function cancelDrag() {
        if (!view.drag) return;
        view.apply(view.drag.start);
        view.endDrag();
    }
    readonly property QtObject settling: settle
    QtObject {
        id: settle
        property string id: ""
        property var from: ({ x: 0, y: 0, width: 0, height: 0 })
        property real away: 0        // of the way, 1 .. 0
        function finish() { glide.stop(); settle.away = 0; settle.id = ""; }
    }
    NumberAnimation {
        id: glide
        target: settle; property: "away"
        from: 1; to: 0
        easing.type: Easing.OutCubic
        onFinished: settle.id = ""
    }
    // the others slide while one is dragged or landing
    readonly property bool moving: view.drag !== null || settle.id !== ""
    function overCard(p) { return p.x >= card.x && p.x < card.x + card.width && p.y >= card.y && p.y < card.y + card.height; }

    // ── keys ──
    // like Vim's: h j k l or an arrow looks that way, Shift takes the drawer along
    readonly property var way: ({ [Qt.Key_H]: "left", [Qt.Key_L]: "right", [Qt.Key_K]: "top", [Qt.Key_J]: "bottom",
        [Qt.Key_Left]: "left", [Qt.Key_Right]: "right", [Qt.Key_Up]: "top", [Qt.Key_Down]: "bottom" })
    Twice { id: sure }
    function key(ev) {
        const s = view.selected, k = ev.key, to = view.way[k];
        view.selKey = s.key;     // the first one is only selected for want of another, until it moves
        const shift = (ev.modifiers & Qt.ShiftModifier) !== 0, ctrl = (ev.modifiers & Qt.ControlModifier) !== 0;
        if (ev.modifiers & (Qt.AltModifier | Qt.MetaModifier)) return;
        const plain = !shift && !ctrl;
        if (!(plain && k === Qt.Key_D)) sure.seen(ev);
        if (view.drag) { if (k === Qt.Key_Escape) view.cancelDrag(); }
        else if (k === Qt.Key_Escape || (plain && k === Qt.Key_Q)) view.svc.endArrange();
        else if (to && ctrl) {
            if (view.runs(s.edge, to)) { view.keep("nudge " + s.id); view.apply(Layout.move(view.layout, s.id, view.sign(to) * (shift ? 1 : 8), view.fit)); }
        }
        else if (to) { if (shift) view.carry(to); else view.look(to); }
        else if (k === Qt.Key_Tab) view.step(1);
        else if (k === Qt.Key_Backtab) view.step(-1);
        else if (k === Qt.Key_Plus || k === Qt.Key_Equal || k === Qt.Key_Minus) {
            if (s.edge !== "") { view.keep("length " + s.id); view.grow(s.id, (k === Qt.Key_Minus ? -1 : 1) * (ctrl ? 1 : 8)); }
        }
        else if (plain && k === Qt.Key_D) { if (s.edge !== "" && sure.press(s.id, ev)) view.turnOff([s.id]); }
        else if (plain && (k === Qt.Key_X || k === Qt.Key_Delete || k === Qt.Key_Backspace)) { if (s.edge !== "") view.turnOff([s.id]); }
        else if (plain && k === Qt.Key_U) view.undo();
        else if (shift && k === Qt.Key_M) view.askEdge();
        else if (k === Qt.Key_M || k === Qt.Key_Return || k === Qt.Key_Enter) { if (!ev.isAutoRepeat) view.askDrawer(); }
        else if (plain && k === Qt.Key_A) {
            const a = Layout.ANCHORS;
            if (s.edge !== "") view.anchor(s.edge, a[(a.indexOf(view.layout[s.edge].anchor) + 1) % a.length]);
        }
        else if (k === Qt.Key_Comma) { view.svc.endArrange(); view.svc.openPane(); }
        else if (k === Qt.Key_Question || k === Qt.Key_F1 || (ctrl && k === Qt.Key_Slash)) view.more = !view.more;
        else return;
        ev.accepted = true;
    }
    Item {
        id: keys
        anchors.fill: parent
        focus: true
        Keys.onPressed: ev => view.key(ev)
    }

    // ── the middle: the drawers that are off; the rest is under More ──
    property bool more: false
    ArrangeCard {
        id: card
        view: me
        waiting: sure.waiting !== ""
        x: Math.round((view.width - card.width) / 2)
        // unless a low screen has no room for that
        y: Math.max(8, Math.min(Math.round((view.height - card.least) / 2), view.height - card.height - 8))
    }

    // where a drawer that is off lies in the tray
    function trayRect(id) {
        return { x: card.x + 20 + view.offIds.indexOf(id) * (Drag.CHIP.w + 12), y: card.y + card.least - 52, w: Drag.CHIP.w, h: Drag.CHIP.h };
    }

    // where the dragged drawer lands
    Rectangle {
        id: landing
        objectName: "landing"
        readonly property var r: {
            if (!view.drag || view.drag.target === "") return null;
            const s = view.segs[view.drag.target][view.drag.id];
            return s ? view.box(view.drag.target, s.pos, s.len, Drag.DEPTH) : null;
        }
        // not under the drawer itself
        visible: landing.r !== null && (view.drag.on === ""
            || Math.abs(landing.r.x - view.dragRect.x) > 2 || Math.abs(landing.r.y - view.dragRect.y) > 2)
        x: landing.r ? landing.r.x : 0; y: landing.r ? landing.r.y : 0
        width: landing.r ? landing.r.w : 0; height: landing.r ? landing.r.h : 0
        radius: view.corner
        color: Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.15)
        border.width: 2
        border.color: Theme.accent
    }

    // ── drawers ──
    // every drawer, on its edge or in the tray in the middle
    Repeater {
        id: blocks
        model: view.svc.drawers
        ArrangeBlock { view: me; settle: settling }
    }

    PickMenu { id: menu; objectName: "arrange-menu"; fs: 13; onClosed: keys.forceActiveFocus() }
}
