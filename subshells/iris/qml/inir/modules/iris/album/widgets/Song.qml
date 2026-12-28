import QtQuick
import inir.services
import inir.modules.common.functions
import inir.modules.iris.components
import inir.modules.iris.style
import inir.modules.iris.widgets
import inir.modules.iris.album.kit

// The song as its cover: the picture is the widget, and it melts into its own colour where the words stand. Wide, the cover
// stands beside them; large, with the lyrics found, they take the picture's place and it steps up beside the title.
Print {
    id: sheet
    readonly property bool resting: sheet.face?.resting ?? true
    readonly property var rest: sheet.face?.restState ?? null
    readonly property string art: sheet.face ? (sheet.resting ? sheet.rest?.coverArt ?? "" : sheet.face.art) : ""
    readonly property bool whole: sheet.art.length > 0 && sheet.face !== null && !sheet.face.medium && !(sheet.face.large && sheet.face.lyricsReady && !sheet.resting)
    tone: !sheet.resting && sheet.art.length > 0 ? IrisTone.song : IrisTone.now

    readonly property Component sleeve: Item {
        AlbumMesh {
            anchors.fill: parent
            visible: sheet.art.length > 0 && !sheet.whole
            source: visible ? sheet.art : ""
            page: sheet.tone.ground
            moving: sheet.face.moving && sheet.face.playing && !sheet.resting
        }
        IrisArtwork {
            visible: sheet.whole
            width: parent.width
            height: sheet.face.small ? parent.height : Math.round(parent.height * 0.78)
            source: sheet.whole ? sheet.art : ""
            circular: false
            radius: 0
            decodeSize: Math.ceil(parent.width * 2)
        }
        // The page comes over the cover along one eased ramp: straight stops left a line where each began.
        Rectangle {
            id: shade
            visible: sheet.whole
            anchors.fill: parent
            readonly property real from: sheet.face.small ? 0.14 : 0.18
            readonly property real to: sheet.face.small ? 0.92 : 0.74
            component Step: GradientStop {
                required property real t
                position: shade.from + (shade.to - shade.from) * t
                color: Qt.alpha(sheet.tone.ground, t * t * t * (t * (t * 6 - 15) + 10))
            }
            gradient: Gradient {
                Step { t: 0 }
                Step { t: 0.12 }
                Step { t: 0.24 }
                Step { t: 0.36 }
                Step { t: 0.48 }
                Step { t: 0.6 }
                Step { t: 0.72 }
                Step { t: 0.86 }
                Step { t: 1 }
            }
        }
    }
    // With no cover yet it stands on the desktop's picture like the rest.
    backdrop: sheet.art.length > 0 ? sheet.sleeve : null
    body: Item {
        id: page
        readonly property var face: sheet.face
        readonly property var media: page.face.playback
        readonly property bool known: !sheet.resting || (sheet.rest?.known ?? false)
        readonly property bool verse: page.face.large && page.face.lyricsReady && !sheet.resting
        readonly property string title: StringUtils.cleanMusicTitle(sheet.resting ? sheet.rest?.title ?? "" : page.media.effectiveTitle || page.face.source)
        readonly property string artist: sheet.resting ? [sheet.rest?.detail ?? "", page.face.small ? "" : sheet.rest?.when ?? ""].filter(part => part.length > 0).join(" · ") : page.media.effectiveArtist ?? ""

        Rest { visible: !page.known; leaf: sheet; glyph: "music_note"; title: Translation.tr("Not playing"); detail: page.face.small ? "" : Translation.tr("Play something and it shows here") }

        TapHandler { enabled: page.known && (page.face.small || (sheet.rest?.tappable ?? false)); onTapped: sheet.resting && !page.face.hasPlayer ? MprisController.resumeLast() : page.media.togglePlaying() }

        Item {
            id: frame
            visible: page.known && !sheet.whole && (page.face.medium || page.verse)
            width: page.face.medium ? page.height : page.face.dp(60)
            height: width
            IrisArtwork { anchors.fill: parent; visible: sheet.art.length > 0; source: frame.visible ? sheet.art : ""; circular: false; radius: page.face.dp(page.face.medium ? 16 : 12); decodeSize: Math.ceil(frame.width * 2) }
            AlbumPlate { anchors.fill: parent; visible: sheet.art.length === 0; share: 0.14 }
        }
        Mark { visible: page.known && sheet.art.length === 0 && !frame.visible; leaf: sheet; flush: true; text: "music_note"; size: page.face.large ? 44 : 28 }
        Column {
            id: words
            visible: page.known
            x: frame.visible ? frame.width + page.face.dp(18) : 0
            width: page.width - x - (page.face.small && !sheet.resting ? page.face.dp(26) : 0)
            y: page.face.small ? page.height - height : page.verse ? Math.round((frame.height - height) / 2) : page.face.medium ? 0 : foot.y - height - page.face.dp(10)
            FaceText { face: page.face; width: parent.width; text: page.title; size: page.face.small ? 14.5 : page.face.medium ? 17 : 21; weight: Font.Bold; color: sheet.ink; wrapMode: page.verse || page.face.small || page.face.medium && !sheet.resting ? Text.NoWrap : Text.Wrap; maximumLineCount: wrapMode === Text.NoWrap ? 1 : 2 }
            FaceText { face: page.face; width: parent.width; visible: text.length > 0; text: page.artist; size: page.face.small ? 12 : page.face.medium ? 13.5 : 15; weight: Font.DemiBold; color: sheet.ink2 }
        }
        AlbumMusic {
            visible: page.face.small && !sheet.resting && page.known
            anchors.right: parent.right
            y: page.height - height - page.face.dp(4)
            playing: page.face.moving && page.face.playing
            ink: sheet.ink
        }
        AlbumVerse {
            visible: page.verse
            live: visible && page.face.moving
            y: frame.height + page.face.dp(14)
            width: parent.width
            height: foot.y - y - page.face.dp(8)
            ink: sheet.ink
            size: page.face.px(20)
            onSeekRequested: seconds => page.media.seek(seconds)
        }
        Item {
            id: foot
            visible: page.known && !page.face.small
            x: page.face.medium ? words.x : 0
            width: page.width - x
            height: line.height + keys.height
            y: page.height - height
            AlbumLevel {
                id: line
                width: parent.width
                visible: !sheet.resting
                seekable: page.media.effectiveCanSeek
                value: page.face.progress
                ink: sheet.ink
                track: Qt.alpha(sheet.tone.ink, 0.2) // iris-literal: the line still to play, over a picture's colour
                onSeeked: next => page.media.seek(next * page.media.effectiveLength)
            }
            Row {
                id: keys
                y: line.height
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: page.face.dp(page.face.medium ? 10 : 22)
                AlbumMark { anchors.verticalCenter: parent.verticalCenter; size: page.face.dp(page.face.medium ? 26 : 32); ink: sheet.ink; glyph: "fast_rewind"; label: Translation.tr("Previous"); enabled: page.media.effectiveCanGoPrevious; opacity: enabled ? 1 : 0.4; onClicked: page.media.previous() }
                AlbumMark { anchors.verticalCenter: parent.verticalCenter; size: page.face.dp(page.face.medium ? 36 : 44); ink: sheet.ink; glyph: page.face.playing ? "pause" : "play_arrow"; label: page.face.playing ? Translation.tr("Pause") : Translation.tr("Play"); onClicked: sheet.resting && !page.face.hasPlayer ? MprisController.resumeLast() : page.media.togglePlaying() }
                AlbumMark { anchors.verticalCenter: parent.verticalCenter; size: page.face.dp(page.face.medium ? 26 : 32); ink: sheet.ink; glyph: "fast_forward"; label: Translation.tr("Next"); enabled: page.media.effectiveCanGoNext; opacity: enabled ? 1 : 0.4; onClicked: page.media.next() }
            }
        }
    }
}
