/* SPDX-License-Identifier: GPL-3.0-only */
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import "../theme"

Singleton {
    id: media

    property var players: []
    property var activePlayer: null

    property bool hasPlayer: false
    property bool playing: false
    property string playerName: ""
    property bool isValen: false
    property string title: ""
    property string artist: ""
    property string album: ""
    property url artUrl: ""
    property real length: 0
    property bool canSeek: false
    property bool canGoNext: false
    property bool canGoPrevious: false
    property string trackKey: ""

    property real position: 0
    readonly property real progress: length > 0 ? Math.max(0, Math.min(1, position / length)) : 0

    // Per-player latched length and position clock (immune to Firefox/YouTube
    // dropping mpris:length between metadata updates or echoing stale Seeked jumps).
    property var _trackLengths: ({})
    property var _trackClocks: ({})
    property var _seekLocks: ({})
    readonly property real _jumpTolerance: 2.0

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

    function _busKey(p) {
        if (!p) return "";
        try {
            return String(p.dbusName || p.identity || "");
        } catch (e) {
            return "";
        }
    }

    function _metaKeyOf(p) {
        if (!p) return "";
        try {
            return [String(p.trackTitle || ""), String(p.trackArtist || ""), String(p.trackAlbum || "")].join("\u0000");
        } catch (e) {
            return "";
        }
    }

    function _pickActivePlayer(list) {
        if (!list || list.length === 0) return null;
        for (var i = 0; i < list.length; ++i) {
            var p1 = list[i];
            if (!p1) continue;
            try {
                var id = String(p1.identity || p1.dbusName || "").toLowerCase();
                if (id.indexOf("valen") >= 0 && p1.isPlaying) return p1;
            } catch (e) {}
        }
        for (var j = 0; j < list.length; ++j) {
            var p2 = list[j];
            if (!p2) continue;
            try {
                if (p2.isPlaying) return p2;
            } catch (e) {}
        }
        for (var k = 0; k < list.length; ++k) {
            var p3 = list[k];
            if (!p3) continue;
            try {
                var id2 = String(p3.identity || p3.dbusName || "").toLowerCase();
                if (id2.indexOf("valen") >= 0) return p3;
            } catch (e) {}
        }
        return list[0] || null;
    }

    function _noteTrackLength(p) {
        if (!p) return;
        try {
            if (p.lengthSupported !== true) return;
            var len = Number(p.length || 0);
            if (!(len > 0) || isNaN(len) || !isFinite(len)) return;
            var bus = _busKey(p);
            var key = _metaKeyOf(p);
            var known = _trackLengths[bus];
            if (known && known.key === key && Math.abs(known.length - len) < 0.01) return;
            var next = Object.assign({}, _trackLengths);
            next[bus] = { key: key, length: len };
            _trackLengths = next;
        } catch (e) {}
    }

    function _trackLengthOf(p) {
        if (!p) return 0;
        try {
            if (p.lengthSupported === true) {
                var liveLen = Number(p.length || 0);
                if (liveLen > 0 && isFinite(liveLen)) return liveLen;
            }
            var known = _trackLengths[_busKey(p)];
            if (known && known.key === _metaKeyOf(p) && known.length > 0) return known.length;
        } catch (e) {}
        return 0;
    }

    function _resetTrackClock(p) {
        if (!p) return;
        try {
            var bus = _busKey(p);
            var raw = Math.max(0, Number(p.position || 0));
            if (isNaN(raw) || !isFinite(raw)) raw = 0;
            var clock = _trackClocks[bus];
            if (clock) {
                clock.base = raw;
                clock.raw = raw;
                clock.wallMs = Date.now();
                clock.wasPlaying = !!p.isPlaying;
            } else {
                _trackClocks[bus] = {
                    base: raw, raw: raw, wallMs: Date.now(), wasPlaying: !!p.isPlaying
                };
            }
            if (_seekLocks[bus]) delete _seekLocks[bus];
        } catch (e) {}
    }

    function _trackPositionOf(p, len) {
        if (!p) return 0;
        var bus = _busKey(p);
        var now = Date.now();
        var lock = _seekLocks[bus];
        var raw = 0;
        var isPlayingNow = false;
        var rate = 1;
        try {
            raw = Math.max(0, Number(p.position || 0));
            if (isNaN(raw) || !isFinite(raw)) raw = 0;
            isPlayingNow = !!p.isPlaying;
            rate = Number(p.rate || 1) || 1;
        } catch (e) {
            return position;
        }

        if (lock && now < lock.until) {
            var heldSinceSeek = lock.target + (isPlayingNow ? ((now - lock.wallMs) / 1000.0) * rate : 0);
            if (Math.abs(raw - heldSinceSeek) <= _jumpTolerance) {
                delete _seekLocks[bus];
            } else {
                return len > 0 ? Math.max(0, Math.min(len, heldSinceSeek)) : Math.max(0, heldSinceSeek);
            }
        } else if (lock) {
            delete _seekLocks[bus];
        }

        var clock = _trackClocks[bus];
        if (!clock) {
            clock = { base: 0, raw: raw, wallMs: now, wasPlaying: isPlayingNow };
            _trackClocks[bus] = clock;
        } else {
            var elapsed = Math.max(0, (now - clock.wallMs) / 1000.0);
            var expected = clock.raw + (clock.wasPlaying ? elapsed * rate : 0);
            if (Math.abs(raw - expected) > _jumpTolerance) {
                if (len > 0 && raw > len - _jumpTolerance) {
                    var held = Math.min(Math.max(0, clock.raw - clock.base), len);
                    clock.base = raw - held;
                } else {
                    clock.base = 0;
                }
            }
            clock.raw = raw;
            clock.wallMs = now;
            clock.wasPlaying = isPlayingNow;
        }
        var pos = Math.max(0, raw - clock.base);
        return len > 0 ? Math.min(pos, len) : pos;
    }

    function _scheduleSync() {
        syncTimer.restart();
    }

    function _syncSnapshot() {
        var vals = [];
        try {
            vals = (Mpris.players && Mpris.players.values) ? Mpris.players.values.slice() : [];
        } catch (e) {
            vals = [];
        }
        players = vals;

        var p = _pickActivePlayer(vals);
        var playerChanged = (p !== activePlayer);
        activePlayer = p;

        if (!p) {
            hasPlayer = false;
            playing = false;
            playerName = "";
            isValen = false;
            title = "";
            artist = "";
            album = "";
            artUrl = "";
            length = 0;
            canSeek = false;
            canGoNext = false;
            canGoPrevious = false;
            trackKey = "";
            position = 0;
            return;
        }

        _noteTrackLength(p);
        var pName = "Player";
        var pPlaying = false;
        var pTitle = "";
        var pArtist = "";
        var pAlbum = "";
        var pArt = "";
        var pCanSeek = false;
        var pCanNext = false;
        var pCanPrev = false;
        try {
            pName = String(p.identity || "Player");
            pPlaying = !!p.isPlaying;
            pTitle = String(p.trackTitle || "");
            pArtist = String(p.trackArtist || "");
            pAlbum = String(p.trackAlbum || "");
            pArt = p.trackArtUrl ? String(p.trackArtUrl) : "";
            pCanSeek = !!p.canSeek;
            pCanNext = !!p.canGoNext;
            pCanPrev = !!p.canGoPrevious;
        } catch (e) {}

        var nextLen = _trackLengthOf(p);
        var nextKey = pTitle + "|" + pArtist + "|" + pArt;

        hasPlayer = true;
        playing = pPlaying;
        playerName = pName;
        isValen = pName.toLowerCase().indexOf("valen") >= 0;
        title = pTitle;
        artist = pArtist;
        album = pAlbum;
        artUrl = pArt;
        length = nextLen;
        canSeek = pCanSeek;
        canGoNext = pCanNext;
        canGoPrevious = pCanPrev;

        if (playerChanged || nextKey !== trackKey) {
            trackKey = nextKey;
        }
        position = _trackPositionOf(p, nextLen);
    }

    function togglePlaying() {
        if (activePlayer) {
            try { activePlayer.togglePlaying(); } catch (e) {}
            _scheduleSync();
        }
    }
    function next() {
        if (activePlayer && canGoNext) {
            try { activePlayer.next(); } catch (e) {}
            _scheduleSync();
        }
    }
    function previous() {
        if (activePlayer && canGoPrevious) {
            try { activePlayer.previous(); } catch (e) {}
            _scheduleSync();
        }
    }
    function _applySeekTarget(target) {
        if (!activePlayer || !canSeek || length <= 0) return;
        var clamped = Math.max(0, Math.min(length, target));
        var bus = _busKey(activePlayer);
        var now = Date.now();
        _trackClocks[bus] = {
            base: 0,
            raw: clamped,
            wallMs: now,
            wasPlaying: playing
        };
        _seekLocks[bus] = {
            target: clamped,
            wallMs: now,
            until: now + 900
        };
        position = clamped;
        try {
            if (activePlayer.positionSupported !== false) {
                activePlayer.position = clamped;
            }
        } catch (e) {}
    }
    function seekFraction(frac) {
        if (!activePlayer || !canSeek || length <= 0) return;
        var f = Math.max(0, Math.min(1, Number(frac) || 0));
        _applySeekTarget(f * length);
    }
    function seekSeconds(sec) {
        if (!activePlayer || !canSeek || length <= 0) return;
        _applySeekTarget(Number(sec) || 0);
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
            try { activePlayer.raise(); } catch (e) {}
        }
    }

    // Coalesce bursts of MPRIS metadata updates off the Qt property-group stack
    // (works around Qt 6.11.1 SIGSEGV in MprisPlayer::onMetadataChanged -> Qt::endPropertyUpdateGroup).
    readonly property Timer _syncTimer: Timer {
        id: syncTimer
        interval: 32
        repeat: false
        onTriggered: media._syncSnapshot()
    }

    readonly property Connections _playersListConn: Connections {
        target: Mpris.players
        ignoreUnknownSignals: true
        function onValuesChanged() { media._scheduleSync(); }
    }

    readonly property Instantiator _playerWatchers: Instantiator {
        model: Mpris.players
        delegate: QtObject {
            required property var modelData
            property Connections watcher: Connections {
                target: modelData
                ignoreUnknownSignals: true
                function onIsPlayingChanged() { media._scheduleSync(); }
                function onPlaybackStateChanged() { media._scheduleSync(); }
                function onTrackTitleChanged() { media._scheduleSync(); }
                function onTrackArtistChanged() { media._scheduleSync(); }
                function onTrackAlbumChanged() { media._scheduleSync(); }
                function onTrackArtUrlChanged() { media._scheduleSync(); }
                function onLengthChanged() { media._scheduleSync(); }
                function onLengthSupportedChanged() { media._scheduleSync(); }
                function onCanSeekChanged() { media._scheduleSync(); }
                function onCanGoNextChanged() { media._scheduleSync(); }
                function onCanGoPreviousChanged() { media._scheduleSync(); }
                function onMetadataChanged() { media._scheduleSync(); }
                function onUniqueIdChanged() {
                    media._resetTrackClock(modelData);
                    media._scheduleSync();
                }
            }
            Component.onCompleted: {
                media._noteTrackLength(modelData);
                media._scheduleSync();
            }
        }
    }

    Component.onCompleted: _syncSnapshot()

    readonly property Timer _posTimer: Timer {
        interval: media.lyricsRequested && Runtime.stageOpen ? 120 : 500
        running: media.hasPlayer && media.playing
        repeat: true
        onTriggered: {
            if (media.activePlayer) {
                try {
                    media._noteTrackLength(media.activePlayer);
                    var len = media._trackLengthOf(media.activePlayer);
                    if (len !== media.length) media.length = len;
                    media.activePlayer.positionChanged();
                    media.position = media._trackPositionOf(media.activePlayer, len);
                } catch (e) {
                    media._scheduleSync();
                }
            }
        }
    }

    onTrackKeyChanged: {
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
