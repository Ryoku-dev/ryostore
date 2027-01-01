/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick3D
import "../theme"

CustomMaterial {
    id: m
    shadingMode: CustomMaterial.Unshaded
    vertexShader: "ps2.vert"
    fragmentShader: "ps2.frag"
    cullMode: Material.BackFaceCulling

    property vector3d lightPos: Qt.vector3d(0, 80, 40)
    property real lightRange: 260
    property real lightPower: 0
    property color lightColor: Pyro.flame
    property vector3d keyDir: Qt.vector3d(-0.4, 0.5, 1)
    property real keyPower: 0.55
    property real ambient: 0.28
    property real steps: 4
    property color emissive: "#000000"
    property real glow: 0
}
