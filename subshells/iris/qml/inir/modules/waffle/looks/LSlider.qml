import QtQuick

Item {
    id: root

    property real value: 0
    property real from: 0
    property real to: 1
    property real stepSize: 0.01
    property bool knob: true
    property color fillColor: Lattice.accent
    property string name: ""
    signal moved(real value)
    signal seekRequested(real value)

    readonly property real span: Math.max(0.0001, root.to - root.from)
    readonly property real share: Lattice.clamp((root.value - root.from) / root.span, 0, 1)
    property real _held: 0
    readonly property real shown: pointer.pressed ? root._held : root.share
    readonly property real thumb: Lattice.s(20)
    readonly property real lead: root.knob ? root.thumb / 2 : 0
    readonly property real lane: Math.max(1, root.width - root.lead * 2)
    readonly property real at: Math.round(root.lead + root.shown * root.lane)

    implicitWidth: Lattice.s(200)
    implicitHeight: Lattice.s(32)
    activeFocusOnTab: root.enabled
    Accessible.role: Accessible.Slider
    Accessible.name: root.name

    function snap(next: real): real {
        const stepped = root.stepSize > 0 ? Math.round((next - root.from) / root.stepSize) * root.stepSize + root.from : next
        return Lattice.clamp(Number(stepped.toFixed(4)), root.from, root.to)
    }
    function hold(px: real): real {
        const next = root.snap(root.from + Lattice.clamp((px - root.lead) / root.lane, 0, 1) * root.span)
        root._held = (next - root.from) / root.span
        root.moved(next)
        return next
    }
    function nudge(steps: int): void {
        const next = root.snap(root.value + steps * (root.stepSize > 0 ? root.stepSize : root.span / 20))
        root.moved(next)
        root.seekRequested(next)
    }
    Keys.onLeftPressed: root.nudge(-1)
    Keys.onDownPressed: root.nudge(-1)
    Keys.onRightPressed: root.nudge(1)
    Keys.onUpPressed: root.nudge(1)
    Keys.onPressed: event => {
        if (event.key === Qt.Key_PageUp) root.nudge(10)
        else if (event.key === Qt.Key_PageDown) root.nudge(-10)
        else if (event.key === Qt.Key_Home) { root.moved(root.from); root.seekRequested(root.from) }
        else if (event.key === Qt.Key_End) { root.moved(root.to); root.seekRequested(root.to) }
        else return
        event.accepted = true
    }

    Rectangle {
        x: root.lead
        width: root.lane
        anchors.verticalCenter: parent.verticalCenter
        height: Lattice.s(4)
        radius: height / 2
        color: Lattice.track
    }
    LFill {
        x: root.lead
        width: Math.max(0, root.at - root.lead)
        anchors.verticalCenter: parent.verticalCenter
        height: Lattice.s(4)
        tone: root.enabled ? root.fillColor : Lattice.textDisabled
    }
    Rectangle {
        visible: root.knob
        x: root.at - width / 2
        anchors.verticalCenter: parent.verticalCenter
        width: root.thumb
        height: width
        radius: width / 2
        color: Lattice.neutral(Lattice.dark ? 0.27 : 1, 1)
        border.width: 1
        border.color: Lattice.strokeControl

        Rectangle {
            anchors.centerIn: parent
            width: pointer.pressed ? Lattice.s(10) : pointer.hovered || root.activeFocus ? Lattice.s(14) : Lattice.s(12)
            height: width
            radius: width / 2
            color: root.enabled ? root.fillColor : Lattice.textDisabled
            Behavior on width { NumberAnimation { duration: Lattice.quick; easing.type: Easing.OutCubic } }
        }
    }

    LPointer {
        id: pointer
        anchors.fill: parent
        enabled: root.enabled
        cursorShape: Qt.PointingHandCursor
        preventStealing: true
        property real last: 0
        onPressed: event => pointer.last = root.hold(event.x)
        onPositionChanged: event => { if (pointer.pressed) pointer.last = root.hold(event.x) }
        onReleased: root.seekRequested(pointer.last)
        onWheel: event => root.nudge(event.angleDelta.y > 0 ? 1 : -1)
    }

    LFocusRing { round: root.height / 2 }
}
