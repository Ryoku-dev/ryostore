import QtQuick
import QtQuick.Shapes
import inir.modules.iris.prism.core

// How a thing moves, as its own path: time across, distance up, the place it settles a hairline. Pointed, a light runs
// along it at the pace it draws.
Item {
    id: root
    property var points: []
    property bool running: false
    property real run: 1
    readonly property real pad: PrismTheme.dp(14)
    readonly property real ceiling: Math.round(root.height * 0.3)
    readonly property real floor: root.height - PrismTheme.dp(13)
    function px(point: var): point {
        return Qt.point(root.pad + point.x * (root.width - 2 * root.pad), root.floor - point.y * (root.floor - root.ceiling))
    }
    readonly property var line: root.points.map(point => root.px(point))
    onRunningChanged: if (root.running && PrismTheme.motion) runner.restart(); else { runner.stop(); root.run = 1 }
    NumberAnimation { id: runner; target: root; property: "run"; from: 0; to: 1; duration: 900 }

    Rectangle {
        x: root.pad
        y: root.ceiling
        width: root.width - 2 * root.pad
        height: 1
        color: Qt.alpha(PrismTheme.paper, 0.2)
    }
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeWidth: PrismTheme.dp(7)
            strokeColor: Qt.alpha(PrismTheme.glow, 0.18)
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathPolyline { path: root.line }
        }
        ShapePath {
            strokeWidth: PrismTheme.dp(2.4)
            strokeColor: PrismTheme.glow
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathPolyline { path: root.line }
        }
    }
    Rectangle {
        readonly property point spot: {
            if (root.points.length === 0) return Qt.point(0, 0)
            // By time, not by sample: the path's own x is the clock.
            const at = root.points.findIndex(point => point.x >= root.run)
            return root.line[at < 0 ? root.points.length - 1 : at]
        }
        width: PrismTheme.dp(9)
        height: width
        radius: width / 2
        x: spot.x - width / 2
        y: spot.y - height / 2
        color: PrismTheme.paper
    }
}
