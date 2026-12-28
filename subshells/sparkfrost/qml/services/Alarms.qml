pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import "../common"
import "AlarmWords.js" as Words

// Timers and alarms, set from the launcher ("20 min pizza", "alarm 7:30") or
// in Settings → System. They are kept in $XDG_STATE_HOME/sparkfrost, so they
// outlive a restart; a time that passed while the computer slept or was off
// is told once it is back. They ring in game mode too: you asked for them.
Singleton {
    id: root

    // [{ id, kind, at (ms), span (s), hour, minute, every, label }], soonest first
    property var list: []
    property bool loaded: false
    property var ringing: null
    readonly property int count: root.list.length

    function read(text) {
        return Words.read(text, Date.now());
    }
    function asks(text) {
        return Words.asks(text);
    }
    function add(what) {
        const now = Date.now();
        const it = Object.assign({}, what, {
            id: now + Math.floor(Math.random() * 1000),
            at: what.kind === "timer" ? now + what.span * 1000 : Words.next(what.hour, what.minute, what.every, now)
        });
        root.put(root.list.concat([it]));
        root.now = now;
    }
    function drop(id) {
        root.put(root.list.filter(a => a.id !== id));
    }
    function put(list) {
        root.list = list.slice().sort((a, b) => a.at - b.at).slice(0, 50);
        saved.items = root.list;
        if (!ShellState.retired)
            file.writeAdapter();
        root.aim();
    }

    // ── What is said about one
    function titleOf(a) {
        if (a.label !== "" && a.label !== undefined)
            return a.label;
        return a.kind === "timer" ? I18n.t("alTimer") + " " + Words.spell(a.span) : I18n.t("alAlarm");
    }
    function timeOf(a) {
        return I18n.time(new Date(a.at), false);
    }
    function detailOf(a) {
        const often = a.every === "day" ? " · " + I18n.t("alDaily") : a.every === "work" ? " · " + I18n.t("alWork") : "";
        const d = new Date(a.at), today = new Date(root.now).toDateString() === d.toDateString();
        return (a.kind === "timer" ? Words.spell(a.span) + " · " : "") + I18n.t(today ? "alRingsAt" : "alRingsTomorrow").replace("%1", root.timeOf(a)) + often;
    }

    // ── The clock's ring: the timer that ends first
    readonly property var running: root.list.find(a => a.kind === "timer") ?? null
    property real now: Date.now()
    readonly property real share: root.running ? Math.max(0, Math.min(1, (root.running.at - root.now) / (root.running.span * 1000))) : 0
    readonly property string leftText: root.running ? Words.left(root.running.at - root.now) : ""
    Timer {
        // A look a second while a timer's countdown is on the bar; in game
        // mode, or with nobody there, only `watch` below.
        interval: 1000
        repeat: true
        triggeredOnStart: true
        running: root.running !== null && !ShellState.quiet && !AmbientClock.resting
        onTriggered: root.now = Date.now()
    }

    // ── Waiting. Never longer than half a minute at once, since a timer does
    // not count the time a computer sleeps or a clock that is set.
    function aim() {
        watch.stop();
        if (root.list.length === 0 || ShellState.retired)
            return;
        watch.interval = Math.max(20, Math.min(30000, root.list[0].at - Date.now()));
        watch.start();
    }
    Timer {
        id: watch
        onTriggered: {
            root.now = Date.now();
            const due = root.list.filter(a => a.at <= root.now);
            if (due.length > 0) {
                const again = due.filter(a => a.kind === "alarm" && a.every).map(a => Object.assign({}, a, {
                        at: Words.next(a.hour, a.minute, a.every, root.now)
                    }));
                root.put(root.list.filter(a => !due.includes(a)).concat(again));
                for (const a of due)
                    root.ring(a);
            } else {
                root.aim();
            }
        }
    }
    Connections {
        target: ShellState
        function onRetiredChanged() {
            if (ShellState.retired) {
                watch.stop();
                root.quiet();
            } else {
                file.reload();
            }
        }
    }

    // ── Ringing: a card that stays, and the sound (two minutes at most)
    function ring(a) {
        const late = root.now - a.at > 90000;
        const card = {
            alarm: true,
            appName: I18n.t(a.kind === "timer" ? "alTimer" : "alAlarm"),
            summary: a.kind === "timer" && !a.label ? I18n.t("alUp") : root.titleOf(a),
            body: late ? I18n.t("alMissed").replace("%1", root.timeOf(a)) : a.kind === "timer" ? Words.spell(a.span) : root.timeOf(a),
            urgency: 2,
            actions: []
        };
        card.actions = [
            {
                identifier: "stop",
                text: I18n.t("alStop"),
                invoke: () => root.quiet()
            },
            {
                identifier: "later",
                text: I18n.t("alLater"),
                invoke: () => {
                    root.quiet();
                    root.add({
                        kind: "timer",
                        span: 300,
                        label: root.titleOf(a)
                    });
                }
            }
        ];
        Notifs.show(card);
        root.ringing = card;
        if (!late)
            root.play();
    }
    function quiet() {
        root.ringing = null;
        root.playing = false;
        player.running = false;
        limit.stop();
    }

    // ── The sound: one of ours, or any file of yours
    property bool playing: false
    property int fails: 0
    readonly property string sound: {
        const s = Settings.o.alarmSound;
        if (s === "custom" && Settings.o.alarmFile !== "")
            return Settings.o.alarmFile.replace(/^file:\/\//, "").replace(/^~/, Quickshell.env("HOME"));
        return root.ownSound(s);
    }
    // Each by its full name: Ryoku's store check follows the files a shell uses.
    readonly property var sounds: ({
            ice: Qt.resolvedUrl("../assets/sounds/ice.oga"),
            bell: Qt.resolvedUrl("../assets/sounds/bell.oga"),
            soft: Qt.resolvedUrl("../assets/sounds/soft.oga")
        })
    function ownSound(name) {
        const which = ["ice", "bell", "soft"].includes(name) ? name : Theme.ryoku ? "bell" : "ice";
        return String(root.sounds[which]).replace("file://", "");
    }
    property string file_: ""
    function play() {
        root.fails = 0;
        root.file_ = root.sound;
        root.playing = Settings.o.alarmSound !== "none";
        limit.restart();
        player.running = false;
        player.running = root.playing;
    }
    // To hear the choice in Settings: once, and again to stop.
    property bool trying: false
    function attempt() {
        if (root.trying || root.playing) {
            root.trying = false;
            root.quiet();
            return;
        }
        root.fails = 0;
        root.file_ = root.sound;
        root.trying = true;
        player.running = true;
    }
    Timer {
        id: limit
        interval: 120000
        onTriggered: {
            root.playing = false;
            player.running = false;
        }
    }
    Process {
        id: player
        property real since: 0
        // PipeWire's own player knows wav, ogg, flac and mp3; the others,
        // where one is installed, know the rest.
        command: ["sh", "-c", 'v=$2; case "$1" in *.[wW][aA][vV]|*.og[ga]|*.OGG|*.[fF][lL][aA][cC]|*.[mM][pP]3) command -v pw-play >/dev/null 2>&1 && [ "$3" = 0 ] && exec pw-play --media-role Alarm --volume "$(awk "BEGIN{print $v/100}")" "$1";; esac; ' + 'command -v ffplay >/dev/null 2>&1 && exec ffplay -v quiet -nodisp -autoexit -volume "$v" "$1"; command -v mpv >/dev/null 2>&1 && exec mpv --no-config --no-video --really-quiet --volume="$v" -- "$1"; exec paplay "$1"', "sh", root.file_, String(Math.max(5, Math.min(100, Settings.o.alarmVolume))), String(root.fails)]
        onStarted: player.since = Date.now()
        onExited: code => {
            root.trying = false;
            if (!root.playing)
                return;
            // A file that cannot be played: another player, then our own sound.
            if (code !== 0 || Date.now() - player.since < 150) {
                root.fails++;
                if (root.fails === 2)
                    root.file_ = root.ownSound("");
                if (root.fails > 3) {
                    root.playing = false;
                    return;
                }
            }
            again.restart();
        }
    }
    Timer {
        id: again
        interval: 500
        onTriggered: if (root.playing)
            player.running = true
    }

    readonly property string stateDir: (Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")) + "/sparkfrost"
    FileView {
        id: file
        path: root.stateDir + "/alarms.json"
        printErrors: false
        onLoaded: {
            root.list = Array.from(saved.items ?? []).filter(a => a && isFinite(a.at)).sort((a, b) => a.at - b.at);
            root.loaded = true;
            root.aim();
        }
        onLoadFailed: root.loaded = true
        JsonAdapter {
            id: saved
            property var items: []
        }
    }
    Component.onCompleted: Quickshell.execDetached(["mkdir", "-p", root.stateDir])
}
