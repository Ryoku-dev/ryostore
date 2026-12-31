import QtQuick

// One field of the grid: a hairline box that draws itself in.
Item {
    id: root
    property color ink: Look.line
    property color fill: "transparent"
    property real k: 1                    // 0 no line yet, 1 closed
    property real thick: 1
    default property alias content: body.data
    property real pad: Look.px(10)
    Rectangle { anchors.fill: parent; color: root.fill; opacity: root.k }
    Rectangle { width: parent.width * root.k; height: root.thick; color: root.ink }
    Rectangle { height: parent.height * root.k; width: root.thick; color: root.ink; anchors.right: parent.right }
    Rectangle { width: parent.width * root.k; height: root.thick; color: root.ink; anchors { right: parent.right; bottom: parent.bottom } }
    Rectangle { height: parent.height * root.k; width: root.thick; color: root.ink; anchors.bottom: parent.bottom }
    Item { id: body; anchors.fill: parent; anchors.margins: root.pad; opacity: Math.max(0, root.k * 2 - 1) }
}
