import QtQuick

// Measuring ticks, a long one every fourth.
Row {
    id: root

    property var look
    property int ticks: 9

    spacing: 15
    height: 12

    Repeater {
        model: root.ticks
        Rectangle {
            required property int index
            anchors.bottom: parent.bottom
            width: 1
            height: index % 4 === 0 ? root.height : root.height / 2
            color: root.look.lineStrong
        }
    }
}
