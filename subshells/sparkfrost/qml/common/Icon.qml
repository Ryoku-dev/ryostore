import QtQuick
import QtQuick.Shapes

// A line icon from Icons.paths, tinted with a text color.
Item {
    id: root

    property string name: ""
    property color color: Theme.text2
    property real size: 18
    property real stroke: 1.5
    // Never a size that is not a number: the renderer does not get over one.
    readonly property real px: root.size > 0 ? root.size : 1
    readonly property bool solid: Icons.filled[root.name] === true

    implicitWidth: root.size
    implicitHeight: root.size

    Shape {
        width: 24
        height: 24
        anchors.centerIn: parent
        scale: root.px / 24
        preferredRendererType: Shape.CurveRenderer
        asynchronous: false

        ShapePath {
            strokeColor: root.solid ? "transparent" : root.color
            strokeWidth: root.solid ? 0 : root.stroke * 24 / root.px
            fillColor: root.solid ? root.color : "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin

            PathSvg {
                path: Icons.paths[root.name] ?? ""
            }
        }
    }
}
