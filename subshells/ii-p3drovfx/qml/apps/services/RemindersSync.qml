pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

/**
 * Standalone RemindersSync IPC bridge.
 */
Singleton {
    id: root

    property bool syncing: false
    property string lastError: ""
    property string statusText: ""

    function syncNow() {
        Quickshell.execDetached(["ryoku-shell", "ipc", "call", "remindersSync", "sync"]);
    }
}
