import QtQuick
import "../common"
import "../services"

// Style B, "Banda de taburi": one full-width slate band with a double rule
// under it, as on the game's Terminal. Workspaces are tabs selected the WuWa
// way, usage sits in capsule pills, and a beam of light crosses the band now
// and then.
Item {
    id: bar

    property var screen: null
    readonly property real bandH: 46
    // The window title and the right group keep at least this far from the
    // clock, the same on both sides.
    readonly property real clockGap: 26
    readonly property real cy: bar.bandH / 2
    // Kept free for the landscape on each side of the clock.
    readonly property real skyRoom: Scenery.mode !== "sound" ? Math.max(0, Math.min(230, (bar.width - 1200) * 0.32)) : 0

    implicitHeight: Theme.barHeight

    BarSky {
        width: parent.width
        height: bar.bandH + 4
        look: "band"
        lineY: bar.cy
        ink: Theme.card
        inkTop: Math.max(0.72, Theme.glassAlpha + 0.2)
        gapL: Qt.vector2d(left.x, left.x + left.width)
        gapR: Qt.vector2d(right.x, right.x + right.width)
    }

    BarEnds {
        width: parent.width
        height: bar.bandH + 4
        from: left.x - 10
        to: right.x + right.width + 10
        box: land.box
        foot: height - 4
        land: land
    }

    Landscape {
        id: land
        joins: true
        y: 0
        width: parent.width
        height: bar.bandH + 4
        free: 1
        veil: 0
        gapL: Qt.vector2d(left.x - 12, left.x + left.width + 12)
        gapR: Qt.vector2d(right.x - 12, right.x + right.width + 12)
        box: Qt.vector2d(clock.x, clock.x + clock.width)
    }

    // A beam of light crossing the band now and then (about every 13.5 s,
    // 2.2 s across), on the ambient clock: an animator would draw the whole
    // bar at the screen's full rate while it crosses.
    Item {
        id: beamBox
        width: parent.width
        height: bar.bandH
        clip: true
        visible: Settings.o.lightSweep && Theme.k > 0
        readonly property bool moving: beamBox.visible && bar.visible && Theme.live && !ShellState.coveredOutputs.includes(bar.Screen.name)
        readonly property real u: beamBox.moving ? AmbientClock.flashAt(AmbientClock.t, 13.5, 2.2, 0.61) : -1
        onMovingChanged: AmbientClock.hold(beamBox, beamBox.moving)
        Component.onCompleted: AmbientClock.hold(beamBox, beamBox.moving)
        Component.onDestruction: AmbientClock.hold(beamBox, false)

        Rectangle {
            id: beam
            x: beamBox.u < 0 ? -120 : -120 + (bar.width + 180) * (0.5 - 0.5 * Math.cos(Math.PI * beamBox.u))
            visible: beamBox.u >= 0
            y: -40
            width: 46
            height: 130
            rotation: 22
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop {
                    position: 0
                    color: "transparent"
                }
                GradientStop {
                    position: 0.5
                    color: Qt.rgba(1, 1, 1, 0.09)
                }
                GradientStop {
                    position: 1
                    color: "transparent"
                }
            }

        }
    }

    StarButton {
        id: star
        x: 6
        y: bar.cy - height / 2
        screen: bar.screen
    }
    Workspaces {
        id: ws
        maxWidth: clock.x - bar.clockGap - x - Math.max(30, bar.skyRoom) - (Settings.o.barTitle ? 130 : 0)
        x: star.x + star.width + 4
        y: bar.cy - height / 2
        screen: bar.screen
        look: "tabs"
        markerY: bar.bandH + 1 - y
    }
    Rule {
        id: sep
        visible: title.visible
        vertical: true
        x: ws.x + ws.width + 10
        y: bar.cy - 12
        height: 24
        color: Theme.alpha(Theme.text1, 0.35)
    }
    WindowTitle {
        id: title
        x: sep.x + 14
        y: bar.cy - height / 2
        maxWidth: Math.min(Math.max(120, bar.width * 0.15), clock.x - bar.clockGap - title.x - Math.max(30, bar.skyRoom))
    }

    ClockEmblem {
        id: clock
        anchors.horizontalCenter: parent.horizontalCenter
        y: bar.cy - height / 2
        width: implicitWidth
        height: implicitHeight
        screen: bar.screen
        look: "row"
    }

    Status {
        id: status
        anchors.right: parent.right
        anchors.rightMargin: 8
        y: bar.cy - height / 2
        screen: bar.screen
        squeeze: fit.level
    }
    Stats {
        id: stats
        anchors.right: status.left
        anchors.rightMargin: 14
        y: bar.cy - height / 2
        screen: bar.screen
        look: "pills"
        squeeze: fit.level
    }
    BarFit {
        id: fit
        stats: stats
        status: status
        room: bar.width - 8 - (clock.x + clock.width + bar.clockGap) - bar.skyRoom
        lend: Math.max(0, bar.skyRoom - 44)
        between: 14
    }

    Gap {
        show: Scenery.wave
        id: left
        from: "right"
        x: (title.visible ? title.x + title.width : ws.x + ws.width) + 20
        y: 2
        width: Math.max(0, clock.x - 20 - x)
        height: bar.bandH - 4
        line: false
    }
    Gap {
        show: Scenery.wave
        id: right
        from: "left"
        x: clock.x + clock.width + 20
        y: 2
        width: Math.max(0, stats.x - 20 - x)
        height: bar.bandH - 4
        line: false
    }
}
