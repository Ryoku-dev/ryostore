/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../theme"
import "../services"

// Chunky nearest-neighbour app/tray icon. When Settings.ditherIcons is on,
// maps the icon through icon15.frag (4x4 Bayer dither into the strict 15-colour
// Pyromaniac palette, zero blue/purple/green, hard PS2 alpha cutout).
Item {
    id: root

    property string source: ""
    property int sampleSize: 24
    property real pixel: 2
    property bool selected: false
    property bool dither: Settings.ditherIcons
    readonly property int status: img.status

    Image {
        id: img
        anchors.fill: parent
        source: root.source
        sourceSize: Qt.size(root.sampleSize, root.sampleSize)
        smooth: false
        mipmap: false
        asynchronous: true
        fillMode: Image.PreserveAspectFit
    }

    ShaderEffectSource {
        id: imgTex
        sourceItem: img
        hideSource: root.dither && img.status === Image.Ready
        live: root.visible && root.dither
        smooth: false
        mipmap: false
        visible: false
    }

    ShaderEffect {
        anchors.fill: parent
        visible: root.dither && img.status === Image.Ready
        property var source: imgTex
        property vector2d size: Qt.vector2d(width, height)
        property real pixel: root.pixel
        property real accent: root.selected ? 1.0 : 0.0
        property color ink: Pyro.ink
        property color char2: Pyro.char2
        property color smoke: Pyro.smoke
        property color ash: Pyro.ash
        property color bone2: Pyro.bone2
        property color bone: Pyro.bone
        property color blood: Pyro.blood
        property color ember: Pyro.ember
        property color flame: Pyro.flame
        property color core: Pyro.core
        fragmentShader: Qt.resolvedUrl("../shaders/icon15.frag.qsb")
        blending: true
    }
}
