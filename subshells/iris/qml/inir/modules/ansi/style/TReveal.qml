pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

// How a pane comes and goes: drawn row by row, out of loose cells, faded, or at once.
Item {
    id: root

    property bool open: false
    property bool upward: false     // drawn from its bottom line up
    property int delay: 0
    // What the compositor blurs: the part already drawn.
    readonly property Region region: Region { item: cut }
    readonly property bool blurs: root.shown && (Tui.opening === "draw" || root.value > 0.6)
    default property alias content: stage.data
    property real value: 0
    readonly property bool shown: root.open || root.value > 0
    readonly property bool still: root.value === 1
    signal gone()
    // Never while it is being closed, also with nothing to draw: what was pressed in it still has to do its work.
    function leave(): void { if (!root.open) root.gone() }

    function go(): void {
        run.stop()
        late.stop()
        const to = root.open ? 1 : 0
        if (Tui.motion <= 0) { root.value = to; if (!root.open) Qt.callLater(root.leave); return }
        run.to = to
        run.duration = Math.max(1, Tui.ms((root.open ? 210 : 130) * Math.abs(to - root.value)))
        root.delay > 0 && root.open ? late.restart() : run.start()
    }
    Timer { id: late; interval: Tui.ms(root.delay); onTriggered: run.start() }
    onOpenChanged: root.go()
    Component.onCompleted: if (root.open) root.go()
    NumberAnimation {
        id: run
        target: root
        property: "value"
        easing.type: root.open ? Easing.OutCubic : Easing.InCubic
        onFinished: if (!root.open) root.gone()
    }

    readonly property bool draws: Tui.opening === "draw" && root.value < 1
    readonly property int drawn: Math.max(2, Math.ceil(root.value * root.height / Tui.ch)) * Tui.ch
    visible: root.shown

    Item {
        id: cut
        width: root.width
        height: root.draws ? Math.min(root.height, root.drawn) : root.height
        y: root.upward ? root.height - height : 0
        clip: root.draws
        opacity: Tui.opening === "fade" ? root.value : 1
        Item {
            id: stage
            y: -cut.y
            width: root.width
            height: root.height
            layer.enabled: Tui.opening === "dissolve" && root.value < 1
            layer.effect: ShaderEffect {
                property real progress: root.value
                property real sweep: 0.35
                property vector2d box: Qt.vector2d(stage.width, stage.height)
                property vector2d cell: Qt.vector2d(Tui.cw * 2, Tui.ch)
                property color ink: Tui.accent
                fragmentShader: Qt.resolvedUrl("dissolve.frag.qsb")
            }
        }
    }
    // The pen: the line the pane is being drawn at.
    Rectangle {
        visible: root.draws && root.value > 0
        x: Math.floor(Tui.cw / 2)
        width: root.width - Tui.cw
        height: Tui.stroke
        y: root.upward ? cut.y + Math.floor(Tui.ch / 2) : cut.height - Math.floor(Tui.ch / 2)
        color: Tui.accent
    }
}
