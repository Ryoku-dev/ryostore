import QtQuick

// The sound-wave marker  -|•|-  that sits outside a selected item. While
// `live` (music playing) its bars rise and fall and its dot breathes, on the
// ambient clock.
Item {
    id: root

    property color color: Theme.khaki
    property bool live: false

    implicitWidth: 22
    implicitHeight: 12

    // The height of a bar beside the dot.
    function reach(i) {
        return pulse.on ? 6 + 5 * Math.abs(Math.sin(pulse.t * (4.1 + i) + i * 1.7)) : 8;
    }

    Rectangle {
        y: 5.5
        width: 5
        height: 1
        color: root.color
    }
    Rectangle {
        x: 6
        y: 6 - height / 2
        width: 1
        height: root.reach(0)
        color: root.color
    }
    Rectangle {
        x: 9
        y: 4
        width: 4
        height: 4
        radius: 2
        color: root.color
        scale: pulse.on ? 1.25 + 0.35 * Math.sin(pulse.t * 4.6) : 1
    }
    Rectangle {
        x: 15
        y: 6 - height / 2
        width: 1
        height: root.reach(1)
        color: root.color
    }
    Rectangle {
        x: 17
        y: 5.5
        width: 5
        height: 1
        color: root.color
    }

    Pulse {
        id: pulse
        anchors.fill: parent
        want: root.live
    }
}
