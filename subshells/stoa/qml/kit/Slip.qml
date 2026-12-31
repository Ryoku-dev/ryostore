import QtQuick

// A solid sheet of the poster's paper with corner brackets: the ground of every small window.
Item {
    id: root
    default property alias content: body.data
    property bool marks: true
    property color edge: Look.line
    Rectangle { anchors.fill: parent; color: Look.ground; border.width: 1; border.color: root.edge }
    Dust { anchors.fill: parent; anchors.margins: 1 }
    Item { id: body; anchors.fill: parent }
    Marks { visible: root.marks; anchors.fill: parent; anchors.margins: -Look.px(4); arm: Look.px(12); thick: Look.px(2) }
}
