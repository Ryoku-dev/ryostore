import QtQuick
import inir.services
import inir.modules.common.widgets
import inir.modules.common.functions
import inir.modules.shared.mediaControls.components
import inir.modules.iris.style
import inir.modules.iris.components
import inir.modules.iris.album.kit

// Now playing on the lock (`lockMedia`): the cover stands large in the middle, its song under it, the line and the three
// keys. Nothing here takes the keyboard: whatever is typed on the lock is the password.
Item {
    id: root
    property Item host: null
    readonly property real d: IrisStyle.density
    // As large as the screen leaves between the clock and the sign-in; where a cover would come out small, the song is a row.
    readonly property real under: words.height + line.height + keys.height + Math.round(20 * root.d)
    readonly property real spare: (root.host?.roomHeight ?? 1080) - root.under
    readonly property bool row: root.spare < 150 * root.d
    readonly property real side: Math.round(root.row ? 64 * root.d : Math.min(300 * root.d, root.spare))
    readonly property real wide: root.row ? Math.round(380 * root.d) : Math.max(root.side, Math.round(260 * root.d))
    readonly property bool playing: media.effectiveIsPlaying
    implicitWidth: root.wide
    implicitHeight: root.row ? root.side + Math.round(10 * root.d) + line.height : root.side + root.under

    PlayerBase { id: media; player: MprisController.activePlayer; positionUpdatesActive: root.visible }

    IrisArtwork {
        property real breath: root.playing || root.row ? 1 : 0.86
        Behavior on breath { NumberAnimation { duration: IrisStyle.duration(560); easing.type: Easing.OutBack; easing.overshoot: 1.2 } }
        x: root.row ? 0 : Math.round((root.wide - root.side) / 2)
        width: root.side
        height: root.side
        scale: breath
        source: MediaArtwork.displaySource
        decodeSize: root.side * 2
        radius: IrisStyle.radiusTile
    }
    Column {
        id: words
        x: root.row ? root.side + Math.round(12 * root.d) : 0
        y: root.row ? Math.round((root.side - height) / 2) : root.side + Math.round(16 * root.d)
        width: root.row ? keys.x - x - Math.round(8 * root.d) : root.wide
        IrisMarquee {
            width: parent.width
            text: StringUtils.cleanMusicTitle(media.effectiveTitle ?? "")
            color: IrisStyle.onMedia
            pixelSize: IrisStyle.typeHeadline
            weight: Font.Bold
            running: root.visible
        }
        IrisMarquee {
            width: parent.width
            text: media.effectiveArtist ?? ""
            color: IrisStyle.onMediaSecondary
            pixelSize: IrisStyle.typeBody
            running: root.visible
        }
    }
    AlbumLevel {
        id: line
        y: root.row ? root.side + Math.round(10 * root.d) : words.y + words.height + Math.round(4 * root.d)
        width: root.wide
        visible: media.effectiveLength > 0 || media.effectiveIsLive
        activeFocusOnTab: false
        seekable: media.effectiveCanSeek && !media.effectiveIsLive
        value: media.effectiveIsLive ? 1 : media.effectiveLength > 0 ? media.effectivePosition / media.effectiveLength : 0
        ink: IrisStyle.onMedia
        track: IrisStyle.onMediaFillHover
        onSeeked: next => media.seek(next * media.effectiveLength)
    }
    Row {
        id: keys
        x: root.row ? root.wide - width : Math.round((root.wide - width) / 2)
        y: root.row ? Math.round((root.side - height) / 2) : line.y + line.height
        spacing: Math.round((root.row ? 0 : 8) * root.d)
        Key { size: Math.round(26 * root.d); glyph: "fast_rewind"; label: Translation.tr("Previous track"); enabled: media.effectiveCanGoPrevious; onClicked: media.previous() }
        Key { size: Math.round(34 * root.d); implicitWidth: Math.round((root.row ? 46 : 60) * root.d); implicitHeight: Math.round(46 * root.d); glyph: root.playing ? "pause" : "play_arrow"; label: root.playing ? Translation.tr("Pause") : Translation.tr("Play"); onClicked: media.togglePlaying() }
        Key { size: Math.round(26 * root.d); glyph: "fast_forward"; label: Translation.tr("Next track"); enabled: media.effectiveCanGoNext; onClicked: media.next() }
    }
    component Key: AlbumMark { ink: IrisStyle.onMedia; activeFocusOnTab: false }
}
