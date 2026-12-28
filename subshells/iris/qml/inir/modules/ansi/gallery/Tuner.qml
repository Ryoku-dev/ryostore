pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.common
import inir.modules.ansi.style

// The folder as a set with a channel for each picture: the whole screen is the picture, a number goes to its channel, and
// the dial below shows where in the band it is. Left alone, only the picture stays.
Item {
    id: root
    property var shelf: null
    property bool open: false
    property int foot: 0
    property string hints: ""
    property int drawer: 0
    readonly property int spare: dial.y - Tui.ch
    signal pressed(string words)
    signal wrote(string text)
    readonly property var blurs: dial.blurs ? [dial.region] : []
    readonly property string here: root.shelf?.here ?? ""
    readonly property url backdrop: tuned.path.length > 0 ? root.shelf.still(tuned.path) : ""
    readonly property bool noisy: true
    readonly property int count: root.shelf?.files.length ?? 0
    readonly property int digits: Math.max(2, String(root.count).length)
    readonly property int channel: (root.shelf?.at ?? -1) + 1

    // Turned fast, it only stops where the hand does.
    Timer { id: tuned; property string path: ""; interval: 70; onTriggered: tuned.path = root.here }
    // Running through by itself, only the number comes back.
    Timer { id: saying; interval: 1500 }
    onHereChanged: { saying.restart(); if (!root.scanning) root.stir(); tuned.path.length === 0 ? tuned.path = root.here : tuned.restart() }
    Component.onCompleted: tuned.path = root.here

    property bool idle: false
    function stir(): void { root.idle = false; quiet.restart() }
    Timer { id: quiet; interval: 4200; running: root.drawer === 0; onTriggered: root.idle = true }

    // A number is written figure by figure and tuned when it is whole or the hand stops.
    property string typed: ""
    function tune(): void { const to = Number(root.typed); root.typed = ""; if (to > 0) root.shelf.go(to - 1) }
    Timer { id: dialing; interval: 1100; onTriggered: root.tune() }

    property bool scanning: false
    Timer { interval: 2600; repeat: true; running: root.scanning && root.open; onTriggered: root.turn(1) }
    function turn(by: int): void { if (root.count > 0) root.shelf.go((Math.max(0, root.shelf.at) + by + root.count) % root.count) }

    function key(event: var): bool {
        root.stir()
        if (event.key !== Qt.Key_Space) root.scanning = false
        if (event.modifiers & Qt.ControlModifier) return false
        const plain = (root.shelf?.words ?? "").length === 0
        if (plain && event.key >= Qt.Key_0 && event.key <= Qt.Key_9) {
            root.typed = (root.typed + event.text).slice(-root.digits)
            if (root.typed.length >= root.digits) { dialing.stop(); root.tune() } else dialing.restart()
            return true
        }
        // A figure with a letter after it was a word all along.
        if (root.typed.length > 0 && /^[^\s\d]$/.test(event.text)) { dialing.stop(); const word = root.typed + event.text; root.typed = ""; root.wrote(word); return true }
        if (root.typed.length > 0 && (event.key === Qt.Key_Return || event.key === Qt.Key_Enter)) { dialing.stop(); root.tune(); return true }
        switch (event.key) {
        case Qt.Key_Up: case Qt.Key_Right: root.turn(1); return true
        case Qt.Key_Down: case Qt.Key_Left: root.turn(-1); return true
        case Qt.Key_PageUp: root.turn(10); return true
        case Qt.Key_PageDown: root.turn(-10); return true
        case Qt.Key_Space: if (!plain) return false; root.scanning = !root.scanning; return true
        }
        return false
    }

    Tones { id: tones; wanted: root.open; small: root.shelf?.small ?? ({}) }

    THand {
        id: hand
        anchors.fill: parent
        cursorShape: root.idle ? Qt.BlankCursor : Qt.ArrowCursor
        property real turned: 0
        onMoved: root.stir()
        onWheel: wheel => {
            hand.turned += wheel.angleDelta.y
            while (Math.abs(hand.turned) >= 120) { root.turn(hand.turned > 0 ? 1 : -1); hand.turned -= hand.turned > 0 ? 120 : -120 }
        }
        onClicked: root.drawer > 0 ? root.pressed("⇥") : root.scanning ? root.scanning = false : root.shelf.wear(false)
    }

    // ── The channel, as a set writes it over the picture ────────────────
    Item {
        anchors.right: parent.right
        anchors.rightMargin: Tui.cw * 4
        y: Tui.ch * 2
        width: plate.width
        height: plate.height
        opacity: root.idle && !saying.running || !root.open ? 0 : 1
        Behavior on opacity { NumberAnimation { duration: Tui.ms(260) } }
        Rectangle {
            id: plate
            width: (Math.ceil(number.width / Tui.cw) + 4) * Tui.cw
            height: number.height + Tui.ch * 2
            color: Qt.alpha(Tui.bg, Math.max(0.78, Tui.opacity))
        }
        TBig {
            id: number
            x: Tui.cw * 2
            y: Tui.ch
            size: 2
            text: root.typed.length > 0 ? root.typed.padEnd(root.digits, "-") : String(Math.max(0, root.channel)).padStart(root.digits, "0")
        }
        Rectangle {
            anchors.right: plate.right
            y: plate.height + Math.round(Tui.ch / 2)
            width: (Math.min(60, name.say.length) + 2) * Tui.cw
            height: Tui.ch
            color: plate.color
            visible: root.channel > 0
            TText { id: name; x: Tui.cw; width: parent.width - Tui.cw; say: root.shelf?.labelOf(root.here) ?? ""; font.bold: true }
        }
        Rectangle {
            anchors.right: plate.right
            y: plate.height + Math.round(Tui.ch * 1.5)
            visible: root.scanning
            width: (scan.implicitWidth / Tui.cw + 2) * Tui.cw
            height: Tui.ch
            color: Tui.accent
            TText { id: scan; x: Tui.cw; say: "▸▸"; color: Tui.inkOnAccent; elide: Text.ElideNone }
        }
    }

    // ── The dial ────────────────────────────────────────────────────────
    TReveal {
        id: dial
        open: root.open && !root.idle
        upward: true
        x: Tui.cw
        y: root.height - root.foot - height
        width: Tui.snapW(root.width) - Tui.cw * 2
        height: Tui.ch * 5
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }
        TFrame {
            anchors.fill: parent
            ground: true
            focused: root.drawer === 0
            raw: true
            pressable: true
            onHinted: words => words.startsWith("␣") ? root.scanning = !root.scanning : root.pressed(words)
            title: root.shelf?.title ?? ""
            status: root.channel + "/" + root.count
            footer: root.hints + "  ␣ " + Tui.say(root.scanning ? Translation.tr("Stop") : Translation.tr("Run through"))
            Item {
                id: band
                anchors.fill: parent
                readonly property int stations: Math.floor(Tui.cols(width) / 2)
                readonly property int half: Math.floor(band.stations / 2)
                readonly property int from: Math.max(0, root.channel - 1) - band.half
                Repeater {
                    model: band.stations
                    Item {
                        id: tick
                        required property int index
                        // The band is a ring: before the first channel comes the last.
                        readonly property int place: band.from + tick.index
                        readonly property int at: root.count > band.stations ? (tick.place + root.count) % root.count : tick.place
                        readonly property bool there: tick.at >= 0 && tick.at < root.count
                        readonly property bool tenth: (tick.at + 1) % 10 === 0
                        x: tick.index * Tui.cw * 2
                        height: parent.height
                        width: Tui.cw * 2
                        Rectangle {
                            visible: tick.there
                            x: Math.floor(Tui.cw / 2)
                            width: Tui.cw
                            anchors.bottom: parent.bottom
                            height: Math.round(Tui.ch * (tick.tenth ? 1.75 : 1.25))
                            color: tick.there ? tones.known[root.shelf.files[tick.at]] ?? Tui.line : Tui.line
                        }
                        TText {
                            visible: tick.there && tick.tenth
                            anchors.horizontalCenter: parent.horizontalCenter
                            elide: Text.ElideNone
                            say: String(tick.at + 1)
                            color: Tui.dim
                        }
                    }
                }
                Rectangle { x: band.half * Tui.cw * 2 - Math.floor(Tui.cw / 4); width: Tui.cw * 2 - Math.floor(Tui.cw / 2); height: parent.height; color: "transparent"; border.width: 2; border.color: Tui.accent }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onPressed: mouse => { const place = band.from + Math.floor(mouse.x / (Tui.cw * 2)); root.shelf.go(root.count > band.stations ? (place + root.count) % root.count : place) }
                    onWheel: wheel => hand.wheel(wheel)
                }
            }
        }
    }
}
