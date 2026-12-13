pragma Singleton

import Quickshell

// Ryoku decides which tray and notification daemons run. The item never looks
// for or kills other processes.
Singleton {
    id: root

    property string killDialogQmlPath: ""

    function load() {
    }
}
