import QtQuick
import inir.modules.iris.style

// The desktop's wallpaper as it is on screen, gone on past the card and melted into the page (AlbumBackdrop.frag). Read small
// from the wallpaper itself, so a try-on, a crop or a grade is in it, and drawn again only when it or the card changes.
Item {
    id: root

    // The wallpaper as the desktop draws it, or its still where another program draws it.
    property Item picture: null
    property string still: ""
    property rect card: Qt.rect(0, 0, root.width, root.height)
    property real corner: 0
    property bool inside: false
    property real amount: 1
    property real lift: 0
    // The card's scale: the blur is the page's, whatever size the desktop is.
    property real scaleNow: 1
    readonly property real grain: 0.4 // iris-literal: only its edge is ever near sharp

    Image {
        id: fallback
        width: root.width
        height: root.height
        visible: false
        asynchronous: true
        source: root.picture ? "" : root.still
        sourceSize: Qt.size(Math.round(root.width * root.grain), Math.round(root.height * root.grain))
        fillMode: Image.PreserveAspectCrop
    }
    ShaderEffectSource {
        id: small
        readonly property Item from: root.picture ?? fallback
        width: root.width
        height: root.height
        visible: false
        sourceItem: small.from
        sourceRect: Qt.rect(-(small.from?.x ?? 0), -(small.from?.y ?? 0), root.width, root.height)
        textureSize: Qt.size(Math.max(64, Math.round(root.width * root.grain)), Math.max(64, Math.round(root.height * root.grain)))
        mipmap: true
        smooth: true
    }
    ShaderEffect {
        id: melt
        anchors.fill: parent
        property var source: small
        readonly property vector4d card: Qt.vector4d(root.card.x, root.card.y, Math.max(1, root.card.width), Math.max(1, root.card.height))
        readonly property size size: Qt.size(Math.max(1, melt.width), Math.max(1, melt.height))
        readonly property size texels: small.textureSize
        readonly property real corner: root.corner
        readonly property real amount: root.amount
        readonly property real lift: root.lift
        readonly property real inside: root.inside ? 1 : 0
        readonly property real reach: (40 + 72 * IrisTone.melt) * IrisStyle.density / Math.max(0.2, root.scaleNow)
        readonly property color ground: IrisTone.ground
        fragmentShader: Qt.resolvedUrl("AlbumBackdrop.frag.qsb")
        layer.enabled: true
        layer.smooth: true
    }
}
