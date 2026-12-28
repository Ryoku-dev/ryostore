pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir.services
import inir.modules.ansi.style

// The pictures as the slats of a blind across the screen: the marked one stands open in its frame, the rest show a strip
// of themselves, narrower the further they are. Behind it the whole desktop wears the marked one.
Item {
    id: root
    property var shelf: null
    property bool open: false
    property int foot: 0
    property string hints: ""
    property int drawer: 0
    readonly property int spare: around.y - Tui.ch
    signal pressed(string words)
    readonly property var blurs: []
    readonly property url backdrop: root.shelf ? root.shelf.still(rest.path) : ""
    readonly property bool noisy: false

    // Cells of the open one, and how wide each slat is by its distance to it.
    readonly property int tall: Math.round(Tui.clamp(Tui.rows(root.height) * 0.34, 9, 24))
    readonly property int wide: Math.round(root.tall * Tui.ch * root.width / Math.max(1, root.height) / Tui.cw)
    readonly property var widths: [16, 12, 9, 7, 6]
    readonly property int least: 5
    function widthOf(far: int): int { return far === 0 ? root.wide : root.widths[far - 1] ?? root.least }
    // How far each one is from the middle of the screen, in cells: half the frame, then slat after slat with one of air.
    readonly property var offsets: {
        const half = Tui.cols(root.width) / 2, list = [0]
        let from = Math.ceil(root.wide / 2) + 3
        for (let far = 1; from < half + root.least * 2; far++) { list.push(from); from += root.widthOf(far) + 1 }
        return list
    }
    readonly property int reach: root.offsets.length - 1
    readonly property var span: {
        const at = Math.max(0, root.shelf?.at ?? 0), from = Math.max(0, at - root.reach)
        const list = (root.shelf?.files ?? []).slice(from, at + root.reach + 1), far = {}
        list.forEach((path, i) => far[path] = from + i - at)
        return { list: list, far: far }
    }
    readonly property int middle: Math.floor(Tui.cols(root.width) / 2) * Tui.cw
    readonly property int line: root.height - root.foot - (Math.ceil(root.tall / 2) + 2) * Tui.ch
    property bool up: false
    Component.onCompleted: Qt.callLater(() => root.up = true)
    readonly property bool stands: root.up && root.open

    // The desktop behind follows once the hand rests.
    Timer { id: rest; property string path: root.shelf?.here ?? ""; interval: 110; onTriggered: { rest.path = root.shelf.here; settled.steady = false; settled.restart() } }
    Timer { id: settled; property bool steady: false; interval: 380; running: true; onTriggered: steady = true }
    readonly property string here: root.shelf?.here ?? ""
    onHereChanged: { settled.steady = false; rest.path.length === 0 ? rest.path = root.here : rest.restart() }

    function key(event: var): bool {
        switch (event.key) {
        case Qt.Key_Left: case Qt.Key_Up: root.shelf.step(-1); return true
        case Qt.Key_Right: case Qt.Key_Down: root.shelf.step(1); return true
        case Qt.Key_PageUp: root.shelf.step(-10); return true
        case Qt.Key_PageDown: root.shelf.step(10); return true
        }
        return false
    }

    MouseArea {
        id: hand
        x: 0
        y: root.line - Math.ceil(root.tall / 2) * Tui.ch
        width: root.width
        height: root.tall * Tui.ch
        property real turned: 0
        property real from: 0
        property bool pulled: false
        onWheel: wheel => {
            hand.turned += wheel.angleDelta.y !== 0 ? wheel.angleDelta.y : -wheel.angleDelta.x
            while (Math.abs(hand.turned) >= 120) { root.shelf.step(hand.turned > 0 ? -1 : 1); hand.turned -= hand.turned > 0 ? 120 : -120 }
        }
        onPressed: mouse => { hand.from = mouse.x; hand.pulled = false }
        // Pulled along, one slat for each of their width.
        onPositionChanged: mouse => {
            const by = Math.trunc((hand.from - mouse.x) / (Tui.cw * 8))
            if (by === 0) return
            hand.pulled = true
            hand.from -= by * Tui.cw * 8
            root.shelf.step(by)
        }
        onClicked: mouse => {
            if (hand.pulled) return
            const slat = slats.at(mouse.x)
            if (slat === root.here) root.shelf.wear(false)
            else if (slat.length > 0) root.shelf.mark(slat)
        }
        cursorShape: Qt.PointingHandCursor
    }
    Rectangle { x: around.x; y: around.y; width: around.width; height: around.height; visible: around.visible; color: Tui.bg }
    Item {
        id: slats
        y: hand.y
        width: root.width
        height: hand.height
        function at(x: real): string {
            for (let i = 0; i < rep.count; i++) { const slat = rep.itemAt(i); if (slat && x >= slat.x - Tui.cw && x < slat.x + slat.width) return slat.modelData }
            return ""
        }
        Repeater {
            id: rep
            model: ScriptModel { values: root.span.list }
            Item {
                id: slat
                required property string modelData
                readonly property int far: root.span.far[slat.modelData] ?? 0
                readonly property int off: Math.abs(slat.far)
                readonly property int cells: root.widthOf(slat.off)
                readonly property int from: slat.far === 0 ? -Math.floor(root.wide / 2) : slat.far > 0 ? root.offsets[Math.min(root.reach, slat.off)] : -root.offsets[Math.min(root.reach, slat.off)] - slat.cells
                x: root.middle + slat.from * Tui.cw
                width: slat.cells * Tui.cw
                height: !root.stands ? 0 : Math.max(Math.ceil(root.tall * 0.4), root.tall - Math.min(6, slat.off) * 2 + (slat.off > 0 ? 1 : 0)) * Tui.ch
                anchors.verticalCenter: parent.verticalCenter
                Behavior on x { enabled: Tui.motion > 0; NumberAnimation { duration: Tui.ms(210); easing.type: Easing.OutCubic } }
                Behavior on width { enabled: Tui.motion > 0; NumberAnimation { duration: Tui.ms(210); easing.type: Easing.OutCubic } }
                Behavior on height { enabled: Tui.motion > 0; NumberAnimation { duration: Tui.ms(240); easing.type: Easing.OutCubic } }
                // Its own dark edge, or it is lost on the picture behind.
                Rectangle { anchors.fill: parent; anchors.margins: -Tui.cw; anchors.topMargin: -Math.round(Tui.ch / 2); anchors.bottomMargin: anchors.topMargin; visible: parent.height > 0; color: Tui.bg }
                Item {
                    anchors.fill: parent
                    clip: true
                    Rectangle { anchors.fill: parent; color: Tui.track }
                    // Always as wide as the open one, so opening a slat only uncovers it.
                    TPicture {
                        anchors.centerIn: parent
                        width: root.wide * Tui.cw
                        height: root.tall * Tui.ch
                        source: root.shelf?.small[slat.modelData] ?? ""
                        answers: false
                        clear: slat.far === 0 && settled.steady
                    }
                    Loader {
                        anchors.centerIn: parent
                        width: root.wide * Tui.cw
                        height: root.tall * Tui.ch
                        active: slat.far === 0 && rest.path === slat.modelData
                        sourceComponent: TPicture { source: root.shelf.still(slat.modelData); answers: false; clear: settled.steady }
                    }
                    Rectangle { anchors.fill: parent; color: Tui.bg; opacity: Math.min(0.6, slat.off * 0.1) }
                }
            }
        }
    }
    TFrame {
        id: around
        x: root.middle - (Math.floor(root.wide / 2) + 2) * Tui.cw
        y: root.line - (Math.ceil(root.tall / 2) + 1) * Tui.ch
        width: (root.wide + 4) * Tui.cw
        height: (root.tall + 2) * Tui.ch
        visible: root.stands && (root.shelf?.files.length ?? 0) > 0
        focused: root.drawer === 0
        raw: true
        pressable: true
        onHinted: words => root.pressed(words)
        titleKind: "inverse"
        title: root.shelf?.labelOf(root.here) ?? ""
        status: root.shelf && root.shelf.at >= 0 ? (root.shelf.at + 1) + "/" + root.shelf.files.length : ""
        footer: root.hints
    }
}
