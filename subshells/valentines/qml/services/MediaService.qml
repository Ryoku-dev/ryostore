/* SPDX-License-Identifier: GPL-3.0-only */
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import "../theme"

Singleton {
    id: media

    readonly property var players: Mpris.players.values

    readonly property var activePlayer: {
        var list = players || [];
        if (list.length === 0) return null;

        for (var i = 0; i < list.length; ++i) {
            var id = String(list[i].identity || list[i].dbusName || "").toLowerCase();
            if (id.indexOf("valen") >= 0 && list[i].isPlaying) return list[i];
        }

        for (var j = 0; j < list.length; ++j) {
            if (list[j].isPlaying) return list[j];
        }

        for (var k = 0; k < list.length; ++k) {
            var id2 = String(list[k].identity || list[k].dbusName || "").toLowerCase();
            if (id2.indexOf("valen") >= 0) return list[k];
        }
        return list[0];
    }

    readonly property bool hasPlayer: activePlayer !== null
    readonly property bool playing: hasPlayer && !!activePlayer.isPlaying
    readonly property string playerName: hasPlayer ? String(activePlayer.identity || "Player") : ""
    readonly property bool isValen: playerName.toLowerCase().indexOf("valen") >= 0
    readonly property string title: hasPlayer ? String(activePlayer.trackTitle || "") : ""
    readonly property string artist: hasPlayer ? String(activePlayer.trackArtist || "") : ""
    readonly property string album: hasPlayer ? String(activePlayer.trackAlbum || "") : ""
    readonly property url artUrl: hasPlayer && activePlayer.trackArtUrl ? activePlayer.trackArtUrl : ""
    readonly property real length: hasPlayer && activePlayer.length > 0 ? activePlayer.length : 0
    readonly property bool canSeek: hasPlayer && !!activePlayer.canSeek
    readonly property bool canGoNext: hasPlayer && !!activePlayer.canGoNext
    readonly property bool canGoPrevious: hasPlayer && !!activePlayer.canGoPrevious
    readonly property string trackKey: title + "|" + artist + "|" + String(artUrl)

    property real position: 0
    readonly property real progress: length > 0 ? Math.max(0, Math.min(1, position / length)) : 0

    property bool lyricsRequested: false
    property string lyricsStatus: "idle"
    property var lyricsLines: []
    property string lyricsPlain: ""
    readonly property int currentLyricIndex: {
        if (lyricsStatus !== "synced" || lyricsLines.length === 0) return -1;
        var pos = position + 0.15;
        var idx = -1;
        for (var i = 0; i < lyricsLines.length; ++i) {
            if (lyricsLines[i].time <= pos) idx = i;
            else break;
        }
        return idx;
    }

    function togglePlaying() {
        if (activePlayer) activePlayer.togglePlaying();
    }
    function next() {
        if (activePlayer && activePlayer.canGoNext) activePlayer.next();
    }
    function previous() {
        if (activePlayer && activePlayer.canGoPrevious) activePlayer.previous();
    }
    function seekFraction(frac) {
        if (!activePlayer || !canSeek || length <= 0) return;
        var target = Math.max(0, Math.min(length, frac * length));
        activePlayer.position = target;
        position = target;
    }
    function seekSeconds(sec) {
        if (!activePlayer || !canSeek || length <= 0) return;
        var target = Math.max(0, Math.min(length, sec));
        activePlayer.position = target;
        position = target;
    }

    function formatTime(sec) {
        if (!sec || sec < 0 || isNaN(sec)) return "0:00";
        var total = Math.floor(sec);
        var m = Math.floor(total / 60);
        var s = total % 60;
        return m + ":" + (s < 10 ? "0" + s : s);
    }

    function openPlayerApp() {
        if (isValen) {
            Quickshell.execDetached(["sh", "-c", "valen || true"]);
        } else if (activePlayer && typeof activePlayer.raise === "function") {
            activePlayer.raise();
        }
    }

    readonly property Timer _posTimer: Timer {
        interval: media.lyricsRequested && Runtime.stageOpen ? 120 : 500
        running: media.hasPlayer && media.playing
        repeat: true
        onTriggered: {
            if (media.activePlayer) {
                media.activePlayer.positionChanged();
                media.position = media.activePlayer.position;
            }
        }
    }

    onActivePlayerChanged: {
        position = activePlayer ? activePlayer.position : 0;
    }

    onTrackKeyChanged: {
        position = activePlayer ? activePlayer.position : 0;
        lyricsLines = [];
        lyricsPlain = "";
        lyricsStatus = "idle";
        if (lyricsRequested && title.length > 0) {
            fetchLyrics();
        }
        if (Settings.colorMode === "cover" && String(artUrl).indexOf("file://") === 0) {
            ValenPalette.extractMatugenFromImage(String(artUrl));
        }
    }

    onLyricsRequestedChanged: {
        if (lyricsRequested && lyricsStatus === "idle" && title.length > 0) {
            fetchLyrics();
        }
    }

    function fetchLyrics() {
        if (!title || title.length === 0) {
            lyricsStatus = "none";
            return;
        }
        lyricsStatus = "loading";
        var xhr = new XMLHttpRequest();
        var url = "https://lrclib.net/api/get?track_name=" + encodeURIComponent(title)
            + "&artist_name=" + encodeURIComponent(artist)
            + (album.length > 0 ? "&album_name=" + encodeURIComponent(album) : "")
            + (length > 0 ? "&duration=" + Math.round(length) : "");
        var expectedKey = trackKey;
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return;
            if (media.trackKey !== expectedKey) return;
            if (xhr.status === 200) {
                try {
                    var res = JSON.parse(xhr.responseText);
                    if (res.syncedLyrics && res.syncedLyrics.length > 0) {
                        media.lyricsLines = media._parseLrc(res.syncedLyrics);
                        media.lyricsStatus = media.lyricsLines.length > 0 ? "synced" : "none";
                        return;
                    }
                    if (res.plainLyrics && res.plainLyrics.length > 0) {
                        media.lyricsPlain = res.plainLyrics;
                        media.lyricsStatus = "plain";
                        return;
                    }
                } catch (e) {}
            }
            media.lyricsStatus = "none";
        };
        xhr.open("GET", url);
        xhr.setRequestHeader("User-Agent", "Valentines-Shell/1.0");
        xhr.send();
    }

    function _parseLrc(raw) {
        var out = [];
        var lines = String(raw).split(/\r?\n/);
        var re = /\[(\d+):(\d+(?:\.\d+)?)\]\s*(.*)/;
        for (var i = 0; i < lines.length; ++i) {
            var m = re.exec(lines[i]);
            if (m) {
                var sec = parseInt(m[1], 10) * 60 + parseFloat(m[2]);
                var txt = m[3].trim();
                if (txt.length > 0) out.push({ time: sec, text: txt });
            }
        }
        out.sort(function(a, b) { return a.time - b.time; });
        return out;
    }
}
