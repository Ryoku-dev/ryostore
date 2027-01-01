pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import "../common"
import "../services"

// The page's own pictures of the wallpapers, made ahead and kept in the cache
// (bake.py): each one sharp, and each one drawn in ink. Made once, quietly,
// a while after the shell starts; what is there already is only looked up.
// Then, unless the page is set to stay still, a few seconds of each that
// moves. It stops for a game.
Singleton {
    id: root

    // key → the name of its two files
    property var made: ({})
    // key → true, for those that have a film too
    property var moving: ({})
    property int serial: 0
    property bool looked: false
    property string dir: (Quickshell.env("XDG_CACHE_HOME") || Quickshell.env("HOME") + "/.cache") + "/sparkfrost/walls"

    function path(url) {
        return decodeURIComponent(String(url).replace(/^file:\/\//, ""));
    }
    function url(path) {
        return path ? "file://" + path.split("/").map(encodeURIComponent).join("/") : "";
    }
    function sharp(e) {
        const n = root.made[e?.key];
        return n ? root.url(root.dir + "/" + n + ".jpg") : e?.type === "static" ? root.url(e.path) : "";
    }
    function ink(e) {
        const n = root.made[e?.key];
        return n ? root.url(root.dir + "/" + n + ".ink.jpg") : "";
    }
    function film(e) {
        const n = root.made[e?.key];
        return n && root.moving[e.key] ? root.url(root.dir + "/" + n + ".mkv") : "";
    }
    readonly property bool free: Settings.o.wallsMove && !GameMode.active && !GameMode.gameOpen
    // The pictures stop for a game too, and go on after it.
    readonly property bool gaming: GameMode.active || GameMode.gameOpen
    property bool halted: false
    onGamingChanged: {
        if (root.gaming && every.running) {
            root.halted = true;
            every.running = false;
        } else if (!root.gaming && root.halted) {
            root.halted = false;
            root.all();
        }
    }
    onFreeChanged: {
        if (root.free && root.looked)
            root.films();
        else if (!root.free)
            reel.running = shot.running = false;
    }
    function films() {
        if (root.free && !reel.running && !every.running)
            reel.running = true;
    }
    function order(key) {
        return ["python3", "-I", root.path(Qt.resolvedUrl("bake.py")), root.dir, root.path(Qt.resolvedUrl("../settings/scenepic.py"))].concat(key ? [key] : []);
    }
    function take(line) {
        const p = line.trim().split("\t");
        if (p.length < 2)
            return;
        root.made[p[0]] = p[1];
        if (p[2] === "moves")
            root.moving[p[0]] = true;
        if (!told.running)
            told.start();
    }
    // Every one of them; new ones since the last time are made.
    function all() {
        root.looked = true;
        if (root.gaming)
            root.halted = true;
        else if (!every.running)
            every.running = true;
    }
    property var after: null
    property var tried: ({})
    // This one before the others: somebody is looking at it.
    function hurry(e) {
        if (!e || root.gaming)
            return;
        if (root.made[e.key]) {
            if (root.free && e.type !== "static" && !root.moving[e.key] && !shot.running && !root.tried["film " + e.key]) {
                root.tried["film " + e.key] = true;
                shot.command = root.order("--move").concat([e.key]);
                shot.running = true;
            }
            return;
        }
        // The last one asked for comes next.
        if (one.running) {
            root.after = e;
            return;
        }
        // Once in a session: one that cannot be made is not asked for again
        // at every stop on it.
        if (root.tried[e.key])
            return;
        root.tried[e.key] = true;
        one.command = root.order(e.key);
        one.running = true;
    }

    Timer {
        id: told
        interval: 40
        onTriggered: root.serial++
    }
    Process {
        id: every
        command: root.order("")
        stdout: SplitParser {
            onRead: line => root.take(line)
        }
        onExited: Qt.callLater(root.films)
    }
    Process {
        id: reel
        command: root.order("--move")
        stdout: SplitParser {
            onRead: line => root.take(line)
        }
    }
    Process {
        id: shot
        stdout: SplitParser {
            onRead: line => root.take(line)
        }
    }
    Process {
        id: one
        stdout: SplitParser {
            onRead: line => root.take(line)
        }
        onExited: {
            const e = root.after;
            root.after = null;
            if (e)
                Qt.callLater(root.hurry, e);
        }
    }
    // Not while a game is on.
    Timer {
        id: early
        interval: 25000
        running: !root.looked
        repeat: true
        onTriggered: if (!GameMode.active && !GameMode.gameOpen)
            root.all()
    }
}
