pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir.services
import inir.modules.common.functions
import inir.modules.ansi.style
import inir.modules.ansi.modules
import "../state/Layouts.js" as Layouts

// Panes tiled as a tree says: a page of the board, or the home of Settings. The keys go to the pane in focus; in edit mode
// they move, split, close, dress and change panes instead, and the whole of a pane is its handle: let go in the middle of
// another the two change places, at an edge it stands there. The right button has all of it. Whoever holds it keeps the tree.
FocusScope {
    id: root

    property var stored: ({ module: "clock" })
    signal written(var tree)
    property bool open: true
    property bool editing: false
    property int at: 0
    property bool zoomed: false
    property bool choosing: false
    property var offered: ModuleList.all
    property bool hints: true
    property bool ground: true
    property string part: "board"
    property var within: null
    // Tab goes round the panes, or on to what comes after them.
    property bool loops: true
    // Panes that would stand smaller than this wait for more room, the last ones first.
    property int leastCols: 0
    property int leastRows: 0
    // Sees each key before the panes do.
    property var first: null
    readonly property var here: root.place.leaves[root.at] ?? root.place.leaves[0] ?? null
    property int stood: 0   // panes that came or went: the ones there are are asked for again
    readonly property var pane: { root.stood; return root.paneAt(root.at)?.pane ?? null }
    signal finished()

    readonly property int cols: Tui.cols(root.width)
    readonly property int rows: Tui.rows(root.height)
    // While a pane is being resized by hand its tree is this one; it is written once, on letting go.
    property var held: null
    readonly property var tree: root.held ?? (root.editing || root.leastRows === 0 ? root.stored : Layouts.fitted(root.stored, root.cols, root.rows, Tui.gap, root.leastCols, root.leastRows))
    // With panes left out a hand waits for the edit mode, that shows them all.
    readonly property bool movable: root.held !== null || root.tree === root.stored
    readonly property var place: Layouts.place(root.tree, root.cols, root.rows, Tui.gap)
    onPlaceChanged: if (root.at >= root.place.leaves.length) root.at = 0
    readonly property var reveals: {
        const list = []
        for (let i = 0; i < panes.count; i++) { const item = panes.itemAt(i); if (item) list.push(item) }
        return list
    }

    function take(): void { keys.forceActiveFocus() }
    function reset(): void { root.zoomed = false; root.choosing = false; root.asking = false; root.fresh = -1; root.past = []; root.at = 0 }
    // One step out: of what is open over the panes, of a pane carried or over the rest, or of the edit mode.
    function back(): bool {
        if (root.asking) root.asking = false
        else if (root.choosing) root.unchosen()
        else if (root.carried >= 0) root.letFall()
        else if (root.zoomed) root.zoomed = false
        else if (root.editing) root.editing = false
        else return false
        return true
    }
    // Each change keeps the tree it found, for Undo.
    property var past: []
    function write(tree: var): void { root.past = root.past.slice(-40).concat([root.stored]); root.written(tree) }
    function undo(): void {
        if (root.past.length === 0) return
        const was = root.past[root.past.length - 1]
        root.past = root.past.slice(0, -1)
        root.written(was)
    }
    function paneAt(i: int): var { return panes.itemAt(i)?.host ?? null }
    function move(dx: int, dy: int): void { root.at = Layouts.towards(root.place.leaves, root.at, dx, dy) }
    function swapTo(to: int): void {
        const a = root.here
        const b = root.place.leaves[to]
        if (!a || !b || to === root.at) return
        root.write(Layouts.swap(root.stored, a.path, b.path))
        root.at = to
    }
    function grow(dir: string, by: real): void {
        const seam = root.here ? Layouts.seamOf(root.stored, root.here.path, dir) : null
        if (seam) root.write(Layouts.drag(root.stored, seam.path, seam.index, by * seam.sign))
    }
    // A new pane wears something that is not there yet, and goes away if nothing is chosen for it.
    property int fresh: -1          // the pane it came out of
    function split(dir: string): void {
        if (!root.here) return
        const count = root.place.leaves.length
        const from = root.at
        root.zoomed = false
        root.write(Layouts.split(root.stored, root.here.path, dir, root.offered.find(item => !Layouts.holds(root.stored, item.id))?.id ?? "clock"))
        root.at = Math.min(count, from + 1)
        root.fresh = from
        root.choosing = true
    }
    // In half of the biggest one, cut across its long side.
    function add(): void {
        const leaves = root.place.leaves
        root.at = leaves.reduce((most, leaf, i) => leaf.w * leaf.h > leaves[most].w * leaves[most].h ? i : most, 0)
        root.split(root.here.w > root.here.h * 2 ? "h" : "v")
    }
    function choose(): void { root.fresh = -1; root.choosing = true }
    function unchosen(): void {
        const from = root.fresh
        root.fresh = -1
        root.choosing = false
        if (from >= 0) { root.undo(); root.at = from }
    }
    function shut(): void {
        if (!root.here || root.place.leaves.length < 2) return
        root.write(Layouts.remove(root.stored, root.here.path))
        root.at = Math.max(0, root.at - 1)
    }
    // Its own colour and line: the next one with a key, any of them from the menu.
    readonly property var tones: [["", "Like the rest"], ["red", "Red"], ["green", "Green"], ["yellow", "Yellow"], ["blue", "Blue"], ["magenta", "Magenta"], ["cyan", "Cyan"], ["ink", "Ink"]]
    readonly property var lines: [["", "Like the rest"], ["round", "Round"], ["light", "Thin"], ["heavy", "Heavy"], ["double", "Double"], ["dashed", "Dashed"], ["ascii", "ASCII"], ["block", "Block"], ["none", "None"]]
    function dress(key: string, name: string): void { root.write(Layouts.dress(root.stored, root.here.path, key, name)) }
    function next(key: string, choices: var): void { root.dress(key, choices[(choices.findIndex(item => item[0] === (root.here?.[key] ?? "")) + 1) % choices.length][0]) }
    function dresses(key: string, choices: var): var { return choices.map(item => ({ text: Translation.tr(item[1]), radio: true, on: (root.here?.[key] ?? "") === item[0], run: () => root.dress(key, item[0]) })) }

    // ── What a pane can be told, at the pointer ─────────────────────────
    property bool asking: false
    property point asked: Qt.point(0, 0)
    function ask(from: Item, x: real, y: real): void {
        root.asked = from.mapToItem(root, x, y)
        root.choosing = false
        root.asking = true
    }
    readonly property var entries: {
        const alone = root.place.leaves.length < 2
        const edits = !root.movable ? [] : [
            { text: Translation.tr("Change the module"), run: () => root.choose() },
            { text: Translation.tr("Split side by side"), run: () => root.split("h") },
            { text: Translation.tr("Split one over the other"), run: () => root.split("v") },
            { text: Translation.tr("Colour"), sub: root.dresses("tone", root.tones) },
            { text: Translation.tr("Frame"), sub: root.dresses("frame", root.lines) },
            { line: true }
        ]
        return edits.concat([
            { text: Translation.tr("Zoom"), enabled: root.zoomed || !alone, run: () => { root.zoomed = !root.zoomed } },
            { text: root.editing ? Translation.tr("Done") : Translation.tr("Edit"), run: () => { root.editing = !root.editing } },
            { text: Translation.tr("Undo"), enabled: root.past.length > 0, run: () => root.undo() },
            root.movable ? { text: Translation.tr("Close the pane"), danger: true, enabled: !alone, run: () => root.shut() } : null
        ])
    }

    // ── A pane in hand ──────────────────────────────────────────────────
    property int carried: -1
    property int target: -1         // the pane under it
    property string side: ""        // and where on it: "" is its middle
    property point tip: Qt.point(0, 0)
    readonly property var landing: {
        const leaf = root.place.leaves[root.target]
        if (!leaf) return null
        const w = root.side === "left" || root.side === "right" ? Math.ceil(leaf.w / 2) : leaf.w
        const h = root.side === "top" || root.side === "bottom" ? Math.ceil(leaf.h / 2) : leaf.h
        return { x: root.side === "right" ? leaf.x + leaf.w - w : leaf.x, y: root.side === "bottom" ? leaf.y + leaf.h - h : leaf.y, w: w, h: h }
    }
    function carryTo(p: point): void {
        const x = p.x / Tui.cw, y = p.y / Tui.ch
        const over = root.place.leaves.findIndex(leaf => x >= leaf.x && x < leaf.x + leaf.w && y >= leaf.y && y < leaf.y + leaf.h)
        root.tip = p
        root.target = over === root.carried ? -1 : over
        root.side = root.target < 0 ? "" : Layouts.sideOf(root.place.leaves[root.target], x, y)
    }
    function letFall(): void { root.carried = -1; root.target = -1; root.side = "" }
    function land(): void {
        const from = root.place.leaves[root.carried], to = root.place.leaves[root.target]
        const side = root.side, over = root.target
        root.letFall()
        if (!from || !to) return
        if (side.length === 0) { root.swapTo(over); return }
        const made = Layouts.dock(root.stored, from.path, to.path, side)
        root.write(made.tree)
        root.at = made.index
    }

    function pressed(event: var): bool {
        const shift = (event.modifiers & Qt.ShiftModifier) !== 0
        const ctrl = (event.modifiers & Qt.ControlModifier) !== 0
        const dx = event.key === Qt.Key_Left ? -1 : event.key === Qt.Key_Right ? 1 : 0
        const dy = event.key === Qt.Key_Up ? -1 : event.key === Qt.Key_Down ? 1 : 0
        if (event.key === Qt.Key_Escape) return root.back()
        if (!ctrl && (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab)) {
            const many = root.place.leaves.length
            const next = root.at + (event.key === Qt.Key_Backtab || shift ? -1 : 1)
            // Left by one end, it is come back to by the other.
            if (!root.loops && !root.editing && (next < 0 || next >= many)) { root.at = next < 0 ? many - 1 : 0; return false }
            root.at = (next + many) % many
            return true
        }
        if (ctrl && (dx || dy)) { root.editing ? root.swapTo(Layouts.towards(root.place.leaves, root.at, dx, dy)) : root.move(dx, dy); return true }
        if (root.editing) {
            if (ctrl && event.key === Qt.Key_Z) { root.undo(); return true }
            if (shift && dx) { root.grow("h", dx * 4); return true }
            if (shift && dy) { root.grow("v", dy * 4); return true }
            if (dx || dy) { root.move(dx, dy); return true }
            switch (event.text) {
            case "e": root.editing = false; return true
            case "|": case "v": root.split("h"); return true
            case "-": case "s": root.split("v"); return true
            case "x": root.shut(); return true
            case "a": case "+": root.add(); return true
            case "u": root.undo(); return true
            case "m": root.choose(); return true
            case "c": root.next("tone", root.tones); return true
            case "b": root.next("frame", root.lines); return true
            }
            if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) root.choose()
            return true
        }
        const pane = root.paneAt(root.at)
        if (pane && pane.key(event)) return true
        // What the pane left alone moves between panes.
        if (dx || dy) { root.move(dx, dy); return true }
        switch (event.text) {
        case "e": root.editing = true; return true
        case "z": root.zoomed = !root.zoomed; return true
        }
        return false
    }

    FocusScope {
        id: keys
        anchors.fill: parent
        focus: true
        activeFocusOnTab: activeFocus || !root.loops
        Keys.onPressed: event => event.accepted = (root.first?.(event) ?? false) || root.pressed(event)
        // A pane field that let go gives the keys back here.

        Repeater {
            id: panes
            model: root.place.leaves.length
            onItemAdded: root.stood++
            onItemRemoved: root.stood++
            TReveal {
                id: slot
                required property int index
                readonly property var leaf: root.place.leaves[slot.index] ?? ({ x: 0, y: 0, w: 4, h: 3, module: "", tone: "", frame: "", path: [] })
                readonly property color own: slot.leaf.tone ? Tui.accentOf(slot.leaf.tone, Tui.wearing) : Tui.accent
                readonly property bool here: root.at === slot.index
                // Its line says focus: none does while the keys are somewhere else on the page.
                readonly property bool lit: slot.here && (root.loops || root.activeFocus)
                readonly property bool full: root.zoomed && slot.here
                readonly property alias host: host
                x: (slot.full ? 0 : slot.leaf.x) * Tui.cw
                y: (slot.full ? 0 : slot.leaf.y) * Tui.ch
                width: (slot.full ? root.cols : slot.leaf.w) * Tui.cw
                height: (slot.full ? root.rows : slot.leaf.h) * Tui.ch
                z: slot.full ? 3 : 0
                open: root.open
                visible: slot.shown && (!root.zoomed || slot.here)
                opacity: root.carried === slot.index ? 0.45 : 1
                // From the corner outwards.
                delay: Math.round((slot.leaf.x / Math.max(1, root.cols) + slot.leaf.y / Math.max(1, root.rows)) * 110)

                // The right button on what has no use for it.
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: mouse => { root.at = slot.index; root.take(); root.ask(this, mouse.x, mouse.y) }
                }
                ModuleHost {
                    id: host
                    width: parent.width
                    height: parent.height
                    ground: root.ground
                    part: root.part
                    within: root.within
                    kind: slot.leaf.frame || host.wear.frame
                    tone: slot.lit ? slot.own : slot.leaf.tone ? ColorUtils.mix(slot.own, Tui.bg, 0.55) : host.wear.line
                    titleTone: slot.lit || slot.leaf.tone ? slot.own : host.wear.title
                    module: root.choosing && slot.here && picker.hovered.length > 0 ? picker.hovered : slot.leaf.module
                    live: root.open && (!root.zoomed || slot.here)
                    focused: slot.lit
                    beside: root.place.leaves.length > 1
                    footerRight: !slot.lit || root.editing || !root.hints ? "" : Tui.say(host.pane?.hints ?? "")
                    onLetGo: root.take()
                    onDone: root.finished()
                }
                // A press anywhere on a pane puts the keys on it.
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton
                    onPressed: mouse => { root.at = slot.index; if (!root.activeFocus) root.take(); mouse.accepted = false }
                }
                // Its title is its handle, and all of it in edit mode, when what it holds stays still.
                MouseArea {
                    id: dragger
                    width: parent.width
                    height: root.editing ? parent.height : Tui.ch
                    acceptedButtons: root.editing ? Qt.LeftButton | Qt.RightButton : Qt.LeftButton
                    cursorShape: pressed ? Qt.ClosedHandCursor : root.editing ? Qt.OpenHandCursor : Qt.ArrowCursor
                    hoverEnabled: root.editing
                    property point from: Qt.point(0, 0)
                    onPressed: mouse => {
                        root.at = slot.index
                        root.take()
                        if (mouse.button === Qt.RightButton) root.ask(dragger, mouse.x, mouse.y)
                        else dragger.from = Qt.point(mouse.x, mouse.y)
                    }
                    onPositionChanged: mouse => {
                        if (!(dragger.pressedButtons & Qt.LeftButton) || !root.movable || root.zoomed) return
                        if (root.carried < 0 && Math.abs(mouse.x - dragger.from.x) + Math.abs(mouse.y - dragger.from.y) < Tui.ch) return
                        root.carried = slot.index
                        root.carryTo(dragger.mapToItem(keys, mouse.x, mouse.y))
                    }
                    onReleased: root.land()
                    onCanceled: root.letFall()
                    onDoubleClicked: mouse => { if (mouse.button !== Qt.LeftButton) return; if (root.editing) root.choose(); else root.zoomed = !root.zoomed }
                    onWheel: wheel => wheel.accepted = root.editing
                    Accessible.ignored: true
                }
                Rectangle {
                    visible: root.editing && slot.here && !root.choosing && root.carried < 0
                    x: Math.max(0, Math.min(Tui.cw * 2, parent.width - width))
                    y: parent.height - Tui.ch
                    z: 2
                    width: tools.width
                    height: Tui.ch
                    color: Tui.bg
                    Row {
                        id: tools
                        readonly property bool brief: slot.width < Tui.cw * 36
                        TButton { focusable: false; hot: tools.brief ? "" : "m"; plain: tools.brief; label: tools.brief ? "m" : Translation.tr("Module"); name: Translation.tr("Change the module"); onOverChanged: root.tell(this); onClicked: root.choose() }
                        TButton { focusable: false; plain: true; raw: true; label: "|"; name: Translation.tr("Split side by side"); onOverChanged: root.tell(this); onClicked: root.split("h") }
                        TButton { focusable: false; plain: true; raw: true; label: "-"; name: Translation.tr("Split one over the other"); onOverChanged: root.tell(this); onClicked: root.split("v") }
                        TButton { focusable: false; plain: true; raw: true; label: "c"; name: Translation.tr("Colour"); onOverChanged: root.tell(this); onClicked: root.next("tone", root.tones) }
                        TButton { focusable: false; plain: true; raw: true; label: "b"; name: Translation.tr("Frame"); onOverChanged: root.tell(this); onClicked: root.next("frame", root.lines) }
                        TButton { focusable: false; plain: true; raw: true; label: "x"; danger: true; enabled: root.place.leaves.length > 1; name: Translation.tr("Close the pane"); onOverChanged: root.tell(this); onClicked: root.shut() }
                    }
                }
            }
        }

        // The lines between panes, for a hand.
        Repeater {
            model: !root.editing || root.zoomed || !root.movable ? 0 : root.place.seams.length
            MouseArea {
                id: seam
                required property int index
                readonly property var line: root.place.seams[seam.index] ?? ({ x: 0, y: 0, w: 0, h: 0, dir: "h", along: 1 })
                readonly property bool sideways: seam.line.dir === "h"
                readonly property int grip: Math.round(Tui.cw * 0.6)
                x: seam.line.x * Tui.cw - (seam.sideways ? seam.grip : 0)
                y: seam.line.y * Tui.ch - (seam.sideways ? 0 : seam.grip)
                width: seam.line.w * Tui.cw + (seam.sideways ? seam.grip * 2 : 0)
                height: seam.line.h * Tui.ch + (seam.sideways ? 0 : seam.grip * 2)
                cursorShape: seam.sideways ? Qt.SplitHCursor : Qt.SplitVCursor
                hoverEnabled: true
                preventStealing: true
                property real from: 0
                property var start: null
                onPressed: mouse => { const p = seam.mapToItem(keys, mouse.x, mouse.y); seam.from = seam.sideways ? p.x : p.y; seam.start = root.stored }
                onPositionChanged: mouse => {
                    if (!pressed || !seam.start) return
                    const p = seam.mapToItem(keys, mouse.x, mouse.y)
                    const moved = ((seam.sideways ? p.x : p.y) - seam.from) / (seam.line.along * (seam.sideways ? Tui.cw : Tui.ch)) * 100
                    root.held = Layouts.drag(seam.start, seam.line.path, seam.line.index, moved)
                }
                onReleased: { const made = root.held; root.held = null; seam.start = null; if (made) root.write(made) }
                onCanceled: { root.held = null; seam.start = null }
                // A grip in its middle in edit mode, the whole of it under the pointer.
                Rectangle {
                    readonly property bool lit: seam.containsMouse || seam.pressed
                    visible: lit || root.editing && root.carried < 0
                    // Clear of the title of the pane under it.
                    x: lit || seam.sideways ? Math.round((parent.width - width) / 2) : Math.round(parent.width * (Tui.titleAlign === "right" ? 0.5 : 0.68) - width / 2)
                    y: Math.round((parent.height - height) / 2)
                    width: seam.sideways ? 2 : lit ? parent.width - Tui.cw * 2 : Math.min(Tui.cw * 4, parent.width)
                    height: !seam.sideways ? 2 : lit ? parent.height - Tui.ch : Math.min(Tui.ch * 2, parent.height)
                    color: Tui.accent
                }
            }
        }
    }
    // What the pane in hand becomes if it is let go here, and its name at the pointer.
    Rectangle {
        id: spot
        readonly property var there: root.landing ?? ({ x: 0, y: 0, w: 0, h: 0 })
        visible: root.landing !== null
        z: 5
        x: spot.there.x * Tui.cw + Math.floor(Tui.cw / 2)
        y: spot.there.y * Tui.ch + Math.floor(Tui.ch / 2)
        width: spot.there.w * Tui.cw - Tui.cw
        height: spot.there.h * Tui.ch - Tui.ch
        color: Qt.alpha(Tui.accent, 0.3)
        Behavior on x { enabled: spot.visible; NumberAnimation { duration: Tui.ms(110); easing.type: Easing.OutCubic } }
        Behavior on y { enabled: spot.visible; NumberAnimation { duration: Tui.ms(110); easing.type: Easing.OutCubic } }
        Behavior on width { enabled: spot.visible; NumberAnimation { duration: Tui.ms(110); easing.type: Easing.OutCubic } }
        Behavior on height { enabled: spot.visible; NumberAnimation { duration: Tui.ms(110); easing.type: Easing.OutCubic } }
    }
    Rectangle {
        visible: root.carried >= 0
        z: 6
        x: Math.round(root.tip.x + Tui.cw + width <= root.width ? root.tip.x + Tui.cw : root.tip.x - Tui.cw - width)
        y: Math.round(Math.min(root.tip.y + Tui.ch / 2, root.height - height))
        width: tag.implicitWidth
        height: Tui.ch
        color: Tui.accent
        TText { id: tag; say: " " + Tui.say(ModuleList.title(root.place.leaves[root.carried]?.module ?? "")) + (root.landing && root.side === "" ? " ⇄ " + Tui.say(ModuleList.title(root.place.leaves[root.target]?.module ?? "")) : "") + " "; color: Tui.inkOnAccent; font.bold: true; elide: Text.ElideNone }
    }
    // What the tool under the pointer does, for whoever has a line to say it.
    property string told: ""
    function tell(tool: Item): void { if (tool.over) root.told = tool.name; else if (root.told === tool.name) root.told = "" }
    onEditingChanged: { root.told = ""; root.letFall() }

    // A press beside what is open over the panes only closes it.
    MouseArea {
        anchors.fill: parent
        z: 5
        visible: root.choosing || root.asking
        acceptedButtons: Qt.AllButtons
        onPressed: root.back()
        onWheel: wheel => wheel.accepted = true
    }
    Loader {
        id: menu
        active: root.asking
        z: 7
        focus: active
        x: Math.round(Tui.clamp(root.asked.x, 0, Math.max(0, root.width - width)))
        y: Math.round(root.asked.y + height <= root.height ? root.asked.y : Math.max(0, root.height - height))
        onActiveChanged: if (!active && !root.choosing) root.take()
        sourceComponent: TMenu {
            id: list
            width: implicitWidth
            height: implicitHeight
            maxRows: Math.max(6, root.rows - 2)
            title: ModuleList.title(root.here?.module ?? "")
            entries: root.entries
            onFinished: root.asking = false
            onActiveFocusChanged: if (!activeFocus) root.asking = false
            Component.onCompleted: { forceActiveFocus(); reset() }
        }
    }

    // Which module goes in the pane: the pane itself wears each one as the cursor passes.
    Loader {
        id: chooser
        active: root.choosing
        z: 6
        onActiveChanged: if (!active) root.take()
        x: {
            const leaf = root.here ?? { x: 0, w: 10 }
            const beside = (leaf.x + leaf.w) * Tui.cw
            return Math.max(0, beside + width <= root.width ? beside : leaf.x * Tui.cw - width >= 0 ? leaf.x * Tui.cw - width : (leaf.x + leaf.w) * Tui.cw - width)
        }
        y: Math.max(0, Math.min(root.rows * Tui.ch - height, (root.here?.y ?? 0) * Tui.ch))
        sourceComponent: ModulePicker {
            width: Tui.cw * 30
            offered: root.offered
            height: Math.min(root.rows, 28) * Tui.ch
            current: root.here?.module ?? "clock"
            onHoveredChanged: picker.hovered = hovered
            // A new pane and what it wears are one change.
            onPicked: module => {
                const made = Layouts.setModule(root.stored, root.here.path, module)
                if (root.fresh >= 0) root.written(made)
                else if (module !== root.here.module) root.write(made)
                root.fresh = -1
                root.choosing = false
            }
            onFinished: root.unchosen()
        }
    }
    QtObject { id: picker; property string hovered: "" }
    onChoosingChanged: picker.hovered = ""
}
