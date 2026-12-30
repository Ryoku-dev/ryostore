import QtQuick
import "../common"

// "Label ........ value" the value right-aligned.
Item {
    id: root

    property string label: ""
    property string value: ""
    property color valueColor: Theme.text1

    implicitHeight: 30
    implicitWidth: 300

    // A thread between rows, so the eye keeps its line.
    Rectangle {
        visible: root.y > 0
        width: parent.width
        height: 1
        color: Theme.hairline
        opacity: 0.55
    }
    Txt {
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width * 0.42
        text: root.label
        color: Theme.text2
    }
    Txt {
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width * 0.55
        horizontalAlignment: Text.AlignRight
        text: root.value
        color: root.valueColor
    }
}
