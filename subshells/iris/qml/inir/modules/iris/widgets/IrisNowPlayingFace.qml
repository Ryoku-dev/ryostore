pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import inir
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.widgets
import inir.modules.mediaControls.components
import inir.modules.iris.style
import inir.modules.iris.components

IrisWidgetFace {
    id: root

    readonly property var player: MprisController.activePlayer
    // What a Design's face (`widgetNowPlaying`) reads: the engine's playback, positions and lyrics stay here.
    readonly property alias playback: media
    // Prism and Vinyl (his 11-06 references) on medium and large: their own faces over the same playback; the Design's
    // print steps aside for them. Prism draws its own body, at rest too. Worn as every widget's design (`widgetPrism`
    // in plugin.json is this face), Prism takes every size.
    readonly property bool prismWorn: root.widget.familyFaceDesign === "prism"
    readonly property string faceChoice: root.prismWorn ? "prism" : root.small ? "classic" : String(root.widget.familyOption("face", "classic"))
    readonly property bool prismStyle: root.faceChoice === "prism"
    readonly property bool ownStyle: root.prismStyle || root.faceChoice === "vinyl"
    ownBody: root.prismStyle
    // What a face of its own reads at rest (the song paused, the one that played last).
    readonly property alias restState: rest
    designFace: root.ownStyle ? "" : IrisDesign.skin("widgetNowPlaying")
    readonly property bool hasPlayer: root.player !== null && root.player !== undefined
    readonly property bool playing: root.hasPlayer && media.effectiveIsPlaying
    // A paused player stays awake by default: resting hid what a tap could have resumed.
    readonly property bool restsWhenPaused: Boolean(root.widget.familyOption("rest", false))
    readonly property bool resting: !root.hasPlayer || (root.restsWhenPaused && !root.playing && restDelay.elapsed)
    readonly property string art: root.hasPlayer ? media.displayedArtFilePath : ""
    // A live stream has no length: its line reads full, its total "Live" (PlayerBase.lengthText).
    readonly property real progress: media.effectiveIsLive ? 1
        : media.effectiveLength > 0 ? Math.min(1, media.effectivePosition / media.effectiveLength) : 0
    readonly property bool lyricsWanted: root.large && (root.prismStyle || !root.ownStyle) && root.live && root.hasPlayer
        && Boolean(root.widget.familyOption("lyrics", true))
    readonly property bool lyricsReady: root.lyricsWanted && LyricsService.status === "ok" && LyricsService.lyricsLines.length > 0
    // Large without lyrics wears the cover whole: beside the title it left a 180 px hole where the lines go.
    readonly property bool coverLarge: root.large && !root.ownStyle && !root.resting && !root.lyricsReady && root.art.length > 0
    readonly property string source: {
        const identity = String(root.player?.identity || String(root.player?.desktopEntry ?? "").split(".").pop() || "")
        return identity.length > 0 ? identity.charAt(0).toUpperCase() + identity.slice(1) : Translation.tr("Music")
    }

    light: root.small || root.art.length === 0 ? "transparent"
        : root.accent
    padding: (root.small && root.art.length > 0 && !root.resting) || root.coverLarge || root.prismStyle ? 0 : root.edgePad

    onLyricsWantedChanged: root.lyricsWanted ? LyricsService.subscribe(root) : LyricsService.unsubscribe(root)
    Component.onDestruction: if (root.lyricsWanted) LyricsService.unsubscribe(root)

    Timer {
        id: restDelay
        property bool elapsed: false
        interval: 30000
        running: root.hasPlayer && !root.playing
        onRunningChanged: if (running) elapsed = false
        onTriggered: elapsed = true
    }

    PlayerBase {
        id: media
        player: root.player
        positionUpdatesActive: root.moving && root.playing && !root.small
    }

    // The player's name, and a dot for each player that can take the face when more than one plays.
    component SourceLine: RowLayout {
        id: sourceLine
        property color ink: root.inkTertiary
        property color pagerInk: root.inkSecondary
        spacing: root.dp(8)
        FaceText {
            face: root
            Layout.fillWidth: true
            text: root.source
            color: sourceLine.ink
            size: 11
            weight: Font.DemiBold
        }
        PlayerPager {
            Layout.alignment: Qt.AlignVCenter
            color: sourceLine.pagerInk
            dot: root.dp(5)
        }
    }

    component Transport: RowLayout {
        id: transport
        property real disc: root.dp(34)
        property bool overMedia: false
        spacing: root.dp(6)
        FaceAction {
            face: root
            implicitWidth: transport.disc
            tint: transport.overMedia ? IrisStyle.onMedia : root.ink
            color: transport.overMedia ? IrisStyle.onMediaFill : root.fill
            glyph: "skip_previous"
            name: Translation.tr("Previous")
            enabled: media.effectiveCanGoPrevious
            opacity: enabled ? 1 : 0.4
            onActivated: media.previous()
        }
        FaceAction {
            face: root
            implicitWidth: Math.round(transport.disc * 1.2)
            glyph: root.playing ? "pause" : "play_arrow"
            name: root.playing ? Translation.tr("Pause") : Translation.tr("Play")
            tint: root.playing ? root.onFill(root.accent) : transport.overMedia ? IrisStyle.onMedia : root.ink
            color: root.playing ? root.accent : transport.overMedia ? IrisStyle.onMediaFill : root.fill
            onActivated: media.togglePlaying()
        }
        FaceAction {
            face: root
            implicitWidth: transport.disc
            tint: transport.overMedia ? IrisStyle.onMedia : root.ink
            color: transport.overMedia ? IrisStyle.onMediaFill : root.fill
            glyph: "skip_next"
            name: Translation.tr("Next")
            enabled: media.effectiveCanGoNext
            opacity: enabled ? 1 : 0.4
            onActivated: media.next()
        }
        FaceAction {
            face: root
            implicitWidth: transport.disc
            glyph: "equalizer"
            name: Translation.tr("Open equalizer")
            onActivated: GlobalStates.openIrisEqualizer(root.QsWindow?.window?.screen?.name ?? "")
        }
    }

    component Progress: Rectangle {
        id: progressBar
        property bool overMedia: false
        implicitHeight: root.dp(4)
        radius: IrisStyle.capsule(height)
        color: progressBar.overMedia ? IrisStyle.onMediaFill : root.fill
        Rectangle {
            width: Math.round(parent.width * root.progress * 2) / 2
            height: parent.height
            radius: IrisStyle.capsule(height)
            color: progressBar.overMedia ? IrisStyle.onMedia : root.ink
        }
    }

    // The keys sit on the timeline's centre, the times pinned to its ends: fillers between two times of
    // different widths pushed the transport off by half their difference. Where the times would touch the keys
    // (a medium face's column) they take their own line under the timeline, as Apple's player does.
    component KeysRow: Item {
        id: keysRow
        property bool overMedia: false
        property real disc: root.dp(36)
        readonly property bool timed: media.effectiveIsLive || media.effectiveLength > 0
        readonly property bool beside: keysRow.width >= keys.implicitWidth
            + 2 * (Math.max(elapsed.implicitWidth, total.implicitWidth) + root.dp(12))
        readonly property real timesH: keysRow.timed && !keysRow.beside ? Math.ceil(elapsed.implicitHeight) + root.dp(2) : 0
        implicitHeight: keysRow.timesH + keys.implicitHeight
        FaceText {
            id: elapsed
            face: root
            visible: keysRow.timed && !media.effectiveIsLive
            y: keysRow.beside ? Math.round(keys.y + (keys.height - height) / 2) : 0
            text: StringUtils.friendlyTimeForSeconds(media.effectivePosition)
            color: keysRow.overMedia ? IrisStyle.onMediaSecondary : root.inkTertiary
            font.family: root.fontNumbers
            font.features: ({ "tnum": 1 })
            size: 11
        }
        Transport {
            id: keys
            x: Math.round((keysRow.width - width) / 2)
            y: keysRow.timesH
            disc: keysRow.disc
            overMedia: keysRow.overMedia
        }
        FaceText {
            id: total
            face: root
            visible: keysRow.timed
            x: keysRow.width - width
            y: elapsed.y
            text: media.lengthText
            color: keysRow.overMedia ? IrisStyle.onMediaSecondary : root.inkTertiary
            font.family: root.fontNumbers
            font.features: ({ "tnum": 1 })
            size: 11
        }
    }

    function ago(at: real): string {
        const minutes = Math.round((DateTime.clock.date.getTime() - at) / 60000)
        return minutes < 1 ? Translation.tr("Now") : minutes < 60 ? Translation.tr("%1 min ago").arg(minutes)
            : minutes < 1440 ? Translation.tr("%1 h ago").arg(Math.round(minutes / 60))
            : Translation.tr("%1 days ago").arg(Math.round(minutes / 1440))
    }

    component Cover: Item {
        IrisArtwork {
            paper: root.lightBackdrop
            anchors.fill: parent
            visible: rest.cover
            source: rest.coverArt
            circular: false
            radius: Math.max(root.dp(6), Math.round(width * 0.14))
        }
        Rectangle {
            anchors.fill: parent
            visible: !rest.cover
            radius: Math.max(root.dp(6), Math.round(width * 0.14))
            color: IrisStyle.tintFill(root.accent)
            MaterialSymbol {
                anchors.centerIn: parent
                text: "music_note"
                fill: 1
                iconSize: Math.round(parent.width * 0.42)
                color: root.accent
            }
        }
    }

    Item {
        id: rest
        anchors.fill: parent
        visible: root.resting && !root.prismStyle
        readonly property bool paused: root.hasPlayer
        readonly property var last: Persistent.states.lastPlayed
        // Only what a tap can bring back: a closed browser video stayed here and a tap did nothing (his 10-30).
        readonly property bool remembered: !rest.paused && String(rest.last.title ?? "").length > 0 && MprisController.lastPlayedApp() !== null
        // A tap wakes it: plays what is paused, or opens the app that played last. Where the face carries its own play
        // button (paused, medium and large) that button is the target.
        readonly property bool tappable: rest.remembered || (rest.paused && root.small)
        TapHandler { enabled: rest.tappable; onTapped: rest.paused ? media.togglePlaying() : MprisController.resumeLast() }
        HoverHandler { enabled: rest.tappable; cursorShape: Qt.PointingHandCursor }
        readonly property bool known: rest.paused || rest.remembered
        readonly property string coverArt: rest.paused ? root.art : rest.remembered ? String(rest.last.art ?? "") : ""
        readonly property bool cover: rest.coverArt.length > 0
        readonly property string title: rest.paused ? (media.effectiveTitle || root.source) : String(rest.last.title ?? "")
        // the artist only: with none, the source already heads the face ("Mozilla firefox" said twice)
        readonly property string detail: rest.paused ? media.effectiveArtist : String(rest.last.artist ?? "")
        readonly property string head: rest.paused ? root.source : rest.remembered ? Translation.tr("Last played") : Translation.tr("Music")
        readonly property string when: rest.remembered ? [String(rest.last.source ?? ""), root.ago(rest.last.at)].filter(part => part.length > 0).join(" · ") : ""

        // Nothing ever played here: the family's empty state, under the head on a large face.
        FaceHeader {
            id: restBlankHead
            face: root
            visible: !rest.known && root.large
            width: parent.width
            glyph: "music_note"
            text: Translation.tr("Music")
            tint: root.accent
        }
        FaceBlank {
            visible: !rest.known
            face: root
            width: parent.width
            y: root.large ? restBlankHead.height + root.dp(24) : Math.round((parent.height - height) / 2)
            glyph: "music_note"
            glyphFill: true
            tint: root.accent
            title: Translation.tr("Not playing")
            detail: Translation.tr("Play something and it shows here")
        }

        // Small: the cover, its song under it.
        Item {
            anchors.fill: parent
            visible: rest.known && root.small
            Cover {
                id: restSmallCover
                width: Math.min(parent.width, parent.height - restSmallTitle.height - root.dp(8))
                height: width
                x: Math.round((parent.width - width) / 2)
            }
            FaceText {
                id: restSmallTitle
                face: root
                y: parent.height - height
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: IrisFaceData.unwidowed(rest.title)
                color: rest.paused ? root.ink : root.inkSecondary
                size: 12.5
                weight: Font.DemiBold
                // a long title takes a second line instead of being cut
                wrapMode: Text.Wrap
                maximumLineCount: 2
            }
        }

        // Medium: the cover and what it is, the play key when something waits.
        Item {
            anchors.fill: parent
            visible: rest.known && root.medium
            Cover {
                id: restMediumCover
                width: parent.height
                height: width
            }
            Column {
                x: restMediumCover.width + root.dp(14)
                width: parent.width - x
                height: parent.height
                FaceHeader {
                    face: root
                    width: parent.width
                    glyph: "music_note"
                    text: rest.head
                    tint: root.accent
                }
            }
            Column {
                id: restMediumSong
                x: restMediumCover.width + root.dp(14)
                y: parent.height - height
                width: parent.width - x
                FaceText {
                    face: root
                    width: parent.width
                    text: IrisFaceData.unwidowed(rest.title)
                    size: 15
                    weight: Font.DemiBold
                    // a long title takes a second line instead of being cut
                    wrapMode: Text.Wrap
                    maximumLineCount: 2
                }
                FaceText {
                    face: root
                    visible: text.length > 0
                    width: parent.width
                    text: rest.detail
                    color: root.inkSecondary
                    size: 12.5
                }
                FaceText {
                    face: root
                    visible: rest.when.length > 0
                    width: parent.width
                    text: rest.when
                    color: root.inkTertiary
                    size: 11.5
                }
                Item { visible: rest.paused; width: 1; height: root.dp(8) }
                Transport {
                    visible: rest.paused
                    anchors.horizontalCenter: parent.horizontalCenter
                    disc: root.dp(30)
                }
            }
        }

        // Large: the cover leads, the song under it.
        Item {
            anchors.fill: parent
            visible: rest.known && root.large
            FaceHeader {
                id: restLargeHead
                face: root
                width: parent.width
                glyph: "music_note"
                text: rest.head
                tint: root.accent
            }
            Cover {
                y: restLargeHead.height + root.dp(10)
                width: Math.min(parent.width, restLargeSong.y - y - root.dp(14))
                height: width
                x: Math.round((parent.width - width) / 2)
            }
            Column {
                id: restLargeSong
                y: parent.height - height
                width: parent.width
                spacing: root.dp(1)
                FaceText {
                    face: root
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: IrisFaceData.unwidowed(rest.title)
                    size: 15
                    weight: Font.DemiBold
                    // a long title takes a second line instead of being cut
                    wrapMode: Text.Wrap
                    maximumLineCount: 2
                }
                FaceText {
                    face: root
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    visible: text.length > 0
                    text: [rest.detail, rest.when].filter(part => part.length > 0).join(" · ")
                    color: root.inkSecondary
                    size: 12.5
                }
                Item { visible: rest.paused; width: 1; height: root.dp(6) }
                Transport {
                    visible: rest.paused
                    anchors.horizontalCenter: parent.horizontalCenter
                    disc: root.dp(32)
                }
            }
        }
    }

    Loader {
        anchors.fill: parent
        active: !root.resting && root.small && !root.ownStyle
        sourceComponent: Item {
            ClippingRectangle {
                anchors.fill: parent
                visible: root.art.length > 0
                radius: root.radius
                color: "transparent"
                IrisImage {
                    anchors.fill: parent
                    source: root.art
                }
                Rectangle {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    height: parent.height * 0.62
                    gradient: Gradient {
                        GradientStop { position: 0; color: "transparent" }
                        GradientStop { position: 1; color: IrisStyle.veilStrong }
                    }
                }
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: root.art.length > 0 ? root.dp(14) : 0
                spacing: root.dp(1)
                IrisArtwork {
                    paper: root.lightBackdrop
                    visible: root.art.length === 0
                    circular: false
                    radius: root.innerRadius
                    Layout.preferredWidth: root.dp(56)
                    Layout.preferredHeight: root.dp(56)
                }
                Item { Layout.fillHeight: true }
                RowLayout {
                    Layout.fillHeight: false
                    Layout.fillWidth: true
                    spacing: root.dp(8)
                    ColumnLayout {
                        Layout.fillHeight: false
                        Layout.fillWidth: true
                        spacing: 0
                        PlayerPager {
                            color: IrisStyle.onMedia
                            dot: root.dp(5)
                        }
                        FaceText {
                            face: root
                            Layout.fillWidth: true
                            text: media.effectiveTitle
                            color: IrisStyle.onMedia
                            size: 13
                            weight: Font.DemiBold
                        }
                        FaceText {
                            face: root
                            Layout.fillWidth: true
                            text: media.effectiveArtist
                            color: IrisStyle.onMediaSecondary
                            size: 11.5
                        }
                    }
                    FaceAction {
                        face: root
                        implicitWidth: root.dp(34)
                        glyph: root.playing ? "pause" : "play_arrow"
                        name: root.playing ? Translation.tr("Pause") : Translation.tr("Play")
                        tint: IrisStyle.onMedia
                        color: IrisStyle.onMediaFill
                        onActivated: media.togglePlaying()
                    }
                }
            }
        }
    }

    // Medium: the cover is the play key (it settles back while paused), the song, and the lane with its times at
    // the ends and the keys on its centre.
    Loader {
        anchors.fill: parent
        active: !root.resting && root.medium && !root.ownStyle
        sourceComponent: RowLayout {
            spacing: root.dp(14)

            FaceText {
                face: root
                Layout.fillWidth: true
                text: root.source
                color: root.inkTertiary
                size: 11
                weight: Font.DemiBold
            }
            FaceText {
                face: root
                Layout.fillWidth: true
                text: media.effectiveTitle
                size: 15
                weight: Font.DemiBold
            }
            FaceText {
                face: root
                Layout.fillWidth: true
                text: media.effectiveArtist
                color: root.inkSecondary
                size: 12.5
            }
            Item { Layout.fillHeight: true }
            Progress {
                Layout.fillWidth: true
                visible: media.effectiveIsLive || media.effectiveLength > 0
            }
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: root.dp(2)

                SourceLine {
                    Layout.fillWidth: true
                }
                FaceText {
                    face: root
                    Layout.fillWidth: true
                    text: media.effectiveTitle
                    size: 15
                    weight: Font.DemiBold
                }
                FaceText {
                    face: root
                    Layout.fillWidth: true
                    text: media.effectiveArtist
                    color: root.inkSecondary
                    size: 12.5
                }
                Item { Layout.fillHeight: true }
                Progress {
                    Layout.fillWidth: true
                    visible: media.effectiveLength > 0
                }
                KeysRow {
                    Layout.fillWidth: true
                    Layout.topMargin: root.dp(4)
                    disc: root.dp(30)
                }
            }
        }
    }

    Loader {
        anchors.fill: parent
        active: !root.resting && root.large && !root.coverLarge && !root.ownStyle
        sourceComponent: ColumnLayout {
            spacing: root.dp(12)

            RowLayout {
                Layout.fillHeight: false
                Layout.fillWidth: true
                spacing: root.dp(14)
                IrisArtwork {
                    paper: root.lightBackdrop
                    source: root.art
                    circular: false
                    radius: root.innerRadius
                    Layout.preferredWidth: root.dp(root.lyricsReady ? 112 : 148)
                    Layout.preferredHeight: Layout.preferredWidth
                }
                ColumnLayout {
                    Layout.fillHeight: false
                    Layout.fillWidth: true
                    spacing: root.dp(2)
                    SourceLine {
                        Layout.fillWidth: true
                    }
                    FaceText {
                        face: root
                        Layout.fillWidth: true
                        text: IrisFaceData.unwidowed(media.effectiveTitle)
                        size: 17
                        weight: Font.DemiBold
                        wrapMode: Text.Wrap
                        maximumLineCount: 2
                    }
                    FaceText {
                        face: root
                        Layout.fillWidth: true
                        text: media.effectiveArtist
                        color: root.inkSecondary
                        size: 13
                    }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: root.dp(4)

                Item { Layout.fillHeight: true }
                FaceText {
                    face: root
                    Layout.fillWidth: true
                    visible: root.lyricsReady
                    text: LyricsService.slots[2] ?? ""
                    color: root.inkTertiary
                    size: 12.5
                }
                FaceText {
                    face: root
                    Layout.fillWidth: true
                    text: IrisFaceData.unwidowed(LyricsService.slots[3] || "♪")
                    visible: root.lyricsReady
                    size: 16
                    weight: Font.DemiBold
                    wrapMode: Text.Wrap
                    maximumLineCount: 2
                }
                FaceText {
                    face: root
                    Layout.fillWidth: true
                    visible: root.lyricsReady
                    text: LyricsService.slots[4] ?? ""
                    color: root.inkTertiary
                    size: 12.5
                }
                Item { Layout.fillHeight: true }
            }

            Progress {
                Layout.fillWidth: true
                visible: media.effectiveLength > 0
            }
            KeysRow {
                Layout.fillWidth: true
            }
            Item { Layout.fillHeight: true }
        }

        Progress {
            Layout.fillWidth: true
            visible: media.effectiveIsLive || media.effectiveLength > 0
        }
        KeysRow {
            Layout.fillWidth: true
        }
    }

    Loader {
        anchors.fill: parent
        active: root.coverLarge
        sourceComponent: Item {
            ClippingRectangle {
                anchors.fill: parent
                radius: root.radius
                color: "transparent"
                IrisImage {
                    anchors.fill: parent
                    source: root.art
                }
                Rectangle {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    height: parent.height * 0.6
                    gradient: Gradient {
                        GradientStop { position: 0; color: "transparent" }
                        GradientStop { position: 1; color: IrisStyle.veilStrong }
                    }
                }
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: root.edgePad
                spacing: root.dp(2)

                Item { Layout.fillHeight: true }
                SourceLine {
                    Layout.fillWidth: true
                    ink: IrisStyle.onMediaSecondary
                    pagerInk: IrisStyle.onMedia
                }
                FaceText {
                    face: root
                    Layout.fillWidth: true
                    text: IrisFaceData.unwidowed(media.effectiveTitle)
                    color: IrisStyle.onMedia
                    size: 19
                    weight: Font.DemiBold
                    wrapMode: Text.Wrap
                    maximumLineCount: 2
                }
                FaceText {
                    face: root
                    Layout.fillWidth: true
                    text: media.effectiveArtist
                    color: IrisStyle.onMediaSecondary
                    size: 13
                }
                Progress {
                    Layout.fillWidth: true
                    Layout.topMargin: root.dp(12)
                    overMedia: true
                    visible: media.effectiveIsLive || media.effectiveLength > 0
                }
                KeysRow {
                    Layout.fillWidth: true
                    Layout.topMargin: root.dp(8)
                    overMedia: true
                }
            }
        }
    }

    Loader {
        anchors.fill: parent
        active: root.prismStyle
        sourceComponent: Component { NowPlayingPrism { face: root; media: media } }
    }
    Loader {
        anchors.fill: parent
        active: root.faceChoice === "vinyl" && !root.resting
        sourceComponent: Component { NowPlayingVinyl { face: root; media: media } }
    }
}
