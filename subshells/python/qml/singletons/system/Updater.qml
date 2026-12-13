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
