pragma Singleton
import QtQuick
import Quickshell

// Ryoku adapter: Ryoku themes other apps (terminals, editors, launchers, window
// borders) from its own palette and design (Ryoku Settings -> Style). This shell writes
// no app config and installs no hooks, so it lists no targets of its own: every switch
// reads off, `stateOf` says "managed", and setEnabled() opens Ryoku's Style page
// instead of pretending a change happened.
Singleton {
    id: root

    readonly property bool ready: true
    readonly property bool settled: true
    readonly property var targets: []
    readonly property var status: ({})

    function target(id) {
        return null
    }

    function enabled(id) {
        return false
    }

    function stateOf(id) {
        return "managed"
    }

    function refreshStatus() {
    }

    function setEnabled(id, on) {
        Quickshell.execDetached(["ryoku-shell", "hub", "open", "style"])
    }

    function revert(id) {
    }
}
