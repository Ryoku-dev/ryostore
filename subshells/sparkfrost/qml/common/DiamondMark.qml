import QtQuick

// The four-diamond glyph that precedes screen titles in the game.
Item {
    id: root

    property real size: 14
    property color color: Theme.text1

    implicitWidth: root.size
    implicitHeight: root.size

    Repeater {
        model: [[0.5, 0.12], [0.88, 0.5], [0.5, 0.88], [0.12, 0.5]]

        Rectangle {
            required property var modelData
            width: root.size * 0.26
            height: width
            rotation: 45
            antialiasing: true
            x: root.size * modelData[0] - width / 2
            y: root.size * modelData[1] - height / 2
            color: root.color
        }
    }
}
