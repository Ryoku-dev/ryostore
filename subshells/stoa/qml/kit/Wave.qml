import QtQuick
import QtQuick.Shapes
import shell.services as Ryoku

// The sound that is playing, as an instrument would write it: the low notes in the middle, the high ones at both ends. Flat when nothing plays.
Item {
    id: root
    property color ink: Look.paper
    property bool on: visible && Ryoku.Media.playing
    onOnChanged: Ryoku.AudioBars.setActive(root, on)
    Component.onCompleted: Ryoku.AudioBars.setActive(root, on)
    Component.onDestruction: Ryoku.AudioBars.setActive(root, false)
    Shape {
        anchors.fill: parent; preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeWidth: 1.2; strokeColor: root.ink; fillColor: "transparent"; joinStyle: ShapePath.BevelJoin
            PathPolyline {
                path: {
                    const p = [], n = 80, m = root.height / 2, L = root.on ? Ryoku.AudioBars.levels : [];
                    for (let i = 0; i <= n; i++) { const v = (L[Math.min(39, Math.abs(i - n / 2) * 0.8 | 0)] ?? 0) * 1.5; p.push(Qt.point(root.width * i / n, m - (i % 2 ? 1 : -1) * Math.min(1, v) * m * 0.95)) }
                    return p;
                }
            }
        }
    }
}
