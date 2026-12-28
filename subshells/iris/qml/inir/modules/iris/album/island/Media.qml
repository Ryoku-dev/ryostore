pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Services.Mpris
import inir
import inir.services
import inir.services.deferred
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.widgets
import inir.modules.shared.mediaControls.components
import inir.modules.iris.state
import inir.modules.iris.style
import inir.modules.iris.components
import inir.modules.iris.bar.island
import inir.modules.iris.album.kit
import "../../../common/functions/LyricsMath.js" as LyricsMath

// Now Playing in Album's Island: a sleeve with its song beside it, one line for the time and one row of keys. The words, when
// the song has them, unroll under it. Everything wears the cover's own colours. An episode, or nothing playing, is the
// engine's page.
Item {
    id: page

    property var island: null
    readonly property real d: IrisStyle.density
    readonly property var player: page.island?.player ?? null
    readonly property bool current: page.island?.effectivePage === "media"
    readonly property bool open: page.current && (page.island?.visualExpanded ?? false)
    readonly property bool plain: !(page.island?.hasMedia ?? false) || AnimeWatch.ownsPlayer(page.player)
    readonly property var blocks: Array.from(Config.options?.iris?.bar?.mediaBlocks ?? ["player", "timeline", "transport", "levels", "players"])
    function has(kind: string): bool { return page.blocks.includes(kind) }
    readonly property var tone: IrisTone.song
    implicitHeight: page.plain ? engine.item?.implicitHeight ?? 0 : body.implicitHeight

    Loader {
        id: engine
        width: page.width
        active: page.plain && page.island !== null
        sourceComponent: IslandMediaPage { width: page.width; island: page.island }
    }

    PlayerBase {
        id: media
        player: page.player
        positionUpdatesActive: page.open
    }
    // The words come only when the song has them: they open under the keys, so nothing that is pressed ever moves.
    readonly property bool wished: Config.options?.iris?.album?.lyrics ?? false
    readonly property bool asks: page.open && page.wished && !page.plain
    onAsksChanged: page.asks ? LyricsService.subscribe(page) : LyricsService.unsubscribe(page)
    Component.onDestruction: LyricsService.unsubscribe(page)
    readonly property bool lyrics: page.wished && LyricsService.status === "ok" && !LyricsMath.isNotice(LyricsService.lyricsLines)
    readonly property bool wordless: page.asks && ["not_found", "no_info", "error", "offline"].includes(LyricsService.status)
    readonly property var streams: {
        const groups = []
        for (const node of (Audio.outputAppNodes ?? [])) {
            if (!node?.audio) continue
            const name = Audio.appNodeDisplayName(node)
            const group = groups.find(g => g.name === name)
            if (group) group.nodes.push(node)
            else groups.push({ name: name, nodes: [node] })
        }
        return groups
    }

    component Mark: AlbumMark { ink: on ? page.tone.spark : page.tone.ink }
    component Time: AlbumWords { voice: "small"; color: page.tone.ink3; font.features: ({ "tnum": 1 }) }

    Column {
        id: body
        visible: !page.plain
        width: page.width
        spacing: Math.round(10 * page.d)

        Item {
            id: stage
            readonly property real side: Math.round(112 * page.d)
            readonly property real aside: page.has("player") ? stage.side + Math.round(14 * page.d) : 0
            width: parent.width
            height: page.has("player") ? stage.side : times.height
            visible: page.has("player") || times.visible

            IrisArtwork {
                id: cover
                visible: page.has("player")
                property real breath: media.effectiveIsPlaying ? 1 : 0.9
                Behavior on breath { enabled: page.open; NumberAnimation { duration: IrisStyle.duration(560); easing.type: Easing.OutBack; easing.overshoot: 1.2 } }
                width: stage.side
                height: width
                scale: cover.breath
                source: MediaArtwork.displaySource
                decodeSize: Math.ceil(stage.side * 2)
                radius: IrisStyle.radiusTile
                opacity: page.island?.coverFlightItem?.hides(cover) ? 0 : 1
                Component.onCompleted: if (page.island) page.island.pageCover = cover
                Connections { target: page; function onIslandChanged(): void { if (page.island) page.island.pageCover = cover } }
                TapHandler { onTapped: if (page.player?.canRaise) page.player.raise() }
                DragHandler {
                    target: null
                    yAxis.enabled: false
                    onActiveChanged: if (!active && Math.abs(translation.x) > 24 * page.d) { if (translation.x < 0) media.next(); else media.previous() }
                }
            }
            // The app that plays it: a tap brings it forward. With more than one, the mark beside it goes to the next.
            Row {
                id: source
                visible: page.has("player")
                anchors.right: parent.right
                spacing: Math.round(4 * page.d)
                Mark {
                    readonly property var players: (MprisController.displayPlayers ?? []).filter(p => p)
                    anchors.verticalCenter: parent.verticalCenter
                    visible: page.has("players") && players.length > 1
                    glyph: "queue_music"
                    size: Math.round(16 * page.d)
                    ink: page.tone.ink2
                    readonly property var follows: players[(players.indexOf(page.player) + 1) % Math.max(1, players.length)]
                    label: Translation.tr("Control %1").arg(follows?.identity ?? "")
                    onClicked: MprisController.setActivePlayer(follows)
                }
                IrisImage {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.round(20 * page.d)
                    height: width
                    decodeWidth: width
                    decodeHeight: width
                    source: {
                        const p = page.player
                        if (!p) return ""
                        const bus = String(p.dbusName ?? "").replace("org.mpris.MediaPlayer2.", "").split(".")[0]
                        return AppSearch.iconSource([String(p.desktopEntry ?? ""), AppSearch.guessIcon(String(p.identity ?? "")), AppSearch.guessIcon(bus)], "")
                    }
                    TapHandler { cursorShape: Qt.PointingHandCursor; onTapped: if (page.player?.canRaise) page.player.raise() }
                }
            }
            Column {
                visible: page.has("player")
                x: stage.aside
                width: stage.width - x
                y: Math.round(((times.visible ? times.y : stage.height) - height) / 2)
                IrisMarquee {
                    width: parent.width - source.width - Math.round(8 * page.d)
                    text: StringUtils.cleanMusicTitle(media.effectiveTitle ?? "")
                    color: page.tone.ink
                    pixelSize: IrisStyle.typeHeadline
                    weight: Font.Bold
                    running: page.open
                }
                IrisMarquee {
                    width: parent.width
                    text: media.effectiveArtist ?? ""
                    color: page.tone.spark
                    pixelSize: IrisStyle.typeLabel
                    running: page.open
                }
            }
            Column {
                id: times
                x: stage.aside
                width: stage.width - x
                y: stage.height - height
                visible: page.has("timeline") && (media.effectiveLength > 0 || media.effectiveIsLive)
                AlbumLevel {
                    width: parent.width
                    seekable: media.effectiveCanSeek && !media.effectiveIsLive
                    value: media.effectiveIsLive ? 1 : media.effectiveLength > 0 ? media.effectivePosition / media.effectiveLength : 0
                    ink: page.tone.ink
                    track: page.tone.line
                    onSeeked: next => media.seek(next * media.effectiveLength)
                }
                Item {
                    width: parent.width
                    height: left.height
                    Time {
                        id: left
                        Binding on text { when: media.positionUpdatesActive; value: page.island?.clockText(media.effectivePosition) ?? ""; restoreMode: Binding.RestoreNone }
                    }
                    Time {
                        anchors.right: parent.right
                        text: media.effectiveIsLive ? Translation.tr("Live") : "−" + (page.island?.clockText(Math.max(0, media.effectiveLength - media.effectivePosition)) ?? "")
                    }
                }
            }
        }

        // One row for every key: what the song does in the middle, how it plays at the start, where it sounds at the end.
        Item {
            width: parent.width
            height: keys.height
            visible: page.has("transport")
            Row {
                x: -lyricsKey.air
                anchors.verticalCenter: parent.verticalCenter
                Mark {
                    id: lyricsKey
                    glyph: "lyrics"
                    size: Math.round(17 * page.d)
                    on: page.wished
                    opacity: page.wordless ? 0.5 : 1
                    label: page.wordless ? Translation.tr("No lyrics for this song") : Translation.tr("Lyrics")
                    onClicked: Config.setNestedValue("iris.album.lyrics", !page.wished)
                }
                Mark {
                    size: Math.round(17 * page.d)
                    visible: page.player?.shuffleSupported ?? false
                    on: page.player?.shuffle ?? false
                    glyph: "shuffle"
                    label: Translation.tr("Shuffle")
                    onClicked: page.player.shuffle = !on
                }
            }
            Row {
                id: keys
                anchors.horizontalCenter: parent.horizontalCenter
                Mark {
                    anchors.verticalCenter: parent.verticalCenter
                    size: Math.round(25 * page.d)
                    glyph: "fast_rewind"
                    label: Translation.tr("Previous track")
                    enabled: media.effectiveCanGoPrevious
                    onClicked: media.previous()
                }
                Mark {
                    anchors.verticalCenter: parent.verticalCenter
                    size: Math.round(34 * page.d)
                    implicitHeight: Math.round(46 * page.d)
                    glyph: media.effectiveIsPlaying ? "pause" : "play_arrow"
                    label: media.effectiveIsPlaying ? Translation.tr("Pause") : Translation.tr("Play")
                    onClicked: media.togglePlaying()
                }
                Mark {
                    anchors.verticalCenter: parent.verticalCenter
                    size: Math.round(25 * page.d)
                    glyph: "fast_forward"
                    label: Translation.tr("Next track")
                    enabled: media.effectiveCanGoNext
                    onClicked: media.next()
                }
            }
            Row {
                anchors.right: parent.right
                anchors.rightMargin: -lyricsKey.air
                anchors.verticalCenter: parent.verticalCenter
                Mark {
                    size: Math.round(17 * page.d)
                    readonly property int loop: page.player?.loopState ?? MprisLoopState.None
                    visible: page.player?.loopSupported ?? false
                    on: loop !== MprisLoopState.None
                    glyph: loop === MprisLoopState.Track ? "repeat_one" : "repeat"
                    label: Translation.tr("Repeat")
                    onClicked: page.player.loopState = loop === MprisLoopState.None ? MprisLoopState.Playlist
                        : loop === MprisLoopState.Playlist ? MprisLoopState.Track : MprisLoopState.None
                }
                Mark {
                    readonly property string device: IrisStyle.soundDeviceGlyph(Audio.defaultSink, false)
                    glyph: device === "speaker" ? "airplay" : device
                    size: Math.round(17 * page.d)
                    visible: Audio.defaultSink !== null
                    label: Translation.tr("Sound output")
                    onClicked: {
                        page.island.expanded = false
                        IrisState.bubbleCardRequest = ""
                        IrisState.bubbleCardRequest = "sound"
                    }
                }
            }
        }

        Item {
            width: parent.width
            height: loud.height
            visible: page.has("levels") && Audio.defaultSink !== null
            MaterialSymbol {
                id: soft
                anchors.verticalCenter: parent.verticalCenter
                text: "volume_mute"
                fill: 1
                iconSize: Math.round(16 * page.d)
                color: page.tone.ink3
            }
            AlbumLevel {
                id: loud
                anchors.left: soft.right
                anchors.leftMargin: Math.round(8 * page.d)
                anchors.right: full.left
                anchors.rightMargin: Math.round(10 * page.d)
                value: Audio.value ?? 0
                ink: page.tone.ink
                track: page.tone.line
                onMoved: next => Audio.setSinkVolume(next)
            }
            MaterialSymbol {
                id: full
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: "volume_up"
                fill: 1
                iconSize: Math.round(16 * page.d)
                color: page.tone.ink3
            }
        }

        // Every app that sounds, when more than one does.
        Column {
            width: parent.width
            visible: page.has("levels") && page.streams.length > 1
            spacing: Math.round(4 * page.d)
            Repeater {
                model: page.has("levels") && page.streams.length > 1 ? page.streams.slice(0, 4) : []
                Item {
                    id: app
                    required property var modelData
                    readonly property var nodes: Array.from(app.modelData?.nodes ?? [])
                    width: parent.width
                    height: Math.round(26 * page.d)
                    IrisImage {
                        id: icon
                        anchors.verticalCenter: parent.verticalCenter
                        width: Math.round(20 * page.d)
                        height: width
                        decodeWidth: width
                        decodeHeight: width
                        source: app.nodes.length > 0 ? MprisController.streamIconSource(app.nodes[0], "audio-x-generic") : ""
                    }
                    AlbumWords {
                        id: called
                        anchors.left: icon.right
                        anchors.leftMargin: Math.round(10 * page.d)
                        anchors.verticalCenter: parent.verticalCenter
                        width: Math.round(112 * page.d)
                        voice: "detail"
                        color: page.tone.ink2
                        text: String(app.modelData?.name ?? "")
                    }
                    AlbumLevel {
                        anchors.left: called.right
                        anchors.leftMargin: Math.round(10 * page.d)
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        value: Math.min(1, Math.max(0, ...app.nodes.map(node => Number(node?.audio?.volume) || 0)))
                        ink: page.tone.ink2
                        track: page.tone.line
                        onMoved: next => app.nodes.forEach(node => { if (node?.audio) node.audio.volume = next })
                    }
                }
            }
        }

        AlbumVerse {
            id: verse
            width: parent.width
            height: Math.round(168 * page.d)
            visible: page.lyrics
            live: page.asks
            opacity: page.lyrics && page.open ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: IrisStyle.duration(320); easing.type: Easing.InOutQuad } }
            ink: page.tone.ink
            size: IrisStyle.typeTitle
            onSeekRequested: seconds => media.seek(seconds)
        }
    }
}
