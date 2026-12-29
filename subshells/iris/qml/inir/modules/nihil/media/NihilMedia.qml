pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import Quickshell.Services.Mpris
import inir
import inir.modules.common
import inir.modules.common.glyph
import inir.modules.common.widgets
import inir.services
import inir.modules.nihil.style

// Media: what plays. The cover stands on a glow of its own colours, with the title, the timeline, the keys, the sound and
// the players there are to switch between. A panel of its own puts the cover beside the title; the dashboard sets it large
// beside the rest.
FocusScope {
    id: root

    property var screen: null
    property bool open: false
    property bool slim: false

    readonly property bool narrow: root.slim || root.width < NihilStyle.s(600)
    readonly property real idealWidth: NihilStyle.s(348)
    readonly property real idealHeight: root.player ? about.implicitHeight + root.pad * 2 + (root.narrow ? cover.height + NihilStyle.s(16) : 0)
        : NihilStyle.s(176)

    readonly property var player: MprisController.activePlayer
    readonly property var players: MprisController.displayPlayers.length > 0 ? MprisController.displayPlayers : MprisController.players
    readonly property real length: MprisController.lengthOf(root.player)
    property real position: 0
    readonly property string art: MprisController.artUrlOf(root.player) || (root.player?.trackArtUrl ?? "")
    readonly property real pad: NihilStyle.s(root.narrow ? 16 : 24)


    function clock(seconds: real): string {
        const s = Math.max(0, Math.floor(seconds))
        const h = Math.floor(s / 3600), m = Math.floor((s % 3600) / 60), r = s % 60
        return (h > 0 ? h + ":" + String(m).padStart(2, "0") : m) + ":" + String(r).padStart(2, "0")
    }
    // The position is read only while the page is open and something plays.
    Timer {
        running: root.open && (root.player?.isPlaying ?? false)
        interval: 500
        repeat: true
        triggeredOnStart: true
        onTriggered: root.position = MprisController.positionOf(root.player)
    }
    onPlayerChanged: root.position = MprisController.positionOf(root.player)

    Keys.onSpacePressed: root.player?.togglePlaying()
    Keys.onLeftPressed: if (root.player?.canSeek) MprisController.seek(root.player, root.position - 5)
    Keys.onRightPressed: if (root.player?.canSeek) MprisController.seek(root.player, root.position + 5)

    // The cover's own colours, spilt over the glass behind it: no edge, so no pane inside the pane.
    Item {
        anchors.fill: parent
        visible: root.art.length > 0
        Image {
            id: haze
            x: Math.round(parent.width * 0.1)
            y: Math.round(parent.height * 0.2)
            width: Math.round(parent.width * 0.62)
            height: Math.round(parent.height * 0.6)
            source: root.art
            sourceSize: Qt.size(96, 96)
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            visible: false
        }
        MultiEffect {
            anchors.fill: haze
            source: haze
            blurEnabled: true
            blur: 1
            blurMax: 64
            blurMultiplier: 1
            saturation: 0.35
            opacity: root.open ? (NihilStyle.dark ? 0.32 : 0.16) : 0
            Behavior on opacity { NumberAnimation { duration: NihilStyle.durationLong } }
        }
    }

    // Nothing plays.
    NEmpty {
        anchors.centerIn: parent
        width: Math.min(parent.width - root.pad * 2, NihilStyle.s(300))
        visible: !root.player
        icon: "music"
        title: Translation.tr("Nothing playing")
        note: Translation.tr("Music and videos you play show up here")
    }

    Item {
        anchors.fill: parent
        anchors.margins: root.pad
        visible: !!root.player

        // The cover.
        Rectangle {
            id: cover
            width: root.narrow ? NihilStyle.s(84) : Math.round(Math.min(parent.height, parent.width * 0.44, NihilStyle.s(300)))
            height: width
            y: root.narrow ? 0 : Math.round((parent.height - height) / 2)
            radius: root.narrow ? NihilStyle.radiusSmall : NihilStyle.radiusCard
            color: artImage.painted ? "transparent" : NihilStyle.fillHover
            NIcon {
                anchors.centerIn: parent
                visible: !artImage.painted
                text: "music"
                size: Math.round(cover.width * 0.32)
                color: NihilStyle.textTertiary
            }
            StyledImage {
                id: artImage
                anchors.fill: parent
                source: root.art
                sourceSize: Qt.size(width * 2, height * 2)
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                visible: false
            }
            // It has no edge toward the words: it comes apart over the sheet.
            GlyphDissolve {
                surface: "artwork"
                anchors.fill: parent
                source: artImage
                visible: artImage.painted
                radius: cover.radius
                way: 0
                start: root.narrow ? 0.62 : 0.5
                end: root.narrow ? 1.1 : 1
                pitch: NihilStyle.s(root.narrow ? 3 : 5)
            }
            GlyphField {
                surface: "artwork"
                anchors.fill: parent
                source: artImage
                active: artImage.painted
                radius: cover.radius
                tint: NihilStyle.accent
            }
        }

        // Beside the cover in a panel of its own: what plays and where.
        Column {
            id: title
            visible: root.narrow
            anchors.left: cover.right
            anchors.leftMargin: NihilStyle.s(14)
            anchors.right: parent.right
            anchors.verticalCenter: cover.verticalCenter
            spacing: NihilStyle.s(2)
            NText {
                width: parent.width
                text: root.player?.identity ?? ""
                font.pixelSize: NihilStyle.textCaption
                color: NihilStyle.textTertiary
            }
            NText {
                width: parent.width
                text: MprisController.titleOf(root.player) || Translation.tr("Unknown title")
                font.pixelSize: NihilStyle.textLarge
                font.weight: Font.DemiBold
                wrapMode: Text.Wrap
                maximumLineCount: 2
            }
            NText {
                width: parent.width
                text: MprisController.artistOf(root.player)
                visible: text.length > 0
                font.pixelSize: NihilStyle.textSmall
                color: NihilStyle.textSecondary
            }
        }

        Column {
            id: about
            x: root.narrow ? 0 : cover.width + root.pad
            y: root.narrow ? cover.height + NihilStyle.s(16) : Math.round((parent.height - height) / 2)
            width: parent.width - x
            spacing: NihilStyle.s(root.narrow ? 14 : 18)

            Column {
                width: parent.width
                visible: !root.narrow
                spacing: NihilStyle.s(4)
                NText {
                    width: parent.width
                    text: root.player?.identity ?? ""
                    font.pixelSize: NihilStyle.textCaption
                    font.weight: Font.Medium
                    color: NihilStyle.textTertiary
                }
                NDisplay {
                    width: parent.width
                    size: NihilStyle.s(30)
                    text: MprisController.titleOf(root.player) || Translation.tr("Unknown title")
                    maximumLineCount: 2
                    wrapMode: Text.Wrap
                }
                NText {
                    width: parent.width
                    text: [MprisController.artistOf(root.player), root.player?.trackAlbum ?? ""].filter(part => String(part).length > 0).join(" · ")
                    color: NihilStyle.textSecondary
                }
            }

            // The timeline: the hand sets where it plays from.
            Column {
                width: parent.width
                visible: root.length > 0
                spacing: NihilStyle.s(4)
                NRuler {
                    width: parent.width
                    height: NihilStyle.s(20)
                    from: 0
                    to: Math.max(1, root.length)
                    stepSize: 0
                    value: root.position
                    name: Translation.tr("Position")
                    handled: root.player?.canSeek ?? false
                    onSeekRequested: value => {
                        MprisController.seek(root.player, value)
                        root.position = value
                    }
                }
                Item {
                    width: parent.width
                    height: NihilStyle.s(16)
                    NText { text: root.clock(root.position); figures: true; font.pixelSize: NihilStyle.textCaption; color: NihilStyle.textTertiary }
                    NText {
                        anchors.right: parent.right
                        text: "-" + root.clock(root.length - root.position)
                        figures: true
                        font.pixelSize: NihilStyle.textCaption
                        color: NihilStyle.textTertiary
                    }
                }
            }

            // The keys.
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: NihilStyle.s(root.narrow ? 8 : 12)
                NButton {
                    anchors.verticalCenter: parent.verticalCenter
                    width: NihilStyle.s(34)
                    height: width
                    tone: "transparent"
                    icon: "shuffle"
                    iconSize: NihilStyle.s(16)
                    visible: root.player?.shuffleSupported ?? false
                    highlighted: root.player?.shuffle ?? false
                    Accessible.name: Translation.tr("Shuffle")
                    onClicked: root.player.shuffle = !root.player.shuffle
                }
                NButton {
                    anchors.verticalCenter: parent.verticalCenter
                    width: NihilStyle.s(42)
                    height: width
                    icon: "previous"
                    iconSize: NihilStyle.s(20)
                    enabled: root.player?.canGoPrevious ?? false
                    Accessible.name: Translation.tr("Previous")
                    onClicked: root.player?.previous()
                }
                NButton {
                    anchors.verticalCenter: parent.verticalCenter
                    width: NihilStyle.s(root.narrow ? 54 : 62)
                    height: width
                    highlighted: true
                    icon: root.player?.isPlaying ? "pause" : "play"
                    iconSize: NihilStyle.s(24)
                    Accessible.name: root.player?.isPlaying ? Translation.tr("Pause") : Translation.tr("Play")
                    onClicked: root.player?.togglePlaying()
                }
                NButton {
                    anchors.verticalCenter: parent.verticalCenter
                    width: NihilStyle.s(42)
                    height: width
                    icon: "next"
                    iconSize: NihilStyle.s(20)
                    enabled: root.player?.canGoNext ?? false
                    Accessible.name: Translation.tr("Next")
                    onClicked: root.player?.next()
                }
                NButton {
                    anchors.verticalCenter: parent.verticalCenter
                    width: NihilStyle.s(34)
                    height: width
                    tone: "transparent"
                    icon: "restart"
                    iconSize: NihilStyle.s(16)
                    visible: root.player?.loopSupported ?? false
                    highlighted: (root.player?.loopState ?? MprisLoopState.None) !== MprisLoopState.None
                    Accessible.name: Translation.tr("Repeat")
                    onClicked: root.player.loopState = root.player.loopState === MprisLoopState.None ? MprisLoopState.Playlist
                        : root.player.loopState === MprisLoopState.Playlist ? MprisLoopState.Track : MprisLoopState.None
                }
            }

            // The sound, for the whole machine.
            NLevel {
                width: parent.width
                keyed: true
                figureSize: NihilStyle.s(16)
                glyph: (Audio.sink?.audio?.muted ?? false) ? "volume_off" : "volume_up"
                name: Translation.tr("Volume")
                value: Audio.sink?.audio?.volume ?? 0
                off: Audio.sink?.audio?.muted ?? false
                enabled: Boolean(Audio.sink?.audio)
                onTapped: if (Audio.sink?.audio) Audio.sink.audio.muted = !Audio.sink.audio.muted
                onMoved: value => Audio.setSinkVolume(value)
            }

            // Every player there is; the one on show is solid.
            Flow {
                width: parent.width
                visible: root.players.length > 1
                spacing: NihilStyle.s(6)
                Repeater {
                    model: root.players
                    NButton {
                        required property var modelData
                        height: NihilStyle.s(30)
                        label: modelData?.identity ?? ""
                        icon: modelData?.isPlaying ? "play" : "pause"
                        iconSize: NihilStyle.s(13)
                        highlighted: modelData === root.player
                        onClicked: MprisController.setActivePlayer(modelData)
                    }
                }
            }
        }
    }
}
