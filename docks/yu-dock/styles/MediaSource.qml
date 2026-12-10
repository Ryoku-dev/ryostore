pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import shell.services

// Which player the yu-panda sound widgets show. By default it is the shell's own
// pick (Media); the user may fix one source instead. The choice is kept in
// ~/.local/state/yu-panda/media-source.json, so the bar, the launcher and the
// dock, which each load a copy of this file, follow the same one.
Singleton {
    id: root

    readonly property string dir: (Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state"))
        + "/yu-panda"
    // the saved choice: the player's bus name, and its name for the next time it
    // runs (a browser takes a new bus name each start)
    property string bus: ""
    property string name: ""

    // every MPRIS player; a test may replace the list
    property var all: Mpris.players ? Mpris.players.values : []
    // those with a track to show; the live wallpaper is scenery, as in the shell
    readonly property var players: root.all.filter(p => p && String(p.trackTitle || "").length > 0
        && !/\.(mp4|webm|mkv|gif)$/i.test(p.trackTitle))

    function nameOf(p) {
        if (!p)
            return "";
        return String(p.identity || String(p.dbusName || "").replace("org.mpris.MediaPlayer2.", "").split(".")[0]);
    }
    function keyOf(p) { return p ? String(p.dbusName || root.nameOf(p)) : ""; }

    // the fixed source, while it has something to show; null leaves the choice
    // to the shell
    readonly property var chosen: !root.bus && !root.name ? null
        : root.players.find(p => root.keyOf(p) === root.bus)
            || root.players.find(p => root.nameOf(p) === root.name) || null
    readonly property bool automatic: root.chosen === null
    readonly property string selected: root.keyOf(root.chosen)

    // what the widgets read
    readonly property var player: root.chosen || Media.player
    readonly property bool present: root.chosen !== null || Media.present === true
    readonly property bool playing: root.chosen === null ? Media.playing === true : root.chosen.isPlaying === true
    readonly property bool radio: root.chosen === null ? Media.radio === true
        : String(root.chosen.dbusName || "").indexOf(".mpv") !== -1
            && String(root.chosen.trackTitle || "").indexOf("LIVE · ") === 0

    // "Auto" first (key ""), then each player; twins are numbered
    readonly property var options: {
        const seen = ({});
        return [{ key: "", name: "Auto" }].concat(root.players.map(p => {
            const base = root.nameOf(p);
            seen[base] = (seen[base] || 0) + 1;
            return { key: root.keyOf(p), name: seen[base] > 1 ? base + " " + seen[base] : base };
        }));
    }
    // there is something to choose between
    readonly property bool several: root.players.length > 1

    function select(key) {
        const p = key ? root.players.find(x => root.keyOf(x) === key) : null;
        root.bus = p ? root.keyOf(p) : "";
        root.name = p ? root.nameOf(p) : "";
        file.setText(JSON.stringify({ bus: root.bus, name: root.name }) + "\n");
    }
    // Auto, then each player, then Auto again
    function cycle() {
        const keys = root.options.map(o => o.key);
        root.select(keys[(keys.indexOf(root.selected) + 1) % keys.length]);
    }
    function toggle() {
        if (root.chosen === null)
            Media.toggle();
        else if (root.chosen.canTogglePlaying)
            root.chosen.togglePlaying();
    }

    function read() {
        let data = ({});
        try {
            data = JSON.parse(file.text()) || ({});
        } catch (e) {
        }
        root.bus = String(data.bus || "");
        root.name = String(data.name || "");
    }

    // FileView does not create the folder, and cannot watch a missing one
    Process {
        id: mkdir
        running: true
        command: ["mkdir", "-p", root.dir]
        onExited: file.reload()
    }
    FileView {
        id: file
        path: root.dir + "/media-source.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.read()
        onLoadFailed: root.read()
    }
}
