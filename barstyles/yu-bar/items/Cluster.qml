import QtQuick
import "../parts"

// A group of the bar. In the islands format it is drawn as a plate of its own,
// with the style's shadow or brackets.
Item {
    id: root

    property var look
    property bool island: false
    property real pad: look.px(6)
    default property alias content: row.data

    readonly property bool empty: row.implicitWidth < 1

    // never hidden as a whole: items of a hidden group count as hidden, so the
    // group would stay empty after they are switched on again
    implicitWidth: root.empty ? 0 : row.implicitWidth + (root.island ? root.pad * 2 : 0)

    Plate {
        visible: root.island && root.look.brutal && !root.empty
        x: root.look.px(4); y: root.look.px(4)
        width: parent.width; height: parent.height
        radius: root.look.radius
        fill: root.look.shade
    }
    Plate {
        anchors.fill: parent
        visible: root.island && !root.empty
        radius: root.look.ink ? height / 2 : root.look.radius
        chamfer: root.look.galdr ? root.look.px(12) : 0
        fill: root.look.surface
    }
    Mark {
        visible: root.island && root.look.galdr && !root.empty
        d: "M-5 11V-5H11M" + (root.width - 11) + " " + (root.height + 5) + "H" + (root.width + 5)
            + "V" + (root.height - 11)
        stroke: root.look.accent
        line: 1.6
    }
    // the island takes the clicks that miss its items
    MouseArea { anchors.fill: parent; enabled: root.island && !root.empty }
    Row {
        id: row
        x: root.island ? root.pad : 0
        height: parent.height
    }
}
