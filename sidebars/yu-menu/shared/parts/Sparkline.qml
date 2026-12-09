import QtQuick
import "../lib/draw.js" as Draw

// A history of 0..1 values as one line on a raised plate.
Item {
    id: root

    property var look
    property var values: []

    implicitHeight: 50
    // the line fills the plate up to a bit above its highest point
    readonly property real peak: Math.max(0.1, Math.max.apply(null, [0].concat(root.values)) * 1.25)

    Plate {
        anchors.fill: parent
        radius: root.look.ink ? 12 : root.look.radius
        chamfer: root.look.chamfer
        fill: root.look.alpha(root.look.raised, 0.7)
    }
    Mark {
        x: 10; y: 8
        d: Draw.line(root.values.map(v => v / root.peak), root.width - 20, root.height - 16)
        stroke: root.look.ink ? root.look.text : root.look.accent
        line: 1.5
    }
}
