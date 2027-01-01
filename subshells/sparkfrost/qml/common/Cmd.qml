import QtQuick
import Quickshell.Io

// One-shot command runner: run(["cmd", "arg"], text => ...).
// A call made while the previous one still runs is queued, last one wins.
Process {
    id: root

    property var callback: null
    property var pending: null
    // Whether the program came up at all.
    property bool began: false

    function run(args, cb) {
        if (root.running) {
            root.pending = {
                args: args,
                cb: cb
            };
            return;
        }
        // Newer than one that waits for its turn.
        root.pending = null;
        root.callback = cb ?? null;
        root.began = false;
        root.command = args;
        root.running = true;
    }

    stdout: StdioCollector {
        id: collector
        onStreamFinished: {
            const cb = root.callback;
            if (cb)
                cb(collector.text);
        }
    }

    onStarted: root.began = true
    onExited: () => Qt.callLater(root.next)
    // A program that is not here never starts and never ends: its answer is
    // nothing, and who asked goes on.
    onRunningChanged: {
        if (root.running || root.began || !root.callback)
            return;
        const cb = root.callback;
        root.callback = null;
        Qt.callLater(() => {
            cb("");
            root.next();
        });
    }
    function next() {
        const p = root.pending;
        if (p && !root.running)
            root.run(p.args, p.cb);
    }
}
