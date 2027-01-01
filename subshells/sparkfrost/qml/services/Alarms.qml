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

    // [{ id, kind, at (ms), span (s), hour, minute, every, label }], soonest
    // first; an alarm may say more of itself, else the settings do:
    //   sound (Sounds), volume (5..100), rise, snooze and length (minutes)
    //   off    it waits, and does not ring;  kept  rung once, it turns off and
    //          stays in the list
    property var list: []
    property bool loaded: false
    // The file is there and cannot be read: it is not written over.
    property bool sealed: false
    property var ringing: []
    readonly property int count: root.list.length

    function read(text) {
        return Words.read(text, Date.now());
    }
    function asks(text) {
        return Words.asks(text);
    }
    // `more`: one that must come though the list is full (a few minutes more).
    function add(what, more) {
        if (root.list.length >= 50 && more !== true) {
            Notifs.show(Alerts.card(I18n.t("alAlarm"), I18n.t("alFull"), "", "alarm"));
            return;
        }
        const now = Date.now();
        const it = Object.assign({}, what, {
            id: now + Math.floor(Math.random() * 1000),
            at: what.kind === "timer" ? now + what.span * 1000 : Words.next(what.hour, what.minute, what.every, now)
        });
        root.put(root.list.concat([it]));
        root.now = now;
    }
    // Changed, it rings at its next time.
    function edit(id, what) {
        root.put(root.list.map(a => {
            if (a.id !== id)
                return a;
            const b = Object.assign({}, a, what);
            return b.kind === "alarm" ? Object.assign(b, {
                at: Words.next(b.hour, b.minute, b.every, Date.now())
            }) : b;
        }));
    }
    function turn(id, on) {
        root.edit(id, {
            off: !on
        });
    }
    function drop(id) {
        root.put(root.list.filter(a => a.id !== id));
    }
    function put(list) {
        root.list = list.slice().sort((a, b) => a.at - b.at);
        saved.items = root.list;
        if (!ShellState.retired && !root.sealed)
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
        const often = root.often(a) === "" ? "" : " · " + root.often(a);
        const d = new Date(a.at), today = new Date(root.now).toDateString() === d.toDateString();
        return (a.kind === "timer" ? Words.spell(a.span) + " · " : "") + I18n.t(today ? "alRingsAt" : "alRingsTomorrow").replace("%1", root.timeOf(a)) + often;
    }

    function often(a) {
        return a.every === "day" ? I18n.t("alDaily") : a.every === "work" ? I18n.t("alWork") : Words.days(a.every).map(d => root.dayName(d)).join(", ");
    }
    // Sunday is 0; 7 January 2024 was one.
    function dayName(d) {
        return I18n.cap(new Date(2024, 0, 7 + d).toLocaleDateString(I18n.locale, "ddd").replace(".", ""));
    }
    // What it does when it rings.
    function manner(a) {
        return {
            sound: a?.sound ?? Settings.o.alarmSound,
            volume: a?.volume ?? Settings.o.alarmVolume,
            rise: a?.rise ?? Settings.o.alarmRise,
            snooze: a?.snooze ?? Settings.o.alarmSnooze,
            length: a?.length ?? Settings.o.alarmLength
        };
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
    // In another time zone half past seven is another moment. Those already
    // due are left: they were missed.
    function settle() {
        Date.timeZoneUpdated();
        const now = Date.now(), list = root.list.map(a => {
            const d = new Date(a.at);
            if (a.kind !== "alarm" || a.at <= now || (d.getHours() === a.hour && d.getMinutes() === a.minute))
                return a;
            const at = Words.next(a.hour, a.minute, a.every, now);
            return at === a.at ? a : Object.assign({}, a, {
                at: at
            });
        });
        if (list.some((a, i) => a !== root.list[i]))
            root.put(list);
    }
    function aim() {
        watch.stop();
        const first = root.list.find(a => !a.off);
        if (!first || ShellState.retired)
            return;
        watch.interval = Math.max(20, Math.min(30000, first.at - Date.now()));
        watch.start();
    }
    Timer {
        id: watch
        onTriggered: {
            root.settle();
            root.now = Date.now();
            const due = root.list.filter(a => !a.off && a.at <= root.now);
            if (due.length > 0) {
                const again = due.filter(a => a.kind === "alarm" && (a.every || a.kept)).map(a => Object.assign({}, a, {
                        off: !a.every,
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

    // ── Ringing: a card that stays, and the sound, for as long as it was set
    function ring(a) {
        const late = root.now - a.at > 90000, how = root.manner(a);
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
                invoke: () => root.hush(card)
            },
            {
                identifier: "later",
                text: I18n.t("alLater").replace("%1", how.snooze),
                invoke: () => {
                    root.hush(card);
                    root.add({
                        kind: "timer",
                        span: how.snooze * 60,
                        label: root.titleOf(a),
                        sound: how.sound,
                        volume: how.volume,
                        rise: how.rise,
                        snooze: how.snooze,
                        length: how.length
                    }, true);
                }
            }
        ];
        Notifs.show(card);
        if (late)
            return;
        // One without a sound leaves another's alone.
        if (Sounds.path(how.sound) === "")
            return;
        root.ringing = root.ringing.concat([card]);
        root.play(how);
    }
    // Stopping one leaves another that rings with it ringing.
    function hush(card) {
        root.ringing = root.ringing.filter(c => c !== card && Notifs.popups.includes(c));
        if (root.ringing.length === 0)
            root.quiet();
    }
    function quiet() {
        root.ringing = [];
        player.stop();
    }

    // ── The sound
    readonly property bool playing: player.playing
    function play(how) {
        player.volume = how.volume;
        player.rise = how.rise ? 30 : 0;
        player.most = how.length * 60;
        player.play(Sounds.path(how.sound));
    }
    SoundPlayer {
        id: player
        loop: true
        spare: Sounds.fallback("")
    }

    readonly property string stateDir: (Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")) + "/sparkfrost"
    FileView {
        id: file
        path: root.stateDir + "/alarms.json"
        printErrors: false
        onLoaded: {
            root.sealed = false;
            // Cut short or not ours: kept beside before anything is written.
            try {
                JSON.parse(file.text());
            } catch (e) {
                Quickshell.execDetached(["cp", "-p", file.path, file.path + ".broken"]);
            }
            root.list = Array.from(saved.items ?? []).filter(a => a && isFinite(a.at)).sort((a, b) => a.at - b.at);
            root.loaded = true;
            root.settle();
            root.aim();
        }
        onLoadFailed: error => {
            root.sealed = error !== FileViewError.FileNotFound;
            root.loaded = true;
        }
        JsonAdapter {
            id: saved
            property var items: []
        }
    }
    Component.onCompleted: Quickshell.execDetached(["mkdir", "-p", root.stateDir])
}
