import QtQuick
import Quickshell
import "../../../ryoku"
import "../../.."

// ii's session screen (`ryoku-shell power`). Its buttons reach Ryoku's
// SessionActions through the Session adapter.
Scope {
    id: root

    readonly property bool shown: PanelHost.booted && GlobalStates.sessionOpen

    function show(mon) {
        GlobalStates.sessionOpen = true;
    }
    function hide() {
        GlobalStates.sessionOpen = false;
    }
    function toggle(mon) {
        GlobalStates.sessionOpen = !GlobalStates.sessionOpen;
    }
    function stateDump() {
        return JSON.stringify({ shown: root.shown, loaded: claim.instance !== null });
    }

    PanelClaim {
        id: claim
        name: "sessionScreen"
        path: "modules/ii/sessionScreen/SessionScreen.qml"
    }
}
