pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import shell.services as Ryoku
import "../../config"

// A local .lrc first, then the synced lyrics Ryoku's music service finds (LRCLIB, cached).
// NetEase is left out: Ryoku's service owns every lyrics request and does not ask it.
Singleton {
    id: root

    property string trackArtist
    property string trackTitle
    property string trackAlbum
    property real trackDuration
    property real offset: 0

    property int preferredBackend: GlobalConfig.services.lyricsBackend
    readonly property int backend: useLocal ? LyricsBackend.Local : LyricsBackend.LRCLIB
    readonly property bool useLocal: preferredBackend === LyricsBackend.Local || (preferredBackend === LyricsBackend.Auto && localLines.length > 0)
    readonly property bool online: !useLocal && Ryoku.Music.title.trim() === trackTitle && !!trackTitle

    property var localLines: []
    readonly property var lines: useLocal ? localLines : online && Ryoku.Music.synced ? Ryoku.Music.lines.map(l => ({
                time: Number(l.t),
                text: l.text
            })) : []
    readonly property list<string> lyrics: lines.map(l => l.text)
    readonly property bool hasLyrics: lines.length > 0
    readonly property bool loading: localFile.loading || (online && Ryoku.Music.searching)

    readonly property LyricCandidate selectedCandidate: LyricCandidate {
        backend: root.backend
        key: root.hasLyrics ? (root.useLocal ? localFile.path : root.trackTitle) : ""
        title: root.trackTitle
        artist: root.trackArtist
        album: root.trackAlbum
        duration: root.trackDuration
    }
    readonly property list<LyricCandidate> lyricCandidates: hasLyrics ? [selectedCandidate] : []

    // Upstream calls this from a binding: reading the track here would tie that binding to it.
    function setTrack(artist: string, title: string, album = "", duration = 0): void {
        Qt.callLater(applyTrack, artist, title, album, duration);
    }

    function applyTrack(artist: string, title: string, album: string, duration: real): void {
        if (artist.trim() === trackArtist && title.trim() === trackTitle && album === trackAlbum && duration === trackDuration)
            return;
        trackArtist = artist.trim();
        trackTitle = title.trim();
        trackAlbum = album;
        trackDuration = duration;
        offset = 0;
        localLines = [];
        const part = s => s.replace(/[\\/:*?"<>|]/g, "_").trim();
        localFile.loading = !!(artist || title);
        localFile.path = artist || title ? `${GlobalConfig.paths.lyricsDir}/${part(artist)} - ${part(title)}.lrc` : "";
    }

    function clearTrack(): void {
        setTrack("", "");
    }

    function refresh(): void {
        localFile.reload();
    }

    function parse(text: string): var {
        const out = [];
        const stamp = /\[(\d+):(\d+(?:\.\d+)?)\]/g;
        for (const line of text.split("\n")) {
            const text = line.replace(stamp, "").trim();
            line.replace(stamp, (_, minutes, seconds) => out.push({
                    time: Number(minutes) * 60 + Number(seconds),
                    text
                }));
        }
        return out.sort((a, b) => a.time - b.time);
    }

    function indexForTime(time: real): int {
        const target = time - offset + 0.1;
        const next = lines.findIndex(l => l.time > target);
        return next < 0 ? lines.length - 1 : next - 1;
    }

    function timeForIndex(index: int): real {
        return index >= 0 && index < lines.length ? lines[index].time + offset : -1;
    }

    onPreferredBackendChanged: GlobalConfig.services.lyricsBackend = preferredBackend

    Connections {
        function onLyricsBackendChanged(): void {
            root.preferredBackend = GlobalConfig.services.lyricsBackend;
        }

        target: GlobalConfig.services
    }

    FileView {
        id: localFile

        property bool loading: false

        printErrors: false
        onLoaded: {
            root.localLines = root.parse(text());
            loading = false;
        }
        onLoadFailed: loading = false
    }
}
