import QtQuick
import QtQuick.Shapes

// A wire globe. rate is turns per minute; it only redraws while it turns.
Item {
    id: root
    property color ink: Look.paper
    property real rate: 0
    property real phase: 0.12
    property real thin: 1
    implicitWidth: Look.px(46); implicitHeight: width
    Timer { interval: 100; repeat: true; running: root.rate > 0.01 && root.visible && !Look.calm; onTriggered: root.phase = (root.phase + root.rate / 600) % 1 }
    Shape {
        anchors.fill: parent; preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeWidth: root.thin; strokeColor: root.ink; fillColor: "transparent"
            PathMultiline {
                paths: {
                    const R = root.width / 2 - 1, c = root.width / 2, out = [], tilt = 0.32, N = 26;
                    const at = (lon, lat) => {
                        const x = Math.cos(lat) * Math.sin(lon), y = Math.sin(lat), z = Math.cos(lat) * Math.cos(lon);
                        const y2 = y * Math.cos(tilt) - z * Math.sin(tilt), z2 = y * Math.sin(tilt) + z * Math.cos(tilt);
                        return [c + R * x, c - R * y2, z2];
                    };
                    const run = f => { let cur = []; for (let i = 0; i <= N; i++) { const p = f(i / N); if (p[2] >= -0.02) cur.push(Qt.point(p[0], p[1])); else { if (cur.length > 1) out.push(cur); cur = [] } } if (cur.length > 1) out.push(cur) };
                    for (let m = 0; m < 12; m++) run(t => at((m + root.phase * 12) / 12 * 2 * Math.PI, (t - 0.5) * Math.PI));
                    for (let l = -2; l <= 2; l++) run(t => at((t - 0.5) * 2 * Math.PI + 0.001, l * 0.5));
                    const ring = []; for (let i = 0; i <= 48; i++) ring.push(Qt.point(c + R * Math.cos(i / 48 * 6.2832), c + R * Math.sin(i / 48 * 6.2832))); out.push(ring);
                    return out;
                }
            }
        }
    }
}
