import QtQuick
import inir.modules.iris.style

// A picture melting into the page under it, as an album's cover does: clear at the top, more and more blurred on its way
// down, and gone into the page's own colour where the words begin. Read small, blurred once and kept: only the fade is
// drawn again when the page changes colour.
Item {
    id: root

    property string art: ""
    property color ground: IrisTone.ground
    // Where it starts to melt and where it is gone, 0..1 from the top.
    property real from: 0.3
    property real to: 0.9
    // The blur at the top and where it is gone, px.
    property real least: 0
    property real most: 64 * IrisStyle.density
    // How much of the page is over it everywhere, and how far its colours are drawn to the page's hue.
    property real wash: 0
    property real mute: IrisTone.light ? 0.34 : 0.42 // iris-literal: how muted a picture stands on its page
    // A left side that opens on something else, 0..1 of the width.
    property real side: 0
    // The page painted on under the picture, px, with the same open side.
    property real tail: 0
    // The part of a taller picture that is kept: Image.AlignTop, AlignVCenter or AlignBottom.
    property int keep: Image.AlignVCenter
    // Under glass it melts into the pane it lies on, and not into a colour of its own.
    property bool open: false
    // Out of a bar it comes in slowly: the edge the bar is at (0 top, 1 bottom, 2 left, 3 right), where it ends and where all of it is there, 0..1.
    property int hem: 0
    property real bar: 0
    property real lead: 0
    // The same open side at the right.
    property real far: 0
    // It fills its page to every edge: the only one that may stay whole (`iris.album.picture`).
    property bool full: false
    readonly property bool whole: root.full && (IrisTone.picture === "whole" || IrisTone.glassy)
    // Pixels read for each one shown.
    property real grain: 0.5
    readonly property string wanted: IrisTone.picture === "none" ? "" : root.art
    readonly property bool ready: root.front?.ready ?? false

    // Two prints: the one on show, and the next, which is read behind it and dissolves over it once it is whole. A picture
    // never sinks into the page to make way for another.
    property Print front: null
    readonly property Print back: root.front === one ? two : one
    // 0 nothing yet, 1 the front print is all there; and how far it has come over the back one.
    property real here: 0
    property real over: 1
    function turn(): void {
        if (root.wanted === (root.front?.art ?? "") && !root.back.next) return
        if (root.wanted.length === 0) { root.back.next = false; swap.stop(); arrive.stop(); root.front = null; one.art = ""; two.art = ""; root.here = 0; return }
        if (swap.running) { swap.stop(); root.settle() }
        root.back.next = true
        root.back.art = root.wanted
        root.land()
    }
    function land(): void {
        const next = root.back
        if (!next.next || !next.ready) return
        next.next = false
        const first = root.front === null
        root.front = next
        if (first) { root.over = 1; arrive.restart() }
        else swap.restart()
    }
    // The old print is let go: it holds two textures.
    function settle(): void { root.over = 1; if (!root.back.next) root.back.art = "" }
    onWantedChanged: root.turn()
    Component.onCompleted: root.turn()
    NumberAnimation { id: arrive; target: root; property: "here"; from: 0; to: 1; duration: IrisStyle.duration(160); easing.type: Easing.OutQuad }
    NumberAnimation { id: swap; target: root; property: "over"; from: 0; to: 1; duration: IrisStyle.duration(420); easing.type: Easing.InOutSine; onFinished: root.settle() }

    component Print: Item {
        id: proof
        property string art: ""
        property bool next: false
        readonly property bool ready: proof.art.length > 0 && picture.status === Image.Ready
        readonly property alias soft: soft
        width: root.width
        height: root.height
        onReadyChanged: if (proof.ready) root.land()
        Image {
            id: picture
            anchors.fill: parent
            visible: false
            asynchronous: true
            retainWhileLoading: true
            source: proof.art
            sourceSize: Qt.size(Math.max(96, Math.round(root.width * root.grain)), Math.max(96, Math.round(root.height * root.grain)))
            fillMode: Image.PreserveAspectCrop
            verticalAlignment: root.keep
            layer.enabled: true
            layer.mipmap: true
            layer.smooth: true
            layer.textureSize: Qt.size(Math.max(1, Math.round(root.width * root.grain)), Math.max(1, Math.round(root.height * root.grain)))
        }
        ShaderEffect {
            id: soft
            anchors.fill: parent
            visible: false
            property var source: picture
            readonly property real from: 0
            readonly property real to: root.whole ? 3 : Math.max(0.05, root.to)
            readonly property real least: root.least
            readonly property real most: root.most
            readonly property size size: Qt.size(Math.max(1, soft.width), Math.max(1, soft.height))
            readonly property size texels: Qt.size(Math.max(1, soft.width * root.grain), Math.max(1, soft.height * root.grain))
            fragmentShader: Qt.resolvedUrl("IrisMeltBlur.frag.qsb")
            blending: false
            layer.enabled: true
            layer.textureSize: Qt.size(Math.max(1, Math.ceil(soft.width * root.grain)), Math.max(1, Math.ceil(soft.height * root.grain)))
            layer.smooth: true
        }
    }
    Print { id: one }
    Print { id: two }
    ShaderEffect {
        width: root.width
        height: root.height + root.tail
        // By opacity alone: under a hidden layer (the Island's page material) Qt never draws a child whose `visible` turns.
        opacity: root.front ? root.here : 0
        property var source: root.front?.soft ?? one.soft
        property var under: root.over < 1 ? root.back.soft : source
        readonly property real over: root.over
        // The person's melt moves where it starts; where it is gone never passes the picture's own edge.
        readonly property real from: root.whole ? 8 : Math.min(root.to - 0.05, root.from + (0.5 - IrisTone.melt) * 0.6)
        readonly property real to: root.whole ? 9 : root.to - Math.max(0, IrisTone.melt - 0.5) * 0.5 * (root.to - root.from)
        readonly property real wash: root.whole ? Math.max(root.wash, IrisTone.light ? 0.56 : 0.46) : root.wash // iris-literal: what keeps an ink legible on a whole picture
        readonly property real film: IrisTone.film * 0.17 // iris-literal: a fast film's grain at its most
        readonly property real mute: root.mute
        readonly property real side: root.side
        readonly property real open: root.open ? 1 : 0
        readonly property real hem: root.hem
        readonly property real bar: root.bar
        readonly property real lead: root.lead
        readonly property real far: root.far
        readonly property real tall: (root.height + root.tail) / Math.max(1, root.height)
        readonly property color ground: root.ground
        fragmentShader: Qt.resolvedUrl("IrisMelt.frag.qsb")
    }
}
