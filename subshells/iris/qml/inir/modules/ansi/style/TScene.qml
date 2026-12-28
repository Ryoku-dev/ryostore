import QtQuick
import inir.modules.common

// A moving picture made of nothing, written in the look's cells and colours.
Item {
    id: root

    property string scene: "rain"
    property bool running: true
    // The moon stands still: how far through its month it is, 0 to 1.
    property real at: 0
    property string kind: Tui.pictures
    property real grain: 1
    property color ground: Tui.bg
    property color ink: Tui.accent

    ShaderEffect {
        id: raw
        width: Math.max(2, Math.ceil(root.width / picture.cell.x * 2))
        height: Math.max(4, Math.ceil(root.height / picture.cell.y * 4))
        property real scene: root.scene === "moon" ? 8 : Math.max(0, Tui.scenes.indexOf(root.scene))
        property real beat: 20
        property real time: root.scene === "moon" ? root.at : raw.beat
        property vector2d box: Qt.vector2d(width, height)
        property real tall: picture.cell.y / 2 / picture.cell.x
        property color back: root.ground
        property color ink: root.ink
        property color light: Tui.fg
        property color red: Tui.red
        property color yellow: Tui.yellow
        property color blue: Tui.blue
        property color cyan: Tui.cyan
        fragmentShader: Qt.resolvedUrl("scene.frag.qsb")
    }
    TPicture {
        id: picture
        anchors.fill: parent
        from: raw
        kind: root.kind === "picture" ? "halves" : root.kind
        grain: root.grain
        ground: root.ground
        ink: root.ink
        answers: false
        density: raw.width / Math.max(1, root.width)
    }
    Timer {
        interval: 66
        repeat: true
        running: root.running && root.visible && Appearance.animationsEnabled
        onTriggered: raw.beat += 0.066
    }
}
