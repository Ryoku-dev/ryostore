pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "Lyrics.js" as Words
import "../common"

// The words of the song that plays, in time with it (Settings → Sound →
// Lyrics turns them off): a song's title and artist go to lrclib.net to find
// them (lyrics.py), only while a view shows them; for a video lrclib does not
// know, YouTube's own captions, through yt-dlp when it is there. From a
// browser only what is a song by its site or its title, unless every title is allowed: a tab can
// play anything. Nothing is asked while titles are
// hidden, in game mode, or while no view shows the words.
Singleton {
    id: root

    readonly property bool on: Settings.o.lyrics && !Media.hidden && !ShellState.safe && !ShellState.quiet && !ShellState.retired
    // The views that show the words now.
    property var watchers: []
    function hold(who, on) {
        const rest = root.watchers.filter(w => w !== who);
        if (on)
            rest.push(who);
        if (rest.length !== root.watchers.length)
            root.watchers = rest;
    }
    readonly property bool active: root.on && root.watchers.length > 0 && Media.present

    // "" | "search" | "synced" | "plain" | "instrumental" | "none" |
    // "offline" | "browser" (left out on purpose)
    property string state: ""
    property var lines: []
    property bool ofYours: false
    // Captions YouTube wrote by listening: they mishear.
    property bool heard: false
    // Read off the pictures of the video: letters can be taken for others.
    property bool seen: false
    // Being read now; better words may come.
    property bool reading: false
    // The line sung now, and how long it lasts from here (ms, 0 unknown).
    property int index: -1
    property real span: 0
    readonly property string line: root.state === "synced" && root.index >= 0 ? root.lines[root.index]?.[1] ?? "" : ""

    readonly property string cache: (Quickshell.env("XDG_CACHE_HOME") || Quickshell.env("HOME") + "/.cache") + "/sparkfrost/lyrics"
    readonly property string own: Settings.dir + "/lyrics"
    readonly property string script: String(Qt.resolvedUrl("lyrics.py")).replace("file://", "")
    readonly property var player: Media.player
    readonly property bool web: Media.isBrowser(root.player)
    // What was looked for last: the same song is not asked for twice.
    property string asked: ""
    readonly property string song: root.active ? Media.track + "\u0001" + Settings.o.lyricsWeb : ""

    onSongChanged: {
        if (root.song === "" || root.song === root.asked && root.state !== "offline" && !(root.unsure && root.timed))
            return root.follow();
        root.asked = "";
        root.state = "";
        root.lines = [];
        root.index = -1;
        settle.restart();
    }
    // Songs skipped in a row are not all asked for, and a length comes late.
    Timer {
        id: settle
        interval: 1100
        onTriggered: root.look()
    }
    // Some players tell how long a song is seconds after its name: until then
    // it looks like a broadcast.
    property bool unsure: false
    readonly property bool timed: Media.length > 0
    onTimedChanged: if (root.timed && root.unsure && root.song !== "" && root.song === root.asked)
        settle.restart()
    function look() {
        if (root.song === "" || !root.player)
            return;
        const p = root.player, title = String(p.trackTitle ?? ""), length = Media.length;
        root.asked = root.song;
        // What was being read was for the song before.
        root.reading = false;
        if (reader.running)
            reader.running = false;
        root.index = -1;
        root.unsure = !(length > 0);
        // A broadcast or an hour's recording is not a song.
        if (title === "" || Media.isLive(p) || length > 1200) {
            root.state = "none";
            return;
        }
        if (root.web && !Settings.o.lyricsWeb && !Words.musicSite(Media.siteFor(p)) && !Words.songLike(title, p.trackArtist, length)) {
            root.state = "browser";
            return;
        }
        const page = Media.pageOf(p);
        let file = "";
        if (page.startsWith("file:///")) {
            try {
                file = decodeURIComponent(page.slice(7));
            } catch (e) {}
        }
        const pairs = Words.pairs(title, p.trackArtist, root.web);
        // YouTube, or a browser that does not say which page it is (Chromium).
        const site = Media.siteFor(p), video = root.web && (page === "" || /(^|\.)youtube\./.test(site + "."));
        const mine = root.song;
        root.state = "search";
        const ask = [root.cache, root.own, file, String(Math.round(length)), video ? title : "", video ? String(p.trackArtist ?? "") : ""].concat(...pairs);
        finder.run(["python3", "-I", root.script, "get"].concat(ask), out => {
            if (mine !== root.asked)
                return;
            const got = root.take(out);
            // The words written on the video itself, read on this computer:
            // better than what YouTube heard, but it takes half a minute.
            if (!got?.more || !Settings.o.lyricsRead)
                return;
            root.reading = true;
            reader.run(["python3", "-I", root.script, "read"].concat(ask), better => {
                if (mine !== root.asked)
                    return;
                root.reading = false;
                if (better.trim() !== "")
                    root.take(better);
            });
        });
    }
    function take(out) {
        let got = null;
        try {
            got = JSON.parse(out);
        } catch (e) {}
        const lines = Array.isArray(got?.lines) ? got.lines : [];
        // The same again: nothing jumps on the screen.
        if (JSON.stringify(lines) !== JSON.stringify(root.lines)) {
            root.index = -1;
            root.lines = lines;
        }
        root.ofYours = got?.from === "file";
        root.heard = got?.from === "heard";
        root.seen = got?.from === "seen";
        root.state = got?.kind ?? "offline";
        root.follow();
        return got;
    }
    function retry() {
        root.asked = "";
        root.look();
    }

    // ── In time. The next line's own moment is waited for, so nothing runs
    // between two lines; a seek or a pause sets it right.
    readonly property int lead: 220
    property real lastSung: 0
    property real lastClock: 0
    // The song went elsewhere within the line.
    signal jumped
    function now() {
        return (root.player?.position ?? 0) * 1000 - Settings.o.lyricsShift;
    }
    function marks(i) {
        const line = root.lines[i], next = root.lines[i + 1];
        return Words.marks(line, next ? next[0] - line[0] : 0);
    }
    function follow() {
        beat.stop();
        if (!root.active || root.state !== "synced" || !root.player)
            return;
        const sung = root.now(), clock = Date.now();
        // A line comes up a moment before it is sung, to be read in time.
        const now = sung + root.lead;
        const i = Words.lineAt(root.lines, now);
        const jump = Math.abs(sung - root.lastSung - (clock - root.lastClock)) > 200;
        root.lastSung = sung;
        root.lastClock = clock;
        const next = root.lines[i + 1];
        root.span = next ? next[0] - now : 0;
        if (i !== root.index)
            root.index = i;
        else if (jump)
            root.jumped();
        if (next && Media.playing)
            beat.start(Math.max(15, Math.min(4000, next[0] - now + 5)));
    }
    Timer {
        id: beat
        function start(ms) {
            beat.interval = ms;
            beat.restart();
        }
        onTriggered: root.follow()
    }
    Connections {
        target: root.active ? root.player : null
        ignoreUnknownSignals: true
        function onPositionChanged() {
            root.follow();
        }
        function onIsPlayingChanged() {
            root.follow();
        }
    }
    function seekTo(i) {
        const at = root.lines[i]?.[0] ?? -1;
        if (at < 0 || !Media.canSeek)
            return;
        Media.seek((at + Settings.o.lyricsShift + 20) / 1000 / Media.length);
        Qt.callLater(root.follow);
    }
    Connections {
        target: Settings.o
        function onLyricsShiftChanged() {
            root.follow();
        }
        // Turned off: what was kept goes too.
        function onLyricsChanged() {
            if (Settings.o.lyrics)
                return;
            root.asked = "";
            root.state = "";
            root.lines = [];
            root.index = -1;
            cleaner.run(["python3", "-I", root.script, "clear", root.cache], null);
        }
    }
    Cmd {
        id: finder
    }
    Cmd {
        id: reader
    }
    Cmd {
        id: cleaner
    }
}
