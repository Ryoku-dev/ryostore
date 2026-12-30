import QtQuick
import QtQuick.Shapes

// The small red triangle: something wants you.
Item {
    id: root
    property real size: 19
    width: Look.px(size); height: width
    onVisibleChanged: if (visible) pop.restart()
    NumberAnimation { id: pop; target: root; property: "scale"; from: 0.2; to: 1; duration: Look.ms(260); easing.type: Easing.OutBack }
    Shape {
        width: 20; height: 20; scale: root.width / 20; transformOrigin: Item.TopLeft; preferredRendererType: Shape.CurveRenderer
        ShapePath { strokeWidth: 3; strokeColor: "#0a0a0a"; fillColor: "#E3260F"; joinStyle: ShapePath.RoundJoin; PathSvg { path: "M2 3 L18 3 L10 18 Z" } }
    }
    Say { voice: "stamp"; size: 11; text: "!"; color: "#fff"; x: (parent.width - width) / 2; y: -Look.px(0.5) }
}
