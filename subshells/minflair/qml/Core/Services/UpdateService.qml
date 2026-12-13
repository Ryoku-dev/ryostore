import QtQuick
import Quickshell
import shell.services as Ryoku
import ".."
import "."
pragma Singleton

// Ryoku adapter for minflair's UpdateService. Upstream counted pacman and AUR
// updates with checkupdates and the AUR helper on an hourly timer and polled
// the pacman lock. In Ryoku the daemon owns the update check and streams it on
// the `updates` topic (Ryoku.Updates); updating runs from Hub's Updates page.
// The two counts map onto what Ryoku reports: "pacman" is the system packages
// pending, "aur" is Ryoku's own pending updates. Both read "..." until the
// first frame. checkUpdates() asks the daemon for a fresh check; the daemon
// keeps its own check schedule.
Item {
    id: updateService

    property bool packageOperationRunning: false
    property bool pacmanLocked: false
    readonly property bool isSystemUpdating: packageOperationRunning || pacmanLocked
    readonly property bool hasFrame: Object.keys(Ryoku.Updates.frame || {}).length > 0
    readonly property string pacmanUpdatesCount: hasFrame ? String(Ryoku.Updates.systemPending) : "..."
    readonly property string aurUpdatesCount: hasFrame ? String(Ryoku.Updates.ryokuPending) : "..."
    property bool isCheckingUpdates: false

    signal checkUpdates()

    onCheckUpdates: {
        updateService.isCheckingUpdates = true;
        checkTimeout.restart();
        Ryoku.Updates.check();
    }

    Connections {
        function onFrameChanged() {
            updateService.isCheckingUpdates = false;
            checkTimeout.stop();
        }

        target: Ryoku.Updates
    }

    // A check whose answer never arrives stops showing as running.
    Timer {
        id: checkTimeout

        interval: 60000
        repeat: false
        onTriggered: updateService.isCheckingUpdates = false
    }

}
