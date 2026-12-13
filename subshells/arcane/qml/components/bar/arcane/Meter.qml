import QtQuick

Rectangle {
    id: root
    required property var colors
    property real value: 0
    implicitHeight: 9
    color: colors.shadow
    border.color: colors.rule
    Rectangle {
        x: 1; y: 1
        height: parent.height-2
        width: Math.max(0,(parent.width-2)*Math.min(1,Math.max(0,root.value)))
        color: root.colors.green
    }
}
