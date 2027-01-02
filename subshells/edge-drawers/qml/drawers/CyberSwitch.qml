import QtQuick
import QtQuick.Shapes
import "kit"

// A switch in the Cyber style: a frame with two corners cut and a block with a slanted
// side, which slides across. On, the frame is filled and the block is dark.
Shape {
    id: sw
    property bool on: false
    property bool hot: false
    property real at: sw.on ? 1 : 0
    Behavior on at { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }

    readonly property real cut: Math.round(sw.height * 0.3)
    readonly property real gap: 4
    readonly property real block: sw.width * 0.46
    readonly property real x0: sw.gap + sw.at * (sw.width - 2 * sw.gap - sw.block)
    readonly property real lean: sw.height * 0.24
    preferredRendererType: Shape.CurveRenderer
    function path(points) { return points.map(p => Qt.point(p[0], p[1])); }

    ShapePath {
        fillColor: sw.on ? Theme.accent : Theme.tileBg
        strokeColor: sw.on || sw.hot ? Theme.accent : Qt.rgba(Theme.dim.r, Theme.dim.g, Theme.dim.b, 0.55)
        strokeWidth: 1
        joinStyle: ShapePath.MiterJoin
        PathPolyline { path: sw.path([[0.5, 0.5], [sw.width - sw.cut, 0.5], [sw.width - 0.5, sw.cut], [sw.width - 0.5, sw.height - 0.5], [sw.cut, sw.height - 0.5], [0.5, sw.height - sw.cut], [0.5, 0.5]]) }
    }
    ShapePath {
        id: face
        readonly property real b: sw.height - sw.gap
        // what is cut off the block where it lies in a cut corner of the frame
        readonly property real left: Math.max(0, sw.cut - 2) * (1 - sw.at)
        readonly property real right: Math.max(0, sw.cut - 2) * sw.at
        fillColor: sw.on ? Theme.accentInk : sw.hot ? Theme.bright : Theme.dim
        strokeColor: "transparent"
        PathPolyline { path: sw.path([[sw.x0 + sw.lean * sw.at, sw.gap], [sw.x0 + sw.block - face.right, sw.gap], [sw.x0 + sw.block, sw.gap + face.right],
            [sw.x0 + sw.block - sw.lean * (1 - sw.at), face.b], [sw.x0 + face.left, face.b], [sw.x0, face.b - face.left], [sw.x0 + sw.lean * sw.at, sw.gap]]) }
    }
}
