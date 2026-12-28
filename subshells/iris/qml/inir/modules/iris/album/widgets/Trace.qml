import QtQuick
import QtQuick.Shapes

// How a reading went, as one thin line over its own fade. It spans its own range, a tenth at least, so a calm one stays calm.
Item {
    id: root
    required property var leaf
    property var values: []
    property color tint: root.leaf.ink
    readonly property var samples: Array.from(root.values ?? []).map(value => Math.max(0, Math.min(1, Number(value) || 0)))
    readonly property real low: Math.min(...root.samples)
    readonly property real span: Math.max(0.1, Math.max(...root.samples) - root.low)
    readonly property real pen: root.leaf.face.dp(2)
    readonly property var points: root.samples.map((value, i) => Qt.point(root.width * i / Math.max(1, root.samples.length - 1),
        root.height - root.pen - (value - root.low) / root.span * (root.height - 2 * root.pen)))
    Shape {
        anchors.fill: parent
        visible: root.points.length > 1
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: "transparent"
            fillGradient: LinearGradient {
                x1: 0; y1: 0; x2: 0; y2: root.height
                GradientStop { position: 0; color: Qt.alpha(root.tint, 0.24) } // iris-literal: a line's own shade, to nothing
                GradientStop { position: 1; color: Qt.alpha(root.tint, 0) }
            }
            PathSvg { path: root.points.length > 1 && root.height > 0 ? root.leaf.face.curve(root.points, root.height) : "" }
        }
        ShapePath {
            strokeColor: root.tint
            strokeWidth: root.pen
            joinStyle: ShapePath.RoundJoin
            capStyle: ShapePath.RoundCap
            fillColor: "transparent"
            PathSvg { path: root.points.length > 1 && root.height > 0 ? root.leaf.face.curve(root.points, -1) : "" }
        }
    }
}
