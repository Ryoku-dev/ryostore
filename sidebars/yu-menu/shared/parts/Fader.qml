import QtQuick

// A name, a readout and the style's slider under them.
Column {
    id: root

    property var look
    property string label: ""
    property string readout: ""
    property real value: 0
    property bool usable: true
    property string sliderName: ""
    signal moved(real value)

    spacing: 2

    Item {
        width: parent.width
        height: 18
        T {
            width: parent.width - amount.width - 10
            look: root.look
            text: root.label
        }
        Text {
            id: amount
            anchors.right: parent.right
            text: root.readout
            textFormat: Text.PlainText
            color: root.look.text
            font.family: root.look.mono
            font.pixelSize: 11
        }
    }
    Slider {
        objectName: root.sliderName
        width: parent.width
        look: root.look
        value: root.value
        usable: root.usable
        onMoved: v => root.moved(v)
    }
}
