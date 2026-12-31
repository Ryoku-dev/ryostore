import QtQuick
import QtQuick.Shapes

// The four-pointed star.
Item {
    id: root
    property color ink: Look.paper
    property real thin: 0.10
    implicitWidth: Look.px(16); implicitHeight: width
    function wink() { if (!Look.still) turn.restart() }
    SequentialAnimation { id: turn; NumberAnimation { target: root; property: "scale"; to: 0.2; duration: 120; easing.type: Easing.InQuad } NumberAnimation { target: root; property: "scale"; to: 1; duration: 380; easing.type: Easing.OutBack } }
    Shape {
        anchors.fill: parent; preferredRendererType: Shape.CurveRenderer
        ShapePath {
            id: p
            strokeWidth: -1; fillColor: root.ink
            readonly property real w: root.width; readonly property real h: root.height; readonly property real a: root.thin
            startX: w / 2; startY: 0
            PathQuad { x: p.w; y: p.h / 2; controlX: p.w * (0.5 + p.a / 2); controlY: p.h * (0.5 - p.a / 2) }
            PathQuad { x: p.w / 2; y: p.h; controlX: p.w * (0.5 + p.a / 2); controlY: p.h * (0.5 + p.a / 2) }
            PathQuad { x: 0; y: p.h / 2; controlX: p.w * (0.5 - p.a / 2); controlY: p.h * (0.5 + p.a / 2) }
            PathQuad { x: p.w / 2; y: 0; controlX: p.w * (0.5 - p.a / 2); controlY: p.h * (0.5 - p.a / 2) }
        }
    }
}
