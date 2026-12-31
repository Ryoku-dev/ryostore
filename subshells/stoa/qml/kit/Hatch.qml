import QtQuick
import QtQuick.Shapes

// Slanted stripes, like the edge of a warning label.
Item {
    id: root
    property color ink: Look.paper
    property real step: Look.px(6)
    property real share: 0.5
    clip: true
    Shape {
        anchors.fill: parent; preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeWidth: -1; fillColor: root.ink
            PathMultiline { paths: { const o = [], h = root.height, s = root.step, b = s * root.share; for (let x = -h; x < root.width + h; x += s) o.push([Qt.point(x, h), Qt.point(x + b, h), Qt.point(x + b + h, 0), Qt.point(x + h, 0), Qt.point(x, h)]); return o } }
        }
    }
}
