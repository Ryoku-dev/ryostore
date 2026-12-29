import QtQuick
import Quickshell
import Quickshell.Io
import "../common"

// Tells the shell how the lock stands, so that it has the same picture ready
// under it (desktop/Welcome.qml): "here" when it comes up, "near" at the
// first key, "ok" once the password was right. Nothing about the password is in it, and nothing
// unlocks because of it.
Item {
    id: root

    function say(state) {
        file.setText(JSON.stringify({
            state: state,
            edition: Theme.edition,
            pid: Quickshell.processId,
            at: Date.now()
        }));
    }

    Component.onCompleted: root.say("here")

    FileView {
        id: file
        path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/sparkfrost/lock.json"
        printErrors: false
        blockLoading: false
        atomicWrites: true
    }
}
