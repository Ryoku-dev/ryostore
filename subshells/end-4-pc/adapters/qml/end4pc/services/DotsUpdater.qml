pragma Singleton

import QtQuick
import Quickshell
import ".."

// Ryoku updates the system and this item itself (Hub > Updates), so both
// buttons open that page instead of running a package manager or a git clone.
Singleton {
    id: root

    function openUpdates() {
        Quickshell.execDetached(["ryoku-shell", "hub", "open", "updates"])
        Qt.callLater(() => GlobalStates.settingsOpen = false)
    }

    function runSystemUpdate() {
        root.openUpdates()
    }

    function runUpdateDots() {
        root.openUpdates()
    }
}
