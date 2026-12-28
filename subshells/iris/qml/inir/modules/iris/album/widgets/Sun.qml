import QtQuick
import QtQuick.Shapes

// The sky over the day: the arch the sun walks from its rise to its set, walked so far in ink, the sun on it in the
// picture's hue. After dark the arch is the night's and the moon walks it.
Item {
    id: root
    required property var leaf
    property real share: 0
    property bool day: true
    readonly property real pen: leaf.face.dp(3)
    readonly property real sun: leaf.face.dp(16)
    readonly property real rx: (root.width - root.sun) / 2
    readonly property real ry: Math.min(root.rx, root.height - root.sun)
    readonly property real cy: root.height - root.sun / 2
    readonly property real at: Math.PI * (1 - Math.max(0, Math.min(1, root.share)))
    component Arc: ShapePath {
        strokeWidth: root.pen
        capStyle: ShapePath.RoundCap
        fillColor: "transparent"
    }
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        Arc { strokeColor: root.leaf.key; PathAngleArc { centerX: root.width / 2; centerY: root.cy; radiusX: root.rx; radiusY: root.ry; startAngle: 180; sweepAngle: 180 } }
        Arc { strokeColor: root.leaf.ink; PathAngleArc { centerX: root.width / 2; centerY: root.cy; radiusX: root.rx; radiusY: root.ry; startAngle: 180; sweepAngle: Math.max(0.1, 180 * root.share) } }
    }
    Rectangle {
        width: root.sun
        height: width
        radius: width / 2
        x: Math.round(root.width / 2 + Math.cos(root.at) * root.rx - width / 2)
        y: Math.round(root.cy - Math.sin(root.at) * root.ry - height / 2)
        color: root.day ? root.leaf.spark : root.leaf.ink
    }
}
