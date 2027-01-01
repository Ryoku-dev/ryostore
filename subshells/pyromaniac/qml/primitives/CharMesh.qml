/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../theme"

// Structure material: flat-shaded low-poly charcoal lit by the active flame.
// Static (no time uniform), so it costs nothing after its first frame.
ShaderEffect {
    id: mesh

    property real cellSize: 46
    property real seed: 3.1
    property real seam: 1.5
    property point lightAt: Qt.point(width * 0.5, height * 0.5)
    property real lightReach: Math.max(width, height) * 0.7
    property real heat: 0.0

    readonly property vector2d size: Qt.vector2d(width, height)
    readonly property vector2d light: Qt.vector2d(lightAt.x, lightAt.y)
    readonly property color base: Pyro.char1
    readonly property color dark: Pyro.char0
    readonly property color lit: Pyro.char3
    readonly property color warm: Pyro.blood
    readonly property color seamCol: Pyro.ink

    fragmentShader: Qt.resolvedUrl("../shaders/charmesh.frag.qsb")
    blending: false
}
