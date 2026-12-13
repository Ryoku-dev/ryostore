import QtQuick
import Quickshell
import "../../../ryoku"
import "../../../services"
import "../../../modules/common"
import "../../.."
import "../../../services/launcherSearch"

// ii's clipboard (Super+V): the Overview's clipboard search, opened with its
// prefix as upstream's overviewClipboardToggle does.
Scope {
    id: root

    readonly property string prefix: PanelHost.booted ? Config.options.search.prefix.clipboard : ""
    readonly property bool shown: PanelHost.booted && GlobalStates.overviewOpen && root.prefix !== ""
        && LauncherSearch.query.startsWith(root.prefix)

    function show(mon) {
        if (root.shown)
            return;
        if (mon)
            GlobalStates.activeSearchMonitor = mon;
        claim.instance?.toggleClipboard();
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
        return JSON.stringify({ shown: root.shown, query: LauncherSearch.query, loaded: claim.instance !== null });
    }

    PanelClaim {
        id: claim
        name: "overview"
        path: "modules/ii/overview/Overview.qml"
    }
}
