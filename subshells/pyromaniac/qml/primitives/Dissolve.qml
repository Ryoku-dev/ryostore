/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick

// Wraps a source item and reveals it with a Bayer dither dissolve.
// Animate `progress` 0 -> 1; while 1, the effect steps aside entirely.
Item {
    id: d

    property Item source: null
    property real progress: 1
    property real pixel: 4
    property point origin: Qt.point(0.5, 0.5)
    property real sweep: 0.6

    readonly property bool _active: progress < 1

    ShaderEffectSource {
        id: tex
        sourceItem: d.source
        hideSource: d._active
        live: true
        visible: false
        anchors.fill: parent
    }

    ShaderEffect {
        anchors.fill: parent
        visible: d._active && d.progress > 0
        property var source: tex
        property real progress: d.progress
        property real pixel: d.pixel
        property vector2d size: Qt.vector2d(width, height)
        property vector2d origin: Qt.vector2d(d.origin.x, d.origin.y)
        property real sweep: d.sweep
        fragmentShader: Qt.resolvedUrl("../shaders/dissolve.frag.qsb")
    }
}
