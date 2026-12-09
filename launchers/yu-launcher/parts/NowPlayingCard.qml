import QtQuick
import Quickshell.Widgets
import shell.services
import "../styles"

// What is playing, with previous, play/pause and next. Design height: 204.
Surface {
    id: root

    property var look
    property bool live: false

    readonly property var player: MediaSource.present ? MediaSource.player : null
    readonly property bool playing: root.player !== null && root.player.isPlaying
    readonly property bool seekable: root.player !== null && !MediaSource.radio
        && root.player.lengthSupported && root.player.length > 0
    readonly property real progress: root.seekable
        ? Math.max(0, Math.min(1, root.player.position / root.player.length)) : 0

    function stamp(seconds) {
        const s = Math.max(0, Math.floor(seconds));
        return Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0");
    }

    implicitHeight: 204
    fill: root.look.galdr ? root.look.mix(root.look.surface, root.look.raised, 0.5) : root.look.raised

    // MPRIS does not push the position: ask while the card is on screen
    Timer {
        interval: 1000
        repeat: true
        triggeredOnStart: true
        running: root.live && root.playing
        onTriggered: root.player.positionChanged()
    }

    ClippingRectangle {
        id: cover
        x: 20; y: 20
        width: 72; height: 72
        radius: root.look.ink ? 20 : root.look.style.radius
        color: root.look.brutal ? root.look.surface : root.look.mix(root.look.surface, root.look.text, 0.1)
        Text {
            anchors.centerIn: parent
            text: "♪"
            color: root.look.muted
            font.family: root.look.serif
            font.pixelSize: 30
        }
        Image {
            anchors.fill: parent
            source: root.player ? root.player.trackArtUrl : ""
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            sourceSize.width: 144
        }
    }

    // which player the sound widgets show: a click goes to the next one
    Meta {
        objectName: "sourcePick"
        visible: MediaSource.several
        anchors { right: parent.right; rightMargin: 20 }
        y: 22
        width: Math.min(implicitWidth, 150)
        elide: Text.ElideRight
        look: root.look
        text: root.look.caps(MediaSource.automatic ? "Auto" : MediaSource.nameOf(MediaSource.player)) + "  ⇄"
        font.pixelSize: 10
        color: pick.containsMouse ? root.look.text : root.look.muted
        MouseArea {
            id: pick
            anchors.fill: parent
            anchors.margins: -8
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: MediaSource.cycle()
        }
    }

    Column {
        x: 108; y: 22
        width: parent.width - x - 20
        spacing: 4
        Meta {
            look: root.look
            text: root.player === null ? root.look.t("QUIET") : root.playing ? root.look.t("NOW PLAYING") : root.look.t("PAUSED")
            font.pixelSize: 10
            color: root.look.ink ? root.look.muted : root.look.accentText
        }
        Text {
            width: parent.width
            elide: Text.ElideRight
            textFormat: Text.PlainText
            text: root.player === null ? root.look.t("Nothing playing")
                : root.look.galdr ? root.player.trackTitle.toUpperCase() : root.player.trackTitle
            color: root.look.text
            font.family: root.look.galdr ? root.look.display : root.look.family
            font.weight: root.look.galdr ? Font.DemiBold : root.look.strongWeight
            font.pixelSize: root.look.galdr ? 22 : 17
        }
        T {
            width: parent.width
            elide: Text.ElideRight
            textFormat: Text.PlainText
            look: root.look
            text: root.player ? Theme.joinArtists(root.player.trackArtists, root.player.trackArtist) : ""
            color: root.look.muted
            font.pixelSize: 13
        }
    }

    Rectangle {
        id: track
        x: 20; y: 112
        width: parent.width - 40
        height: root.look.brutal ? 3 : root.look.galdr ? 2 : 1
        color: root.look.lineStrong
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width * root.progress
            height: Math.max(2, parent.height) + (root.look.ink ? 1 : 0)
            radius: root.look.ink ? 2 : 0
            color: root.look.ink ? root.look.text : root.look.accent
        }
        MouseArea {
            anchors.fill: parent
            anchors.margins: -8
            enabled: root.seekable && root.player.canSeek && root.player.positionSupported
            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: mouse => root.player.position = root.player.length
                * Math.max(0, Math.min(1, (mouse.x - 8) / track.width))
        }
    }
    Meta {
        x: 20; y: 122
        look: root.look
        text: root.seekable ? root.stamp(root.player.position) : MediaSource.radio ? root.look.t("LIVE") : ""
        font.pixelSize: 10
        font.letterSpacing: 0
    }
    Meta {
        anchors { right: track.right }
        y: 122
        look: root.look
        text: root.seekable ? root.stamp(root.player.length) : ""
        font.pixelSize: 10
        font.letterSpacing: 0
    }

    component Skip: Item {
        id: skip
        property bool forward: false
        property bool usable: false
        property color tone
        signal act()
        width: 34; height: 34
        opacity: usable ? 1 : 0.35
        Poly {
            anchors.centerIn: parent
            width: 14; height: 14
            d: skip.forward ? "M0 0 L11 7 L0 14 Z M12 0 L14 0 L14 14 L12 14 Z"
                : "M0 0 L2 0 L2 14 L0 14 Z M14 0 L3 7 L14 14 Z"
            fill: skip.tone
        }
        MouseArea { anchors.fill: parent; enabled: skip.usable; cursorShape: Qt.PointingHandCursor; onClicked: skip.act() }
    }

    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 150
        spacing: 22
        Skip {
            anchors.verticalCenter: parent.verticalCenter
            tone: root.look.text
            usable: root.player !== null && root.player.canGoPrevious
            onAct: root.player.previous()
        }
        Item {
            width: 44; height: 44
            opacity: root.player !== null && root.player.canTogglePlaying ? 1 : 0.35
            Surface {
                anchors.fill: parent
                radius: root.look.ink ? 22 : root.look.style.radius
                chamfer: root.look.galdr ? 10 : 0
                fill: root.look.controlFill
            }
            Poly {
                x: 15; y: 14
                width: 14; height: 16
                d: root.playing ? "M0 0 L5 0 L5 16 L0 16 Z M9 0 L14 0 L14 16 L9 16 Z" : "M1 0 L14 8 L1 16 Z"
                fill: root.look.controlInk
            }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: MediaSource.toggle() }
        }
        Skip {
            anchors.verticalCenter: parent.verticalCenter
            tone: root.look.text
            forward: true
            usable: root.player !== null && root.player.canGoNext
            onAct: root.player.next()
        }
    }
}
