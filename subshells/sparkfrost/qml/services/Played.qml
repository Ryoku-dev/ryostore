pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import "../common"

// How long each game was played, counted while it is the window in front. Kept
// in ~/.local/state/sparkfrost/played.json and nowhere else; a day's figures
// for sixty days, a game's sum for good.
Singleton {
    id: root

    // key → { name, sec, last, days: { "2026-12-25": sec } }
    property var games: ({})
    property bool loaded: false
    readonly property var playing: Settings.o.gameLog && root.loaded ? Games.focused : null
    readonly property string key: root.playing?.key ?? ""
    property real since: 0
    property string before: ""

    // Most played first.
    readonly property var list: Object.keys(root.games).map(k => Object.assign({
                key: k
            }, root.games[k])).sort((a, b) => b.sec - a.sec)
    readonly property real week: {
        const from = root.dayKey(new Date(Date.now() - 6 * 86400000));
        let sum = 0;
        for (const g of root.list)
            for (const d of Object.keys(g.days ?? {}))
                if (d >= from)
                    sum += g.days[d];
        return sum;
    }

    function dayKey(d) {
        return d.getFullYear() + "-" + String(d.getMonth() + 1).padStart(2, "0") + "-" + String(d.getDate()).padStart(2, "0");
    }
    function of(key) {
        return Number(root.games[key]?.sec) || 0;
    }
    // "12 h 40 min", "25 min"
    function say(sec) {
        const m = Math.round(sec / 60), h = Math.floor(m / 60);
        return h > 0 ? h + " h " + (m % 60) + " min" : m + " min";
    }
    function add(key, name, sec) {
        if (key === "" || !(sec > 0))
            return;
        const was = root.games[key] ?? {}, today = root.dayKey(new Date()), days = {};
        for (const d of Object.keys(was.days ?? {}).sort().slice(-59))
            days[d] = was.days[d];
        days[today] = Math.round((Number(days[today]) || 0) + sec);
        root.games = Object.assign({}, root.games, {
            [key]: {
                name: name || was.name || key,
                sec: Math.round((Number(was.sec) || 0) + sec),
                last: Math.round(Date.now() / 1000),
                days: days
            }
        });
    }
    // What passed since the last count. A gap much longer than the timer's
    // was not playing: the computer slept.
    function count() {
        const now = Date.now(), sec = (now - root.since) / 1000;
        root.since = now;
        if (root.before === "" || sec > 90 || ShellState.retired)
            return;
        root.add(root.before, root.before === root.key ? Games.infoOf(root.playing).name || root.playing.name : "", sec);
        root.store();
    }
    onKeyChanged: {
        root.count();
        root.before = root.key;
    }
    Timer {
        interval: 60000
        repeat: true
        running: root.key !== "" && !ShellState.retired
        onTriggered: root.count()
    }

    // The file is there and cannot be read: it is not written over.
    property bool sealed: false
    function store() {
        if (ShellState.retired || root.sealed)
            return;
        saved.games = root.games;
        file.writeAdapter();
    }
    function clear() {
        root.games = ({});
        root.store();
    }

    readonly property string stateDir: (Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")) + "/sparkfrost"
    FileView {
        id: file
        path: root.stateDir + "/played.json"
        printErrors: false
        onLoaded: {
            root.sealed = false;
            try {
                JSON.parse(file.text());
            } catch (e) {
                Quickshell.execDetached(["cp", "-p", file.path, file.path + ".broken"]);
            }
            root.games = saved.games ?? {};
            root.loaded = true;
        }
        onLoadFailed: error => {
            root.sealed = error !== FileViewError.FileNotFound;
            root.loaded = true;
        }
        JsonAdapter {
            id: saved
            property var games: ({})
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
    Component.onDestruction: root.count()
}
