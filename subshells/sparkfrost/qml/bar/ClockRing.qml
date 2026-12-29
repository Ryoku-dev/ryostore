import QtQuick
import "../common"
import "../services"

// The living crescents round the clock (clockring.frag): light flowing in
// the inner pair, sixty ticks that light up to the minute with a bead at
// it, a turning echo outside, and a ring that leaves on every beat.
ShaderEffect {
    id: root

    property real cy: root.height / 2
    property real a: 40
    property real h: 18
    property real minute: 0
    property bool lit: false
    property real hot: root.lit ? 1 : 0
    Behavior on hot {
        NumberAnimation {
            duration: Theme.t300
        }
    }

    readonly property vector2d size: Qt.vector2d(root.width, root.height)
    readonly property real bulge: 9
    readonly property real t: pulse.t
    readonly property real bass: Sound.bass * Sound.act
    readonly property real beat: Sound.beat
    readonly property color accent: Theme.rawAccent
    readonly property vector4d shift: Theme.shift
    readonly property color gold: Theme.gold

    readonly property real day: Theme.light ? 1 : 0
    fragmentShader: Qt.resolvedUrl("../shaders/clockring.frag.qsb")

    readonly property bool listening: pulse.on
    onListeningChanged: Sound.hold(root, root.listening, false)
    Component.onCompleted: Sound.hold(root, root.listening, false)
    Component.onDestruction: Sound.hold(root, false, false)

    Pulse {
        id: pulse
        anchors.fill: parent
    }
}
