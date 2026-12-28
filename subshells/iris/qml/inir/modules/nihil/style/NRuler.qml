import QtQuick
import Quickshell
import inir.modules.nihil.style

// A level as a ruler: the dial's ticks laid along a line, lit up to the level, the needle where it stands. Ticks rise
// under the pointer. `moved` follows the hand, `seekRequested` is where it let go. With no `handled` it only shows.
Item {
    id: root

    property real value: 0
    property real from: 0
    property real to: 1
    property real stepSize: 0.02
    property bool handled: true
    property string name: ""
    property color fillColor: NihilStyle.accent
    // Room from one tick to the next: whole pixels, so every tick is drawn alike.
    property real pitch: NihilStyle.s(5)
    signal moved(real value)
    signal seekRequested(real value)

    readonly property real span: Math.max(0.0001, root.to - root.from)
    property real _held: 0
    readonly property real share: NihilStyle.clamp((root.value - root.from) / root.span, 0, 1)
    readonly property real shown: hand.pressed ? root._held : root.share
    readonly property real lead: NihilStyle.s(2)
    // Ticks come in fives, so the ruler starts and ends on a tall one.
    readonly property int ticks: Math.max(5, Math.floor((root.width - root.lead * 2) / root.pitch / 5) * 5)
    readonly property real gap: root.ticks * root.pitch > root.width - root.lead * 2 ? (root.width - root.lead * 2) / root.ticks
        : Math.max(root.pitch, Math.floor((root.width - root.lead * 2) / root.ticks * 2) / 2)
    readonly property real lane: root.ticks * root.gap

    implicitWidth: NihilStyle.s(220)
    implicitHeight: NihilStyle.s(20)
    activeFocusOnTab: activeFocus || root.handled && root.enabled
    Accessible.role: root.handled ? Accessible.Slider : Accessible.ProgressBar
    Accessible.name: root.name

    function snap(next: real): real {
        const stepped = root.stepSize > 0 ? Math.round((next - root.from) / root.stepSize) * root.stepSize + root.from : next
        return NihilStyle.clamp(Number(stepped.toFixed(4)), root.from, root.to)
    }
    function held(px: real): real {
        const next = root.snap(root.from + NihilStyle.clamp((px - root.lead) / root.lane, 0, 1) * root.span)
        root._held = (next - root.from) / root.span
        root.moved(next)
        return next
    }
    function nudge(steps: int): void {
        const next = root.snap(root.value + steps * (root.stepSize > 0 ? root.stepSize : root.span / 20))
        root.moved(next)
        root.seekRequested(next)
    }
    Keys.onLeftPressed: if (root.handled) root.nudge(-1)
    Keys.onDownPressed: if (root.handled) root.nudge(-1)
    Keys.onRightPressed: if (root.handled) root.nudge(1)
    Keys.onUpPressed: if (root.handled) root.nudge(1)

    ShaderEffect {
        anchors.fill: parent
        readonly property size box: Qt.size(width, height)
        readonly property real level: root.shown
        readonly property real ticks: root.ticks
        readonly property real gap: root.gap
        readonly property real lead: root.lead
        property real pointer: hand.pressed ? root.lead + root.shown * root.lane : hand.mouseX
        property real lift: hand.containsMouse || hand.pressed || root.activeFocus ? 1 : 0
        readonly property real needle: root.handled ? 1 : 0
        readonly property real unit: Math.max(0.5, NihilStyle.scale * 0.55)
        readonly property real px: 1 / Math.max(1, root.QsWindow.window?.devicePixelRatio ?? 1)
        readonly property color tickColor: Qt.alpha(NihilStyle.text, 0.24)
        readonly property color fillColor: Qt.alpha(root.fillColor, root.enabled ? 1 : 0.5)
        fragmentShader: Qt.resolvedUrl("ruler.frag.qsb")
        Behavior on lift { NumberAnimation { duration: NihilStyle.durationShort; easing.type: Easing.OutCubic } }
    }

    MouseArea {
        id: hand
        anchors.fill: parent
        anchors.topMargin: -NihilStyle.s(6)
        anchors.bottomMargin: -NihilStyle.s(6)
        enabled: root.handled
        hoverEnabled: root.handled && root.enabled
        cursorShape: Qt.PointingHandCursor
        property real last: 0
        onPressed: event => hand.last = root.held(event.x)
        onPositionChanged: event => { if (hand.pressed) hand.last = root.held(event.x) }
        onReleased: root.seekRequested(hand.last)
        onWheel: event => root.nudge((event.angleDelta.y > 0 ? 1 : -1) * 2)
    }
    NFocusRing { round: NihilStyle.r(6); gap: NihilStyle.s(4) }
}
