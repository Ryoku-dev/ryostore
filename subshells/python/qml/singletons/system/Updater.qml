pragma Singleton
import QtQuick
import Quickshell
import shell.services as Ryoku
import "../../"

// Ryoku seam: the serpantinum self-updater is gone -- Ryoku ships signed
// packages and `ryoku update` is the one update path. This keeps the badge
// shape the guide and the about page read (localVersion / remoteVersion /
// updateAvailable) fed from the shell daemon's update frame instead.
Item {
    id: root

    property bool isChecking: false
    property string localVersion: root.bare(Ryoku.Updates.installed) || "..."
    // Upstream's installed package version; on Ryoku the installed release.
    readonly property string packageVersion: root.localVersion
    property string remoteVersion: root.bare(Ryoku.Updates.latest)
    readonly property bool updateAvailable: Ryoku.Updates.notifyRyoku && Ryoku.Updates.ryokuAvailable
    property string lastNotifiedVersion: ""

    // The panel's state machine has one state here: a release is waiting. Ryoku
    // downloads and installs it from Settings > Updates, so no progress, error,
    // rollback or automatic update ever happens in this shell.
    readonly property string state: root.updateAvailable ? "available" : ""
    readonly property string kind: ""
    readonly property real progress: 0
    readonly property string errorCode: ""
    readonly property string errorMessage: ""
    readonly property var reasons: []
    readonly property bool terminalMissing: false
    readonly property string rolledBackFrom: ""
    readonly property string rolledBackTo: ""

    function formatReason(reason) { return String(reason); }
    function openTerminalUpdate() { Quickshell.execDetached(["ryoku-shell", "hub", "open", "updates"]); }
    function restartToUpdate() { root.openTerminalUpdate(); }
    function retry() { root.openTerminalUpdate(); }
    function openLog() { root.openTerminalUpdate(); }
    function dismissRollback() {}

    function bare(version) {
        return String(version || "").replace(/^v/, "");
    }

    function checkUpdate() {
        Ryoku.Updates.check();
    }

    Connections {
        target: Ryoku.Updates
        function onPendingChanged() { root.framePulse++; }
    }
    property int framePulse: 0

    // keep the version strings fresh when the daemon's frame lands
    Connections {
        target: Ryoku.Updates
        function onFrameChanged() {
            root.localVersion = root.bare(Ryoku.Updates.installed) || "...";
            root.remoteVersion = root.bare(Ryoku.Updates.latest);
        }
    }
}
