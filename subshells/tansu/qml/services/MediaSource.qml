import Quickshell
import QtQuick
import shell.services as Ryoku

// Ryoku adapter for upstream's MediaSource: the player the shell shows comes
// from Ryoku's Media service (one MPRIS pick for the whole shell: the sticky
// "last player that started" rule, with wallpaper and radio players left out),
// so every surface agrees and no second MPRIS watcher runs here.
//
//   player        the MprisPlayer, or null
//   present / playing, title, artist, artUrl
//   changeVolume(direction), togglePlaying(), next(), previous()
Scope {
    id: root

    readonly property var player: Ryoku.Media.player

    // Ryoku's pick already is the last player that started; kept for upstream's API.
    readonly property var lastStarted: root.player

    readonly property bool present: root.player !== null
    readonly property bool playing: Ryoku.Media.playing

    readonly property string title: {
        if (root.player === null)
            return ""
        // A few players report no title at all; name the app instead
        // of showing an empty pill.
        return (root.player.trackTitle || "") !== "" ? root.player.trackTitle : (root.player.identity ?? "")
    }
    readonly property string artist: root.player?.trackArtist ?? ""

    // Cover art from the player; when a browser doesn't hand one over but the
    // tab is a YouTube video, that video's own thumbnail.
    readonly property string artUrl: {
        if (root.player === null)
            return ""
        const direct = root.player.trackArtUrl ?? ""
        return direct !== "" ? direct : root.youtubeThumbnail()
    }

    function youtubeThumbnail() {
        const md = root.player ? root.player.metadata : null
        const url = md ? md["xesam:url"] : undefined
        if (typeof url !== "string")
            return ""
        const m = url.match(/(?:[?&]v=|youtu\.be\/|\/shorts\/)([A-Za-z0-9_-]{11})/)
        return m ? "https://i.ytimg.com/vi/" + m[1] + "/mqdefault.jpg" : ""
    }

    function pickPlayer() {
        return root.player
    }

    // The wheel over the pill changes the player's own volume (MPRIS Volume,
    // 0..1), five points a notch.
    function changeVolume(direction) {
        if (root.player === null || !root.player.volumeSupported || !root.player.canControl)
            return
        root.player.volume = Math.max(0, Math.min(1, (root.player.volume ?? 0) + direction * 0.05))
    }

    readonly property bool volumeAvailable: root.player !== null && root.player.volumeSupported

    function togglePlaying() {
        Ryoku.Media.toggle()
    }

    function next() {
        if (root.player !== null && root.player.canGoNext)
            root.player.next()
    }

    function previous() {
        if (root.player !== null && root.player.canGoPrevious)
            root.player.previous()
    }
}
