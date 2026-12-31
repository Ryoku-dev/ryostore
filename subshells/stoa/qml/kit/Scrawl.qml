import QtQuick
import QtQuick.Shapes

// A mark made by hand: circle, line, strike, arrow, tick, cross, box. It is drawn stroke by stroke and trembles while hot.
Item {
    id: root
    property string kind: "circle"
    property color ink: Look.paper
    property real thick: Look.px(2)
    property bool on: true
    property bool hot: false
    property int seed: 1
    property real t: 0
    property int span: 340
    visible: t > 0.001
    function draw() { pen.stop(); root.t = Look.still ? 1 : 0; if (!Look.still) pen.start() }
    onOnChanged: if (on) { drawIt() } else { pen.stop(); lift.start() }
    function drawIt() { lift.stop(); draw() }
    Component.onCompleted: if (on) draw()
    NumberAnimation { id: pen; target: root; property: "t"; from: 0; to: 1; duration: Look.ms(root.span); easing.type: Easing.InOutSine }
    NumberAnimation { id: lift; target: root; property: "t"; to: 0; duration: Look.ms(120) }
    onHotChanged: Look.boil(root, hot)
    Component.onDestruction: Look.boil(root, false)

    readonly property int take: seed + (hot ? Look.beat % 3 : 0) * 17
    function r(n) { const x = Math.sin((root.take * 12.9898 + n * 78.233)) * 43758.5453; return x - Math.floor(x) - 0.5 }
    // the middle lines, in shares of the box
    function lines() {
        const w = width, h = height, q = root.r;
        if (kind === "line" || kind === "strike") {
            const y = kind === "line" ? h * 0.6 : h * 0.5, p = [];
            for (let i = 0; i <= 14; i++) p.push([w * i / 14, y + h * (0.14 * q(i >> 2) + 0.16 * Math.sin(i * 0.5 + root.take) * 0.5)]);
            return [p];
        }
        if (kind === "tick") return [[[w * 0.08, h * 0.55], [w * 0.2, h * 0.68], [w * 0.36, h * (0.9 + 0.08 * q(1))], [w * 0.6, h * 0.45], [w * (0.96 + 0.06 * q(2)), h * 0.06]]];
        if (kind === "cross") return [[[w * 0.08, h * 0.1], [w * (0.5 + 0.1 * q(1)), h * 0.5], [w * 0.94, h * 0.92]], [[w * 0.92, h * 0.06], [w * (0.5 + 0.1 * q(2)), h * 0.48], [w * 0.06, h * 0.94]]];
        if (kind === "arrow") return [[[0, h * 0.75], [w * 0.3, h * (0.35 + 0.1 * q(1))], [w * 0.62, h * 0.3], [w * 0.97, h * 0.5]], [[w * 0.8, h * 0.18], [w * 0.98, h * 0.5], [w * 0.74, h * 0.76]]];
        if (kind === "box") { const j = i => h * 0.05 * q(i) * 2; return [[[j(1), j(2)], [w * 0.5, j(3)], [w + j(4), j(5)], [w + j(6), h * 0.5], [w + j(7), h + j(8)], [w * 0.5, h + j(9)], [j(10), h + j(11)], [j(12), h * 0.5], [j(13), -h * 0.03]]] }
        const p = [], a0 = -2.2 + 0.5 * q(1), turn = 6.28 + 0.9 + 0.4 * q(2), gx = 0.06 * q(3), gy = 0.10 * q(4);
        for (let i = 0; i <= 30; i++) {
            const k = i / 30, a = a0 + turn * k, g = 0.90 + 0.10 * k + 0.05 * q(5 + (i >> 3));
            p.push([w / 2 + w / 2 * g * Math.cos(a) * (1 + gx), h / 2 + h / 2 * g * Math.sin(a) * (1 + gy)]);
        }
        return [p];
    }
    // smooth the middle line, then give it the width of a pen that presses and lifts
    function inked(p, until) {
        const c = [];
        for (let i = 0; i < p.length - 1; i++) {
            const a = p[Math.max(0, i - 1)], b = p[i], d = p[i + 1], e = p[Math.min(p.length - 1, i + 2)];
            for (let k = 0; k < 5; k++) {
                const t = k / 5, t2 = t * t, t3 = t2 * t;
                c.push([0, 1].map(n => 0.5 * (2 * b[n] + (d[n] - a[n]) * t + (2 * a[n] - 5 * b[n] + 4 * d[n] - e[n]) * t2 + (3 * b[n] - a[n] - 3 * d[n] + e[n]) * t3)));
            }
        }
        c.push(p[p.length - 1]);
        const n = Math.max(2, Math.ceil(c.length * until)), L = [], R = [];
        for (let i = 0; i < n; i++) {
            const a = c[Math.max(0, i - 1)], b = c[Math.min(n - 1, i + 1)], dx = b[0] - a[0], dy = b[1] - a[1], m = Math.hypot(dx, dy) || 1;
            const s = i / (c.length - 1), wide = root.thick * (0.42 + 0.58 * Math.sin(Math.PI * Math.min(1, s * 1.15 + 0.12))) * (1 + 0.35 * root.r(30 + (i >> 2))) / 2;
            L.push(Qt.point(c[i][0] - dy / m * wide, c[i][1] + dx / m * wide)); R.unshift(Qt.point(c[i][0] + dy / m * wide, c[i][1] - dx / m * wide));
        }
        return L.concat(R, [L[0]]);
    }
    readonly property var strokes: {
        void take; if (!(width > 0 && height > 0) || t <= 0) return [];
        const all = lines(), n = all.length;
        return all.map((p, i) => [p, Math.max(0, Math.min(1, t * n - i))]).filter(x => x[1] > 0).map(x => inked(x[0], x[1]));
    }
    Shape {
        anchors.fill: parent; preferredRendererType: Shape.CurveRenderer
        ShapePath { strokeWidth: -1; fillColor: root.ink; fillRule: ShapePath.WindingFill; PathMultiline { paths: root.strokes } }
    }
}
