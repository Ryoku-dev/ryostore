import QtQuick
import Lithic

// The body of an edge strip in Ryoku's own style: a button that grows out of the
// edge, so only the two corners facing into the screen are shaped.
Item {
    id: body
    required property Item strip
    readonly property string edge: body.strip.edge
    clip: true                           // for what an outline has beyond the edge

    component Plane: CutRect {
        id: shape
        // an outline is open towards the screen's edge
        property real past: 0
        part: "button"
        anchors.fill: parent
        anchors.leftMargin: body.edge === "left" ? -shape.past : 0
        anchors.rightMargin: body.edge === "right" ? -shape.past : 0
        anchors.topMargin: body.edge === "top" ? -shape.past : 0
        anchors.bottomMargin: body.edge === "bottom" ? -shape.past : 0
        cutTopLeft: body.edge === "right" || body.edge === "bottom" ? shape.cut : 0
        cutTopRight: body.edge === "left" || body.edge === "bottom" ? shape.cut : 0
        cutBottomLeft: body.edge === "right" || body.edge === "top" ? shape.cut : 0
        cutBottomRight: body.edge === "left" || body.edge === "top" ? shape.cut : 0
    }
    Plane {
        visible: body.strip.solid
        fill: Lithic.stateFill(Lithic.sel, Lithic.onSel, body.strip.hovered, false, false)
    }
    Plane {
        visible: !body.strip.filled
        past: 4
        fill: "transparent"
        strokeColor: body.strip.shade
        strokeWidth: 3.5
    }
    Plane {
        visible: !body.strip.solid
        past: 4
        fill: body.strip.ground
        strokeColor: Theme.accent
        strokeWidth: 1.5
    }

    // the scale of Lithic's rulers, along the screen edge
    Repeater {
        readonly property real length: body.strip.vertical ? body.height : body.width
        model: Theme.ryoku.ruled ? Math.max(0, Math.floor((length - 9) / 8)) : 0
        Rectangle {
            required property int index
            readonly property real along: 8 + index * 8
            readonly property real tall: index % 5 ? 2 : 4
            x: body.edge === "right" ? body.width - tall : body.edge === "left" ? 0 : along
            y: body.edge === "bottom" ? body.height - tall : body.edge === "top" ? 0 : along
            width: body.strip.vertical ? tall : 1
            height: body.strip.vertical ? 1 : tall
            color: body.strip.ink
            opacity: 0.6
        }
    }
}
