import QtQuick
import QtQuick.Shapes

// The few symbols the card uses, drawn here: a store design cannot import the
// shell's own icon component. Same properties as that component.
Item {
    id: root

    property string text: ""
    property real fill: 0
    property font font
    property color color: "transparent"

    readonly property var paths: ({
        close: "M6 6L18 18M18 6L6 18",
        expand_more: "M6 9.5L12 15.5L18 9.5",
        open_in_new: "M10 5H5v14h14v-5M14 4h6v6M20 4l-9 9",
        notifications: "M4 17.5h16M6 17.5V11a6 6 0 0 1 12 0v6.5M10 20.5h4",
        priority_high: "M12 4v10M12 19.4v.2"
    })

    implicitWidth: root.font.pixelSize
    implicitHeight: root.font.pixelSize

    Shape {
        width: 24
        height: 24
        anchors.centerIn: parent
        scale: root.font.pixelSize / 24
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: "transparent"
            strokeColor: root.color
            strokeWidth: root.text === "priority_high" ? 3 : 1.8
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: root.paths[root.text] || "" }
        }
    }
}
