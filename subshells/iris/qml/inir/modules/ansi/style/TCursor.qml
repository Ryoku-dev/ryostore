import QtQuick

// The cursor: a block, a bar or an underline, blinking on the beat unless it is asked not to.
Item {
    id: root
    property bool running: true
    property color tone: Tui.accent
    property string kind: Tui.cursor
    width: Tui.cw
    height: Tui.fontSize + 3
    Rectangle {
        id: mark
        y: root.kind === "underline" ? parent.height - height : 0
        width: root.kind === "bar" ? 2 : Tui.cw
        height: root.kind === "underline" ? 2 : parent.height
        color: Qt.alpha(root.tone, root.kind === "block" ? 0.75 : 1)
    }
    Timer {
        interval: 530
        repeat: true
        running: root.running && Tui.blink && root.visible
        onTriggered: mark.visible = !mark.visible
        onRunningChanged: mark.visible = true
    }
}
