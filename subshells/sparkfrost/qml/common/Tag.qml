import QtQuick

// A small readout that floats over a control (a slider's value, a time on
// the waveform): a dark plate with a 1 px khaki edge and a little diamond
// pointing at what it reads.
Item {
    id: root

    property string text: ""
    property bool shown: false
    property bool mono: true

    implicitWidth: Math.max(26, label.implicitWidth + 12)
    implicitHeight: 20
    opacity: root.shown ? 1 : 0

    Behavior on opacity {
        NumberAnimation {
            duration: Theme.t100
        }
    }

    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        y: root.height - 4
        width: 7
        height: 7
        rotation: 45
        antialiasing: true
        color: Theme.alpha(Theme.deepest, 0.96)
        border.width: 1
        border.color: Theme.khaki
    }
    Rectangle {
        anchors.fill: parent
        color: Theme.alpha(Theme.deepest, 0.96)
        border.width: 1
        border.color: Theme.khaki
    }
    Txt {
        id: label
        anchors.centerIn: parent
        text: root.text
        mono: root.mono
        font.pixelSize: 11
        weight: Font.Medium
        color: Theme.select
    }
}
