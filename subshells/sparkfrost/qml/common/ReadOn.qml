import QtQuick

// One line that may be longer than its room: at rest it ends in dots, and
// when asked (`read`) it goes by once to its end and comes back.
Item {
    id: root

    property alias text: line.text
    property alias font: line.font
    property alias weight: line.weight
    property alias color: line.color
    readonly property bool longer: line.implicitWidth > root.width + 1

    implicitWidth: line.implicitWidth
    implicitHeight: line.implicitHeight
    clip: trip.running

    function read() {
        if (root.longer && root.width > 0 && !trip.running)
            trip.start();
    }
    function rest() {
        trip.stop();
        line.x = 0;
    }
    onTextChanged: root.rest()
    onWidthChanged: root.rest()

    Txt {
        id: line
        width: trip.running ? line.implicitWidth : root.width
        height: root.height
    }
    SequentialAnimation {
        id: trip
        PauseAnimation {
            duration: 450
        }
        NumberAnimation {
            target: line
            property: "x"
            to: Math.min(0, root.width - line.implicitWidth)
            duration: Math.max(300, (line.implicitWidth - root.width) * 22)
            easing.type: Easing.InOutSine
        }
        PauseAnimation {
            duration: 1100
        }
        NumberAnimation {
            target: line
            property: "x"
            to: 0
            duration: 420
            easing.type: Easing.InOutCubic
        }
    }
}
