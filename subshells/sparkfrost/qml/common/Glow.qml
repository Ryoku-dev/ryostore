import QtQuick
import QtQuick.Shapes

// A soft round glow: a disc whose colour fades from the middle to nothing at
// the edge. It is drawn once; breathing or beating only changes its opacity
// and scale, so it costs nothing per frame.
Shape {
    id: root

    property color color: "white"
    // Alpha at the centre.
    property real strength: 1
    // How far out (0..1) the colour stays strong before it fades.
    property real core: 0.18

    preferredRendererType: Shape.CurveRenderer

    ShapePath {
        strokeColor: "transparent"
        fillGradient: RadialGradient {
            centerX: root.width / 2
            centerY: root.height / 2
            centerRadius: Math.min(root.width, root.height) / 2
            focalX: root.width / 2
            focalY: root.height / 2

            GradientStop {
                position: 0
                color: Qt.rgba(root.color.r, root.color.g, root.color.b, root.strength)
            }
            GradientStop {
                position: Math.max(0.02, Math.min(0.9, root.core))
                color: Qt.rgba(root.color.r, root.color.g, root.color.b, root.strength * 0.62)
            }
            GradientStop {
                position: Math.max(0.03, Math.min(0.95, root.core + (1 - root.core) * 0.42))
                color: Qt.rgba(root.color.r, root.color.g, root.color.b, root.strength * 0.18)
            }
            GradientStop {
                position: 1
                color: Qt.rgba(root.color.r, root.color.g, root.color.b, 0)
            }
        }

        PathAngleArc {
            centerX: root.width / 2
            centerY: root.height / 2
            radiusX: root.width / 2
            radiusY: root.height / 2
            startAngle: 0
            sweepAngle: 360
        }
    }
}
