import QtQuick
import QtQuick.Shapes

// A filled plate: per-corner rounding, or 45-degree cuts when `chamfer` > 0.
// Corner order everywhere: top left, top right, bottom right, bottom left.
Item {
    id: root

    property color fill: "transparent"
    property color stroke: "transparent"
    property real line: 0
    property real radius: 0
    property var rounded: [true, true, true, true]
    property real chamfer: 0
    property var cuts: [false, true, false, true]

    function cut(i) { return root.cuts[i] ? Math.min(root.chamfer, root.width / 2, root.height / 2) : 0; }

    Rectangle {
        anchors.fill: parent
        visible: root.chamfer <= 0
        color: root.fill
        border.width: root.line
        border.color: root.stroke
        topLeftRadius: root.rounded[0] ? root.radius : 0
        topRightRadius: root.rounded[1] ? root.radius : 0
        bottomRightRadius: root.rounded[2] ? root.radius : 0
        bottomLeftRadius: root.rounded[3] ? root.radius : 0
    }

    Loader {
        anchors.fill: parent
        active: root.chamfer > 0
        sourceComponent: Shape {
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                fillColor: root.fill
                strokeColor: root.line > 0 ? root.stroke : "transparent"
                strokeWidth: root.line > 0 ? root.line : -1
                joinStyle: ShapePath.MiterJoin
                startX: root.cut(0); startY: 0
                PathLine { x: root.width - root.cut(1); y: 0 }
                PathLine { x: root.width; y: root.cut(1) }
                PathLine { x: root.width; y: root.height - root.cut(2) }
                PathLine { x: root.width - root.cut(2); y: root.height }
                PathLine { x: root.cut(3); y: root.height }
                PathLine { x: 0; y: root.height - root.cut(3) }
                PathLine { x: 0; y: root.cut(0) }
                PathLine { x: root.cut(0); y: 0 }
            }
        }
    }
}
