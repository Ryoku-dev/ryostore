import QtQuick

// A level set by hand. Thin (under a pill's height): a hairline track that thickens under the hand, the accent run up
// to a round knob. A pill (the OSD): a capsule the accent fills, nothing drawn on its end. Also the shell's scrubber
// (part control.scrubber): `moved` follows the hand, `seekRequested` is where it let go.
Item {
    id: root

    property real value: 0
    property bool wheelEnabled: true
    property real from: 0
    property real to: 1
    property real stepSize: 0.05
    property bool knob: true
    property color fillColor: NihilStyle.accent
    property string name: ""
    // A thin track's thickness when the holder sets it (an OSD's meter); 0 keeps the hairline that thickens under the hand.
    property real weight: 0
    signal moved(real value)
    signal seekRequested(real value)

    readonly property real span: Math.max(0.0001, root.to - root.from)
    readonly property real share: NihilStyle.clamp((root.value - root.from) / root.span, 0, 1)
    property real _held: 0
    readonly property real shown: hand.pressed ? root._held : root.share
    readonly property bool pill: root.height >= NihilStyle.s(26)
    readonly property bool engaged: root.enabled && (hand.containsMouse || hand.pressed || root.activeFocus)
    readonly property bool hasKnob: !root.pill && root.knob
    readonly property real knobSize: Math.min(root.width, root.height, NihilStyle.s(hand.pressed ? 18 : 16))
    // Where the value runs: a knob stays whole inside the item, a pill's run keeps its round start.
    readonly property real lead: Math.min(root.width / 2, root.pill ? root.height / 2 : root.hasKnob ? (Math.min(root.height, NihilStyle.s(18)) + NihilStyle.s(2)) / 2 : 0)
    readonly property real lane: Math.max(1, root.width - root.lead * 2)
    readonly property real at: Math.max(root.lead, Math.min(root.width - root.lead, Math.round(root.lead + root.shown * root.lane)))
    readonly property real thickness: root.pill ? root.height : root.weight > 0 ? root.weight : NihilStyle.s(root.engaged ? 6 : 4)

    implicitWidth: NihilStyle.s(220)
    implicitHeight: NihilStyle.s(20)
    activeFocusOnTab: true
    Accessible.role: Accessible.Slider
    Accessible.name: root.name

    function snap(next: real): real {
        const stepped = root.stepSize > 0 ? Math.round((next - root.from) / root.stepSize) * root.stepSize + root.from : next
        return NihilStyle.clamp(Number(stepped.toFixed(4)), root.from, root.to)
    }
    function held(px: real): real {
        const share = NihilStyle.clamp((px - root.lead) / root.lane, 0, 1)
        const next = root.snap(root.from + share * root.span)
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

    Rectangle {
        id: track
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: root.thickness
        radius: Math.min(width, height) / 2
        color: root.pill ? NihilStyle.fillHover : Qt.alpha(NihilStyle.text, root.engaged ? 0.2 : 0.14)
        Behavior on height { NumberAnimation { duration: NihilStyle.durationShort; easing.type: Easing.OutCubic } }
    }
    // The run: from the start to the knob's centre, or for a pill to its end, never shorter than its own height.
    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: Math.max(0, Math.min(root.width, root.pill ? root.at + root.height / 2 : root.at))
        visible: root.shown > 0 && width > 0
        height: track.height
        radius: Math.min(width, height) / 2
        color: root.fillColor
        opacity: root.enabled ? 1 : 0.5
    }
    // The knob: paper on dark, white with a hairline on light, a soft shade under it.
    Rectangle {
        visible: root.hasKnob
        x: Math.max(0, Math.min(root.width - width, root.at - width / 2))
        y: Math.max(0, Math.min(root.height - height, Math.round((root.height - height) / 2) + NihilStyle.s(1)))
        width: Math.min(root.width, root.height, root.knobSize + NihilStyle.s(2))
        height: width
        radius: width / 2
        color: Qt.alpha("#000000", NihilStyle.dark ? 0.35 : 0.14)
    }
    Rectangle {
        visible: root.hasKnob
        x: Math.max(0, Math.min(root.width - width, root.at - width / 2))
        y: Math.round((root.height - height) / 2)
        width: root.knobSize
        height: width
        radius: width / 2
        color: NihilStyle.dark ? "#F5F6F8" : "#FFFFFF"
        border.width: NihilStyle.dark ? 0 : 1
        border.color: Qt.alpha("#000000", 0.14)
        Behavior on width { NumberAnimation { duration: NihilStyle.durationShort; easing.type: Easing.OutCubic } }
    }

    MouseArea {
        id: hand
        anchors.fill: parent
        anchors.topMargin: -NihilStyle.s(6)
        anchors.bottomMargin: -NihilStyle.s(6)
        hoverEnabled: root.enabled
        cursorShape: Qt.PointingHandCursor
        property real last: 0
        onPressed: event => hand.last = root.held(event.x)
        onPositionChanged: event => { if (hand.pressed) hand.last = root.held(event.x) }
        onReleased: root.seekRequested(hand.last)
        onWheel: event => {
            if (!root.wheelEnabled) { event.accepted = false; return }
            const delta = event.angleDelta.y || event.pixelDelta.y
            if (delta !== 0) root.nudge(delta > 0 ? 1 : -1)
        }
    }
    NFocusRing { round: height / 2 }
}
