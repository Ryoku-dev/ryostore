import QtQuick

// Stands where upstream draws its logo, which does not ship (NOTICE section 7): Shima's island on the horizon.
Item {
    id: root
    property real implicitSize: 48
    property color ink: "#f1efe9"
    property color accent: "#ffb224"
    implicitWidth: implicitSize
    implicitHeight: implicitSize

    readonly property real side: Math.min(width, height)

    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        y: (root.height - root.side) / 2 + root.side * 0.30
        width: root.side * 0.74
        height: root.side * 0.30
        radius: height / 2
        color: root.ink
    }
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        y: (root.height - root.side) / 2 + root.side * 0.72
        width: root.side * 0.92
        height: Math.max(1, root.side * 0.08)
        radius: height / 2
        color: root.accent
    }
}
