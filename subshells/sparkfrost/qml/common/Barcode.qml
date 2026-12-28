import QtQuick

// A tiny "tech" barcode for corner furniture, about 40% opacity.
Row {
    id: root

    property color color: Theme.alpha(Theme.text1, 0.4)
    property real barHeight: 8

    spacing: 1

    Repeater {
        model: [1, 2, 1, 1, 3, 1, 2, 1, 1, 1, 2, 3, 1, 1, 2, 1]

        Rectangle {
            required property var modelData
            width: modelData
            height: root.barHeight
            color: root.color
        }
    }
}
