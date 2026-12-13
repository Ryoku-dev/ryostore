pragma Singleton

import QtQuick
import Quickshell

// Ryoku adapter. Upstream kills kded6, mako and dunst at startup, or asks to,
// because ii runs its own notification server and tray. Inside Ryoku the
// daemon and the shell own both, so there is nothing to kill.
Singleton {
    id: root

    property string killDialogQmlPath: ""

    function load() {
        // kept for callers; nothing to start
    }
}
