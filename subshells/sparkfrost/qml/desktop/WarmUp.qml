import QtQuick
import Quickshell
import Quickshell.Io
import "../common"
import "../services"

// After an install, an update or a new graphics driver, has every shader
// built once, by a program apart (warm.qml), soon after the shell starts: the
// lock screen, the settings, and the panels from the next start on, then do
// not wait for the driver. Once done it is noted, and nothing starts until one of the
// three changes.
// The driver gives what was built only to a program started after it, so an
// update has it done before the new version comes up (tools/update.sh).
Scope {
    id: root

    property bool due: true

    // Not while a game has the card.
    Timer {
        interval: 3000
        running: root.due && !ShellState.quiet
        onTriggered: {
            root.due = false;
            job.running = true;
        }
    }
    Process {
        id: job
        command: Session.clean(["sh", root.path(Qt.resolvedUrl("warm.sh")), root.path(Qt.resolvedUrl("..")), Updates.version])
    }
    function path(url) {
        return decodeURIComponent(String(url)).replace("file://", "").replace(/\/$/, "");
    }
}
