import QtQuick
import Quickshell
import "../../../ryoku"
import "../../.."

// The tablet family's Recents (Super+Tab): every open window as a card, most recent
// first, swipe a card up to close it, with the dock row and the action pills, as
// upstream's bottom-edge hold and recents toggle open it.
Scope {
    id: root

    readonly property bool shown: PanelHost.booted && claim.instance !== null && GlobalStates.recentsOpen

    function show(mon) {
        if (!root.shown)
            GlobalStates.openRecents(mon || "");
    }
    function hide() {
        GlobalStates.recentsOpen = false;
    }
    function toggle(mon) {
        if (root.shown)
            root.hide();
        else
            root.show(mon);
    }
    function stateDump() {
        return JSON.stringify({ shown: root.shown, monitor: GlobalStates.activeRecentsMonitor, loaded: claim.instance !== null });
    }

    PanelClaim {
        id: claim
        name: "tabletRecents"
        path: "modules/tablet/recents/TabletRecents.qml"
    }
}
