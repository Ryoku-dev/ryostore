import QtQuick
import Quickshell
import Quickshell.Io
import Ryoku.Ui.Singletons

// Keeps the window in step with the language set in Ryoku. Ryoku's I18n reads
// shell.json again before its own reload has finished, so it can trail one change
// behind: once the new text is in, ask it to look again.
Item {
    FileView {
        path: (Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")) + "/ryoku/shell.json"
        watchChanges: true
        preload: false
        printErrors: false
        onFileChanged: nudge.restart()
    }
    Timer {
        id: nudge
        interval: 300
        // private to Ryoku: if it ever goes, the plain behaviour is what is left
        onTriggered: if (typeof I18n._loadCfg === "function") I18n._loadCfg()
    }
}
