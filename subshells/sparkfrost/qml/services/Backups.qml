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
    property var held: ({})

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
        Notes.flush();
        saver.run(["sh", "-c", 'sleep 0.3; exec sh "$@"', "sh", root.script, "save", root.dir, Settings.path, kind], out => {
            if (!String(out).startsWith("ok\n")) {
                root.say("bkFail", true);
                return;
            }
            root.read(out);
            if (then)
                then();
            else
                root.say("bkSaved");
        });
    }
    function drop(name) {
        dropper.names.push(name);
        if (!dropper.busy)
            dropper.next();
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
        root.held = {};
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
        root.held = {};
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
        // Under a name nothing has yet.
        namer.run(["sh", "-c", "b=${1%.json}; f=$b.json; n=2; while [ -e \"$f\" ]; do f=$b-$n.json; n=$((n + 1)); done; printf %s \"$f\"", "sh", root.full(path)], out => {
            const at = String(out).trim() || root.full(path);
            root.where = at.split("/").pop();
            paper.path = at;
            paper.setText(JSON.stringify(o, null, 2) + "\n");
        });
    }
    property string where: ""
    function open(path) {
        root.held = {};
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
            const held = {};
            if (odd.length > 0) {
                held.shortcuts = theirs;
                delete o.shortcuts;
            }
            // The same for programs of the AI list, and for how much an AI may
            // do without asking.
            const own = Array.from(Settings.o.aiOwn ?? []).map(a => JSON.stringify(a));
            if (Array.isArray(o.aiOwn) && o.aiOwn.some(a => String(a?.cmd ?? "") !== "" && !own.includes(JSON.stringify(a)))) {
                held.aiOwn = o.aiOwn;
                delete o.aiOwn;
            }
            const free = ["ask", "look", "most"];
            if ("aiAuto" in o && !(free.indexOf(o.aiAuto) >= 0 && free.indexOf(o.aiAuto) <= free.indexOf(Settings.o.aiAuto))) {
                if (free.includes(o.aiAuto))
                    held.aiAuto = o.aiAuto;
                delete o.aiAuto;
            }
            root.save("before", () => {
                // The edition first: it notes the look to go back to.
                if (["sparkfrost", "ryoku"].includes(o.edition))
                    Editions.choose(o.edition);
                root.join(o);
                Settings.put(o, false);
                root.held = held;
                root.say("bkTaken");
            });
        });
    }
    // Saved themes and frames come beside yours, not in their place.
    function join(o) {
        const list = v => Array.isArray(v) ? v.filter(t => t && typeof t === "object") : [];
        const same = (a, b) => JSON.stringify(a) === JSON.stringify(b);
        if ("themes" in o) {
            const mine = Array.from(Settings.o.themes ?? []);
            for (const t of list(o.themes)) {
                if (mine.some(m => same(m, t)) || mine.length >= Themes.most)
                    continue;
                let name = String(t.name ?? "");
                for (let n = 2; mine.some(m => m.name === name); n++)
                    name = t.name + " " + n;
                mine.push(Object.assign({}, t, {
                    name: name
                }));
            }
            o.themes = mine;
        }
        if ("frames" in o) {
            const mine = Array.from(Settings.o.frames ?? []), worn = o.frameCurrent;
            for (const f of list(o.frames)) {
                if (mine.some(m => same(m, f)))
                    continue;
                let id = String(f.id ?? "");
                for (let n = 2; mine.some(m => m.id === id); n++)
                    id = f.id + "-" + n;
                mine.push(Object.assign({}, f, {
                    id: id
                }));
                if (worn === f.id)
                    o.frameCurrent = id;
            }
            o.frames = mine;
        }
    }
    readonly property var heldCommands: (root.held.shortcuts ?? []).map(s => String(s?.run ?? "")).concat((root.held.aiOwn ?? []).map(a => String(a?.cmd ?? ""))).filter(r => r !== "").concat(root.held.aiAuto ? [I18n.t("aiAuto") + ": " + I18n.t("aiAuto_" + root.held.aiAuto)] : [])
    function takeHeld() {
        Settings.put(root.held, false);
        root.held = {};
    }

    Cmd {
        id: lister
    }
    Cmd {
        id: saver
    }
    Cmd {
        id: namer
    }
    Cmd {
        id: dropper
        // Names still to go; one command at a time.
        property var names: []
        property bool busy: false
        function next() {
            const name = dropper.names.shift();
            dropper.busy = name !== undefined;
            if (!dropper.busy)
                return;
            dropper.run(["sh", root.script, "drop", root.dir, name], out => {
                root.read(out);
                dropper.next();
            });
        }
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
