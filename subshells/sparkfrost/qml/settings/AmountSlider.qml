import QtQuick
import "../common"

// 0..100 with its number.
Row {
    id: am
    property real value: 0
    property real from: 0
    property real to: 100
    property real step: 1
    signal moved(real value)
    spacing: Theme.s4
    Slider {
        wheels: false
        anchors.verticalCenter: parent.verticalCenter
        width: 220
        from: am.from
        to: am.to
        step: am.step
        value: am.value
        onMoved: v => am.moved(v)
    }
    Txt {
        anchors.verticalCenter: parent.verticalCenter
        width: 40
        horizontalAlignment: Text.AlignRight
        text: Math.round(am.value) + "%"
        mono: true
        color: Theme.text2
    }
}
