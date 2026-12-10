import QtQuick
import shell.services
import "styles"

// The song as the pill and the card show it. It comes from the shell's Media and
// Music services, or straight from the player the user fixed as the source. It
// keeps the last song while nothing plays, so a piece on its way out never goes
// blank.
Item {
    id: track

    readonly property var player: MediaSource.player
    readonly property bool present: MediaSource.present
    readonly property bool playing: MediaSource.playing
    readonly property bool radio: MediaSource.radio
    // a source the shell's Music service is not following
    readonly property bool own: !MediaSource.automatic && track.player !== Media.player

    // ── the clock ───────────────────────────────────────────────────────
    readonly property real duration: track.radio ? 0
        : !track.own ? Music.duration : track.player.length > 0 ? track.player.length : 0
    readonly property real position: track.own ? track.player.position || 0
        : track.playing || !track.player ? Music.position : track.player.position || 0
    function seek(fraction) {
        if (track.own)
            track.player.position = fraction * track.duration;
        else
            Music.seek(fraction * track.duration);
    }
    // who is watching the clock: a player of our own is asked only then
    property var watchers: []
    function hold(who, on) {
        Music.hold(who, on);
        const others = track.watchers.filter(w => w !== who);
        track.watchers = on ? others.concat([who]) : others;
    }
    Timer {
        interval: 1000
        repeat: true
        triggeredOnStart: true
        running: track.own && track.playing && track.watchers.length > 0
        onTriggered: track.player.positionChanged()
    }

    property string title: ""
    property string artist: ""
    property string album: ""
    // file:// or empty, never a web address
    property string art: ""
    // the player's own name
    property string source: ""

    readonly property var now: !track.present ? null
        : track.own ? [String(track.player.trackTitle || ""), String(track.player.trackArtist || ""),
            String(track.player.trackAlbum || ""), Music.coverFor(track.player), MediaSource.nameOf(track.player)]
        : [Music.title, Music.artist, Music.album, Music.coverFor(track.player), MediaSource.nameOf(track.player)]
    function keep() {
        const n = track.now;
        if (!n)
            return;
        track.title = n[0] || "";
        track.artist = n[1] || "";
        track.album = n[2] || "";
        track.art = n[3] || "";
        track.source = n[4];
    }
    onNowChanged: track.keep()
    Component.onCompleted: track.keep()

    // ── transport ───────────────────────────────────────────────────────
    readonly property bool canToggle: track.present && track.player !== null && track.player.canTogglePlaying
    readonly property bool canPrevious: track.present && track.player !== null && track.player.canGoPrevious
    readonly property bool canNext: track.present && track.player !== null && track.player.canGoNext
    function toggle() { if (track.canToggle) MediaSource.toggle(); }
    function previous() { if (track.canPrevious) track.player.previous(); }
    function next() { if (track.canNext) track.player.next(); }
}
