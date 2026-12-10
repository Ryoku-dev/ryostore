import QtQuick
import "../lib/draw.js" as Draw

// The mark around today, drawn as `t` goes from 0 to 1: a block that stamps
// down, a crystal that closes its brackets, or a brushed circle.
Item {
    id: root

    property var look
    property real t: 1

    width: 38
    height: 34

    Item {
        anchors.fill: parent
        visible: root.look.brutal
        scale: 1 + 0.9 * (1 - root.t)
        opacity: 0.3 + 0.7 * root.t
        Rectangle { x: 3; y: 3; width: 38; height: 34; radius: 3; color: root.look.shade }
        Rectangle { anchors.fill: parent; radius: 3; color: root.look.accent }
    }
    Item {
        anchors.fill: parent
        visible: root.look.galdr
        opacity: 0.3 + 0.7 * root.t
        Plate {
            anchors.centerIn: parent
            width: 38 * (0.4 + 0.6 * root.t)
            height: 34 * (0.4 + 0.6 * root.t)
            chamfer: 10
            fill: root.look.accent
        }
        Mark {
            readonly property real off: 5 + 12 * (1 - root.t)
            d: root.look.galdr ? "M" + (-off) + " " + (14 - off) + "V" + (-off) + "H" + (14 - off)
                + "M" + (38 + off) + " " + (20 + off) + "V" + (34 + off) + "H" + (24 + off) : ""
            stroke: root.look.accent
            line: 1.4
        }
    }
    Mark {
        visible: root.look.ink && root.t > 0.02
        d: root.look.ink && root.t > 0.02 ? Draw.enso(19, 17, 19, -100, 340 * root.t, 5.5) : ""
        fill: root.look.accent
    }
}
