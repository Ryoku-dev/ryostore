/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../theme"

// Chunky pixel fire. mode "column" rises from `source`; mode "frame" burns
// inward/outward along all four edges (used for focus frames).
ShaderEffect {
    id: fire

    property bool running: visible
    property real intensity: 1.0
    property real pixel: Pyro.firePixel
    property real seed: 0.37
    property point source: Qt.point(0.5, 1.0)
    property real spread: 0.35
    property string mode: "column"
    property real edge: 28
    property int fps: Pyro.pixelFps
    property point worldOffset: Qt.point(0, 0)

    property real time: 0
    readonly property vector2d size: Qt.vector2d(width, height)
    readonly property real shape: mode === "frame" ? 1 : 0
    readonly property real pad0: 0
    readonly property color c0: Pyro.coal
    readonly property color c1: Pyro.blood
    readonly property color c2: Pyro.ember
    readonly property color c3: Pyro.flame
    readonly property color c4: Pyro.core
    readonly property color c5: Pyro.hot
    readonly property vector2d worldPos: Qt.vector2d(worldOffset.x, worldOffset.y)


    fragmentShader: Qt.resolvedUrl("../shaders/fire.frag.qsb")
    blending: true

    Timer {
        interval: Math.round(1000 / Math.max(1, fire.fps))
        repeat: true
        running: fire.running && fire.visible && fire.width > 0 && !Pyro.reducedMotion
        onTriggered: fire.time += interval / 1000
    }
}
