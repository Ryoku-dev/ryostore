import QtQuick
import inir.services
import inir.modules.common.widgets
import inir.modules.common
import inir.modules.shared.mediaControls.components
import inir.modules.iris.style
import inir.modules.iris.album.kit

// What the lock stands in while a song has a cover (`lockAir`): the cover's own air over the wallpaper, gone when it stops.
// It follows the player's own switch for the cover behind the words, and the lock's Now playing block.
Item {
    id: root
    property Item host: null
    readonly property bool sung: (root.host?.sings ?? false) && (Config.options?.iris?.player?.artworkBackground ?? true)
        && MediaArtwork.displaySource.length > 0
    opacity: root.sung && media.effectiveIsPlaying ? 1 : 0
    visible: opacity > 0
    Behavior on opacity { NumberAnimation { duration: IrisStyle.duration(700); easing.type: Easing.InOutQuad } }

    PlayerBase { id: media; player: MprisController.activePlayer; positionUpdatesActive: false }
    AlbumMesh {
        anchors.fill: parent
        source: MediaArtwork.displaySource
        page: "black" // iris-literal: the night the cover lights
        night: true
        strength: 0.86
        moving: root.visible
    }
}
