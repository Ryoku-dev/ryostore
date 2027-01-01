/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick3D
import "../theme"

// Inverted-hull outline: the back faces, extruded in screen space, in ink.
CustomMaterial {
    shadingMode: CustomMaterial.Unshaded
    vertexShader: "ink.vert"
    fragmentShader: "ink.frag"
    cullMode: Material.FrontFaceCulling
    property color inkColor: Pyro.ink
    property real outlinePx: 1.0
    property vector2d viewport: Qt.vector2d(640, 360)
    property real depthBias: 0.0
}
