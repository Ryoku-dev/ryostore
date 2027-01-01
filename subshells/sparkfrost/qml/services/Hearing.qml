pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import "../common"

// Safe listening, after the WHO-ITU standard (H.870): a weekly sound dose,
// estimated, a message when it reaches 100%, and a highest volume that can
// be locked with a PIN.
//
// The dose is energy: sound pressure squared over time, in Pa²h. A week of
// 80 dB(A) for 40 hours is 1.6 Pa²h (adults); the sensitive mode allows
// 75 dB(A), 0.51 Pa²h. It is estimated from what reaches the device (its
// live peak, after the equalizer and every volume) and how loud the device
// is with a full-scale signal at 100% (hearMaxSpl, 100 dB(A) unless you
// set it). The meter gives a block's peak; its loudness is taken as 6 dB below
// it. Music sits 8 to 14 dB below its peaks, and less counts once weighted
// for the ear, so the estimate still errs high; it is not a measurement and
// is never shown as "safe".
// The last seven days are kept in $XDG_STATE_HOME/sparkfrost/hearing.json.
Singleton {
    id: root

    readonly property bool on: Settings.o.hearOn
    readonly property real crest: 6
    readonly property real limit: Settings.o.hearMode === "sensitive" ? 0.51 : 1.6
    // The device that plays (with the equalizer on, the one after it).
    readonly property var device: Eq.device
    // Its own volume, applied after the point the meter listens at.
    readonly property real deviceGain: {
        const a = root.device?.audio;
        if (!a)
            return 1;
        return a.muted ? 0 : Math.pow(a.volume, 3);
    }

    // ── The meter: four readings a second are plenty for a weekly sum.
    LazyLoader {
        id: tap
        active: root.on && root.device !== null && !ShellState.retired
        source: Qt.resolvedUrl("HearTap.qml")
        onItemChanged: {
            if (tap.item) {
                tap.item.node = Qt.binding(() => root.device);
                tap.item.listening = Qt.binding(() => root.on);
            }
        }
    }
    readonly property bool measuring: tap.item !== null

    // Today (as the meter last saw it), its dose so far and the rest of the
    // week's, in Pa²h.
    property string day: ""
    property var days: ({})
    property real todayDose: 0
    readonly property real weekDose: {
        let sum = root.todayDose;
        const now = new Date();
        for (let i = 1; i < 7; i++) {
            sum += Number(root.days[root.dayKey(root.before(now, i))] ?? 0);
        }
        return sum;
    }
    readonly property real percent: root.weekDose / root.limit * 100
    readonly property bool over: root.on && root.percent >= 100

    // By the calendar: a day the clock changes on is not 24 hours long.
    function before(d, n) {
        return new Date(d.getFullYear(), d.getMonth(), d.getDate() - n, 12);
    }
    function dayKey(d) {
        return d.getFullYear() + "-" + String(d.getMonth() + 1).padStart(2, "0") + "-" + String(d.getDate()).padStart(2, "0");
    }

    // The level at the ear, in dB(A): the device at full scale, less how far
    // below full scale the sound plays.
    function levelOf(peak) {
        const a = Math.pow(Math.max(0, peak), 3) * root.deviceGain;
        return a > 1e-6 ? Math.max(80, Math.min(120, Settings.o.hearMaxSpl)) - root.crest + 20 * Math.log10(a) : -Infinity;
    }

    // Counting runs only while something is heard, and stops after 5 s of
    // silence (which adds nothing to the dose).
    property bool playing: false
    property int silentTicks: 0
    readonly property bool heard: (tap.item?.peak ?? 0) > 0
    onHeardChanged: if (root.heard)
        root.playing = true
    Timer {
        interval: 250
        repeat: true
        running: root.measuring && root.playing
        onTriggered: {
            root.silentTicks = root.heard ? 0 : root.silentTicks + 1;
            if (root.silentTicks >= 20) {
                root.silentTicks = 0;
                root.playing = false;
            }
            root.turn();
            const level = root.levelOf(tap.item?.peak ?? 0);
            if (!isFinite(level))
                return;
            // Pa² for 0.25 s, in hours.
            root.todayDose += 4e-10 * Math.pow(10, level / 10) * (0.25 / 3600);
        }
    }

    // A new day: yesterday goes into the week's list, and is counted there
    // only. The day turns with nothing playing too.
    function turn() {
        const key = root.dayKey(new Date());
        if (key === root.day)
            return;
        const was = root.day, dose = root.todayDose;
        root.todayDose = Number(root.days[key] ?? 0);
        if (was !== "") {
            const all = Object.assign({}, root.days);
            all[was] = dose;
            root.days = all;
        }
        root.day = key;
        if (was !== "")
            root.store();
    }

    // ── The message at 100% (once a day while above it), and a way down.
    property string toldDay: ""
    onOverChanged: root.tell()
    onDayChanged: root.tell()
    function tell() {
        if (!root.over || ShellState.retired || root.toldDay === root.day)
            return;
        root.toldDay = root.day;
        root.store();
        Quickshell.execDetached(["notify-send", "-a", "SparkFrost", "-i", "audio-volume-high", I18n.t("hearDoseTitle"), I18n.t("hearDoseBody")]);
    }
    // 10 dB down: the cubic volume times 10^(-10/60).
    function lower() {
        Audio.setVolume(Audio.volume * Math.pow(10, -10 / 60));
    }

    // ── The highest volume: on the system output and, with the equalizer on,
    // on the device after it. Locked, it changes only with the PIN.
    readonly property real cap: Math.max(0.1, Math.min(1, Settings.o.volCap))
    readonly property bool capped: root.cap < 1
    readonly property bool locked: Settings.o.volLock !== ""
    function enforce() {
        if (!root.capped || ShellState.retired)
            return;
        const s = Audio.sink?.audio;
        if (s && s.volume > root.cap + 0.002)
            s.volume = root.cap;
        const d = root.device?.audio;
        if (d && root.device !== Audio.sink && d.volume > root.cap + 0.002)
            d.volume = root.cap;
    }
    Connections {
        target: Audio
        function onVolumeChanged() {
            root.enforce();
        }
    }
    Connections {
        target: root.device?.audio ?? null
        ignoreUnknownSignals: true
        function onVolumeChanged() {
            root.enforce();
        }
    }
    onCapChanged: root.enforce()

    function hash(pin) {
        return Qt.md5("sparkfrost-volume:" + pin);
    }
    function lock(pin) {
        if (String(pin).length < 4)
            return false;
        Settings.o.volLock = root.hash(pin);
        return true;
    }
    function unlock(pin) {
        if (root.hash(pin) !== Settings.o.volLock)
            return false;
        Settings.o.volLock = "";
        return true;
    }
    function setCap(v) {
        if (!root.locked)
            Settings.o.volCap = Math.max(0.1, Math.min(1, v));
    }

    // ── The week on disk.
    readonly property string stateDir: (Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")) + "/sparkfrost"
    // Not before it was read, nor over one that is there and would not open.
    property bool loaded: false
    property bool sealed: false
    function store() {
        if (ShellState.retired || root.sealed || !root.loaded)
            return;
        const all = Object.assign({}, root.days);
        if (root.day !== "")
            all[root.day] = root.todayDose;
        // Only the last seven days are kept.
        const keep = {};
        const now = new Date();
        for (let i = 0; i < 7; i++) {
            const k = root.dayKey(root.before(now, i));
            if (all[k] !== undefined)
                keep[k] = all[k];
        }
        root.days = keep;
        saved.days = keep;
        saved.crest = root.crest;
        saved.told = root.toldDay;
        file.writeAdapter();
    }
    Timer {
        interval: 60000
        repeat: true
        running: root.measuring
        onTriggered: {
            root.turn();
            root.store();
        }
    }
    FileView {
        id: file
        path: root.stateDir + "/hearing.json"
        printErrors: false
        onLoadFailed: error => {
            root.sealed = error !== FileViewError.FileNotFound;
            root.loaded = true;
        }
        onLoaded: {
            root.sealed = false;
            root.loaded = true;
            try {
                JSON.parse(file.text());
            } catch (e) {
                Quickshell.execDetached(["cp", "-p", file.path, file.path + ".broken"]);
            }
            const days = Object.assign({}, saved.days ?? {});
            // Before 0.57.3 the peak itself was summed.
            if (saved.crest !== root.crest)
                for (const k in days)
                    days[k] = Number(days[k]) * Math.pow(10, (saved.crest - root.crest) / 10);
            saved.crest = root.crest;
            root.toldDay = saved.told;
            root.days = days;
            if (root.day !== "")
                root.todayDose = Math.max(root.todayDose, Number(root.days[root.day] ?? 0));
        }
        JsonAdapter {
            id: saved
            property var days: ({})
            property real crest: 0
            property string told: ""
        }
    }
    Connections {
        target: ShellState
        function onRetiredChanged() {
            if (!ShellState.retired)
                file.reload();
        }
    }
    Component.onCompleted: Quickshell.execDetached(["mkdir", "-p", root.stateDir])
    Component.onDestruction: root.store()
}
