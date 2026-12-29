import QtQuick
import Quickshell.Io

// One-shot command runner: run(["cmd", "arg"], text => ...).
// A call made while the previous one still runs is queued, last one wins.
Process {
    id: root

    property var callback: null
    property var pending: null
    property int lastExitCode: 0

    function run(args, cb) {
        if (root.running) {
            root.pending = {
                args: args,
                cb: cb
            };
            return;
        }
        root.callback = cb ?? null;
        root.command = args;
        root.running = true;
    }

    stdout: StdioCollector {
        id: collector
        onStreamFinished: {
            const cb = root.callback;
            if (cb)
                cb(collector.text, root.lastExitCode);
        }
    }

    onExited: (exitCode, exitStatus) => {
        root.lastExitCode = exitCode;
        if (root.pending) {
            const p = root.pending;
            root.pending = null;
            Qt.callLater(() => root.run(p.args, p.cb));
        }
    }
}
