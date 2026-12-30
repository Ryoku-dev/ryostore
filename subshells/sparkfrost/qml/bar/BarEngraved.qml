import QtQuick
import "../common"
import "../services"

// The Ryoku edition's bar: a black plate engraved with a sea, line by line.
// By day a red sun rides the sea before the clock, by night the moon the one
// after it (SkyClock.qml); what plays swells the sea out from the clock,
// which stands in a bare box with marked corners. The button is Ryoku's 力.
Item {
    id: bar

    property var screen: null
    // How far the plate has been cut, 0..1.
    property real born: 1
    readonly property real bandH: 46
    readonly property real clockGap: 26
    readonly property real cy: bar.bandH / 2
    // Kept free on each side of the clock, for the sun and the moon.
    readonly property real skyRoom: Math.max(0, Math.min(230, (bar.width - 1200) * 0.32))

    implicitHeight: Theme.barHeight

    Landscape {
        id: land
        joins: true
        width: parent.width
        height: bar.bandH + 4
        gapL: Qt.vector2d(left.x, left.x + left.width)
        gapR: Qt.vector2d(right.x, right.x + right.width)
        box: Qt.vector2d(clock.x - 6, clock.x + clock.width + 6)
        born: bar.born
        accent: Theme.accent
        fire: Theme.accent
        ink: Theme.ryoku ? Theme.khaki : Theme.text2
    }
    Rectangle {
        visible: GraphicsInfo.api === GraphicsInfo.Software
        width: parent.width
        height: bar.bandH
        color: Theme.deepest
    }
    // Over the plate, which is not clear here.
    BarEnds {
        width: parent.width
        height: bar.bandH + 4
        from: left.x
        to: right.x + right.width
        box: land.box
        foot: bar.bandH
        land: land
    }
    MarkedBox {
        x: clock.x - 2
        y: 6
        width: clock.width + 4
        height: bar.bandH - 12
        lit: clock.open
    }

    RyokuButton {
        id: star
        x: 8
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
        vertical: true
        visible: title.visible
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
        ring: false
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

    // The free stretches, where the sea is at its strongest. The sky
    // fills them, up to the title or the workspaces; or both sides are as
    // wide as the narrower one (Settings → Bar), unless that has no room.
    readonly property real roomL: Math.max(0, clock.x - 10 - (title.visible ? title.x + title.width : ws.x + ws.width) - 14)
    readonly property real roomR: Math.max(0, stats.x - 14 - clock.x - clock.width - 10)
    readonly property real narrow: Math.min(bar.roomL, bar.roomR)
    readonly property bool even: !Settings.o.skyFill && bar.narrow >= 70
    property real wideL: bar.even ? bar.narrow : bar.roomL
    property real wideR: bar.even ? bar.narrow : bar.roomR
    component Glide: NumberAnimation {
        duration: 700
        easing.type: Easing.OutCubic
    }
    // Another title, another figure: the sky widens or narrows, it never jumps.
    Behavior on wideL {
        enabled: land.ready && Theme.live && bar.born >= 1
        Glide {}
    }
    Behavior on wideR {
        enabled: land.ready && Theme.live && bar.born >= 1
        Glide {}
    }
    Item {
        id: left
        x: clock.x - 10 - width
        width: bar.wideL
        height: bar.bandH

        Gap {
            anchors.fill: parent
            anchors.margins: 3
            from: "right"
            line: false
            show: Scenery.wave
        }
    }
    Item {
        id: right
        x: clock.x + clock.width + 10
        width: bar.wideR
        height: bar.bandH

        Gap {
            anchors.fill: parent
            anchors.margins: 3
            from: "left"
            line: false
            show: Scenery.wave
        }
    }
}
