import QtQuick
import inir.services
import inir.modules.common.functions
import inir.modules.common.widgets
import inir.modules.shared.mediaControls.components
import inir.modules.iris.style
import inir.modules.iris.components
import inir.modules.iris.album.kit

// What plays, at the head of Home: its cover standing on the picture, its song and the three keys beside it.
Item {
    id: root

    property bool live: false
    readonly property real d: IrisStyle.density
    readonly property bool present: MprisController.activePlayer !== null && String(media.effectiveTitle ?? "").length > 0
    readonly property real side: Math.round(120 * root.d)
    implicitWidth: root.side + Math.round(20 * root.d) + Math.round(300 * root.d)
    implicitHeight: root.side
    visible: root.present

    PlayerBase {
        id: media
        player: MprisController.activePlayer
        positionUpdatesActive: root.live && root.present
    }
    IrisArtwork {
        id: cover
        property real breath: media.effectiveIsPlaying ? 1 : 0.88
        Behavior on breath { enabled: root.live; NumberAnimation { duration: IrisStyle.duration(520); easing.type: Easing.OutBack; easing.overshoot: 1.2 } }
        width: root.side
        height: root.side
        scale: cover.breath
        source: MediaArtwork.displaySource
        decodeSize: root.side * 2
        radius: IrisStyle.radiusRow
        TapHandler { onTapped: if (media.player?.canRaise) media.player.raise() }
    }
    Column {
        x: root.side + Math.round(20 * root.d)
        width: root.width - x
        anchors.verticalCenter: parent.verticalCenter
        spacing: Math.round(2 * root.d)
        IrisMarquee {
            width: parent.width
            text: StringUtils.cleanMusicTitle(media.effectiveTitle ?? "")
            color: IrisTone.ink
            pixelSize: IrisStyle.typeTitle
            weight: Font.Bold
            running: root.live
        }
        IrisMarquee {
            width: parent.width
            text: media.effectiveArtist ?? ""
            color: IrisTone.ink2
            pixelSize: IrisStyle.typeHeadline
            running: root.live
        }
        Item { width: 1; height: Math.round(6 * root.d) }
        AlbumLevel {
            width: parent.width
            seekable: media.effectiveCanSeek && !media.effectiveIsLive
            value: media.effectiveIsLive ? 1 : media.effectiveLength > 0 ? media.effectivePosition / media.effectiveLength : 0
            ink: IrisTone.ink
            track: IrisTone.line
            onSeeked: next => media.seek(next * media.effectiveLength)
        }
        Row {
            x: -Math.round(10 * root.d)
            AlbumMark { size: Math.round(26 * root.d); ink: IrisTone.ink; glyph: "fast_rewind"; label: Translation.tr("Previous track"); enabled: media.effectiveCanGoPrevious; onClicked: media.previous() }
            AlbumMark { size: Math.round(32 * root.d); implicitWidth: Math.round(56 * root.d); implicitHeight: Math.round(46 * root.d); ink: IrisTone.ink; glyph: media.effectiveIsPlaying ? "pause" : "play_arrow"; label: media.effectiveIsPlaying ? Translation.tr("Pause") : Translation.tr("Play"); onClicked: media.togglePlaying() }
            AlbumMark { size: Math.round(26 * root.d); ink: IrisTone.ink; glyph: "fast_forward"; label: Translation.tr("Next track"); enabled: media.effectiveCanGoNext; onClicked: media.next() }
        }
    }
}
