import QtQuick
import Quickshell
import "../../.."
import "../../../shared"
import "../../../extras/sessionScreen"

// Imi's session screen (lock, sleep, log out, OLED saver, hibernate, shut down,
// reboot, reboot to firmware) as the power menu. Ryoku's power route (`ryoku-shell power`)
// and Imi's own session buttons open it through GlobalStates.sessionOpen; the
// actions go through Imi's Session helper, unchanged from the bundle. With
// Imi's island set to draw the session menu, the island shows it instead.
Scope {
    id: root

    readonly property bool shown: GlobalStates.sessionOpen

    function show(mon) { GlobalStates.sessionOpen = true; }
    function hide() { GlobalStates.sessionOpen = false; }
    function toggle(mon) { GlobalStates.sessionOpen = !GlobalStates.sessionOpen; }
    function stateDump() {
        return ({ shown: root.shown, island: GlobalStates.islandOwnsSession });
    }

    Component.onCompleted: {
        Runtime.componentUsers++;
        Runtime.sessionScreens++;
    }
    Component.onDestruction: {
        GlobalStates.sessionOpen = false;
        Qt.callLater(() => {
            Runtime.componentUsers--;
            Runtime.sessionScreens--;
        });
    }

    SessionScreen {}
}
