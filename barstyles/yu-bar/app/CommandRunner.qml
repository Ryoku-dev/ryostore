import QtQuick
import Quickshell.Io

// Runs one command at a time from an argument array (no shell) and reports the
// result as a note the window puts into words: {text} on success, and on failure
// also {unstarted: true} or {code, detail}. `text` is an English key.
Item {
    id: root

    readonly property bool busy: process.running

    signal done(bool ok, var note)

    property bool waiting: false
    property string successMessage: ""
    property string failureMessage: ""

    function run(command, success, failure) {
        if (process.running)
            return;
        root.successMessage = success;
        root.failureMessage = failure;
        root.waiting = true;
        process.command = command;
        process.running = true;
    }

    // A program that cannot be started stops running without ever exiting.
    function checkStarted() {
        if (!root.waiting || process.running)
            return;
        root.waiting = false;
        root.done(false, { text: root.failureMessage, unstarted: true });
    }

    Process {
        id: process
        stdout: StdioCollector { id: output }
        stderr: StdioCollector { id: errors }
        onExited: (exitCode, exitStatus) => {
            root.waiting = false;
            if (exitCode === 0 && exitStatus === 0) {
                root.done(true, { text: root.successMessage });
                return;
            }
            const detail = (errors.text.trim() || output.text.trim());
            root.done(false, { text: root.failureMessage, code: exitCode, detail: detail });
        }
        onRunningChanged: if (!running) Qt.callLater(root.checkStarted)
    }
}
