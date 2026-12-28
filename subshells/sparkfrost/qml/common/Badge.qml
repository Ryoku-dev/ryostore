import QtQuick

// Notification badge: a red diamond with a thin white rim, never a circle.
Item {
    id: root

    property real size: 14
    property color color: Theme.badge
    property string label: ""

    implicitWidth: root.size
    implicitHeight: root.size

    Rectangle {
        anchors.centerIn: parent
        width: root.size * 0.72
        height: width
        rotation: 45
        antialiasing: true
        color: root.color
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.85)
    }
    Text {
        anchors.centerIn: parent
        text: root.label
        color: "white"
        font.family: Theme.sans
        font.pixelSize: Math.round(root.size * 0.52)
        font.weight: Font.DemiBold
    }
}
