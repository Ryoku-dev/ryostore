import QtQuick
import QtQuick.Controls

ScrollBar {
    id: root

    readonly property bool wide: root.hovered || root.pressed
    policy: ScrollBar.AsNeeded
    minimumSize: 0.08
    padding: Lattice.space1
    hoverEnabled: true

    contentItem: Rectangle {
        implicitWidth: root.wide ? Lattice.s(6) : Lattice.s(2)
        implicitHeight: root.wide ? Lattice.s(6) : Lattice.s(2)
        radius: Math.min(width, height) / 2
        color: root.pressed ? Lattice.textSecondary : Lattice.strong
        opacity: root.active || root.hovered ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Lattice.calm } }
        Behavior on implicitWidth { NumberAnimation { duration: Lattice.quick } }
        Behavior on implicitHeight { NumberAnimation { duration: Lattice.quick } }
    }
    background: Rectangle {
        radius: Lattice.radiusControl
        color: root.wide ? Lattice.veil(Lattice.canvas, 0.6) : "transparent"
    }
}
