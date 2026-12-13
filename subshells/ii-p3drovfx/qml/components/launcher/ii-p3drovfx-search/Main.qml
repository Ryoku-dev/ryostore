import QtQuick
import Quickshell
import "../../../ryoku"
import "../../.."

// ii's search on its own (Super+Space): the Overview in search-only mode, as
// upstream's searchOnlyToggle opens it. The Overview is shared with the
// overview and clipboard components.
Scope {
    id: root

    readonly property bool shown: PanelHost.booted && GlobalStates.overviewOpen && GlobalStates.searchOnlyMode

    function show(mon) {
        if (!root.shown)
            GlobalStates.toggleSearchOnly(mon || "");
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
