pragma ComponentBehavior: Bound

import QtQuick
import inir.modules.ansi.style

// A picture over the whole screen, written as the desktop would wear it. The next one comes in once it is read: cell by
// cell, or through the static of a set between two channels.
Item {
    id: root

    property url source: ""
    property bool noisy: false
    property int front: 0
    readonly property bool busy: root.pending || mix.running
    property bool pending: false
    clip: true

    onSourceChanged: root.next()
    Component.onCompleted: root.next()
    function next(): void {
        if (String(root.source).length === 0) return
        if (mix.running) { mix.stop(); root.turn() }
        const back = layers.itemAt(1 - root.front)
        if (!back) return
        back.share = 0
        root.pending = true
        if (root.noisy) hiss.burst()
        back.source = root.source
        Qt.callLater(root.check)
    }
    // The new one goes to the bottom, whole, and the old one leaves: it is the next to be written.
    function turn(): void {
        const old = layers.itemAt(root.front)
        root.front = 1 - root.front
        layers.itemAt(root.front).share = 1
        old.share = 0
    }
    function check(): void {
        const back = layers.itemAt(1 - root.front)
        if (!root.pending || !back?.ready || String(back.source) !== String(root.source)) return
        root.pending = false
        if (root.noisy || Tui.motion <= 0) { back.share = 1; root.turn(); hiss.settle(); return }
        mix.target = back
        mix.start()
    }
    NumberAnimation { id: mix; property: "share"; from: 0; to: 1; duration: Math.max(1, Tui.ms(420)); easing.type: Easing.InOutSine; onFinished: root.turn() }

    Rectangle { anchors.fill: parent; color: Tui.bg }
    Repeater {
        id: layers
        model: 2
        TPicture {
            id: sheet
            required property int index
            property real share: 0
            anchors.fill: parent
            z: root.front === sheet.index ? 0 : 1
            visible: sheet.share > 0
            kind: Tui.wallpaper
            grain: Tui.wallpaperGrain
            most: Math.max(1024, Math.round(root.width))
            answers: false
            onReadyChanged: if (sheet.ready) Qt.callLater(root.check)
            layer.enabled: mix.running && mix.target === sheet
            layer.effect: ShaderEffect {
                property real progress: sheet.share
                property real sweep: 0.2
                property vector2d box: Qt.vector2d(sheet.width, sheet.height)
                property vector2d cell: Qt.vector2d(Tui.cw * 2, Tui.ch)
                property color ink: Tui.accent
                fragmentShader: Qt.resolvedUrl("../style/dissolve.frag.qsb")
            }
        }
    }

    ShaderEffect {
        id: hiss
        z: 2
        anchors.fill: parent
        visible: hiss.amount > 0
        property real amount: 0
        property real time: 0
        property vector2d box: Qt.vector2d(root.width, root.height)
        property vector2d cell: Qt.vector2d(Tui.cw, Math.round(Tui.ch / 2))
        property color back: Tui.bg
        property color ink: Tui.fg
        fragmentShader: Qt.resolvedUrl("static.frag.qsb")
        function burst(): void { fade.stop(); hiss.amount = Tui.motion > 0 ? 1 : 0 }
        function settle(): void { if (hiss.amount > 0) fade.restart() }
        NumberAnimation { id: fade; target: hiss; property: "amount"; to: 0; duration: Math.max(1, Tui.ms(340)); easing.type: Easing.InQuad }
        NumberAnimation on time { running: hiss.visible; loops: Animation.Infinite; from: 0; to: 60; duration: 60000 }
    }
}
