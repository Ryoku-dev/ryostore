import QtQuick
import QtQuick.Window
import "../common"

// What stands behind the lock screen, in the edition's own hand: a frozen
// lake under the aurora (lockspark.frag), or a bay before the red sun
// (lockryoku.frag). The land is painted (assets/lock, made by tools/art) and
// comes in layers, so that what shines and moves can light it. Its clock is
// the wall's, so the copy the shell takes apart after unlocking
// (desktop/Welcome.qml) shows the very same moment.
Item {
    id: root

    property point aim: Qt.point(0, 0)
    property date now: new Date()
    // Px of one unit, and where the clock's middle is.
    property real unit: 1080
    property vector2d centre: Qt.vector2d(root.width / 2, root.height * 0.4)
    property real grown: 1
    property real bad: 0
    property real busy: 0
    property bool want: true
    property real drive: -1

    // The light of a key needs the clock to go out again.
    function typed() {
        if (!Theme.live)
            return;
        root.keyAt = root.t;
        keyGone.restart();
    }
    Timer {
        id: keyGone
        interval: 2000
        onTriggered: root.keyAt = -1
    }

    property real keyAt: -1
    property real own: Date.now() / 1000 % 3600
    readonly property real t: root.drive >= 0 ? root.drive : root.own
    readonly property bool ice: !Theme.ryoku
    // The horizon, from the top.
    readonly property real line: root.ice ? 0.735 : 0.76

    // ── The painting: 21 to 9, and every screen shows the part it has room for
    readonly property real wideness: 5120 / 2194
    readonly property real shape: root.width / Math.max(1, root.height)
    readonly property vector4d art: root.shape <= root.wideness ? Qt.vector4d(0.5 - 0.5 * root.shape / root.wideness, 0, root.shape / root.wideness, 1) : Qt.vector4d(0, root.line * (1 - root.wideness / root.shape), 1, root.wideness / root.shape)
    readonly property bool come: root.ice ? one.done && two.done && three.done : one.done && two.done && four.done && five.done && six.done && seven.done && heap.status === Image.Ready
    property real shown: root.come ? 1 : 0
    Behavior on shown {
        enabled: root.want
        NumberAnimation {
            duration: Theme.t500
            easing.type: Easing.OutCubic
        }
    }
    component Layer: Image {
        id: layer
        property string file: ""
        // Its height against the whole painting's.
        property real part: 1
        readonly property bool done: layer.status === Image.Ready
        anchors.fill: parent
        visible: false
        asynchronous: true
        cache: false
        // As large as the screen needs it, no more.
        sourceSize.height: Math.max(8, Math.ceil(root.height * Math.max(1, root.shape / root.wideness) * Screen.devicePixelRatio * layer.part))
        source: layer.file !== "" && root.height > 8 ? Qt.resolvedUrl("../assets/lock/" + layer.file) : ""
    }
    Layer {
        id: one
        file: root.ice ? "frost-land.jpg" : "ryoku-land.jpg"
    }
    Layer {
        id: two
        file: root.ice ? "frost-mask.jpg" : "ryoku-mask.jpg"
    }
    Layer {
        id: three
        part: 0.5
        file: root.ice ? "frost-light.jpg" : ""
    }
    Layer {
        id: four
        part: 0.12
        file: root.ice ? "" : "ryoku-sea.jpg"
    }
    Layer {
        id: five
        part: 0.12
        file: root.ice ? "" : "ryoku-seamask.jpg"
    }
    Layer {
        id: six
        part: 0.5
        file: root.ice ? "" : "ryoku-bough.jpg"
    }
    Layer {
        id: seven
        part: 0.5
        file: root.ice ? "" : "ryoku-boughmask.jpg"
    }
    Image {
        id: heap
        visible: false
        asynchronous: true
        cache: false
        source: root.ice ? "" : Qt.resolvedUrl("../assets/lock/ryoku-clouds.jpg")
    }
    Image {
        id: loose
        visible: false
        mipmap: true
        source: root.ice ? "" : Qt.resolvedUrl("../assets/lock/ryoku-leaves.png")
    }

    Behavior on aim {
        PropertyAnimation {
            duration: Theme.t500 * 2
            easing.type: Easing.OutCubic
        }
    }

    // Sixty steps a second, whatever the screen's own rate; none at rest.
    FrameAnimation {
        property real last: 0
        running: root.want && root.visible && Theme.live && root.Window.visibility !== Window.Hidden
        onTriggered: {
            const t = Date.now() / 1000 % 3600;
            if (Math.abs(t - last) < 0.0145)
                return;
            last = t;
            root.own = t;
            root.watch(t);
        }
    }

    // A card that cannot keep up draws the scene smaller, a step at a time;
    // letters and buttons stay sharp. When a step does not help (a screen of
    // thirty pictures a second), it is taken back and that is the end of it.
    property real fineness: 1
    property var pace: ({
            since: 0,
            count: 0,
            before: 0,
            done: false
        })
    function watch(t) {
        const p = root.pace;
        if (p.done || !root.come || root.grown < 1)
            return;
        // The first moments, and the hour's turn, tell nothing.
        if (p.since === 0 || p.since - t > 2) {
            p.since = t + 1;
            p.count = 0;
            return;
        }
        if (t < p.since || (++p.count < 90 && t - p.since < 3))
            return;
        const each = (t - p.since) / p.count;
        if (p.before > 0 && each > p.before * 0.88) {
            root.fineness = Math.min(1, root.fineness / 0.7);
            p.done = true;
        } else if (each > 0.021 && root.fineness > 0.6) {
            p.before = each;
            root.fineness *= 0.7;
        } else {
            p.done = true;
        }
        p.since = 0;
    }

    // ── The aurora, small
    ShaderEffect {
        id: veil
        width: 640
        height: 320
        visible: false
        readonly property real wide: root.width / Math.max(1, root.height * root.line) * 0.75
        // It drifts: thirty times a second is as smooth as sixty, at half the work.
        readonly property real t: Math.floor(root.t * 30) / 30
        readonly property real grown: root.grown
        readonly property real bad: root.bad
        readonly property color accent: Theme.rawAccent
        readonly property vector4d place: Qt.vector4d(-root.centre.x / root.unit, -root.centre.y / root.unit, root.width / root.unit, root.height * root.line / root.unit)
        fragmentShader: root.ice ? Qt.resolvedUrl("../shaders/lockaurora.frag.qsb") : ""
    }
    ShaderEffectSource {
        id: veilKept
        width: 640
        height: 320
        visible: false
        smooth: true
        sourceItem: root.ice ? veil : null
    }

    ShaderEffect {
        anchors.fill: parent
        readonly property vector2d size: Qt.vector2d(root.width, root.height)
        readonly property vector2d centre: root.centre
        readonly property real unit: root.unit
        readonly property vector2d look: Qt.vector2d(root.aim.x, root.aim.y)
        readonly property real t: root.t
        readonly property real grown: root.grown
        readonly property real key: root.keyAt < 0 ? 9 : Math.min(9, (root.t - root.keyAt + 3600) % 3600)
        readonly property real bad: root.bad
        readonly property real busy: root.busy
        readonly property real minute: root.now.getMinutes()
        readonly property color accent: Theme.rawAccent
        readonly property vector4d shift: Theme.shift
        readonly property color gold: Theme.gold
        readonly property color deep: Theme.deepest
        readonly property real line: root.line
        readonly property vector4d art: root.art
        readonly property real shown: root.shown
        readonly property var land: one
        readonly property var mask: two
        readonly property var light: three
        readonly property var veil: veilKept
        readonly property var sea: four
        readonly property var seamask: five
        readonly property var bough: six
        readonly property var boughmask: seven
        readonly property var leaves: loose
        readonly property var clouds: heap
        layer.enabled: root.fineness < 0.99
        layer.smooth: true
        layer.textureSize: Qt.size(Math.ceil(root.width * Screen.devicePixelRatio * root.fineness), Math.ceil(root.height * Screen.devicePixelRatio * root.fineness))
        fragmentShader: Qt.resolvedUrl(root.ice ? "../shaders/lockspark.frag.qsb" : "../shaders/lockryoku.frag.qsb")
    }
}
