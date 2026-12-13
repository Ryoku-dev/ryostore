import QtQuick
import Quickshell
import "../../../ryoku"
import "../../.."

// Waffle's session screen (`ryoku-shell power`): Lock, Sign out, Change password,
// OLED saver and the power button, as upstream's sessionToggle opens it. The
// buttons reach Ryoku's SessionActions through the item's Session adapter.
Scope {
    id: root

    readonly property bool shown: PanelHost.booted && claim.instance !== null && GlobalStates.sessionOpen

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
        name: "wSessionScreen"
        path: "modules/waffle/sessionScreen/WaffleSessionScreen.qml"
    }
}
