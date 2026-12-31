import QtQuick
import QtQuick.Shapes

// Tonight's moon: a photograph with the real shadow on it.
Item {
    id: root
    property date day: new Date()
    readonly property real age: { const d = (day.getTime() / 86400000 - 10962.76) / 29.530588; return d - Math.floor(d) }     // new moon of 6 January 2000, 18:14 UTC
    implicitWidth: Look.px(60); implicitHeight: width
    Accessible.role: Accessible.StaticText
    Etching { anchors.fill: parent; source: Look.art("moon"); how: "photo" }
    Shape {
        anchors.fill: parent; preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeWidth: -1; fillColor: Look.alpha(Look.dark ? Look.ground : "#101010", 0.93)
            PathPolyline {
                path: {
                    const p = [], R = root.width / 2 + 0.6, c = root.width / 2, k = Math.cos(root.age * 2 * Math.PI), wax = root.age < 0.5, N = 40;
                    for (let i = 0; i <= N; i++) { const a = -Math.PI / 2 + Math.PI * i / N; p.push(Qt.point(c + (wax ? -1 : 1) * R * Math.cos(a), c + R * Math.sin(a))) }
                    for (let i = N; i >= 0; i--) { const a = -Math.PI / 2 + Math.PI * i / N; p.push(Qt.point(c + (wax ? 1 : -1) * R * k * Math.cos(a), c + R * Math.sin(a))) }
                    return p;
                }
            }
        }
    }
}
