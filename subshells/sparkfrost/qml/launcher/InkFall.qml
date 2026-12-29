import QtQuick
import "../common"
import "../services"

// How the launcher comes and goes (inkfall.frag): ink from the bar, or ice in
// the editions of ice, spreads into the plate and draws back up. Without
// `flowing` the plate only fades. `shows` is the plate's own opacity, `cut`
// how far its landscape has been drawn. It draws only while it moves.
Item {
    id: root

    property real areaWidth: 1920
    property real areaHeight: 1080
    property rect plateBox: Qt.rect(0, 0, 0, 0)
    property vector4d season: Qt.vector4d(0, 0, 0, 0)
    property bool flowing: true
    // "flow" is another way each time; else one of `ways`.
    property string want: "flow"
    readonly property var ways: ["run", "curtain", "sides", "strokes", "drops"]
    property int way: 0
    function choose() {
        const at = root.ways.indexOf(root.want), n = root.ways.length;
        // Kept outside: Ryoku unloads the launcher soon after it closes.
        root.way = at >= 0 ? at : (Apps.wayIn < 0 ? Math.floor(Math.random() * n) : (Apps.wayIn + 1 + Math.floor(Math.random() * (n - 1))) % n);
        Apps.wayIn = root.way;
    }
    signal landed

    // 0 gone, 1 there.
    property real p: 0
    property real cut: 1
    // Fixed for one coming or going, whatever the settings do meanwhile.
    property bool flows: true
    readonly property real shows: root.flows ? Math.max(0, Math.min(1, (root.p - 0.60) / 0.24)) : root.p
    readonly property real k: Theme.k * 100 / Math.max(25, Settings.o.launcherOpenSpeed)

    function come() {
        going.stop();
        coming.stop();
        root.flows = root.flowing;
        ink.seed = Math.random() * 40;
        root.choose();
        if (Theme.k <= 0) {
            root.p = 1;
            root.cut = 1;
            root.landed();
            return;
        }
        root.cut = 0;
        coming.start();
    }
    function leave() {
        coming.stop();
        if (Theme.k <= 0) {
            root.p = 0;
            return;
        }
        going.start();
    }

    // Held at one moment (for pictures of it).
    function stop() {
        coming.stop();
        going.stop();
    }
    function at(v) {
        root.p = v;
        root.cut = v;
    }

    SequentialAnimation {
        id: coming
        NumberAnimation {
            target: root
            property: "p"
            to: root.flows ? 0.55 : 0.1
            duration: Math.max(1, Math.round((root.flows ? 330 : 20) * root.k))
        }
        ScriptAction {
            script: root.landed()
        }
        ParallelAnimation {
            NumberAnimation {
                target: root
                property: "p"
                to: 1
                duration: Math.max(1, Math.round((root.flows ? 330 : 160) * root.k))
            }
            NumberAnimation {
                target: root
                property: "cut"
                to: 1
                duration: Math.max(1, Math.round(1100 * root.k))
                easing.type: Easing.OutCubic
            }
        }
    }
    NumberAnimation {
        id: going
        target: root
        property: "p"
        to: 0
        duration: Math.max(1, Theme.launcherLeaving)
        easing.type: Easing.InQuad
    }

    // Only as much of the screen as it can reach.
    ShaderEffect {
        id: ink
        z: -1
        readonly property real x0: Math.max(0, root.plateBox.x - 110)
        readonly property real y0: Math.min(Theme.barHeight - 4, root.plateBox.y - 8)
        x: x0
        y: y0
        width: Math.min(root.areaWidth, root.plateBox.x + root.plateBox.width + 110) - x0
        height: Math.min(root.areaHeight, root.plateBox.y + root.plateBox.height + 60) - y0
        visible: root.flows && root.p > 0.001 && root.p < 0.999
        readonly property vector2d size: Qt.vector2d(width, height)
        readonly property vector4d plate: Qt.vector4d(root.plateBox.x - x0, root.plateBox.y - y0, root.plateBox.width, root.plateBox.height)
        readonly property vector2d from: Qt.vector2d(root.areaWidth / 2 - x0, 0)
        readonly property real p: root.p
        readonly property real ice: Theme.ryoku ? 0 : 1
        property real seed: 1
        readonly property real way: root.way
        readonly property vector4d season: root.season
        readonly property color paper: Theme.deepest
        readonly property color ink: Theme.ryoku ? Theme.khaki : Theme.text1
        readonly property color accent: Theme.rawAccent
        readonly property vector4d shift: Theme.shift
        readonly property color fire: Theme.accent.hslHue > 0.2 && Theme.accent.hslHue < 0.88 ? Theme.warmGold : Theme.accent
        fragmentShader: Qt.resolvedUrl("../shaders/inkfall.frag.qsb")
    }
}
