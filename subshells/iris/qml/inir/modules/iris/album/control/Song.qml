import QtQuick
import inir.services
import inir.modules.common.functions
import inir.modules.common.widgets
import inir.modules.iris.components
import inir.modules.iris.pieces
import inir.modules.iris.style
import inir.modules.iris.album.kit

// What plays, in the Control Center (`controlMedia`): its cover, melting into the panel where the words and the keys stand.
// With nothing playing it is the music app and its offer.
Item {
    id: root
    property Item host: null
    readonly property var media: root.host?.playback ?? null
    readonly property bool playing: root.host?.hasPlayer ?? false
    readonly property bool row: root.host?.strip || root.host?.wide || false
    readonly property bool strip: root.host?.strip ?? false
    readonly property string art: root.playing ? String(MediaArtwork.displaySource ?? "") : ""
    readonly property real d: IrisStyle.density
    readonly property real pad: Math.round((root.strip ? 8 : 12) * root.d)

    // ── Nothing playing ──
    Item {
        anchors.fill: parent
        visible: !root.playing
        opacity: IrisPieces.musicLaunch === "opening" ? 0.7 : 1
        Behavior on opacity { NumberAnimation { duration: IrisStyle.duration(200); easing.type: IrisStyle.feedbackEasing } }
        Column {
            id: offer
            width: parent.width
            y: root.row ? Math.round((parent.height - height) / 2) : parent.height - height - root.pad
            AlbumWords { width: parent.width; text: Translation.tr("Not playing"); font.pixelSize: IrisStyle.typeLabel; color: IrisTone.ink }
            AlbumWords { width: parent.width; voice: "detail"; text: IrisPieces.musicDetail; color: IrisTone.ink2 }
        }
        AlbumAppIcon {
            visible: !root.row && IrisPieces.musicAppIcon.length > 0
            y: offer.y - height - Math.round(10 * root.d)
            size: Math.round(30 * root.d)
            icon: IrisPieces.musicAppIcon
        }
    }

    // ── A song ──
    IrisArtwork {
        id: cover
        visible: root.art.length > 0
        source: root.art
        width: root.row ? Math.round(root.height * 1.2) : root.width
        height: root.row ? root.height : Math.round(root.height * 0.78)
        radius: IrisStyle.radiusChip
        circular: false
        melt: 1
        way: root.row ? 0 : 90
        start: root.row ? 0.5 : 0.36
        end: 1
    }
    Item {
        visible: root.playing
        anchors.fill: parent
        Column {
            id: words
            x: root.row && cover.visible ? cover.width : 0
            width: parent.width - x - (root.strip ? keys.width + root.pad : 0)
            y: root.strip ? Math.round((parent.height - height) / 2) : keys.y - height - Math.round(2 * root.d)
            AlbumWords { width: parent.width; text: root.media?.effectiveTitle ?? ""; font.pixelSize: IrisStyle.typeLabel; color: IrisTone.ink }
            AlbumWords { width: parent.width; visible: text.length > 0; voice: "small"; text: root.media?.effectiveArtist ?? ""; color: IrisTone.ink2 }
        }
        Row {
            id: keys
            readonly property real side: Math.round(28 * root.d)
            x: root.strip ? parent.width - width - Math.round(4 * root.d) : words.x - Math.round(5 * root.d)
            y: root.strip ? Math.round((parent.height - height) / 2) : parent.height - height - Math.round(6 * root.d)
            spacing: Math.round((root.strip ? 0 : 8) * root.d)
            enabled: root.host?.live ?? true
            component Key: AlbumMark { anchors.verticalCenter: parent.verticalCenter; implicitWidth: keys.side; ink: IrisTone.ink; size: Math.round(18 * root.d) }
            Key { glyph: "fast_rewind"; label: Translation.tr("Previous"); enabled: root.media?.effectiveCanGoPrevious ?? false; onClicked: root.media.previous() }
            Key { glyph: root.media?.effectiveIsPlaying ? "pause" : "play_arrow"; label: root.media?.effectiveIsPlaying ? Translation.tr("Pause") : Translation.tr("Play"); size: Math.round(24 * root.d); implicitWidth: Math.round(36 * root.d); onClicked: root.media.togglePlaying() }
            Key { glyph: "fast_forward"; label: Translation.tr("Next"); enabled: root.media?.effectiveCanGoNext ?? false; onClicked: root.media.next() }
        }
    }
}
