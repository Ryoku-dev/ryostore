import QtQuick
import "../common"
import "../services"

// The sheet a note is written on (notepaper.frag), in the note's own colours,
// and the colour its words have on it.
Item {
    id: root

    property var note: ({})
    property real pitch: 24
    property real first: 34
    property real fine: 2
    property bool live: false
    property real hot: 0
    property real seed: 0.3

    readonly property string tone: root.note.tone ?? "auto"
    readonly property bool bright: root.note.bright ?? false
    readonly property color tint: Qt.darker(root.tone === "auto" ? Theme.accent : root.tone.charAt(0) === "h" ? Qt.hsla(Number(root.tone.slice(1)) % 1, 0.70, 0.64, 1) : (Tags.tones[root.tone] ?? Tags.tones.ice)[0], 1)
    readonly property real hue: Math.max(0, root.tint.hslHue)
    readonly property color paper: root.bright ? root.tone === "auto" ? (Theme.ryoku ? "#E9DECA" : "#DDEAF1") : Qt.hsla(root.hue, Math.min(0.48, root.tint.hslSaturation * 0.6), 0.86, 1) : root.tone === "auto" && Theme.ryoku ? "#1B1513" : Qt.hsla(root.hue, Math.min(0.42, root.tint.hslSaturation * 0.55), 0.115, 1)
    readonly property color words: root.bright ? Qt.hsla(root.hue, 0.40, 0.12, 1) : Qt.tint("#F6F3EE", Qt.rgba(root.tint.r, root.tint.g, root.tint.b, 0.10))
    // Of its boxes and signs: seen on either paper.
    readonly property color mark: root.bright ? Qt.hsla(root.hue, Math.min(0.7, root.tint.hslSaturation), 0.34, 1) : Qt.hsla(root.hue, root.tint.hslHue < 0 ? 0 : root.tint.hslSaturation, Math.max(0.58, root.tint.hslLightness), 1)
    readonly property color faint: Theme.alpha(root.words, 0.66)
    readonly property bool plain: GraphicsInfo.api === GraphicsInfo.Software

    Rectangle {
        visible: root.plain
        anchors.fill: parent
        color: root.paper
        border.width: 1
        border.color: root.tint
    }
    ShaderEffect {
        visible: !root.plain
        anchors.fill: parent
        readonly property vector2d size: Qt.vector2d(width, height)
        readonly property real kind: Math.max(0, Notes.papers.indexOf(root.note.paper))
        readonly property real bright: root.bright ? 1 : 0
        readonly property real ink: Theme.ryoku ? 1 : 0
        readonly property real pitch: Math.max(6, root.pitch)
        readonly property real first: root.first
        readonly property real seed: root.seed
        readonly property real t: life.t
        readonly property real fine: root.fine
        readonly property real hot: root.hot
        readonly property color paper: root.paper
        readonly property color tone: root.tint
        fragmentShader: Qt.resolvedUrl("../shaders/notepaper.frag.qsb")
    }
    Pulse {
        id: life
        anchors.fill: parent
        want: root.live
    }
}
