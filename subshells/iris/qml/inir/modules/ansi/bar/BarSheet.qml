import QtQuick
import inir.modules.ansi.style
import inir.modules.ansi.state

// A status line with its ground, as its style draws it: on its edge, or on the desktop while that is arranged.
Item {
    id: root

    property string edge: "top"
    property string output: ""
    property var screen: null
    readonly property bool strip: AnsiBars.style === "strip"
    // The part with a ground, for the compositor's blur; none when each part stands alone.
    readonly property Item ground: root.strip ? root : AnsiBars.style === "float" ? box : null
    signal menu(var item, real at, var icons)

    readonly property var wear: Tui.dress("bar")
    height: AnsiBars.space
    Rectangle { anchors.fill: parent; visible: root.strip; color: root.wear.ground }
    // The one line that parts it from the desktop.
    Rectangle {
        visible: root.strip && root.wear.frame !== "none"
        y: root.edge === "top" ? parent.height - height : 0
        width: parent.width
        height: root.wear.frame === "heavy" || root.wear.frame === "block" ? 2 : 1
        color: root.wear.line
    }
    TBox {
        id: box
        part: "bar"
        visible: AnsiBars.style === "float"
        tight: true
        x: AnsiBars.margin
        width: parent.width - x * 2
        y: root.edge === "top" ? AnsiBars.margin : 0
        height: AnsiBars.thickness
    }
    // A press at the very edge of the screen reaches the part it is level with; on none, it closes what is open.
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        onClicked: mouse => { const part = line.partAt(mouse.x - line.x); part ? part.used(mouse.button) : AnsiState.close() }
        onWheel: wheel => { const part = line.partAt(wheel.x - line.x); if (part && wheel.angleDelta.y !== 0) part.turned(wheel.angleDelta.y > 0 ? 1 : -1) }
    }
    // An editor's message: for a moment the line tells what just moved, and nothing else.
    Item {
        id: message
        readonly property var said: AnsiBars.said?.output === root.output && AnsiBars.enabledEdges[0] === root.edge ? AnsiBars.said : null
        readonly property bool level: message.said !== null && (message.said.level ?? -1) >= 0
        visible: message.said !== null
        x: line.x
        y: line.y
        width: line.width
        height: Tui.ch
        Rectangle { anchors.fill: parent; visible: root.ground === null; color: root.wear.ground }
        TText { id: told; label: true; say: message.said?.title ?? ""; color: Tui.accent; font.bold: true }
        TGauge {
            visible: message.level
            x: Math.max(12, Math.ceil(told.implicitWidth / Tui.cw) + 2) * Tui.cw
            width: Math.max(0, Tui.snapW(parent.width - x - Tui.cw * 6))
            value: message.said?.level ?? 0
            tone: message.said?.muted ? Tui.dim : Tui.accent
        }
        TText { x: Math.max(12, Math.ceil(told.implicitWidth / Tui.cw) + 2) * Tui.cw; width: parent.width - x; visible: !message.level; say: message.said?.words ?? "" }
        TText { visible: message.level; anchors.right: parent.right; say: message.said?.muted ? "mute" : Math.round((message.said?.level ?? 0) * 100) + "%"; font.bold: true }
    }
    BarLine {
        id: line
        opacity: message.visible ? 0 : 1
        x: root.strip ? Tui.cw : AnsiBars.style === "float" ? box.x + Tui.cw * 2 : AnsiBars.margin + Tui.cw
        width: Tui.snapW(parent.width - x * 2)
        height: Tui.ch
        y: root.strip ? AnsiBars.padding : (root.edge === "top" ? AnsiBars.margin : 0) + Math.round((AnsiBars.thickness - Tui.ch) / 2)
        output: root.output
        screen: root.screen
        edge: root.edge
        onMenu: (item, at, icons) => root.menu(item, at, icons)
    }
    TScan { anchors.fill: parent; visible: root.strip && strength > 0 }
}
