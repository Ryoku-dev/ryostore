pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../common"

// The player that comes over everything, games too (desktop/PlayerOver.qml):
// whether it is out, what its buttons and keys do, and how loud the music is.
// The volume here is the music's own, the one the mixer shows for its
// program, so a game stays as loud as it was.
Singleton {
    id: root

    readonly property bool on: Settings.o.mpOn && !ShellState.retired
    property bool out: false
    // Who holds it out: the pointer on it.
    property bool held: false
    // Called by its key it takes the keyboard while it is out (arrows, space,
    // Esc): a game lets go of the pointer then, so it can be clicked too.
    // Coming by itself it takes nothing.
    property bool hands: false
    // Counts up at every act, for the card to answer to.
    property int acts: 0
    property string act: ""

    onOnChanged: if (!root.on)
        root.out = false
    Binding {
        target: ShellState
        property: "playerOpen"
        value: root.out
    }
    function show() {
        if (!root.on)
            return;
        root.out = true;
        if (Settings.o.mpStay > 0 && !root.held)
            away.restart();
        else
            away.stop();
    }
    function hide() {
        away.stop();
        root.out = false;
    }
    onOutChanged: if (!root.out)
        root.hands = false
    // One key pressed on it; says whether it was one of its own.
    function key(k) {
        const what = ({
                [Qt.Key_Space]: "play",
                [Qt.Key_Return]: "play",
                [Qt.Key_Enter]: "play",
                [Qt.Key_Left]: "previous",
                [Qt.Key_Right]: "next",
                [Qt.Key_Up]: "up",
                [Qt.Key_Down]: "down",
                [Qt.Key_Tab]: "player"
            })[k];
        if (what)
            root.run(what);
        else if (k === Qt.Key_Escape)
            root.hide();
        else
            return false;
        return true;
    }
    onHeldChanged: {
        if (root.held)
            away.stop();
        else if (root.out && Settings.o.mpStay > 0)
            away.restart();
    }
    Timer {
        id: away
        interval: Math.max(2, Settings.o.mpStay) * 1000
        onTriggered: root.out = root.held
    }
    // A new song brings it out, unless its own panel is open already.
    Connections {
        target: Media
        function onTrackSerialChanged() {
            fresh.restart();
        }
    }
    // A song's words come in pieces, and a list of songs is skipped through.
    Timer {
        id: fresh
        interval: 500
        onTriggered: if (root.on && Settings.o.mpSong && Media.playing && Media.title !== "" && ShellState.openPanel !== "media")
            root.show()
    }

    readonly property var deeds: ["toggle", "play", "next", "previous", "up", "down", "player"]
    // From a key (ipc call sparkfrost player next) or a button.
    // byKey: by a shortcut, whose keys may still be held.
    function run(what, byKey) {
        if (!root.on || !root.deeds.includes(what))
            return;
        if (what === "toggle") {
            if (root.out && root.hands) {
                root.hide();
                return;
            }
            root.hands = true;
            root.show();
            return;
        }
        if (what === "play")
            Media.toggle();
        else if (what === "next")
            root.skip(1, byKey === true);
        else if (what === "previous")
            root.skip(-1, byKey === true);
        else if (what === "up")
            // Muted, it first comes back as loud as it was.
            root.setVolume(root.muted && root.level > 0 ? root.level : root.level + 0.05);
        else if (what === "down") {
            if (!root.muted)
                root.setVolume(root.level - 0.05);
        }
        else
            root.another();
        root.act = what;
        root.acts++;
        root.show();
    }
    // By the player's own word; a feed of clips by its page's key; and with
    // nothing before it, back to the start.
    function skip(by, byKey) {
        const p = Media.player;
        if (by > 0 ? p?.canGoNext : p?.canGoPrevious)
            by > 0 ? p.next() : p.previous();
        else if (!(Media.isBrowser(p) && Pages.turn(p, by, byKey)) && by < 0)
            Media.seek(0);
    }
    function canSkip(by) {
        const p = Media.player;
        return !!p && ((by > 0 ? p.canGoNext : p.canGoPrevious || Media.canSeek) || (Media.isBrowser(p) && Pages.can(p, by)));
    }
    function another() {
        const all = Media.players;
        if (all.length > 1)
            Media.choose(all[(all.indexOf(Media.player) + 1) % all.length]);
    }

    // ── How loud
    // A node says nothing until somebody asks after it.
    SafeTracker {
        objects: root.on ? Mixer.nodes.filter(n => n.audio && n.isStream && n.isSink) : []
    }
    readonly property var streams: root.on && Media.player ? Mixer.streams.filter(s => Media.playerFor(s) === Media.player) : []
    readonly property var stream: root.streams.find(s => (s.audio?.volumes?.length ?? 0) > 0) ?? null
    // "stream" its program, "player" by its own word, "all" the computer's:
    // that one is only shown, for the game would go louder with it.
    readonly property string by: root.stream ? "stream" : Media.player?.volumeSupported && Media.player?.canControl ? "player" : "all"
    readonly property bool canLoud: root.by !== "all"
    readonly property bool muted: root.by === "stream" ? root.stream.audio.muted : root.by === "all" && Audio.muted
    readonly property real level: root.by === "stream" ? root.stream.audio.volume : root.by === "player" ? Media.player.volume : Audio.volume
    readonly property real volume: root.muted ? 0 : root.level
    // Up to all of it; what the mixer has set louder still is not pulled down
    // by asking for more.
    function setVolume(v) {
        const to = Math.max(0, Math.min(Math.max(1, root.level), Math.round(v * 100) / 100));
        if (root.by === "stream")
            root.streams.forEach(s => Mixer.setVolume(s, to));
        else if (root.by === "player")
            Media.player.volume = to;
    }

    // ── Its keys
    // Inside Ryoku its own Hub adds and takes away a shortcut, on whichever
    // compositor, and says no to one that is taken. Elsewhere the command is
    // shown, for your compositor's file.
    readonly property bool binds: Host.inRyoku
    function command(what) {
        return (Host.inRyoku ? "qs -c shell ipc call sparkfrost player " : "sparkfrost player ") + what;
    }
    // Turned on, its keys come back, and the first time it gets one to be
    // called by, if free. Turned off it gives them back: one that does nothing
    // would be lost to every other program.
    property var armed: null
    function arm(yes) {
        root.armed = yes;
        if (!root.binds)
            return;
        const all = Settings.o.mpKeys ?? {}, had = Object.keys(all);
        if (yes && had.length === 0)
            root.bind("toggle", "SUPER + S");
        for (const what of had)
            if (root.deeds.includes(what) && String(all[what]) !== "")
                root.ask({
                    what: what,
                    add: yes ? String(all[what]) : "",
                    drop: yes ? "" : String(all[what]),
                    again: true
                });
    }
    // Turned by other means too: a reset, a copy put back.
    Timer {
        id: settle
        interval: 3000
        running: true
        onTriggered: {
            if (root.armed === null)
                root.armed = Settings.o.mpOn;
            else if (root.armed !== Settings.o.mpOn && !ShellState.retired)
                root.arm(Settings.o.mpOn);
        }
    }
    Connections {
        target: Settings.o
        function onMpOnChanged() {
            settle.restart();
        }
    }
    // What the Hub answered to the last one: { what, text }.
    property var said: ({})
    property var line: []
    property bool binding: false
    function bind(what, keys) {
        if (!root.binds || !root.deeds.includes(what) || !/^[A-Za-z0-9_+ ]{1,60}$/.test(keys || "x"))
            return;
        root.ask({
            what: what,
            add: keys
        });
    }
    // One at a time, in turn.
    function ask(job) {
        root.line = root.line.concat([job]);
        if (!root.binding)
            root.step();
    }
    function step() {
        const job = root.line[0];
        if (!job)
            return;
        root.line = root.line.slice(1);
        const had = String(Settings.o.mpKeys?.[job.what] ?? "");
        const drop = job.drop ?? had;
        if (!job.again && had === job.add) {
            Qt.callLater(root.step);
            return;
        }
        root.binding = true;
        root.said = ({});
        // The new one first: the old one goes only if the new one was taken,
        // and if it will not go, the new one goes back.
        hub.run(["sh", "-c", `unset QS_CONFIG_NAME QS_CONFIG_PATH
hub() { timeout 10 ryoku-hub desktop keybind "$@" 2>&1 >/dev/null; }
no() { printf 'no\\n%s' "$1"; exit; }
[ -z "$1" ] || e=$(hub add "$1" "$3") || no "$e"
[ -z "$2" ] || e=$(hub remove "$2" "$3") || { [ -z "$1" ] || hub remove "$1" "$3" >/dev/null; no "$e"; }
printf 'ok\\n'`, "sh", job.add, drop, root.command(job.what)], text => {
            root.binding = false;
            const lines = String(text ?? "").split("\n"), ok = lines[0] === "ok";
            // Turned off, it is remembered for the next time. One taken away
            // stays as "": known, so that it is not given again by itself.
            if (ok && !job.again || !ok && job.again && job.add !== "") {
                const m = Object.assign({}, Settings.o.mpKeys);
                m[job.what] = ok ? job.add : "";
                Settings.o.mpKeys = m;
            }
            if (!ok) {
                const taken = lines.slice(1).join(" ").match(/already used by (.*)$/);
                root.said = {
                    what: job.what,
                    text: taken ? I18n.t("mpTaken").replace("%1", taken[1].trim().slice(0, 60)) : I18n.t("mpNoBind")
                };
            }
            Qt.callLater(root.step);
        });
    }
    Cmd {
        id: hub
    }
}
