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
            .concat(Layout.ANCHORS.map(a => ({ name: view.growsTo(e, a), on: view.layout[e].anchor === a, run: () => view.anchor(e, a) })))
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
    component Slide: NumberAnimation {
        duration: 200
        easing.type: Easing.BezierSpline
        easing.bezierCurve: [0.2, 0, 0, 1, 1, 1]
    }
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

    component Label: Text {
        color: Theme.bright
        font.family: Theme.font
        font.pixelSize: 12
    }
    // a word to click, on the card
    component Choice: Item {
        id: choice
        property alias text: word.text
        property alias part: face.part
        property alias chosen: face.chosen
        signal clicked()
        width: word.implicitWidth + 24
        height: 26
        Plate { id: face; anchors.fill: parent; style: view.style; part: "chip"; hovered: area.containsMouse }
        PlainLabel { id: word; anchors.centerIn: parent; cfg: view.svc.cfg.shared; fs: 12; color: face.ink }
        MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: choice.clicked() }
    }

    // ── the middle: the drawers that are off; the rest is under More ──
    property bool more: false
    // which way drawers grow with that anchor: away from it
    function growsTo(edge, anchor) {
        const i = Layout.ANCHORS.indexOf(anchor);
        return (Layout.vertical(edge) ? ["Down", "Both ways", "Up"] : ["Right", "Both ways", "Left"])[i];
    }
    Rectangle {
        id: card
        objectName: "card"
        // More opens downward, so what is above it stays under the pointer
        readonly property real least: 202
        x: Math.round((view.width - card.width) / 2)
        // unless a low screen has no room for that
        y: Math.max(8, Math.min(Math.round((view.height - card.least) / 2), view.height - card.height - 8))
        // room for every drawer to be off
        width: Math.max(520, 40 + view.svc.drawers.length * (Drag.CHIP.w + 12) - 12)
        height: card.least + (view.more ? extra.implicitHeight + 20 : 0)
        color: "transparent"
        Plate { anchors.fill: parent; style: view.style; part: "panel" }
        readonly property bool wanted: view.drag !== null && view.drag.target === ""
        Rectangle {
            visible: card.wanted
            anchors.fill: parent
            radius: Look.of(view.style).radius
            color: "transparent"
            border.width: 2
            border.color: Theme.accent
        }
        Label { x: 20; y: 20; text: "Arrange drawers"; font.pixelSize: 16; font.weight: Font.Bold }
        Row {
            anchors { top: parent.top; right: parent.right; margins: 16 }
            spacing: 8
            Choice { objectName: "more"; width: 64; height: 30; text: view.more ? "Less" : "More"; onClicked: view.more = !view.more }
            Choice { objectName: "done"; width: 84; height: 30; part: "button"; text: "Done"; onClicked: view.svc.endArrange() }
        }
        component Hint: Row {
            id: hint
            required property var modelData     // [what you do, what it does]
            Label { width: 110; text: hint.modelData[0] }
            Label { width: 150; color: Theme.dim; text: hint.modelData[1] }
        }
        Column {
            x: 20; y: 56
            spacing: 6
            Repeater {
                model: [["Drag a drawer", "move it, on its edge or to another"], ["Drag its ends", "make it longer or shorter"],
                    ["Drop it here", "turn it off" + (view.offIds.length > 0 ? "; drag it back out to turn it on" : "")]]
                delegate: Hint {}
            }
        }
        Label {
            objectName: "sure"
            x: 20; y: 124
            width: card.width - 40
            elide: Text.ElideRight
            color: sure.waiting !== "" ? Theme.danger : Theme.dim
            text: sure.waiting !== "" ? "Press d again to turn off " + view.svc.drawer(view.selected.id).label
                : [view.selected.edge === "" ? "Shift + arrow puts " + view.svc.drawer(view.selected.id).label + " on that edge" : "",
                    view.canUndo ? "u to undo" : "", "? for the keys"].filter(t => t).join("  \u00b7  ")
        }
        Label { x: 20; y: card.least - 42; visible: view.offIds.length === 0; color: Theme.dim; text: "No drawers are off." }

        Column {
            id: extra
            visible: view.more
            x: 20; y: card.least
            width: card.width - 40
            spacing: 10
            Rectangle { width: parent.width; height: 1; color: Theme.hair }
            // the anchor of the selected edge
            Row {
                spacing: 6
                height: 26
                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    rightPadding: 6
                    text: view.selected.edge === "" ? "Anchor: click a drawer on an edge to choose which way it grows."
                        : "Anchor: drawers on the " + view.selected.edge + " edge grow"
                }
                Repeater {
                    model: Layout.ANCHORS
                    delegate: Choice {
                        required property string modelData
                        objectName: "anchor-" + modelData
                        visible: view.selected.edge !== ""
                        text: view.growsTo(view.selected.edge, modelData)
                        chosen: visible && view.layout[view.selected.edge].anchor === modelData
                        onClicked: view.anchor(view.selected.edge, modelData)
                    }
                }
            }
            Label { color: Theme.dim; text: "For example, when the tray gets a new icon." }
            Rectangle { width: parent.width; height: 1; color: Theme.hair }
            Grid {
                columns: 2
                columnSpacing: 24
                rowSpacing: 6
                Repeater {
                    model: [["h j k l, arrows", "select that way"], ["Shift + those", "carry: to an edge, or off"], ["Ctrl + those", "nudge along the edge"],
                        ["+  \u2212", "longer, shorter"], ["d d, x", "turn it off"], ["u", "undo"], ["m, Enter", "the drawer's menu"], ["M", "the edge's menu"],
                        ["a", "change the anchor"], [",", "all settings"], ["?", "these keys"], ["Esc, q", "save and leave"]]
                    delegate: Hint {}
                }
            }
        }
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
        delegate: Rectangle {
            id: block
            required property var modelData
            readonly property string drawerId: block.modelData.drawerId
            readonly property string key: "d:" + block.drawerId
            readonly property string edge: Layout.EDGES.find(e => block.drawerId in view.segs[e]) || ""
            readonly property bool dragged: view.drag !== null && view.drag.id === block.drawerId
            objectName: "drawer:" + block.drawerId
            // its place, and the way there while others are dragged past it
            readonly property var rect: {
                const s = block.edge === "" ? null : view.segs[block.edge][block.drawerId];
                return s ? view.box(block.edge, s.pos, s.len, Drag.DEPTH) : view.trayRect(block.drawerId);
            }
            property real px: block.rect.x
            property real py: block.rect.y
            readonly property bool slides: view.moving && !block.dragged && settle.id !== block.drawerId
            Behavior on px { enabled: block.slides; Slide {} }
            Behavior on py { enabled: block.slides; Slide {} }
            // from the hand to its place
            readonly property real away: settle.id === block.drawerId ? settle.away : 0
            function between(to, from) { return block.away > 0 ? to + (settle.from[from] - to) * block.away : to; }
            x: block.dragged ? view.dragRect.x : block.between(block.px, "x")
            y: block.dragged ? view.dragRect.y : block.between(block.py, "y")
            width: block.dragged ? view.dragRect.width : block.between(block.rect.w, "width")
            height: block.dragged ? view.dragRect.height : block.between(block.rect.h, "height")
            z: block.dragged ? 3 : block.away > 0 ? 2 : 0
            scale: block.dragged ? 1.02 : 1
            Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
            opacity: block.dragged ? 0.9 : 1
            // a soft shadow while it is up
            Repeater {
                model: block.dragged ? 4 : 0
                Rectangle {
                    required property int index
                    z: -1
                    anchors.fill: parent
                    anchors.margins: -3 * (index + 1)
                    anchors.topMargin: -3 * index
                    radius: view.corner + 3 * (index + 1)
                    color: Qt.rgba(0, 0, 0, 0.09)
                }
            }
            radius: view.corner
            color: Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, view.selected.key === block.key ? 0.9 : 0.55)
            border.width: view.selected.key === block.key ? 2 : 0
            border.color: Theme.bright
            Label {
                anchors.centerIn: parent
                readonly property string side: block.dragged ? view.drag.shape : block.edge
                rotation: side !== "" && Layout.vertical(side) ? -90 : 0
                Behavior on rotation { enabled: view.moving; Turn {} }
                text: block.modelData.label
                color: Theme.cardTop
                font.weight: Font.Bold
            }
            // not a DragHandler: that lets go when a second button is pressed
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                preventStealing: true
                cursorShape: view.drag ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                property point from
                property int button: Qt.NoButton    // the one that began it, and ends it
                property bool dragging: false
                onPressed: mouse => {
                    if (button !== Qt.NoButton) return;
                    button = mouse.button;
                    from = mapToItem(null, mouse.x, mouse.y);
                    view.selKey = block.key;
                }
                onPositionChanged: mouse => {
                    if (button === Qt.NoButton) return;
                    const p = mapToItem(null, mouse.x, mouse.y);
                    if (!dragging) {
                        if (Math.hypot(p.x - from.x, p.y - from.y) < 4) return;
                        dragging = true;
                        // the right one takes it off its edge at once
                        view.beginDrag(block.drawerId, from, { x: block.x, y: block.y, width: block.width, height: block.height }, button === Qt.RightButton);
                    }
                    view.dragTo(p);
                }
                onReleased: mouse => {
                    if (mouse.button !== button) return;
                    if (dragging) view.endDrag();
                    else if (button === Qt.RightButton) view.askDrawer();
                    button = Qt.NoButton;
                    dragging = false;
                }
                onCanceled: {
                    if (dragging) view.cancelDrag();
                    button = Qt.NoButton;
                    dragging = false;
                }
            }
            // its two ends
            Repeater {
                model: 2
                delegate: MouseArea {
                    id: end
                    required property int index
                    readonly property int side: end.index === 0 ? -1 : 1
                    objectName: end.index === 0 ? "strip-start" : "strip-end"
                    visible: block.edge !== "" && !view.moving
                    readonly property bool upright: Layout.vertical(block.edge)
                    readonly property var r: Layout.box(block.edge, end.side < 0 ? 0 : (end.upright ? block.height : block.width) - 12, 12, 0, Drag.DEPTH, block.width, block.height)
                    x: end.r.x; y: end.r.y; width: end.r.w; height: end.r.h
                    preventStealing: true
                    cursorShape: end.upright ? Qt.SizeVerCursor : Qt.SizeHorCursor
                    property var from: null     // where it was taken, and how things were then
                    function along(mouse) { const p = end.mapToItem(null, mouse.x, mouse.y); return end.upright ? p.y : p.x; }
                    onPressed: mouse => { view.selKey = block.key; view.keep(""); end.from = { at: end.along(mouse), layout: view.layout, fit: view.fit }; }
                    onPositionChanged: mouse => { if (end.from) view.stretch(block.drawerId, end.side, (end.along(mouse) - end.from.at) * end.side, end.from); }
                    onReleased: end.from = null
                    onCanceled: end.from = null
                    Rectangle {
                        anchors.centerIn: parent
                        width: end.upright ? 20 : 3
                        height: end.upright ? 3 : 20
                        radius: 1.5
                        color: Theme.cardTop
                    }
                }
            }
        }
    }

    PickMenu { id: menu; objectName: "arrange-menu"; cfg: Object.assign({ fontSize: 13 }, view.svc.cfg.shared); onClosed: keys.forceActiveFocus() }
}
