import QtQuick
import Quickshell
import "../../../ryoku"
import "../../.."

// Waffle's Task View (Super+Tab): every window of every workspace as a card on
// each screen, as upstream's overviewWorkspacesToggle opens it. The taskbar's Task
// View button sets the same overviewOpen flag; PanelHost counts this panel as
// the flag's holder while it is held.
Scope {
    id: root

    readonly property bool shown: PanelHost.booted && claim.instance !== null
        && GlobalStates.overviewOpen && !GlobalStates.searchOnlyMode

    function show(mon) {
        if (root.shown)
            return;
        GlobalStates.searchOnlyMode = false;
        GlobalStates.overviewOpen = true;
    }
    function hide() {
        GlobalStates.overviewOpen = false;
    }
    function toggle(mon) {
        if (root.shown)
            root.hide();
        else
            root.show(mon);
    }
    function stateDump() {
        return JSON.stringify({ shown: root.shown, loaded: claim.instance !== null });
    }

    PanelClaim {
        id: claim
        name: "wTaskView"
        path: "modules/waffle/taskView/WaffleTaskView.qml"
    }
}
