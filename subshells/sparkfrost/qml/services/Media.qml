pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Mpris
import "MediaMatch.js" as Match
import "../common"

// The player worth showing: the one you picked, else the one playing, else
// the first. Every player is listed too, so a view can offer the choice, and
// a program's sound in the mixer can be paired with the player behind it
// (a YouTube tab with the browser's player, Spotify with Spotify's).
Singleton {
    id: root

    property MprisPlayer manual: null
    // playerctld only repeats the others.
    readonly property var players: Mpris.players.values.filter(p => !/\.playerctld$/.test(p.dbusName))
    // Paused, the one that played last stays: play goes on where you stopped,
    // not in whichever player happens to be first.
    property MprisPlayer lately: null
    readonly property MprisPlayer sounding: root.players.find(p => p.isPlaying) ?? null
    onSoundingChanged: {
        if (!root.sounding)
            return;
        // The same one between two songs is not another.
        const other = root.sounding !== root.lately;
        root.lately = root.sounding;
        // Another one starts while the one you picked is silent.
        if (other && root.manual && !root.manual.isPlaying)
            root.manual = null;
    }
    readonly property MprisPlayer player: {
        const list = root.players;
        if (root.manual && list.includes(root.manual))
            return root.manual;
        return root.sounding ?? (list.includes(root.lately) ? root.lately : list[0]) ?? null;
    }
    readonly property bool present: root.player !== null
    readonly property bool playing: root.player?.isPlaying ?? false
    // The player that sounds now, for a picture that should follow it (the
    // equalizer's half): the first one playing, else the chosen one. Its
    // cover at the sharpest size, with one to fall back to.
    readonly property MprisPlayer audible: root.players.find(p => p.isPlaying) ?? root.player
    readonly property bool anyPlaying: root.audible?.isPlaying ?? false
    readonly property var audibleArt: root.pictureFor(root.audible)
    // With mediaHideTitles everything here that is shown says the program and
    // nothing of the track; `track` is for telling two tracks apart only.
    readonly property bool hidden: Privacy.media
    readonly property string track: (root.player?.trackTitle ?? "") + "\u0001" + (root.player?.trackArtist ?? "")
    readonly property string title: root.titleOf(root.player)
    readonly property string artist: root.hidden ? "" : root.player?.trackArtist ?? ""
    readonly property string album: root.hidden ? "" : Match.linked(root.player?.trackAlbum).album
    readonly property var picture: root.pictureFor(root.player)
    readonly property string art: root.picture.url
    readonly property string artFallback: root.picture.fallback
    readonly property string site: root.siteFor(root.player)
    readonly property bool live: root.isLive(root.player)
    readonly property string source: root.player?.identity ?? ""
    readonly property string desktopEntry: root.player?.desktopEntry ?? ""
    readonly property real length: root.player?.length ?? 0
    readonly property real position: root.player?.position ?? 0
    readonly property real progress: root.length > 0 ? Math.max(0, Math.min(1, root.position / root.length)) : -1
    readonly property bool canSeek: (root.player?.canSeek ?? false) && (root.player?.positionSupported ?? true) && root.length > 0
    readonly property bool canShuffle: root.player?.shuffleSupported ?? false
    readonly property bool shuffle: root.player?.shuffle ?? false
    readonly property bool canLoop: root.player?.loopSupported ?? false
    // "none", "track" or "playlist"
    readonly property string loop: {
        const s = root.player?.loopState;
        if (s === MprisLoopState.Track)
            return "track";
        if (s === MprisLoopState.Playlist)
            return "playlist";
        return "none";
    }
    // Counts up with every new song, so the cards can play their change.
    property int trackSerial: 0

    onTrackChanged: root.trackSerial++

    function titleOf(p) {
        const t = p?.trackTitle ?? "";
        return root.hidden && t !== "" ? I18n.cap(p.identity || I18n.t("program")) : t;
    }

    function choose(p) {
        root.manual = p;
    }

    // The player behind a program's sound, or null (a game, a call).
    function playerFor(stream) {
        if (!stream)
            return null;
        const list = root.players;
        const i = Match.bestPlayer(stream.properties ?? {}, list.map(p => ({
                        identity: p.identity,
                        desktopEntry: p.desktopEntry,
                        dbusName: p.dbusName,
                        isPlaying: p.isPlaying
                    })));
        return i >= 0 ? list[i] : null;
    }
    // A player's picture at its sharpest, with the one it sent to show until
    // that comes: { url, fallback }. A Chromium browser sends a tiny one and
    // no address; WebArt can find the page, if you let it.
    function pictureFor(p) {
        if (!p || root.hidden)
            return {
                url: "",
                fallback: ""
            };
        const page = root.pageOf(p), link = Match.linked(p.trackAlbum);
        const sent = String(p.trackArtUrl ?? "");
        if (link.cover !== "") {
            const pic = Match.pictureOf(link.cover, page);
            return {
                url: pic.url,
                fallback: pic.fallback || sent
            };
        }
        if (page === "" && root.isBrowser(p)) {
            const found = WebArt.pictureFor(p.trackTitle);
            if (found)
                return {
                    url: found.url,
                    fallback: sent || found.fallback
                };
        }
        return Match.pictureOf(sent, page);
    }
    // Where it plays: by the player's own word, or the browser's link.
    function pageOf(p) {
        return String(p?.metadata?.["xesam:url"] ?? "") || Match.linked(p?.trackAlbum).page;
    }
    // Whether a browser here has the link in it.
    readonly property bool linked: root.players.some(p => String(p.trackAlbum ?? "").includes("\u2063"))
    readonly property string unknownPages: root.hidden ? "" : root.players.filter(p => root.isBrowser(p) && root.pageOf(p) === "" && p.trackTitle).map(p => p.trackTitle).join("\n")
    onUnknownPagesChanged: root.askPages()
    Connections {
        target: Settings.o
        function onWebCoversChanged() {
            Qt.callLater(root.askPages);
        }
    }
    function askPages() {
        for (const t of root.unknownPages.split("\n"))
            WebArt.ask(t);
    }
    // youtube.com, twitch.tv …: where a browser's track plays.
    function siteFor(p) {
        return root.hidden ? "" : Match.site(root.pageOf(p));
    }
    // A stream with no end: a live broadcast, a radio.
    function isLive(p) {
        return !!p && p.isPlaying && (p.lengthSupported === false || !(p.length > 0));
    }
    function isBrowser(p) {
        return !!p && Match.isBrowser([p.identity, p.desktopEntry, p.dbusName]);
    }
    function toggleFor(p) {
        if (p?.canTogglePlaying)
            p.togglePlaying();
    }
    function nextFor(p) {
        if (p?.canGoNext)
            p.next();
    }
    function previousFor(p) {
        if (p?.canGoPrevious)
            p.previous();
    }
    // Bring the player's window (the browser tab's window) to the front.
    function raise(p) {
        if (p?.canRaise) {
            p.raise();
            ShellState.close();
        }
    }
    function toggle() {
        if (root.player?.canTogglePlaying)
            root.player.togglePlaying();
    }
    function next() {
        if (root.player?.canGoNext)
            root.player.next();
    }
    function previous() {
        if (root.player?.canGoPrevious)
            root.player.previous();
    }
    function seek(ratio) {
        if (root.canSeek)
            root.player.position = Math.max(0, Math.min(1, ratio)) * root.length;
    }
    function seekBy(seconds) {
        if (root.canSeek)
            root.player.position = Math.max(0, Math.min(root.length, root.position + seconds));
    }
    function toggleShuffle() {
        if (root.canShuffle)
            root.player.shuffle = !root.player.shuffle;
    }
    // None → whole list → this song → none, as most players order them.
    function cycleLoop() {
        if (!root.canLoop)
            return;
        const s = root.player.loopState;
        root.player.loopState = s === MprisLoopState.None ? MprisLoopState.Playlist : (s === MprisLoopState.Playlist ? MprisLoopState.Track : MprisLoopState.None);
    }
    function time(sec) {
        if (!(sec >= 0))
            return "0:00";
        const h = Math.floor(sec / 3600), m = Math.floor(sec % 3600 / 60), s = Math.floor(sec % 60);
        return (h > 0 ? h + ":" + String(m).padStart(2, "0") : m) + ":" + String(s).padStart(2, "0");
    }
    // A player's icon from its desktop entry, or "" when there is none.
    function iconFor(p) {
        const entry = p?.desktopEntry ?? "";
        return entry !== "" ? Quickshell.iconPath(entry, true) : "";
    }

    // MPRIS does not push position updates; ask for them while playing and
    // something shows them (not in game mode or behind full-screen windows,
    // unless a panel is open).
    Timer {
        interval: 1000
        repeat: true
        running: root.playing && !ShellState.retired && ((!ShellState.quiet && !ShellState.covered) || ShellState.panelOpen || ShellState.playerOpen)
        onTriggered: root.player?.positionChanged()
    }

    // For the rest at idle (AmbientClock), which lives in common.
    Binding {
        target: ShellState
        property: "playing"
        value: root.playing
    }
}
