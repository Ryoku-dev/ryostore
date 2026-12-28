import QtQuick
import "../common"

// A made-up tune for the pictures in Settings, so they move without music:
// it has the shape of the Sound service.
Item {
    id: root

    // Named like a row, so a search never hides it.
    property string key: ""
    readonly property real t: pulse.t
    readonly property real step: (root.t * 1.9) % 1
    readonly property var bands: {
        const t = root.t, hit = Math.exp(-3.5 * root.step), b = new Array(16);
        for (let i = 0; i < 16; i++) {
            const low = i < 4 ? hit * (0.9 - 0.12 * i) : 0;
            const run = 0.5 + 0.5 * Math.sin(t * (1.7 + 0.31 * i) + i * 2.1);
            b[i] = Math.min(1, 0.16 + low + 0.55 * run * run * (1 - i / 26));
        }
        return b;
    }
    function four(i) {
        const b = root.bands;
        return Qt.vector4d(b[i], b[i + 1], b[i + 2], b[i + 3]);
    }
    readonly property vector4d l0: root.four(0)
    readonly property vector4d l1: root.four(4)
    readonly property vector4d l2: root.four(8)
    readonly property vector4d l3: root.four(12)
    readonly property vector4d p0: root.l0
    readonly property vector4d p1: root.l1
    readonly property vector4d p2: root.l2
    readonly property vector4d p3: root.l3
    readonly property real act: 1
    readonly property real bass: root.bands[0]
    readonly property real beat: root.step
    readonly property real glow: 0.8 * (1 - root.step)
    function hold(who, on, ask) {
    }

    Pulse {
        id: pulse
        anchors.fill: parent
    }
}
