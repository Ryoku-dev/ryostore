pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import "../common"

// Copies of every choice, kept in ~/.config/sparkfrost/backups (backup.sh):
// yours, one a day by itself when something changed, and one before anything
// that changes many settings at once, so each of those can be undone.
// Costs one short command every six hours.
Singleton {
    id: root

    property bool ready: false
    readonly property string dir: Settings.dir + "/backups"
    readonly property string script: String(Qt.resolvedUrl("backup.sh")).replace("file://", "")
    // Newest first: { name, kind, date }
    property var list: []
    // What the last step came to, as a word of I18n; "" for nothing.
    property string note: ""
    property bool bad: false
    // The Terminal shortcuts of an imported file that run commands of their
    // own. A file from someone else could hold anything, so you say.
    property var held: []

    function say(word, bad) {
        root.note = word;
        root.bad = bad === true;
    }
    function read(text) {
        const out = [];
        for (const line of String(text ?? "").split("\n")) {
            const m = line.match(/^(\d{4})(\d\d)(\d\d)-(\d\d)(\d\d)(\d\d)-(mine|day|before)\.json$/);
            if (m)
                out.push({
                    name: line,
                    kind: m[7],
                    date: new Date(+m[1], m[2] - 1, +m[3], +m[4], +m[5], +m[6])
                });
        }
        root.list = out;
    }
    function refresh() {
        lister.run(["sh", root.script, "list", root.dir], out => root.read(out));
    }

    // A change of a moment ago is written first.
    function save(kind, then) {
        Settings.flush();
        saver.run(["sh", "-c", 'sleep 0.3; exec sh "$@"', "sh", root.script, "save", root.dir, Settings.path, kind], out => {
            root.read(out);
            if (then)
                then();
            else
                root.say("bkSaved");
        });
    }
    function drop(name) {
        lister.run(["sh", root.script, "drop", root.dir, name], out => root.read(out));
        root.say("");
    }

    function parse(text) {
        try {
            const o = JSON.parse(text);
            if (o && typeof o === "object" && !Array.isArray(o) && Object.keys(Settings.defaults).some(k => Object.prototype.hasOwnProperty.call(o, k)))
                return o;
        } catch (e) {}
        return null;
    }
    function restore(name) {
        root.held = [];
        reader.run(["sh", root.script, "show", root.dir, name], out => {
            const o = root.parse(out);
            if (!o) {
                root.say("bkBad", true);
                return;
            }
            root.save("before", () => {
                Settings.put(o, true);
                root.say("bkRestored");
            });
        });
    }
    function reset() {
        root.held = [];
        root.save("before", () => {
            Eq.setEnabled(false);
            Settings.reset();
            root.say("bkReset");
        });
    }

    // ── A file to take along, or to give away

    function full(path) {
        return String(path).trim().replace(/^~(?=\/|$)/, Quickshell.env("HOME") ?? "");
    }
    // Without `all`, what is about you and your computer stays out.
    function write(path, all) {
        const o = Settings.snapshot();
        for (const k of Settings.live.concat(all ? [] : Settings.personal))
            delete o[k];
        paper.path = root.full(path);
        paper.setText(JSON.stringify(o, null, 2) + "\n");
    }
    function open(path) {
        root.held = [];
        reader.run(["head", "-c", "2000000", "--", root.full(path)], out => {
            const o = root.parse(out);
            if (!o) {
                root.say("bkBad", true);
                return;
            }
            const plain = ["settings", "cc", "media", "calendar", "network", "thermals", "storage", "gpu", "terminal", "lock", "power"];
            const mine = Array.from(Settings.o.shortcuts ?? []).map(s => String(s?.run ?? ""));
            const theirs = Array.isArray(o.shortcuts) ? o.shortcuts : [];
            const odd = theirs.filter(s => !plain.includes(String(s?.run ?? "")) && !mine.includes(String(s?.run ?? "")));
            if (odd.length > 0)
                delete o.shortcuts;
            root.save("before", () => {
                Settings.put(o, false);
                root.held = odd.length > 0 ? theirs : [];
                root.say("bkTaken");
            });
        });
    }
    readonly property var heldCommands: root.held.map(s => String(s?.run ?? "")).filter(r => r !== "")
    function takeHeld() {
        Settings.put({
            shortcuts: root.held
        }, false);
        root.held = [];
    }

    Cmd {
        id: lister
    }
    Cmd {
        id: saver
    }
    Cmd {
        id: reader
    }
    FileView {
        id: paper
        preload: false
        printErrors: false
        atomicWrites: true
        onSaved: root.say("bkWritten")
        onSaveFailed: root.say("bkNotWritten", true)
    }

    // The day's copy: a while after the start, then every six hours.
    Timer {
        id: day
        interval: 45000
        running: !ShellState.retired
        repeat: true
        onTriggered: {
            day.interval = 6 * 3600 * 1000;
            lister.run(["sh", root.script, "daily", root.dir, Settings.path], out => root.read(out));
        }
    }
    Component.onCompleted: root.ready = true
}
