pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Ryoku's game mode, read live from its flags file: while it is on, the yu-panda
// parts do not animate.
Singleton {
    id: root

    readonly property bool game: root.flag
    property bool flag: false

    function read(text) {
        try {
            root.flag = JSON.parse(text).gameMode === true;
        } catch (e) {
            // half written: keep the last answer
        }
    }

    FileView {
        id: file
        path: (Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")) + "/ryoku/flags.json"
        blockLoading: true
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.read(file.text())
    }
    // the file may not exist yet
    Timer {
        interval: 5000
        repeat: true
        running: file.text() === ""
        onTriggered: file.reload()
    }
    Component.onCompleted: root.read(file.text())
}
