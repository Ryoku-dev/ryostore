import QtQuick

// What another item draws, with a ground only behind the cells that hold something: the way a terminal with no
// background of its own shows words over a wallpaper.
Item {
    id: root

    required property Item from
    property color ground: Tui.ground
    // The columns its frame takes at each side.
    property int rim: 0
    // Where the first row of cells starts.
    property int offset: 0
    readonly property vector2d many: Qt.vector2d(Math.max(1, Math.ceil(root.width / Tui.cw)), Math.max(1, Math.ceil(root.height / Tui.ch)))
    readonly property vector2d cell: Qt.vector2d(Tui.cw / Math.max(1, root.width), Tui.ch / Math.max(1, root.height))
    readonly property vector2d origin: Qt.vector2d(0, root.offset / Math.max(1, root.height))

    ShaderEffectSource {
        id: words
        anchors.fill: parent
        visible: false
        sourceItem: root.from
        hideSource: true
    }
    ShaderEffect {
        id: held
        visible: false
        width: root.many.x
        height: root.many.y
        layer.enabled: true
        layer.smooth: false
        layer.textureSize: Qt.size(root.many.x, root.many.y)
        property variant source: words
        property vector2d many: root.many
        property vector2d cell: root.cell
        property vector2d origin: root.origin
        fragmentShader: Qt.resolvedUrl("drawn.frag.qsb")
    }
    ShaderEffect {
        anchors.fill: parent
        property variant source: words
        property variant held: held
        property vector2d many: root.many
        property vector2d cell: root.cell
        property vector2d origin: root.origin
        property color ground: root.ground
        property real rim: root.rim
        fragmentShader: Qt.resolvedUrl("backed.frag.qsb")
    }
}
