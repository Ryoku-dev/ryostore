import QtQuick
import QtQuick.Shapes

// A soft ink wash: a radial fade, no blur pass. Drawn round and then squashed,
// so the fade reaches zero on every side of an ellipse.
Item {
    id: root

    property color tone: "black"
    property real strength: 0.2

    Shape {
        width: root.width
        height: root.width
        transform: Scale { yScale: root.height / Math.max(1, root.width) }

        ShapePath {
            strokeColor: "transparent"
            strokeWidth: -1
            fillGradient: RadialGradient {
                centerX: root.width / 2; centerY: root.width / 2
                focalX: centerX; focalY: centerY
                centerRadius: Math.max(1, root.width / 2)
                GradientStop { position: 0.0; color: Qt.rgba(root.tone.r, root.tone.g, root.tone.b, root.strength) }
                GradientStop { position: 0.45; color: Qt.rgba(root.tone.r, root.tone.g, root.tone.b, root.strength * 0.65) }
                GradientStop { position: 1.0; color: Qt.rgba(root.tone.r, root.tone.g, root.tone.b, 0) }
            }
            PathAngleArc {
                centerX: root.width / 2; centerY: root.width / 2
                radiusX: root.width / 2; radiusY: root.width / 2
                startAngle: 0; sweepAngle: 360
            }
        }
    }
}
