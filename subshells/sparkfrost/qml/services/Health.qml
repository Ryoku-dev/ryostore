pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import "../common"

// Watches for the crashes no QML can prevent: the ones that come from the Qt
// under Quickshell.
//
//  - mismatch: the installed Quickshell was built for another Qt than the
//    one on the system ("built against Qt X but the system has updated to
//    Qt Y"). Quickshell uses Qt's private parts, so a shell started now can
//    fall at any moment until the package is rebuilt.
//  - broken: the installed Quickshell does not start at all any more.
//    Restarting the shell now would leave no bar, so nothing offers it.
//  - stale: an update replaced the Qt or Quickshell files under the running
//    shell. The next plugin it loads (a picture format, a QML module) comes
//    from the new Qt and the shell falls "from nothing". A restart fixes it.
//
// Looks once at start and again a little after each package transaction
// (pacman, dpkg and dnf write a log), never on a timer. Each finding is told
// once, as a notification with a button that restarts the shell when that
// is safe, and stays on Settings → System.
Singleton {
    id: root

    property string builtQt: ""
    property string systemQt: ""
    readonly property bool mismatch: root.builtQt !== "" && root.builtQt !== root.systemQt
    property string broken: ""
    property bool stale: false
    readonly property bool ok: !root.mismatch && root.broken === "" && !root.stale
    // A restart only helps when the Quickshell on disk is sound.
    readonly property bool canRestart: !root.mismatch && root.broken === ""
    property bool checking: false
    // False until the first look has come back.
    property bool known: false
    property string packageLog: ""
    property bool toldStale: false
    // Quickshell's crash reports of the last 14 days, newest last: { time (ms), signal, where (the first named frame) }.
    property var crashes: []
    readonly property var lastCrash: root.crashes.length > 0 ? root.crashes[root.crashes.length - 1] : null

    // Its own pid when this Quickshell says it, else the probe's parent.
    readonly property int pid: Quickshell.processId ?? 0

    readonly property string probe: ["p=$1; [ \"$p\" -gt 0 ] 2>/dev/null || p=$PPID",
        // The package manager's log, to look again after each transaction.
        "for f in /var/log/pacman.log /var/log/dpkg.log /var/log/dnf5.log /var/log/dnf.rpm.log; do", "    [ -r \"$f\" ] && { echo \"log $f\"; break; }", "done",
        // Qt or Quickshell files the running shell maps that an update
        // removed from the disk. Only system paths: Quickshell's own QML
        // cache under ~/.cache is replaced all the time and is harmless.
        "grep -qE ' /usr/(lib|lib64|bin)/[^ ]*(Qt6|qt6|quickshell)[^ ]* \\(deleted\\)$' \"/proc/$p/maps\" 2>/dev/null && echo stale",
        // Whether the installed Quickshell starts, and what it says of its Qt.
        "if q=$(command -v qs || command -v quickshell); then", "    if out=$(\"$q\" --version 2>&1); then",
        "        \"$q\" --private-check-compat 2>/dev/null | sed -n 's/.*built against Qt \\([0-9.]*\\) but the system has updated to Qt \\([0-9.]*\\).*/compat \\1 \\2/p'",
        "    else", "        printf 'broken %s\\n' \"$(printf '%s' \"$out\" | head -n 1)\"", "    fi", "fi",
        // Crash reports of the last two weeks: when, the signal, and the
        // first frame with a name that is not the crash handler's own.
        "d=\"${XDG_CACHE_HOME:-$HOME/.cache}/quickshell/crashes\"", "if [ -d \"$d\" ]; then", "    find \"$d\" -name report.txt -mtime -14 2>/dev/null | while IFS= read -r f; do",
        "        t=$(stat -c %Y \"$f\" 2>/dev/null) || continue", "        s=$(sed -n 's/^Signal: \\(.*\\) ([0-9]*)$/\\1/p' \"$f\" | head -n 1)",
        "        w=$(sed -n '/===== Stacktrace =====/,/===== Log Tail =====/p' \"$f\" | grep -o ' in [A-Za-z_][A-Za-z0-9_:~]*' | sed 's/^ in //' | grep -v -E '^(qs::crash|cpptrace|raise|abort|__|_start|std::|QMessageLogger|qt_message|gsignal|killpg)' | head -n 1)",
        "        printf 'crash %s %s|%s\\n' \"$t\" \"$s\" \"$w\"", "    done | sort -k2 -n", "fi", "exit 0"].join("\n")

    function check() {
        if (root.checking || ShellState.retired)
            return;
        root.checking = true;
        look.running = true;
    }

    function read(text) {
        let built = "", system = "", broken = "", stale = false, log = "";
        const crashes = [];
        for (const line of String(text).split("\n")) {
            const sp = line.indexOf(" ");
            const key = sp < 0 ? line : line.slice(0, sp);
            const rest = sp < 0 ? "" : line.slice(sp + 1);
            if (key === "log")
                log = rest;
            else if (key === "stale")
                stale = true;
            else if (key === "broken")
                broken = rest.trim() || "?";
            else if (key === "compat") {
                const v = rest.split(" ");
                built = v[0] ?? "";
                system = v[1] ?? "";
            } else if (key === "crash") {
                const sp2 = rest.indexOf(" ");
                const at = Number(rest.slice(0, sp2));
                const [sig, where] = rest.slice(sp2 + 1).split("|");
                if (at > 0)
                    crashes.push({
                        time: at * 1000,
                        signal: (sig ?? "").trim(),
                        where: (where ?? "").trim()
                    });
            }
        }
        root.crashes = crashes;
        root.packageLog = log;
        root.builtQt = built;
        root.systemQt = system;
        root.broken = broken;
        root.stale = stale;
        root.known = true;
        root.tell();
    }

    // One notification per finding: a version pair or a broken Quickshell
    // once ever (it stays on Settings → System), a stale shell once per run.
    function tell() {
        if (root.broken !== "")
            root.notify("broken:" + root.broken, I18n.t("healthBrokenTitle"), I18n.t("healthBrokenBody"), false);
        else if (root.mismatch)
            root.notify("qt:" + root.builtQt + ">" + root.systemQt, I18n.t("healthQtTitle"), I18n.t("healthQtBody").arg(root.builtQt).arg(root.systemQt), false);
        else if (root.stale && !root.toldStale) {
            root.toldStale = true;
            root.notify("", I18n.t("healthStaleTitle"), I18n.t("healthStaleBody"), true);
        }
    }

    function notify(key, title, body, offerRestart) {
        if (key !== "") {
            if (Settings.o.healthTold === key)
                return;
            Settings.o.healthTold = key;
        }
        if (offerRestart && !note.running) {
            note.plain = ["notify-send", "-u", "critical", "-a", "SparkFrost", "-i", "dialog-warning", title, body];
            note.command = ["notify-send", "-u", "critical", "-a", "SparkFrost", "-i", "dialog-warning", "-A", "restart=" + I18n.t("healthRestart"), title, body];
            note.running = true;
        } else {
            Quickshell.execDetached(["notify-send", "-u", "critical", "-a", "SparkFrost", "-i", "dialog-warning", title, body]);
        }
    }

    // A fresh process loads the Qt on the disk now. In Ryoku its shell
    // daemon restarts every surface; on its own SparkFrost asks the running
    // instance to quit and starts the same shell again.
    function restart() {
        if (!root.canRestart)
            return;
        Settings.flush();
        Notes.flush();
        if (!ShellState.standalone)
            Quickshell.execDetached(Session.clean(["sh", "-c", "command -v ryoku >/dev/null && exec ryoku reload; exec ryoku-shell reload"]));
        else
            Quickshell.execDetached(Session.clean(["sh", "-c", "q=$(command -v qs || command -v quickshell) || exit 1; if [ \"$1\" -gt 0 ]; then \"$q\" kill --pid \"$1\"; else \"$q\" kill -p \"$2\"; fi; sleep 0.5; [ -x \"$2/run.sh\" ] && exec \"$2/run.sh\"; exec \"$q\" -p \"$2\"", "sh", String(root.pid), Quickshell.shellDir]));
    }

    Process {
        id: look
        command: Session.clean(["sh", "-c", root.probe, "sh", String(root.pid)])
        stdout: StdioCollector {
            id: lookOut
            onStreamFinished: root.read(lookOut.text)
        }
        onExited: root.checking = false
    }

    // notify-send waits with -A until the notification closes and prints the
    // button that was pressed. A notify-send without -A (before libnotify
    // 0.7.10) fails, and the plain message goes out instead.
    Process {
        id: note
        property var plain: []
        property real since: 0
        onStarted: note.since = Date.now()
        stdout: StdioCollector {
            id: noteOut
            onStreamFinished: if (noteOut.text.trim() === "restart")
                root.restart()
        }
        onExited: code => {
            // At once: later it is the message that went, not the way it was asked.
            if (code !== 0 && note.plain.length > 0 && Date.now() - note.since < 1500)
                Quickshell.execDetached(note.plain);
        }
    }

    // pacman, dpkg and dnf append to their log during every transaction.
    // Settle a minute after the last line, then look again. FileView picks
    // up watchChanges only when the path is set, so it stays true; the log
    // itself is never read.
    FileView {
        path: root.packageLog
        preload: false
        watchChanges: true
        printErrors: false
        onFileChanged: settle.restart()
    }
    Timer {
        id: settle
        interval: 60000
        onTriggered: root.check()
    }

    // A little after start, out of the way of the first frames.
    Timer {
        running: true
        interval: 8000
        onTriggered: root.check()
    }
}
