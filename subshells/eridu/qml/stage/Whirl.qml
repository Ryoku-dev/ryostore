import QtQuick
import QtQuick.Shapes
import "../kit"

// Streaks that run round the agent on a turn. front draws the near half, so the agent stands inside the ring.
Item {
    id: root
    property real t: 1              // 0 to 1
    property int way: 1
    property bool front: false
    property color tone: Look.voltA
    visible: t < 1
    readonly property real out: 1 - Math.pow(1 - t, 3)

    component Arc: ShapePath {
        property var on
        property var span: [0, 0]
        strokeColor: span[1] > 0.5 ? on.ink : "transparent"; strokeWidth: Look.px(on.thick * (1 - on.k * 0.6)); fillColor: "transparent"; capStyle: ShapePath.RoundCap
        PathAngleArc {
            centerX: root.width / 2; centerY: root.height * on.cy
            radiusX: Look.px(on.rx) * (0.7 + 0.3 * root.out); radiusY: Look.px(on.ry) * (0.7 + 0.3 * root.out)
            startAngle: root.way > 0 ? span[0] : 180 - span[0] - span[1]
            sweepAngle: span[1]
        }
    }
    component Streak: Shape {
        id: st
        property real rx: 200
        property real ry: 40
        property real cy: 0
        property real lag: 0
        property real thick: 6
        property color ink: root.tone
        readonly property real k: Math.max(0, Math.min(1, (root.t - lag) / (1 - lag)))
        readonly property real head: 520 * (1 - Math.pow(1 - k, 2.4))
        readonly property real len: 200 * Math.sin(Math.PI * Math.pow(k, 0.7))
        // the half ring this layer owns: near is 0..180, far is 180..360
        readonly property real lo: root.front ? 0 : 180
        function part(turn) {
            const a = head - len, b = head;
            const s = Math.max(a, lo + turn * 360), e = Math.min(b, lo + 180 + turn * 360);
            return e > s ? [s, e - s] : [0, 0];
        }
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        opacity: Math.min(1, (1 - k) * 3)
        Arc { on: st; span: st.part(0) }
        Arc { on: st; span: st.part(1) }
    }
    Streak { cy: 0.90; rx: 215; ry: 46; thick: 9 }
    Streak { cy: 0.62; rx: 185; ry: 30; lag: 0.08; thick: 5; ink: "#ffffff" }
    Streak { cy: 0.44; rx: 205; ry: 36; lag: 0.14; thick: 7; ink: Agents.accent }
    Streak { cy: 0.24; rx: 150; ry: 24; lag: 0.2; thick: 4 }

    Repeater {
        model: root.front ? 9 : 0
        Slab {
            required property int index
            readonly property real seed: (index * 0.618) % 1
            readonly property real dir: index % 2 ? 1 : -1
            width: Look.px(8 + 14 * seed); height: Look.px(6 + 10 * (1 - seed)); radius: Look.px(1.5)
            color: index % 3 === 0 ? "#ffffff" : index % 3 === 1 ? root.tone : Agents.accent
            x: root.width / 2 + dir * (Look.px(60) + root.out * Look.px(90 + 130 * seed)) - width / 2
            y: root.height * (0.2 + 0.7 * ((index * 0.37) % 1)) - root.out * Look.px(40)
            rotation: root.out * 200 * dir * root.way
            opacity: Math.min(1, (1 - root.t) * 2.5) * Math.min(1, root.t * 12)
        }
    }
}
