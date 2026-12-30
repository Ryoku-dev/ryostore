import QtQuick
import "../common"
import "../services"

// Style A, "Linia de rezonanță": no boxes. The world darkens towards the top
// edge; one hairline runs across the screen, broken by the content and ending
// in dots. Workspaces are stars on it, the clock an emblem between two
// crescents, and the sound lives on the line between the groups.
Item {
    id: bar

    property var screen: null
    readonly property real lineY: 22
    // The window title and the right group keep at least this far from the
    // clock, the same on both sides.
    readonly property real clockGap: 26
    // Kept free for the landscape on each side of the clock.
    readonly property real skyRoom: Scenery.mode !== "sound" ? Math.max(0, Math.min(230, (bar.width - 1200) * 0.32)) : 0

    implicitHeight: Theme.barHeight

    BarSky {
        anchors.fill: parent
        lineY: bar.lineY + 0.5
        inkTop: Math.max(0.6, Theme.glassAlpha + 0.26)
        inkMid: Math.max(0.36, Theme.glassAlpha * 0.8)
        gapL: Qt.vector2d(left.x, left.x + left.width)
        gapR: Qt.vector2d(right.x, right.x + right.width)
    }

    BarEnds {
        width: parent.width
        height: bar.height
        from: left.x - 6
        to: right.x + right.width + 6
        box: land.box
        foot: height - 4
        land: land
    }

    Landscape {
        id: land
        joins: true
        y: 0
        width: parent.width
        height: bar.height
        free: 1
        veil: 0
        gapL: Qt.vector2d(left.x, left.x + left.width - 10)
        gapR: Qt.vector2d(right.x + 10, right.x + right.width)
        box: Qt.vector2d(clock.x, clock.x + clock.width)
    }

    StarButton {
        id: star
        x: 8
        y: bar.lineY - height / 2
        screen: bar.screen
    }
    Workspaces {
        id: ws
        maxWidth: clock.x - bar.clockGap - x - Math.max(30, bar.skyRoom) - (Settings.o.barTitle ? 130 : 0)
        x: star.x + star.width + 4
        y: bar.lineY - ws.lineY
        screen: bar.screen
        look: "stars"
    }
    WindowTitle {
        id: title
        x: ws.x + ws.width + 12
        y: bar.lineY - height / 2
        maxWidth: Math.min(Math.max(120, bar.width * 0.15), clock.x - bar.clockGap - title.x - Math.max(30, bar.skyRoom))
    }

    ClockEmblem {
        id: clock
        anchors.horizontalCenter: parent.horizontalCenter
        y: 0
        width: implicitWidth
        height: bar.height
        lineY: bar.lineY
        screen: bar.screen
        look: "emblem"
    }

    Status {
        id: status
        anchors.right: parent.right
        anchors.rightMargin: 10
        y: bar.lineY - height / 2
        screen: bar.screen
        squeeze: fit.level
    }
    Stats {
        id: stats
        anchors.right: status.left
        anchors.rightMargin: 16
        y: bar.lineY - height / 2
        screen: bar.screen
        look: "ruler"
        squeeze: fit.level
    }
    BarFit {
        id: fit
        stats: stats
        status: status
        room: bar.width - 10 - (clock.x + clock.width + bar.clockGap) - bar.skyRoom
        lend: Math.max(0, bar.skyRoom - 44)
        between: 16
    }

    Gap {
        show: Scenery.wave
        id: left
        from: "right"
        line: false
        x: (title.visible ? title.x + title.width : ws.x + ws.width) + 16
        width: Math.max(0, clock.x + 6 - x)
        height: bar.height
        lineY: bar.lineY
    }
    Gap {
        show: Scenery.wave
        id: right
        from: "left"
        line: false
        x: clock.x + clock.width - 6
        width: Math.max(0, stats.x - 14 - x)
        height: bar.height
        lineY: bar.lineY
    }

    // Corner furniture
    Row {
        visible: !Settings.o.barIce && land.join < 0.5
        anchors.right: parent.right
        anchors.rightMargin: 14
        y: bar.height - 12
        spacing: 8

        Txt {
            anchors.verticalCenter: parent.verticalCenter
            text: "SPARKFROST"
            mono: true
            font.pixelSize: 8
            font.letterSpacing: 1.6
            color: Theme.alpha(Theme.text1, 0.36)
        }
        Barcode {
            anchors.verticalCenter: parent.verticalCenter
            barHeight: 7
        }
    }
}
