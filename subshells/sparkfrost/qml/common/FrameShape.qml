import QtQuick

// The banner's or the portrait's outline of a frame (Frames.qml), filled
// with white: a mask for the picture inside. It keeps its proportions at any
// size.
ShaderEffect {
    id: root

    property var design: null
    // The portrait's, else the banner's.
    property bool face: false
    // 1: a thin line along it instead.
    property real edge: 0

    readonly property vector2d size: root.face ? Qt.vector2d(92, 92) : Qt.vector2d(164, 214)
    readonly property real portrait: root.face ? 1 : 0
    readonly property real cut: Math.max(0, root.face ? Frames.avatarShapes.indexOf(root.design?.avatar ?? "circle") : Frames.bannerShapes.indexOf(root.design?.banner ?? "arch"))
    fragmentShader: Qt.resolvedUrl("../shaders/framemask.frag.qsb")
}
