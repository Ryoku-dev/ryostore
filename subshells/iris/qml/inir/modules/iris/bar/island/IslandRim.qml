pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Shapes
import inir.modules.iris.style

// The light on an edge face's rim (Aura, Comet, Lumen): a soft halo and a fine line, both one conical gradient turned to
// `angle`. The face hands in up to six stops as [position, colour]; a face with fewer repeats its last. It takes the
// body's own corner, and on a side the body is melted into the rim runs off it: no line is drawn across a weld.
Item {
    id: rim
    property real line: Math.max(1.5, Math.round(2 * IrisStyle.density))
    property real angle: 0
    property var stops: []
    property real halo: 0.3
    property bool showHalo: true
    property real corner: Math.min(rim.width, rim.height) / 2
    property var weld: []
    readonly property real margin: Math.round(2 * IrisStyle.density)

    function stop(i: int): var {
        const list = rim.stops ?? []
        return list[Math.min(i, list.length - 1)] ?? [i / 5, "transparent"]
    }

    Repeater {
        model: rim.showHalo ? [{ inset: 0, alpha: rim.halo, width: 5 }, { inset: 1.5, alpha: 1, width: 1 }]
            : [{ inset: 1.5, alpha: 1, width: 1 }]
        Shape {
            id: ring
            required property var modelData
            readonly property real gap: rim.margin + Math.round(ring.modelData.inset * IrisStyle.density)
            readonly property real thick: rim.line * ring.modelData.width
            // How far it runs past a weld: its corners and its line stay out of sight there.
            readonly property real past: rim.corner + ring.gap + ring.thick
            readonly property real fromLeft: rim.weld.includes("left") ? -ring.past : ring.gap
            readonly property real fromTop: rim.weld.includes("top") ? -ring.past : ring.gap
            readonly property real toRight: rim.weld.includes("right") ? ring.width + ring.past : ring.width - ring.gap
            readonly property real toFoot: rim.weld.includes("bottom") ? ring.height + ring.past : ring.height - ring.gap
            readonly property real bend: Math.max(0, Math.min(rim.corner - ring.gap, (ring.toRight - ring.fromLeft) / 2, (ring.toFoot - ring.fromTop) / 2))
            anchors.fill: parent
            clip: rim.weld.length > 0
            opacity: ring.modelData.alpha
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: "transparent"
                fillRule: ShapePath.OddEvenFill
                fillGradient: ConicalGradient {
                    centerX: ring.width / 2
                    centerY: ring.height / 2
                    angle: rim.angle
                    GradientStop { position: rim.stop(0)[0]; color: rim.stop(0)[1] }
                    GradientStop { position: rim.stop(1)[0]; color: rim.stop(1)[1] }
                    GradientStop { position: rim.stop(2)[0]; color: rim.stop(2)[1] }
                    GradientStop { position: rim.stop(3)[0]; color: rim.stop(3)[1] }
                    GradientStop { position: rim.stop(4)[0]; color: rim.stop(4)[1] }
                    GradientStop { position: rim.stop(5)[0]; color: rim.stop(5)[1] }
                }
                PathRectangle { x: ring.fromLeft; y: ring.fromTop; width: Math.max(0, ring.toRight - ring.fromLeft); height: Math.max(0, ring.toFoot - ring.fromTop); radius: ring.bend }
                PathRectangle {
                    x: ring.fromLeft + ring.thick
                    y: ring.fromTop + ring.thick
                    width: Math.max(0, ring.toRight - ring.fromLeft - 2 * ring.thick)
                    height: Math.max(0, ring.toFoot - ring.fromTop - 2 * ring.thick)
                    radius: Math.max(0, ring.bend - ring.thick)
                }
            }
        }
    }
}
