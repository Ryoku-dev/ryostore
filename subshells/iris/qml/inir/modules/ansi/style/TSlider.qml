import QtQuick

// A gauge a hand moves: drag, wheel (Ctrl for the smallest step), or the arrows once the keys are on it. `moved` comes at
// every step and `seekRequested` where it comes to rest.
Item {
    id: root

    property real value: 0
    property real from: 0
    property real to: 1
    property real stepSize: 0.05
    property real notch: 0          // how far a notch of the wheel goes; 0 works it out
    property bool wheelEnabled: true
    property bool focusable: true
    property string name: ""
    property color fillColor: Tui.gaugeTone
    property bool lit: root.activeFocus
    property bool knob: false       // asked for by shared sheets; a gauge has none
    signal moved(real value)
    signal seekRequested(real value)

    readonly property real span: Math.max(0.0001, root.to - root.from)
    property real _held: 0
    // Where it stands, the hand's place while it is moving.
    readonly property real shown: hand.pressed || rest.running ? root._held : root.value
    readonly property real share: Tui.clamp((root.shown - root.from) / root.span, 0, 1)

    implicitWidth: Tui.cw * 16
    implicitHeight: Tui.ch
    activeFocusOnTab: activeFocus || root.enabled && root.focusable
    opacity: root.enabled ? 1 : 0.5
    Accessible.role: Accessible.Slider
    Accessible.name: root.name

    function snap(share: real): real {
        const raw = root.from + Tui.clamp(share, 0, 1) * root.span
        const next = root.stepSize > 0 ? root.from + Math.round((raw - root.from) / root.stepSize) * root.stepSize : raw
        return Math.min(root.to, Math.max(root.from, Number(next.toFixed(6))))
    }
    function go(by: real): void {
        root._held = root.snap(root.share + by / root.span)
        rest.restart()
        root.moved(root._held)
    }
    function nudge(by: int): void { root.go(by * (root.stepSize > 0 ? root.stepSize : root.span / 20)) }
    Timer { id: rest; interval: 260; onTriggered: root.seekRequested(root._held) }
    Keys.onLeftPressed: root.nudge(-1)
    Keys.onRightPressed: root.nudge(1)

    TGauge {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        value: root.share
        tone: hand.containsMouse || hand.pressed || root.lit ? Qt.lighter(root.fillColor, Tui.dark ? 1.12 : 0.9) : root.fillColor
    }
    MouseArea {
        id: hand
        anchors.fill: parent
        hoverEnabled: true
        preventStealing: true
        cursorShape: Qt.PointingHandCursor
        function take(x: real): void {
            root._held = root.snap(x / Math.max(1, root.width))
            root.moved(root._held)
        }
        onPressed: mouse => { rest.stop(); take(mouse.x) }
        onPositionChanged: mouse => { if (pressed) take(mouse.x) }
        onReleased: root.seekRequested(root._held)
    }
    TWheel {
        enabled: root.wheelEnabled
        // Forty notches from end to end at most, in whole steps.
        readonly property real stride: root.notch > 0 ? root.notch : root.stepSize <= 0 ? root.span / 20 : Math.max(1, Math.round(root.span / 40 / root.stepSize)) * root.stepSize
        onTurned: (by, fine) => root.go(by * (fine && root.stepSize > 0 ? root.stepSize : stride))
    }
}
