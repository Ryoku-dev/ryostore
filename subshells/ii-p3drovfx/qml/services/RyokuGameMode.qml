pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

// Ryoku's own game mode (ryoku-cmd-game-mode), so this shell's switches and Ryoku never disagree.
Singleton {
    id: root

    property bool active: false

    function set(on: bool) {
        command.command = ["ryoku-cmd-game-mode", on ? "on" : "off"];
        command.running = true;
    }

    Process {
        id: command
        onExited: state.reload()
    }

    // The request file is the state: it exists while game mode is on.
    FileView {
        id: state
        path: (Quickshell.env("RYOKU_STATE_PATH") || (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/ryoku") + "/game-mode.enabled"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.active = true
        onLoadFailed: root.active = false
    }
}
