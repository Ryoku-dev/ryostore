/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick.Shapes
import "../theme"

// A filled octagon-cornered rectangle with an optional inner ink stroke.
// Corners: which corners are cut (tl, tr, br, bl) so slabs can butt together.
Shape {
    id: c

    property color fill: Pyro.bone
    property color strokeColor: Pyro.ink
    property real strokeW: Pyro.stroke
    property real cut: Pyro.chamfer
    property bool cutTL: true
    property bool cutTR: true
    property bool cutBR: true
    property bool cutBL: true

    preferredRendererType: Shape.GeometryRenderer
    antialiasing: false

    readonly property real _k: Math.min(cut, width / 2, height / 2)
    readonly property real _i: strokeW / 2

    ShapePath {
        fillColor: c.fill
        strokeColor: c.strokeW > 0 ? c.strokeColor : "transparent"
        strokeWidth: c.strokeW
        joinStyle: ShapePath.MiterJoin
        capStyle: ShapePath.SquareCap
        startX: c._i + (c.cutTL ? c._k : 0); startY: c._i
        PathLine { x: c.width - c._i - (c.cutTR ? c._k : 0); y: c._i }
        PathLine { x: c.width - c._i; y: c._i + (c.cutTR ? c._k : 0) }
        PathLine { x: c.width - c._i; y: c.height - c._i - (c.cutBR ? c._k : 0) }
        PathLine { x: c.width - c._i - (c.cutBR ? c._k : 0); y: c.height - c._i }
        PathLine { x: c._i + (c.cutBL ? c._k : 0); y: c.height - c._i }
        PathLine { x: c._i; y: c.height - c._i - (c.cutBL ? c._k : 0) }
        PathLine { x: c._i; y: c._i + (c.cutTL ? c._k : 0) }
        PathLine { x: c._i + (c.cutTL ? c._k : 0); y: c._i }
    }
}
