import QtQuick

Rectangle {
    id: root

    property Item target: parent
    property real round: Lattice.radiusControl
    property real gap: 0
    property bool shown: (root.target?.activeFocus ?? false) && (root.target?.visualFocus ?? true)

    x: -root.gap - 2
    y: -root.gap - 2
    width: (root.target?.width ?? 0) + (root.gap + 2) * 2
    height: (root.target?.height ?? 0) + (root.gap + 2) * 2
    radius: root.round + root.gap + 2
    color: "transparent"
    border.width: 2
    border.color: Lattice.focus
    visible: root.shown
    z: 100

    Rectangle {
        anchors.fill: parent
        anchors.margins: 2
        radius: Math.max(0, parent.radius - 2)
        color: "transparent"
        border.width: 1
        border.color: Lattice.focusInner
    }
}
