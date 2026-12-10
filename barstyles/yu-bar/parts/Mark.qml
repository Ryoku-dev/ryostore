import QtQuick
import QtQuick.Shapes

// A flat shape from SVG path data.
Shape {
    id: root

    property string d: ""
    property color fill: "transparent"
    property color stroke: "transparent"
    property real line: 0

    preferredRendererType: Shape.CurveRenderer
    visible: root.d !== ""

    ShapePath {
        fillColor: root.fill
        strokeColor: root.line > 0 ? root.stroke : "transparent"
        strokeWidth: root.line > 0 ? root.line : -1
        capStyle: ShapePath.RoundCap
        joinStyle: ShapePath.RoundJoin
        PathSvg { path: root.d }
    }
}
