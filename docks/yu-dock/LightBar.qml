import QtQuick
import QtQuick.Shapes
import "lib/shapes.js" as Shapes

// The facet style's light bar: one 45-degree band crossing a chamfered piece.
Shape {
    id: bar

    required property var look
    // 0..1 across the piece; drawn only strictly in between
    property real sweep: 1
    property real cut: 0
    property real thick: 20
    property bool alongX: true

    visible: bar.look.facet && bar.sweep > 0 && bar.sweep < 1
    preferredRendererType: Shape.CurveRenderer

    ShapePath {
        fillColor: bar.look.alpha(bar.look.accent, 0.22)
        strokeColor: "transparent"
        PathSvg {
            path: {
                if (!bar.visible)
                    return "M 0 0";
                const head = bar.sweep * (bar.width + bar.height + bar.thick);
                return Shapes.path(Shapes.band(Shapes.chamfer(bar.width, bar.height, bar.cut, bar.look.diagonal),
                    bar.alongX, bar.width, bar.height, head - bar.thick, head));
            }
        }
    }
}
