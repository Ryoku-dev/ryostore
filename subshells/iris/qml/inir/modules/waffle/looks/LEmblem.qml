import QtQuick

Item {
    id: root

    property real size: Lattice.s(24)
    property bool lit: false
    property bool held: false
    property color tone: Lattice.accent
    readonly property real gap: Math.max(1, Math.round(root.size * 0.09))
    readonly property real cell: (root.size - root.gap) / 2
    readonly property real round: Math.max(1, Math.round(root.cell * 0.28))

    implicitWidth: root.size
    implicitHeight: root.size
    scale: root.held ? 0.88 : 1
    Behavior on scale { NumberAnimation { duration: Lattice.quick; easing.type: Easing.OutCubic } }

    Repeater {
        model: 4
        Rectangle {
            required property int index
            readonly property bool key: index === 1
            x: (index % 2) * (root.cell + root.gap)
            y: Math.floor(index / 2) * (root.cell + root.gap)
            width: root.cell
            height: root.cell
            radius: root.round
            topRightRadius: key ? root.cell / 2 : root.round
            color: key ? root.tone : Lattice.veil(root.tone, root.lit ? 0.92 : 0.62)
            Behavior on color { ColorAnimation { duration: Lattice.brisk } }
        }
    }
}
