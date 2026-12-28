pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir.services
import inir.modules.common
import inir.modules.ansi.style

// The whole collection at once: every picture a block of a few cells, by colour or as the folder has them, as large as
// lets them all be seen. Fewer pictures, larger blocks: writing a word makes the ones left grow.
Item {
    id: root
    property var shelf: null
    property bool open: false
    property int foot: 0
    property string hints: ""
    property int drawer: 0          // what the folders take from the left
    readonly property int spare: field.height
    signal pressed(string words)
    readonly property url backdrop: ""
    readonly property bool noisy: false
    readonly property var blurs: [field.region, side.region, past.region]
    readonly property bool byColour: String(Config.options?.ansi?.wallpapers?.order ?? "colour") === "colour"
    readonly property string here: root.shelf?.here ?? ""
    readonly property int sideCols: Math.round(Tui.clamp(Tui.cols(root.width) * 0.36, 40, 96))

    Tones { id: tones; wanted: root.open && root.byColour; small: root.shelf?.small ?? ({}) }

    // ── Where each one goes ─────────────────────────────────────────────
    readonly property int count: root.shelf?.files.length ?? 0
    // The block that leaves least of the pane empty: so many cells across, so many half rows down, between a square and a
    // wide screen.
    readonly property var plan: {
        const cols = blocks.cols, halves = blocks.rows * 2
        let best = { wide: 1, tall: 1, across: Math.max(1, cols), down: Math.max(1, halves) }, most = 1
        for (let tall = 1; tall <= Math.min(22, halves); tall++)
            for (let wide = Math.max(1, Math.round(tall * 1.4)); wide <= Math.min(cols, Math.round(tall * 2.5)); wide++) {
                const across = Math.floor(cols / wide), down = Math.floor(halves / tall)
                const size = wide * tall - Math.abs(wide / tall - 2) * 0.5
                if (across * down < root.count || size <= most) continue
                most = size
                best = { wide: wide, tall: tall, across: across, down: Math.max(1, Math.ceil(root.count / across)) }
            }
        return best
    }
    // What is left over goes to the blocks, up to a quarter more, and they reach the edge of the pane.
    readonly property real blockW: Math.min(blocks.width / root.plan.across, root.plan.wide * Tui.cw * 1.25)
    readonly property real blockH: Math.min(blocks.height / root.plan.down, root.plan.tall * Tui.ch / 2 * 1.25)
    readonly property int air: root.plan.tall > 5 ? 2 : root.plan.tall > 2 ? 1 : 0
    // By colour it is read down each column: the hues go across, light to dark goes down, and the greys come last.
    readonly property var order: {
        const files = root.shelf?.files ?? []
        if (!root.byColour) return files
        const read = files.map(path => {
            const c = Qt.color(tones.known[path] ?? "#000000")
            const grey = c.hsvSaturation < 0.16 || c.hsvValue < 0.1
            return { path: path, hue: tones.known[path] === undefined ? 3 : grey ? 2 : (c.hsvHue + 0.04) % 1, light: 0.3 * c.r + 0.59 * c.g + 0.11 * c.b }
        })
        read.sort((a, b) => a.hue - b.hue || b.light - a.light)
        const out = []
        for (let from = 0; from < read.length; from += root.plan.down) out.push(...read.slice(from, from + root.plan.down).sort((a, b) => (a.hue >= 2) - (b.hue >= 2) || b.light - a.light))
        return out.map(one => one.path)
    }
    readonly property var places: { const at = {}; root.order.forEach((path, i) => at[path] = i); return at }
    readonly property int place: root.places[root.here] ?? -1
    function colOf(place: int): int { return root.byColour ? Math.floor(place / root.plan.down) : place % root.plan.across }
    function rowOf(place: int): int { return root.byColour ? place % root.plan.down : Math.floor(place / root.plan.across) }
    function xOf(col: int): int { return Math.round(col * root.blockW) }
    function yOf(row: int): int { return Math.round(row * root.blockH) }
    function placeAt(x: real, y: real): int {
        const col = Math.floor(x / root.blockW), row = Math.floor(y / root.blockH)
        if (col < 0 || row < 0 || col >= root.plan.across || row >= root.plan.down) return -1
        const place = root.byColour ? col * root.plan.down + row : row * root.plan.across + col
        return place < root.order.length ? place : -1
    }
    function goTo(place: int): void { if (root.order.length > 0) root.shelf.mark(root.order[Math.max(0, Math.min(root.order.length - 1, place))]) }
    function key(event: var): bool {
        const at = Math.max(0, root.place), across = root.byColour ? root.plan.down : 1, down = root.byColour ? 1 : root.plan.across
        switch (event.key) {
        case Qt.Key_Left: root.goTo(at - across); return true
        case Qt.Key_Right: root.goTo(at + across); return true
        case Qt.Key_Up: root.goTo(at - down); return true
        case Qt.Key_Down: root.goTo(at + down); return true
        case Qt.Key_Home: root.goTo(0); return true
        case Qt.Key_End: root.goTo(root.order.length - 1); return true
        case Qt.Key_O: if (!(event.modifiers & Qt.ControlModifier)) return false; root.turnOrder(); return true
        }
        return false
    }
    function turnOrder(): void { Config.setNestedValue("ansi.wallpapers.order", root.byColour ? "folder" : "colour") }

    Timer { id: rest; property string path: ""; interval: 70; onTriggered: { rest.path = root.here; settled.steady = false; settled.restart() } }
    Timer { id: settled; property bool steady: false; interval: 340; onTriggered: steady = true }
    onHereChanged: rest.path.length === 0 ? rest.triggered() : rest.restart()
    Component.onCompleted: if (root.here.length > 0) rest.triggered()

    // ── The map ─────────────────────────────────────────────────────────
    TReveal {
        id: field
        open: root.open
        x: Tui.cw + root.drawer
        width: Tui.snapW(root.width) - (root.sideCols + 3) * Tui.cw - root.drawer
        height: Tui.snapH(root.height - root.foot)
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }
        TFrame {
            anchors.fill: parent
            ground: true
            focused: root.drawer === 0
            raw: true
            pressable: true
            onHinted: words => words.startsWith("^o") ? root.turnOrder() : root.pressed(words)
            title: root.shelf?.title ?? ""
            status: String(root.count)
            footer: root.hints + "  ^o " + Tui.say(root.byColour ? Translation.tr("By folder") : Translation.tr("By color"))
            Item {
                id: blocks
                anchors.fill: parent
                readonly property int cols: Tui.cols(width)
                readonly property int rows: Tui.rows(height)
                Repeater {
                    model: ScriptModel { values: root.shelf?.all ?? [] }
                    Image {
                        id: block
                        required property string modelData
                        readonly property int place: root.places[block.modelData] ?? -1
                        readonly property int col: root.colOf(Math.max(0, block.place))
                        readonly property int row: root.rowOf(Math.max(0, block.place))
                        x: root.xOf(block.col)
                        y: root.yOf(block.row)
                        width: root.xOf(block.col + 1) - root.xOf(block.col) - root.air
                        height: root.yOf(block.row + 1) - root.yOf(block.row) - root.air
                        visible: block.place >= 0
                        source: root.shelf?.small[block.modelData] ?? ""
                        asynchronous: true
                        retainWhileLoading: true
                        // Read at one pixel for each half cell, and shown whole: a picture written in half blocks.
                        sourceSize: Qt.size(root.plan.wide, root.plan.tall)
                        fillMode: Image.PreserveAspectCrop
                        smooth: false
                        Behavior on x { enabled: Tui.motion > 0; NumberAnimation { duration: Tui.ms(420); easing.type: Easing.InOutCubic } }
                        Behavior on y { enabled: Tui.motion > 0; NumberAnimation { duration: Tui.ms(420); easing.type: Easing.InOutCubic } }
                    }
                }
                // The one marked, a little larger than its block.
                Rectangle {
                    visible: root.place >= 0
                    readonly property int edge: 3
                    readonly property int col: root.colOf(Math.max(0, root.place))
                    readonly property int row: root.rowOf(Math.max(0, root.place))
                    x: root.xOf(col) - edge
                    y: root.yOf(row) - edge
                    width: root.xOf(col + 1) - root.xOf(col) - root.air + edge * 2
                    height: root.yOf(row + 1) - root.yOf(row) - root.air + edge * 2
                    color: "transparent"
                    border.width: edge
                    border.color: Tui.accent
                    Rectangle { anchors.fill: parent; anchors.margins: -1; color: "transparent"; border.width: 1; border.color: Tui.bg }
                    Behavior on x { enabled: Tui.motion > 0; NumberAnimation { duration: Tui.ms(90); easing.type: Easing.OutCubic } }
                    Behavior on y { enabled: Tui.motion > 0; NumberAnimation { duration: Tui.ms(90); easing.type: Easing.OutCubic } }
                }
                THand {
                    id: hand
                    anchors.fill: parent
                    onMoved: { const place = root.placeAt(hand.mouseX, hand.mouseY); if (place >= 0 && place !== root.place) root.goTo(place) }
                    onClicked: mouse => { const place = root.placeAt(mouse.x, mouse.y); if (place >= 0) { root.goTo(place); root.shelf.wear(false) } }
                }
            }
        }
    }

    // ── The one marked, and the last ones worn ──────────────────────────
    readonly property int pictureRows: Math.round((root.sideCols - 4) * Tui.cw * root.height / Math.max(1, root.width) / Tui.ch)
    TReveal {
        id: side
        open: root.open && root.count > 0
        delay: 60
        x: field.x + field.width + Tui.cw
        width: root.sideCols * Tui.cw
        height: (root.pictureRows + 4) * Tui.ch
        TFrame {
            anchors.fill: parent
            ground: true
            raw: true
            title: root.shelf?.labelOf(root.here) ?? ""
            status: root.place >= 0 ? (root.shelf.at + 1) + "/" + root.count : ""
            THand { anchors.fill: parent; Accessible.role: Accessible.Button; Accessible.name: Translation.tr("Wear"); onClicked: root.shelf.wear(false) }
            TPicture {
                id: shown
                width: parent.width
                height: root.pictureRows * Tui.ch
                source: rest.path.length > 0 ? root.shelf.still(rest.path) : ""
                clear: settled.steady
            }
            // The colours it brings.
            Row {
                y: (root.pictureRows + 1) * Tui.ch
                Repeater {
                    model: Array.from(brings.colors ?? []).sort((a, b) => a.hslLightness - b.hslLightness)
                    Rectangle { required property color modelData; width: shown.width / 8; height: Tui.ch; color: modelData }
                }
            }
            ColorQuantizer { id: brings; source: root.open ? String(root.shelf?.small[rest.path] ?? "").split("#")[0] : ""; depth: 3; rescaleSize: 64 }
        }
    }
    readonly property var worn: Array.from(Wallpapers.recentWallpapers ?? []).slice(0, 6)
    TReveal {
        id: past
        open: root.open && root.worn.length > 1 && past.y + past.height <= root.height - root.foot
        delay: 120
        x: side.x
        y: side.height
        width: side.width
        readonly property int cellCols: Math.floor((root.sideCols - 2) / 3) - 1
        readonly property int cellRows: Math.max(3, Math.round(past.cellCols * Tui.cw * 9 / 16 / Tui.ch))
        height: (Math.ceil(root.worn.length / 3) * past.cellRows + (root.worn.length > 3 ? 3 : 2)) * Tui.ch
        TFrame {
            anchors.fill: parent
            ground: true
            title: Translation.tr("Recent")
            Repeater {
                model: root.worn
                THand {
                    id: old
                    required property string modelData
                    required property int index
                    x: (old.index % 3) * (past.cellCols + 1) * Tui.cw
                    y: Math.floor(old.index / 3) * (past.cellRows * Tui.ch + Tui.ch)
                    width: past.cellCols * Tui.cw
                    height: past.cellRows * Tui.ch
                    Accessible.role: Accessible.Button
                    Accessible.name: root.shelf?.nameOf(old.modelData) ?? ""
                    onClicked: { Wallpapers.select(old.modelData, Appearance.m3colors.darkmode, root.shelf.monitor); root.shelf.worn(false) }
                    TPicture { anchors.fill: parent; source: Wallpapers.stillUrlFor(old.modelData); answers: false; clear: old.over }
                }
            }
        }
    }
}
