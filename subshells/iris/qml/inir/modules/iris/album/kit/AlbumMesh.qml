import QtQuick
import inir.modules.iris.style
import inir.modules.iris.components

// The air of a cover: its colours folded into each other behind the words, drifting while the song plays and still when it
// stops. Another cover comes in over the last.
Item {
    id: root
    property string source: ""
    property color page: IrisTone.song.ground
    property real strength: 0.9
    property bool moving: false
    // A page that is dark whatever the shell is (the lock).
    property bool night: false

    // Over the shell's glass it is a tint of the pane and lets it through.
    property bool open: false
    // Out of a bar it comes in slowly: the edge the bar is at (0 top, 1 bottom, 2 left, 3 right), where it ends and where all of it is there, 0..1.
    property int hem: 0
    property real bar: 0
    property real lead: 0

    Rectangle { anchors.fill: parent; visible: !root.open; color: root.page }
    Image {
        id: tiny
        width: 32
        height: 32
        visible: false
        source: root.source
        sourceSize: Qt.size(32, 32)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: false
        layer.enabled: true
        layer.smooth: true
    }
    ShaderEffect {
        id: air
        anchors.fill: parent
        property var source: tiny
        property real drift: 0
        readonly property real strength: root.strength
        readonly property real day: IrisTone.light && !root.night ? 1 : 0
        readonly property real open: root.open ? 0.74 : 0 // iris-literal: the most of a pane a cover's colours may cover
        readonly property real hem: root.hem
        readonly property real bar: root.bar
        readonly property real lead: root.lead
        readonly property real aspect: air.width / Math.max(1, air.height)
        readonly property color ground: root.page
        // By opacity alone: under a hidden layer (the Island's page material) Qt never draws a child whose `visible` turns.
        opacity: tiny.status === Image.Ready ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: IrisStyle.duration(420); easing.type: Easing.InOutQuad } }
        fragmentShader: Qt.resolvedUrl("AlbumMesh.frag.qsb")
        NumberAnimation on drift {
            from: 0; to: 62.83
            duration: 210000
            loops: Animation.Infinite
            running: root.moving && root.opacity > 0 && IrisStyle.motionEnabled
        }
    }
}
