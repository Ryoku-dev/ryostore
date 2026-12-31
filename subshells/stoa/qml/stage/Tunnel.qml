import QtQuick
import QtQuick.Shapes
import "../kit"

// A corridor of lines that runs away behind the figure.
Item {
    id: root
    property color ink: Look.line
    property real go: 0                   // 0 to 1, one ring further
    property real vy: 0.42
    clip: true
    Shape {
        anchors.fill: parent; preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeWidth: 1; strokeColor: root.ink; fillColor: "transparent"
            PathMultiline {
                paths: {
                    const w = root.width, h = root.height, cx = w / 2, cy = h * root.vy, o = [], box = k => [Qt.point(cx - cx * k, cy - cy * k), Qt.point(cx + (w - cx) * k, cy - cy * k), Qt.point(cx + (w - cx) * k, cy + (h - cy) * k), Qt.point(cx - cx * k, cy + (h - cy) * k), Qt.point(cx - cx * k, cy - cy * k)];
                    for (let i = 0; i < 13; i++) { const k = 0.12 * Math.pow(1.19, i + root.go); if (k <= 1) o.push(box(k)) }
                    const a = box(0.12), z = box(1);
                    for (let s = 0; s < 4; s++) for (let i = 0; i < 8; i++) { const t = i / 8, m = (p, q) => Qt.point(p.x + (q.x - p.x) * t, p.y + (q.y - p.y) * t); o.push([m(a[s], a[s + 1]), m(z[s], z[s + 1])]) }
                    return o;
                }
            }
        }
    }
}
