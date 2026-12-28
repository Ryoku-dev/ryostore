import QtQuick

// How far a surface has come out (`value`, 0 to 1) and how far its words have (`content`), and what NihilStyle's opening
// makes of it: the body comes on NihilStyle's fold curve in durationEmerge and leaves in the shorter durationRecede.
// Under "unfold" the words arrive a beat after the body; otherwise they come with it. Both leave before it. Turned
// half-way, it goes back from where it stands, in the share of the time the rest of the way takes. With no motion, or
// the opening "none", it jumps.
Item {
    id: root

    property bool open: false
    property real value: 0
    property real content: 0
    // A pane that rolls out of the bar under "unfold" (the dashboard); any other pane rises then.
    property bool rolls: false
    // The size a rising pane starts from.
    property real from: 0.96
    // Still on screen: open, or on its way out.
    readonly property bool shown: root.open || root.value > 0

    readonly property string style: NihilStyle.opening === "unfold" && !root.rolls ? "rise" : NihilStyle.opening
    // How much of a rolling pane shows along its axis.
    readonly property real reach: root.style === "unfold" ? root.value : 1
    readonly property real fade: root.style === "unfold" ? 1 : Math.min(1, root.value / 0.6)
    readonly property real grow: root.style === "rise" ? 1 - (1 - root.from) * NihilStyle.travel * (1 - root.value) : 1
    // How far a rising pane still stands back towards where it comes from.
    readonly property real lift: root.style === "rise" ? NihilStyle.s(10) * NihilStyle.travel * (1 - root.value) : 0
    // The compositor's blur cannot fade: under a rolling pane it grows with the glass; under one that rises or fades it
    // comes once the glass mostly covers it, and leaves first.
    readonly property bool blurs: root.style === "unfold" ? root.value > 0.005 : root.open && root.value > 0.5

    visible: false
    width: 0
    height: 0

    function go(): void {
        const to = root.open ? 1 : 0
        run.stop()
        const left = Math.abs(to - root.value)
        if (NihilStyle.motion <= 0 || NihilStyle.opening === "none" || left <= 0) {
            root.value = to
            root.content = to
            return
        }
        const time = Math.max(1, Math.round((root.open ? NihilStyle.durationEmerge : NihilStyle.durationRecede) * left))
        const late = root.open && root.style === "unfold"
        body.to = to
        body.duration = time
        words.to = to
        wait.duration = late ? Math.round(time * 0.18) : 0
        words.duration = Math.max(1, Math.round(time * (late ? 0.4 : root.open ? 0.5 : 0.35)))
        run.start()
    }
    onOpenChanged: root.go()
    Component.onCompleted: root.go()

    ParallelAnimation {
        id: run
        NumberAnimation {
            id: body
            target: root
            property: "value"
            easing.type: Easing.BezierSpline
            easing.bezierCurve: NihilStyle.curveFold
        }
        SequentialAnimation {
            PauseAnimation { id: wait }
            NumberAnimation { id: words; target: root; property: "content"; easing.type: Easing.OutCubic }
        }
    }
}
