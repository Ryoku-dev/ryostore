pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../common"
import "../lock"

// The end of the lock screen on one screen. SparkFrost: a star strikes it, it
// breaks like ice, and two walls of sound carry the stars to both sides.
// Ryoku: a katana comes out, cuts it four times, and the pieces fall. Then
// your name.
Item {
    id: root

    property bool soon: false
    property bool play: false
    signal done
    // Every effect has been on the screen, unseen, and is ready.
    signal drawn

    // Seconds since it began.
    property real at: 0
    // The pieces fly: what is under can be clicked.
    readonly property bool open: root.at > (Theme.ryoku ? 2.5 : 1.0)
    readonly property bool broken: root.at >= root.whole
    readonly property real whole: Theme.ryoku ? 3.5 : 2.1
    // When the name comes.
    readonly property real nameAt: Theme.ryoku ? 2.95 : 1.35
    readonly property bool named: Settings.o.lockName && !Privacy.on
    readonly property real length: root.named ? (Theme.ryoku ? 6.0 : 4.7) : root.whole
    readonly property vector2d full: Qt.vector2d(root.width, root.height)
    // Struck at the portrait; the sword's cuts cross round the clock.
    readonly property vector2d hit: Qt.vector2d(root.width / 2, face.cy + (Theme.ryoku ? 0 : 0.25 * root.unit))
    readonly property real unit: 1080 * face.k

    // Up to where the desktop is free it goes faster: nobody should wait for
    // it. The rest takes its time.
    readonly property real opening: Theme.ryoku ? 2.32 : 0.9
    SequentialAnimation {
        running: root.play
        onFinished: root.done()
        NumberAnimation {
            target: root
            property: "at"
            from: 0
            to: root.opening
            duration: Theme.ryoku ? 1550 : 700
        }
        NumberAnimation {
            target: root
            property: "at"
            to: root.length
            duration: (root.length - root.opening) * 1000
        }
    }
    FrameAnimation {
        property int seen: 0
        // Not before the painting is there, and no more than a moment for it.
        property int waited: 0
        running: seen < 14
        onTriggered: if ((face.painted && (logo.painted || !root.named) || ++waited > 90) && ++seen === 14)
            root.drawn()
    }

    LockFace {
        id: face
        anchors.fill: parent
        still: true
        enabled: false
        phase: "ok"
        user: Quickshell.env("USER") ?? ""
        visible: !root.broken
    }
    // The scene keeps the wall's time until it is struck, like the lock's.
    FrameAnimation {
        running: root.soon
        onTriggered: face.drive = Date.now() / 1000 % 3600
    }
    Component.onCompleted: face.drive = Date.now() / 1000 % 3600

    // The lock screen's own colours while its picture is taken.
    Binding {
        target: Theme
        property: "night"
        value: root.at === 0
    }
    ShaderEffectSource {
        id: picture
        anchors.fill: parent
        sourceItem: face
        hideSource: true
        live: root.at === 0
        visible: false
    }

    // ── Ice
    Repeater {
        id: shards
        readonly property int cols: 10
        readonly property int rows: 6
        readonly property vector2d cell: Qt.vector2d(root.width / cols, root.height / rows)
        model: Theme.ryoku ? 0 : (cols + 2) * (rows + 2)
        delegate: ShaderEffect {
            id: shard
            required property int index
            readonly property vector2d full: root.full
            readonly property vector2d cell: shards.cell
            readonly property vector2d id: Qt.vector2d(shard.index % (shards.cols + 2) - 1, Math.floor(shard.index / (shards.cols + 2)) - 1)
            readonly property vector2d origin: Qt.vector2d(shard.x, shard.y)
            readonly property vector2d quad: Qt.vector2d(shard.width, shard.height)
            readonly property vector2d hit: root.hit
            readonly property real unit: root.unit
            readonly property real at: root.at
            readonly property color accent: Theme.rawAccent
            readonly property vector4d shift: Theme.shift
            readonly property var source: picture
            x: (shard.id.x - 0.75) * shards.cell.x
            y: (shard.id.y - 0.75) * shards.cell.y
            width: shards.cell.x * 2.5
            height: shards.cell.y * 2.5
            visible: !root.broken
            vertexShader: Qt.resolvedUrl("../shaders/lockshard.vert.qsb")
            fragmentShader: Qt.resolvedUrl("../shaders/lockshard.frag.qsb")
        }
    }
    ShaderEffect {
        anchors.fill: parent
        visible: !Theme.ryoku && !root.broken
        readonly property vector2d size: root.full
        readonly property vector2d hit: root.hit
        readonly property real unit: root.unit
        readonly property real at: root.at
        readonly property color accent: Theme.rawAccent
        readonly property vector4d shift: Theme.shift
        readonly property color gold: Theme.gold
        fragmentShader: Qt.resolvedUrl("../shaders/lockpart.frag.qsb")
    }

    // ── Steel
    ShaderEffect {
        id: katana
        width: 2400
        height: 576
        visible: false
        readonly property vector2d size: Qt.vector2d(width, height)
        readonly property color accent: Theme.rawAccent
        readonly property vector4d shift: Theme.shift
        readonly property color gold: Theme.gold
        fragmentShader: Theme.ryoku ? Qt.resolvedUrl("../shaders/katana.frag.qsb") : ""
    }
    ShaderEffectSource {
        id: katanaKept
        width: 2400
        height: 576
        visible: false
        live: false
        smooth: true
        sourceItem: Theme.ryoku ? katana : null
    }
    ShaderEffect {
        anchors.fill: parent
        visible: Theme.ryoku && !root.broken
        readonly property vector2d size: root.full
        readonly property vector2d hit: root.hit
        readonly property real unit: root.unit
        readonly property real at: root.at
        readonly property color accent: Theme.accent
        readonly property vector4d shift: Theme.shift
        readonly property color gold: Theme.gold
        readonly property var source: picture
        readonly property var blade: katanaKept
        fragmentShader: Qt.resolvedUrl("../shaders/lockslash.frag.qsb")
    }

    NameLogo {
        id: logo
        // There from the start, unseen: a shader's first frame is slow, and it
        // is better spent while the lock screen still covers all.
        visible: root.named
        opacity: logo.at > 0 ? 1 : 0.004
        anchors.horizontalCenter: parent.horizontalCenter
        y: root.height * 0.42 - height / 2
        width: root.width
        k: face.k * 1.35
        at: root.at - root.nameAt
        until: root.length - root.nameAt
    }
}
