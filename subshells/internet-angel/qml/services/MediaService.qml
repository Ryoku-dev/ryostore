/* SPDX-License-Identifier: GPL-3.0-only */
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Mpris

QtObject {
    id: media

    readonly property var players: Mpris.players ? Mpris.players.values : []
    readonly property var activePlayer: {
        var list = players || [];
        for (var i = 0; i < list.length; ++i) {
            if (list[i] && list[i].playbackState === MprisPlaybackState.Playing) return list[i];
        }
        return list.length > 0 ? list[0] : null;
    }

    readonly property bool hasPlayer: !!activePlayer
    readonly property bool isPlaying: !!activePlayer && activePlayer.playbackState === MprisPlaybackState.Playing
    readonly property string title: activePlayer && activePlayer.trackTitle
        ? String(activePlayer.trackTitle) : "INTERNET OVERDOSE"
    readonly property string artist: activePlayer && activePlayer.trackArtist
        ? String(activePlayer.trackArtist) : "NEEDY GIRL OVERDOSE"
    readonly property string album: activePlayer && activePlayer.trackAlbum
        ? String(activePlayer.trackAlbum) : ""
    readonly property string artUrl: activePlayer && activePlayer.trackArtUrl
        ? String(activePlayer.trackArtUrl) : ""
    readonly property real length: activePlayer ? Number(activePlayer.length || 0) : 0
    readonly property real position: activePlayer ? Number(activePlayer.position || 0) : 0
    readonly property real progress: length > 0 ? Math.max(0, Math.min(1, position / length)) : 0

    function togglePlay() {
        if (!activePlayer) return;
        if (typeof activePlayer.togglePlaying === "function") activePlayer.togglePlaying();
        else if (isPlaying) activePlayer.pause();
        else activePlayer.play();
    }

    function next() {
        if (activePlayer && activePlayer.canGoNext) activePlayer.next();
    }

    function previous() {
        if (activePlayer && activePlayer.canGoPrevious) activePlayer.previous();
    }
}
