import QtQuick
import "../common"
import "../services"

// The bar's living ground (barsky.frag): a strip of night sky, threads of
// light between the groups and the clock, and the scale on the edge.
// Settings → Bar: `barSky` for the sky, `barThreads` for the threads.
ShaderEffect {
    id: root

    property string look: "line"
    property real lineY: 22
    property vector2d gapL: Qt.vector2d(0, 0)
    property vector2d gapR: Qt.vector2d(0, 0)
    property real inkTop: 0.7
    property real inkMid: 0.4
    property color ink: Theme.deepest

    readonly property vector2d size: Qt.vector2d(root.width, root.height)
    readonly property real t: pulse.t
    readonly property real style: root.look === "band" ? 1 : (root.look === "shards" ? 2 : 0)
    readonly property real stars: Settings.o.barSky / 100
    // A step back while a panel is open, as the sound does.
    property real threads: Settings.o.barThreads / 100 * (1 - Scenery.land) * (ShellState.openPanel !== "" ? 0.45 : 1)
    Behavior on threads {
        NumberAnimation {
            duration: Theme.t300
        }
    }
    readonly property real bass: Sound.bass * Sound.act
    readonly property real beat: Sound.beat
    readonly property color accent: Theme.rawAccent
    readonly property vector4d shift: Theme.shift
    readonly property color gold: Theme.gold

    fragmentShader: Qt.resolvedUrl("../shaders/barsky.frag.qsb")

    readonly property bool listening: pulse.on
    onListeningChanged: Sound.hold(root, root.listening, false)
    Component.onCompleted: Sound.hold(root, root.listening, false)
    Component.onDestruction: Sound.hold(root, false, false)

    Pulse {
        id: pulse
        anchors.fill: parent
        want: Settings.o.barSky > 0 || Settings.o.barThreads > 0
    }
}
