import QtQuick
import "../common"

// Draws `source` through fall.frag while it moves; `source` itself is hidden
// for that long. `spread` is the room round it that is drawn as well.
ShaderEffect {
    id: root

    required property Item face
    property int pad: 0
    property real cell: 26
    property real come: 1
    property real go: 0
    property real seed: 0

    x: root.face.x - root.pad
    y: root.face.y - root.pad
    width: root.face.width + 2 * root.pad
    height: root.face.height + 2 * root.pad

    // A child, never the value of a property: on its own it outlives the window
    // it draws in, and Qt falls when it goes.
    readonly property Item source: feed
    ShaderEffectSource {
        id: feed
        visible: false
        width: root.width
        height: root.height
        sourceItem: root.face
        sourceRect: Qt.rect(-root.pad, -root.pad, root.width, root.height)
        hideSource: true
    }
    readonly property vector2d size: Qt.vector2d(width, height)
    readonly property real kind: Theme.ryoku ? 1 : 0
    readonly property color accent: Theme.accent
    readonly property vector4d shift: Theme.shift
    fragmentShader: Qt.resolvedUrl("../shaders/fall.frag.qsb")
}
