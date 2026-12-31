import QtQuick
import QtQuick.Shapes
import "../kit"

// Half of a ring around a head: the far half goes behind it, the near half in front. With words it is a band of type, else a brush stroke.
Item {
    id: root
    property bool near: true
    property string words: ""
    property real phase: 0
    property color ink: Look.paper
    property real tall: Look.px(28)
    readonly property real rx: width / 2
    readonly property real ry: height / 2
    readonly property string line: { if (!words) return ""; let s = words.toUpperCase() + " ✦ "; while (s.length < 58) s += s; return s }
    Repeater {
        model: root.line.length
        Text {
            required property int index
            readonly property real a: 2 * Math.PI * (index / root.line.length + root.phase)
            readonly property real c: Math.cos(a)
            visible: root.near ? c > 0.03 : c < -0.03
            text: root.line[index] === "✦" ? "·" : root.line[index]
            color: root.near ? root.ink : Look.dim
            font.family: Look.f1.name; font.variableAxes: ({ "wdth": 112, "wght": 800 }); font.pixelSize: root.tall; renderType: Text.QtRendering
            x: root.rx + root.rx * Math.sin(a) - width / 2; y: root.ry + root.ry * c - height / 2
            transform: Scale { origin.x: width / 2; xScale: Math.abs(c) * (root.near ? 1 : -1) }
        }
    }
    Shape {
        visible: !root.line; anchors.fill: parent; preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeWidth: -1; fillColor: root.near ? root.ink : Look.ash
            PathPolyline {
                path: {
                    const p = [], N = 44, a0 = root.near ? -Math.PI / 2 : Math.PI / 2;
                    const w = a => Look.px(1) + Look.px(7) * Math.pow(Math.max(0, Math.cos(a + 2 * Math.PI * root.phase)), 2);
                    for (let i = 0; i <= N; i++) { const a = a0 + Math.PI * i / N; p.push(Qt.point(root.rx + root.rx * Math.sin(a), root.ry + root.ry * Math.cos(a) + w(a) / 2)) }
                    for (let i = N; i >= 0; i--) { const a = a0 + Math.PI * i / N; p.push(Qt.point(root.rx + root.rx * Math.sin(a), root.ry + root.ry * Math.cos(a) - w(a) / 2)) }
                    return p;
                }
            }
        }
    }
}
