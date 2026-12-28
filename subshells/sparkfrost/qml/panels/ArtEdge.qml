import QtQuick
import "../common"
import "../services"

// An engraved frame over a picture's edges, the picture itself left clean;
// it moves with what plays (shaders/artedge.frag).
ShaderEffect {
    id: root

    // How wide the frame is at rest.
    readonly property real band: 1.5 + 4 * root.gap + 1

    readonly property vector2d size: Qt.vector2d(root.width, root.height)
    property real cut: 26
    property real gap: 3
    property real reach: 16
    property real disc: 9
    // Another sound than the one that plays (Settings shows a made-up one).
    property var sound: Sound
    readonly property real act: Settings.o.reaction !== "off" && (root.sound === Sound ? pulse.on : Theme.live) ? (root.sound?.act ?? 0) : 0
    readonly property real bass: root.sound?.bass ?? 0
    readonly property real beat: root.act > 0 ? (root.sound?.beat ?? -1) : -1
    readonly property vector4d l0: root.sound?.l0 ?? Qt.vector4d(0, 0, 0, 0)
    readonly property vector4d l1: root.sound?.l1 ?? Qt.vector4d(0, 0, 0, 0)
    readonly property vector4d l2: root.sound?.l2 ?? Qt.vector4d(0, 0, 0, 0)
    readonly property vector4d l3: root.sound?.l3 ?? Qt.vector4d(0, 0, 0, 0)
    readonly property color paper: Theme.deepest
    readonly property color ink: Theme.text1
    readonly property color accent: Theme.accent

    fragmentShader: Qt.resolvedUrl("../shaders/artedge.frag.qsb")

    readonly property bool listening: root.sound === Sound && pulse.on && Settings.o.reaction !== "off"
    onListeningChanged: Sound.hold(root, root.listening, true)
    Component.onCompleted: Sound.hold(root, root.listening, true)
    Component.onDestruction: Sound.hold(root, false, true)
    // With the game mode on it still moves while you look at it.
    Pulse {
        id: pulse
        want: root.sound === Sound && ShellState.panelOpen
        gentle: true
        anchors.fill: parent
    }
}
