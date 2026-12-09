import QtQuick
import "../lib/draw.js" as Draw

// A level that is only shown, in the style's language: blocks, shards or one
// brush stroke. The sliders without their handle.
Item {
    id: root

    property var look
    property real value: 0
    property color tone: root.look.mark
    readonly property real at: Math.max(0, Math.min(1, root.value)) * root.width

    implicitHeight: 12

    Mark {
        visible: root.look.brutal
        d: root.look.brutal ? Draw.segments(root.width, 0, root.at, 1, 10, 6, 3, 0) : ""
        fill: root.tone
    }
    Mark {
        visible: root.look.brutal
        d: root.look.brutal ? Draw.segments(root.width, root.at, root.width, 1, 10, 6, 3, 0) : ""
        fill: root.look.faint
    }
    Mark {
        visible: root.look.galdr
        d: root.look.galdr ? Draw.segments(root.width - 4, 0, root.at, 1, 10, 7, 3, 4) : ""
        fill: root.tone
    }
    Mark {
        visible: root.look.galdr
        d: root.look.galdr ? Draw.segments(root.width - 4, root.at, root.width - 4, 1, 10, 7, 3, 4) : ""
        fill: root.look.alpha(root.look.text, 0.12)
    }
    Mark {
        visible: root.look.ink
        d: root.look.ink ? Draw.stroke(0, root.width, 6, 2, 0.8, 7) : ""
        fill: root.look.alpha(root.look.text, 0.2)
    }
    Mark {
        visible: root.look.ink && root.at > 4
        d: root.look.ink ? Draw.stroke(3, root.at, 6, 8, 3, 2) + Draw.blob(root.at, 6, 6, 5, 0.36) : ""
        fill: root.look.ink && root.tone === root.look.mark ? root.look.text : root.tone
    }
}
