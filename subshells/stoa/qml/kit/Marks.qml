import QtQuick

// The four corner brackets.
Item {
    id: root
    property color ink: Look.paper
    property real arm: Look.px(16)
    property real thick: Look.px(2)
    property real open: 0                 // pushes them outwards
    Repeater {
        model: 4
        Item {
            id: c
            required property int index
            readonly property bool east: index % 2 === 1
            readonly property bool low: index > 1
            width: root.arm; height: root.arm
            x: (east ? root.width - width : 0) + (east ? 1 : -1) * root.open; y: (low ? root.height - height : 0) + (low ? 1 : -1) * root.open
            Rectangle { width: parent.width; height: root.thick; y: c.low ? parent.height - height : 0; color: root.ink }
            Rectangle { height: parent.height; width: root.thick; x: c.east ? parent.width - width : 0; color: root.ink }
        }
    }
}
