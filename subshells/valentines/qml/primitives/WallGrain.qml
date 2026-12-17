/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../theme"

ShaderEffect {
    id: root
    property vector2d uSize: Qt.vector2d(width, height)
    property real uLightStrength: 0.036
    property real uDarkStrength: 0.071
    property real strength: 1.0

    opacity: strength
    fragmentShader: Qt.resolvedUrl("../shaders/grain.frag.qsb")
    visible: strength > 0.001
}
