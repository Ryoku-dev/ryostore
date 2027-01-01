/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../theme"

// Dithered darkening over whatever is underneath. coverage 0..1.
ShaderEffect {
    property real coverage: 0.5
    property real pixel: 2
    property color color: Pyro.ink
    readonly property vector2d size: Qt.vector2d(width, height)
    fragmentShader: Qt.resolvedUrl("../shaders/screendoor.frag.qsb")
}
