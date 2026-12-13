import QtQuick
import Quickshell
import "../../../ryoku"
import "../../.."

// ii's Overview (Super+Tab): workspaces, windows and search, as upstream's
// overviewWorkspacesToggle opens it.
Scope {
    id: root

    readonly property bool shown: PanelHost.booted && GlobalStates.overviewOpen && !GlobalStates.searchOnlyMode

    function show(mon) {
        if (root.shown)
            return;
        GlobalStates.searchOnlyMode = false;
        GlobalStates.openOverview(mon || "");
    }
    function hide() {
        if (GlobalStates.overviewOpen)
            GlobalStates.closeOverview();
    }
    function toggle(mon) {
        if (root.shown)
            root.hide();
        else
            root.show(mon);
    }
    function stateDump() {
        return JSON.stringify({ shown: root.shown, monitor: GlobalStates.activeSearchMonitor, loaded: claim.instance !== null });
    }

    PanelClaim {
        id: claim
        name: "overview"
        path: "modules/ii/overview/Overview.qml"
    }
}
