import QtQuick
import QtQuick.Effects
import inir.modules.common
import inir.modules.iris.style

// What a widget of Album stands on: the picture behind it, out of focus further down, melting into the page its words are
// on (Glass). Solid is the page alone, Tinted the page under its own light. No line round it.
Item {
    id: root

    property var face: null
    property var tone: IrisTone.now
    property real radius: root.face?.radius ?? 24
    // A widget that draws its own picture (a song's cover) takes the page for the rest.
    property bool bringsOwn: false
    default property alias content: over.data

    // The gallery shows it off the desktop: there the picture is the wallpaper's own, small.
    readonly property bool posed: root.face?.widget?.posing ?? false
    readonly property string material: root.posed ? "glass" : root.face?.material ?? "solid"
    readonly property Item frost: root.posed ? (small.status === Image.Ready ? small : null) : root.face?.frost ?? null
    readonly property bool pictured: !root.bringsOwn && root.material === "glass" && root.frost !== null && IrisTone.picture !== "none"
    readonly property var wall: root.posed ? null : root.face?.wall ?? null
    Component.onCompleted: IrisTone.readers++
    Component.onDestruction: IrisTone.readers--

    RectangularShadow {
        anchors.fill: parent
        radius: root.radius
        blur: Math.round(30 * IrisStyle.density)
        spread: -Math.round(4 * IrisStyle.density)
        offset: Qt.vector2d(0, Math.round(12 * IrisStyle.density))
        color: Qt.alpha(root.tone.shadow, root.tone.light ? 0.2 : 0.46) // iris-literal: a card's lift, lighter by day
    }
    Image {
        id: small
        visible: false
        width: 40
        height: Math.max(8, Math.round(40 * root.height / Math.max(1, root.width)))
        source: root.posed ? IrisTone.art : ""
        sourceSize: Qt.size(40, 40)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        layer.enabled: root.posed
        layer.smooth: true
    }
    ShaderEffect {
        anchors.fill: parent
        fragmentShader: Qt.resolvedUrl("Cover.frag.qsb")
        readonly property var frost: root.pictured ? root.frost : blank
        readonly property var wall: root.wall?.item ?? blank
        readonly property real radius: root.radius
        readonly property real sharp: root.wall !== null && root.pictured ? 1 : 0
        readonly property real pictured: root.pictured ? 1 : 0
        // The page over the picture where words may stand on it: more the further the picture is from the page's light.
        readonly property real veil: {
            const seen = root.posed ? 0.5 : Math.max(0, root.face?.widget?.regionBrightness ?? 0.5)
            const far = Math.abs((root.tone.light ? 0.92 : 0.12) - seen)
            return Math.max(0, Math.min(0.8, 0.14 + far * 0.72)) * (root.face?.strength ?? 1) // iris-literal: what keeps an ink legible on it
        }
        readonly property real melt: 1.16 - 0.72 * IrisTone.melt
        readonly property real lit: root.material === "tinted" ? (root.tone.light ? 0.6 : 0.85) : root.material === "glass" && !root.pictured ? 0.35 : 0 // iris-literal: a wash by day, a lamp at night
        readonly property real strength: root.material === "glass" ? 1 : root.face?.strength ?? 1
        readonly property real whole: IrisTone.picture === "whole" ? 1 : 0
        readonly property real film: IrisTone.film * 0.17 // iris-literal: a fast film's grain at its most
        readonly property vector4d box: Qt.vector4d(width, height, 0, 0)
        readonly property vector4d cut: root.wall?.at ?? Qt.vector4d(0, 0, 1, 1)
        property color ground: root.tone.light ? root.tone.card : root.tone.ground
        readonly property color lamp: root.tone.glow
        Behavior on ground { ColorAnimation { duration: IrisStyle.duration(420); easing.type: Easing.InOutQuad } }
    }
    ShaderEffectSource { id: blank; visible: false; width: 1; height: 1; sourceItem: Item { width: 1; height: 1 } textureSize: Qt.size(1, 1); live: false }
    Item { id: over; anchors.fill: parent }
}
