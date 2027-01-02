import QtQuick
import QtQuick.Shapes
import "kit"
import "cyber.js" as Cyber

// The line under a drawer's title in the Cyber style: two traces, one of which steps
// down and runs to a pad. As high as Lithic's ruler, so that it is as far from what follows.
Shape {
    id: rule
    readonly property real bend: width * 0.44
    height: 7
    preferredRendererType: Shape.CurveRenderer
    component Trace: ShapePath {
        property var lines: []
        fillColor: "transparent"
        strokeWidth: 1.2
        joinStyle: ShapePath.MiterJoin
        PathMultiline { paths: lines.map(l => l.map(p => Qt.point(p[0], p[1]))) }
    }
    Trace { strokeColor: Theme.accent; lines: [[[0, 1], [rule.bend, 1], [rule.bend + 3.5, 4.5], [rule.width - 5, 4.5]], Cyber.pad(rule.width - 3, 4.5, 2)] }
    Trace { strokeColor: Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.4); lines: [[[0, 4.5], [rule.bend - 9, 4.5]], Cyber.pad(rule.bend - 7, 4.5, 2)] }
}
