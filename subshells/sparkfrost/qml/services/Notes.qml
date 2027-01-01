pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import "../common"

// Your notes, in a file of their own (notes.json beside the shell's state), so
// that a copy of the settings given to someone holds none of them. A note is
// its words and its look:
//   id, text, made, edited (ms), pin
//   tone    "auto" (the theme's or the wallpaper's), one of Tags.tones, or a
//           hue "h0.52"
//   paper   one of `papers`;  bright  light paper, dark ink
//   font    a face (TagFonts), "" the shell's;  size  px;  align  0 left,
//           1 middle, 2 right
// A line that starts with □ is something to do, with ■ something done.
Singleton {
    id: root

    readonly property var papers: ["plain", "lines", "grid", "dots", "aurora", "sea", "petals", "snow"]
    readonly property var look: ["tone", "paper", "bright", "font", "size", "align"]
    property var all: []
    property bool loaded: false
    // It could not be read: nothing is written over it.
    property bool sealed: true
    readonly property int most: 200
    readonly property int longest: 20000
    readonly property var sorted: root.all.slice().sort((a, b) => (b.pin ? 1 : 0) - (a.pin ? 1 : 0) || b.edited - a.edited)

    // The pointer is on an open note: a drag there chooses words, and does not
    // carry the widget away.
    property bool under: false
    property var gone: null
    Timer {
        id: forget
        interval: 7000
        onTriggered: root.gone = null
    }

    // Something to say about them, for a moment (PageSay): a text's key.
    property string told: ""
    function tell(key) {
        root.told = key;
        hush.restart();
    }
    Timer {
        id: hush
        interval: 4000
        onTriggered: root.told = ""
    }

    function clean(n) {
        const num = (v, d) => isFinite(Number(v)) ? Number(v) : d;
        return {
            id: String(n.id ?? root.newId()),
            text: String(n.text ?? "").slice(0, root.longest),
            made: Math.max(0, Math.min(Date.now(), num(n.made, Date.now()))),
            edited: Math.max(0, Math.min(Date.now(), num(n.edited, Date.now()))),
            pin: n.pin === true,
            tone: typeof n.tone === "string" && /^(auto|[a-z]+|h[01](\.\d+)?)$/.test(n.tone) ? n.tone : "auto",
            paper: root.papers.includes(n.paper) ? n.paper : Theme.ryoku ? "sea" : "aurora",
            bright: n.bright === true,
            font: String(n.font ?? ""),
            size: Math.max(11, Math.min(34, num(n.size, 15))),
            align: Math.max(0, Math.min(2, Math.round(num(n.align, 0))))
        };
    }
    property int count: 0
    function newId() {
        root.count++;
        return "n" + Date.now().toString(36) + root.count.toString(36);
    }
    function get(id) {
        return root.all.find(n => n.id === id) ?? null;
    }
    // A new one looks like the one you wrote last.
    function add() {
        if (root.sealed || root.all.length >= root.most) {
            root.tell(root.sealed ? "meSealed" : "meFull");
            return "";
        }
        const like = root.all.slice().sort((a, b) => b.edited - a.edited)[0] ?? {}, n = {};
        for (const k of root.look)
            n[k] = like[k];
        const made = root.clean(n);
        root.all = root.all.concat([made]);
        later.restart();
        return made.id;
    }
    function change(id, what) {
        const was = root.get(id);
        if (!was)
            return;
        const now = root.clean(Object.assign({}, was, what, what.text !== undefined && what.text !== was.text ? {
            edited: Date.now()
        } : {}));
        if (JSON.stringify(now) === JSON.stringify(was))
            return;
        root.all = root.all.map(n => n.id === id ? now : n);
        later.restart();
    }
    function drop(id) {
        const was = root.get(id);
        if (!was)
            return;
        root.all = root.all.filter(n => n.id !== id);
        // One with no words is not missed, and does not take the place of one
        // that is.
        if (was.text.trim() !== "") {
            root.gone = was;
            forget.restart();
        }
        later.restart();
    }
    function back() {
        if (root.gone)
            root.all = root.all.concat([root.gone]);
        root.gone = null;
        later.restart();
    }
    function copy(id) {
        const n = root.get(id);
        if (n)
            Quickshell.execDetached(["wl-copy", "--", n.text]);
    }
    // The line at `at` turned between to do and done.
    function ticked(text, at) {
        const from = text.lastIndexOf("\n", at - 1) + 1, c = text.charAt(from);
        return c === "□" || c === "■" ? text.slice(0, from) + (c === "□" ? "■" : "□") + text.slice(from + 1) : text;
    }

    Timer {
        id: later
        interval: 600
        onTriggered: root.store()
    }
    function store() {
        later.stop();
        if (ShellState.retired || root.sealed)
            return;
        saved.notes = root.all;
        file.writeAdapter();
    }
    // Before the shell goes on purpose: what was typed last is on the disk.
    function flush() {
        if (!later.running)
            return;
        root.store();
        file.waitForJob();
    }
    Connections {
        target: ShellState
        function onLeaving() {
            root.flush();
        }
        // Taken up again: another one may have written meanwhile.
        function onRetiredChanged() {
            if (ShellState.retired)
                return;
            root.sealed = true;
            file.reload();
        }
    }
    readonly property string stateDir: (Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")) + "/sparkfrost"
    FileView {
        id: file
        path: root.stateDir + "/notes.json"
        printErrors: false
        atomicWrites: true
        onLoaded: {
            // One that cannot be read is kept as it is, beside the new one.
            try {
                JSON.parse(file.text());
            } catch (e) {
                root.all = [];
                root.sealed = root.loaded = true;
                keeper.command = ["cp", "-p", file.path, file.path + ".broken-" + Date.now()];
                keeper.running = true;
                return;
            }
            root.all = Array.from(saved.notes ?? []).filter(n => n && typeof n === "object").map(root.clean);
            root.sealed = false;
            root.loaded = true;
        }
        onLoadFailed: error => {
            root.sealed = error !== FileViewError.FileNotFound;
            root.loaded = true;
        }
        JsonAdapter {
            id: saved
            property var notes: []
        }
    }
    // Written over only once the copy is there.
    Process {
        id: keeper
        onExited: code => root.sealed = code !== 0
    }
    Component.onCompleted: Quickshell.execDetached(["mkdir", "-p", root.stateDir])
    Component.onDestruction: {
        try {
            root.flush();
        } catch (e) {}
    }
}
