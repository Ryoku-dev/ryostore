import QtQuick
import "../common"

// A slider with its value written beside it.
Row {
    id: vs
    property real from: 0
    property real to: 100
    property real step: 1
    property real value: 0
    property string unit: ""
    property string label: ""
    signal moved(real value)

    spacing: Theme.s4

    Slider {
        wheels: false
        anchors.verticalCenter: parent.verticalCenter
        width: 264
        from: vs.from
        to: vs.to
        step: vs.step
        value: vs.value
        label: vs.label
        onMoved: v => vs.moved(v)
    }
    Txt {
        anchors.verticalCenter: parent.verticalCenter
        width: 56
        horizontalAlignment: Text.AlignRight
        text: Math.round(vs.value) + vs.unit
        mono: true
        color: Theme.text2
    }
}
