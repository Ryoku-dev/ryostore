import QtQuick
import "../lib/draw.js" as Draw

// A named icon from lib/draw.js, drawn on a 24 box and scaled to `size`.
Item {
    id: root

    property string name: ""
    property real size: 20
    property color tone: "transparent"
    property real weight: 1.7
    readonly property var entry: Draw.ICONS[root.name] || null

    implicitWidth: root.size
    implicitHeight: root.size

    Mark {
        width: 24
        height: 24
        scale: root.size / 24
        transformOrigin: Item.TopLeft
        d: root.entry ? root.entry.d : ""
        fill: root.entry && !root.entry.stroke ? root.tone : "transparent"
        stroke: root.tone
        line: root.entry && root.entry.stroke ? root.weight : 0
    }
}
