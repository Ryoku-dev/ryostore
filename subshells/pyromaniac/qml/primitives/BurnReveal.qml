/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../theme"

// Reveals `source` through a growing ring of pixel fire centred on `origin`.
// progress 0 = nothing, 1 = fully revealed (the effect then steps aside).
Item {
    id: burn

    property Item source: null
    property real progress: 1
    property point origin: Qt.point(width / 2, height / 2)
    property real band: 34
    property real pixel: Pyro.firePixel
    property real time: 0

    readonly property real _reach: {
        var dx = Math.max(origin.x, width - origin.x), dy = Math.max(origin.y, height - origin.y);
        return Math.sqrt(dx * dx + dy * dy) + band * 2.5;
    }
    readonly property bool _active: progress < 1

    ShaderEffectSource {
        id: tex
        sourceItem: burn.source
        hideSource: burn._active
        live: true
        visible: false
        anchors.fill: parent
    }

    ShaderEffect {
        anchors.fill: parent
        visible: burn._active && burn.progress > 0
        property var source: tex
        property real radius: burn.progress * burn._reach
        property real band: burn.band
        property real pixel: burn.pixel
        property real time: burn.time
        property vector2d size: Qt.vector2d(width, height)
        property vector2d origin: Qt.vector2d(burn.origin.x, burn.origin.y)
        property color c0: Pyro.coal
        property color c1: Pyro.blood
        property color c2: Pyro.ember
        property color c3: Pyro.flame
        property color c4: Pyro.core
        property color c5: Pyro.hot
        property color charCol: Pyro.ink
        fragmentShader: Qt.resolvedUrl("../shaders/burn.frag.qsb")
    }

    Timer {
        interval: Pyro.pixelFrameMs
        repeat: true
        running: burn._active && burn.visible
        onTriggered: burn.time += interval / 1000
    }
}
