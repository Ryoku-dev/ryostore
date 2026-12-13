pragma Singleton

import "../modules/common"
import "../modules/common/functions"
import QtQuick
import Quickshell
import Quickshell.Io

// Upstream greets on its first run with a notification and its welcome app,
// which it started as a separate `qs -p welcome.qml`. In Ryoku the welcome is
// a window of the complete subshell (qml/extras loads welcome.qml while
// welcomeOpen), first shown the first time the subshell runs, with the same
// first_run marker in the item's state folder. Upstream also set its bundled
// default wallpaper there; under Ryoku the user's wallpaper (Ryogami's) is kept
// when the subshell is applied, so nothing replaces it.
Singleton {
    id: root
    property string firstRunFilePath: `${Directories.state}/user/first_run.txt`
    property string firstRunFileContent: "This file is just here to confirm you've been greeted :>"
    property string firstRunNotifSummary: "Welcome!"
    property string firstRunNotifBody: "Hit Super+/ for a list of keybinds"
    property bool welcomeOpen: false

    function load() {
        firstRunFileView.reload()
    }

    function enableNextTime() {
        Quickshell.execDetached(["rm", "-f", FileUtils.trimFileProtocol(root.firstRunFilePath)])
    }
    function disableNextTime() {
        Quickshell.execDetached(["bash", "-c", `echo '${root.firstRunFileContent}' > '${FileUtils.trimFileProtocol(root.firstRunFilePath)}'`])
    }

    function handleFirstRun() {
        root.welcomeOpen = true
    }

    FileView {
        id: firstRunFileView
        path: Qt.resolvedUrl(firstRunFilePath)
        printErrors: false
        onLoadFailed: (error) => {
            if (error == FileViewError.FileNotFound) {
                firstRunFileView.setText(root.firstRunFileContent)
                root.handleFirstRun()
            }
        }
    }
}
