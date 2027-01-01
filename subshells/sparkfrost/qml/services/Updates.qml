pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import "../common"

// New versions of SparkFrost (Settings → System → Updates). Only for a copy
// installed from a folder cloned with git: its installer leaves that folder's
// place in ~/.local/state/sparkfrost/source, and tools/update.sh there does
// the work. A copy from Ryoku's store is renewed by the store, and nothing
// here runs.
//
// "tell" says so once, with a button; "off" never looks. "auto" puts a new
// version on by itself, at a moment when nothing is in the way: only for the
// copy SparkFrost is tested on (git config sparkfrost.auto true), never for
// anybody else, whatever their settings say.
Singleton {
    id: root

    // The same as in tools/store-entry.json (tools/lint.sh looks).
    readonly property string version: "0.87.2"

    readonly property string state: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/sparkfrost"
    property string source: ""
    readonly property bool able: root.source !== ""
    property bool test: false
    readonly property string mode: Settings.o.updates === "auto" && !root.test ? "tell" : Settings.o.updates
    property string next: ""
    property string title: ""
    // Why not: "" | "nogit" | "offline" | "own" | "bad" | "locked"
    property string held: ""
    property bool checking: false
    property bool looked: false
    property bool applying: false
    readonly property bool there: root.next !== "" && root.held === ""

    // ── Ryoku's own and the system's, for the control center's button
    readonly property int ofRyoku: Host.ryoku?.newRyoku ?? 0
    readonly property int ofSystem: Host.ryoku?.newSystem ?? 0
    readonly property int waiting: root.ofRyoku + root.ofSystem > 0 ? root.ofRyoku + root.ofSystem : root.there ? 1 : 0
    readonly property bool shown: Host.inRyoku || root.there
    readonly property string sum: {
        const parts = [];
        if (root.ofRyoku > 0)
            parts.push("Ryoku " + root.ofRyoku);
        if (root.ofSystem > 0)
            parts.push(I18n.t("system") + " " + root.ofSystem);
        if (parts.length === 0)
            return root.there ? "SparkFrost " + root.next : I18n.t("upFresh");
        return parts.join(" · ");
    }
    // Ryoku counts once a day; whoever looks gets a fresh number, at most
    // once in a quarter of an hour.
    property double asked: 0
    function recount() {
        if (!Host.inRyoku || Date.now() - root.asked < 900000)
            return;
        root.asked = Date.now();
        Host.ryoku.lookForNew?.();
    }
    // Ryoku's updates are taken on its own page, which asks for the password
    // and shows how it goes.
    function open() {
        root.asked = 0;
        if (Host.inRyoku && (root.ofRyoku + root.ofSystem > 0 || !root.there)) {
            ShellState.close();
            Quickshell.execDetached(Session.clean(["ryoku-shell", "hub", "open", "updates"]));
        } else {
            ShellState.openSettings("system", "secUpdates");
        }
    }

    // Nothing is in the way: no game, no window full screen, nothing of ours
    // open, no screen being shared.
    readonly property bool calm: !ShellState.quiet && !ShellState.covered && ShellState.coveredOutputs.length === 0 && !ShellState.panelOpen && !ShellState.settingsOpen && !ShellState.guideOpen && !ShareWatch.sharing
    readonly property bool due: root.mode === "auto" && root.there && !root.applying && root.calm
    Timer {
        running: root.due
        interval: 20000
        onTriggered: root.apply()
    }

    function check() {
        if (!root.able || look.running || root.applying || ShellState.retired)
            return;
        root.checking = true;
        look.running = true;
    }
    function read(text) {
        let next = "", title = "", held = "";
        for (const line of String(text ?? "").split("\n")) {
            const sp = line.indexOf(" "), rest = sp < 0 ? "" : line.slice(sp + 1);
            if (line.startsWith("new "))
                next = rest;
            else if (line.startsWith("title "))
                title = rest.replace(/^\d+\.\d+\.\d+:\s*/, "");
            else if (line.startsWith("held "))
                held = rest;
        }
        root.looked = true;
        // No way out to the network now: what was found before still stands.
        if (held === "offline" && root.there)
            return;
        root.next = next;
        root.title = title;
        root.held = held;
        if (root.there && root.mode === "tell" && Settings.o.updateTold !== next) {
            Settings.o.updateTold = next;
            root.offer();
        }
    }
    function apply() {
        if (!root.there || root.applying)
            return;
        root.applying = true;
        patience.restart();
        Settings.flush();
        Notes.flush();
        Quickshell.execDetached(Session.clean(["sh", root.source + "/tools/update.sh", "start"]));
    }
    // It came to nothing (a locked screen, no network): free to try again.
    Timer {
        id: patience
        interval: 240000
        onTriggered: {
            root.applying = false;
            root.check();
        }
    }

    function offer() {
        const plain = ["notify-send", "-a", "SparkFrost", "-i", "software-update-available", I18n.t("upThere").arg(root.next), root.title];
        // The last one still waits for an answer: this one is only told.
        if (note.running) {
            Quickshell.execDetached(plain);
            return;
        }
        note.plain = plain;
        note.command = note.plain.slice(0, 5).concat(["-A", "go=" + I18n.t("upGo")], note.plain.slice(5));
        note.running = true;
    }
    Process {
        id: note
        property var plain: []
        property real since: 0
        onStarted: note.since = Date.now()
        stdout: StdioCollector {
            id: noteOut
            onStreamFinished: if (noteOut.text.trim() === "go")
                root.apply()
        }
        // A notify-send without -A: the plain message instead.
        onExited: code => {
            // At once: later it is the message that went, not the way it was asked.
            if (code !== 0 && note.plain.length > 0 && Date.now() - note.since < 1500)
                Quickshell.execDetached(note.plain);
        }
    }

    Process {
        id: look
        command: Session.clean(["sh", root.source + "/tools/update.sh", "check"])
        stdout: StdioCollector {
            id: lookOut
            onStreamFinished: root.read(lookOut.text)
        }
        onExited: root.checking = false
    }
    // Where the folder is, and how the last update went, told once.
    Process {
        id: first
        running: true
        command: ["sh", "-c", 'd=$(cat "$1/source" 2>/dev/null) && [ -f "$d/tools/update.sh" ] && [ -d "$d/.git" ] && printf "source %s\\n" "$d" && [ "$(git -C "$d" config --local --get sparkfrost.auto 2>/dev/null)" = true ] && echo test; exit 0', "sh", root.state]
        stdout: StdioCollector {
            id: firstOut
            onStreamFinished: {
                const m = firstOut.text.match(/^source (.+)$/m);
                root.test = /^test$/m.test(firstOut.text);
                root.source = m ? m[1] : "";
            }
        }
    }
    // Written by update.sh once the new version has answered for a while.
    FileView {
        id: told
        path: root.state + "/updated"
        watchChanges: true
        printErrors: false
        onFileChanged: told.reload()
        onLoaded: root.tell(told.text())
    }
    // A file that is not there yet is not watched: looked at again for the
    // first minutes, when it can only come from an update.
    Timer {
        property int turns: 0
        running: turns < 6
        repeat: true
        interval: 10000
        onTriggered: {
            turns++;
            told.reload();
        }
    }
    function tell(text) {
        const lines = String(text ?? "").split("\n"), m = lines[0].match(/^(done|back) (\S+) (\S+)$/);
        if (!m || ShellState.retired)
            return;
        const well = m[1] === "done";
        // Whoever takes the file away says it, so it is said once.
        Quickshell.execDetached(["sh", "-c", 'f=$1; shift; mv "$f" "$f.told" 2>/dev/null && exec "$@"', "sh", root.state + "/updated", "notify-send", "-a", "SparkFrost", "-i", well ? "software-update-available" : "dialog-warning", I18n.t(well ? "upDone" : "upBack").arg(m[3]), well ? (lines[1] ?? "").replace(/^\d+\.\d+\.\d+:\s*/, "") : I18n.t("upBackBody").arg(m[2])]);
        root.applying = false;
        patience.stop();
    }

    Timer {
        running: root.able && root.mode !== "off"
        interval: 45000
        onTriggered: root.check()
    }
    // One short git request; none during a game.
    Timer {
        running: root.able && root.mode !== "off" && !ShellState.quiet
        interval: 1800000
        repeat: true
        onTriggered: root.check()
    }
}
