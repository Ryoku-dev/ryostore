import QtQuick
import "../common"

// The dock drawn through dockfall.frag while it comes or goes; `face` itself
// is hidden for that long, and still takes the pointer.
ShaderEffect {
    id: root

    required property Item face
    property string edge: "bottom"
    property real gap: 8
    property real come: 1
    property real go: 0
    property real leaving: 0
    property real seed: 0
    property real at: 0

    readonly property bool upright: root.edge === "left" || root.edge === "right"
    readonly property real wide: 34
    readonly property real outer: 40
    readonly property real side: ["bottom", "top", "left", "right"].indexOf(root.edge)

    readonly property real before: root.edge === "bottom" || root.edge === "right" ? root.outer : root.gap
    x: root.face.x - (root.upright ? root.before : root.wide)
    y: root.face.y - (root.upright ? root.wide : root.before)
    width: root.face.width + (root.upright ? root.outer + root.gap : 2 * root.wide)
    height: root.face.height + (root.upright ? 2 * root.wide : root.outer + root.gap)

    // A child, never the value of a property: on its own it outlives the window
    // it draws in, and Qt falls when it goes.
    readonly property Item source: feed
    ShaderEffectSource {
        id: feed
        visible: false
        width: root.width
        height: root.height
        sourceItem: root.face
        sourceRect: Qt.rect(root.x - root.face.x, root.y - root.face.y, root.width, root.height)
        textureSize: Qt.size(Math.ceil(root.width * Theme.zoom * Screen.devicePixelRatio), Math.ceil(root.height * Theme.zoom * Screen.devicePixelRatio))
        hideSource: true
    }
    readonly property vector2d size: Qt.vector2d(width, height)
    readonly property real kind: Theme.ryoku ? 1 : 0
    readonly property real day: Theme.light ? 1 : 0
    readonly property color accent: Theme.accent
    readonly property color ink: Theme.khaki
    readonly property vector4d shift: Theme.shift
    fragmentShader: Qt.resolvedUrl("../shaders/dockfall.frag.qsb")
}
