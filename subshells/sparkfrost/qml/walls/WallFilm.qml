import QtQuick
import QtMultimedia

// A few silent seconds of a wallpaper, going round. On its own in a file, so
// that where Qt has no multimedia the page only stays still.
Item {
    id: root

    property url film
    property bool playing: false
    // A picture has really come.
    readonly property bool ready: player.position > 0 && player.source == root.film && root.film != ""

    MediaPlayer {
        id: player
        source: root.film
        videoOutput: out
        loops: MediaPlayer.Infinite
        onSourceChanged: root.turn()
        onMediaStatusChanged: if (player.mediaStatus === MediaPlayer.LoadedMedia)
            root.turn()
    }
    onPlayingChanged: root.turn()
    function turn() {
        if (root.playing && root.film != "")
            player.play();
        else
            player.pause();
    }
    VideoOutput {
        id: out
        anchors.fill: parent
        fillMode: VideoOutput.Stretch
    }
}
