import QtQuick
import Quickshell
import "../../../ryoku"
import "../../.."

// The tablet family's app drawer as Ryoku's launcher (Super+Space): every app in one
// searchable grid with the search tools, as upstream's appDrawer toggle opens it.
// Opened through GlobalStates so the dock's drawer button, the bottom-edge swipe and
// type-to-search reach the same surface.
Scope {
    id: root

    readonly property bool shown: PanelHost.booted && claim.instance !== null && GlobalStates.appDrawerOpen
    property bool openPending: false
    property string pendingMonitor: ""

    function show(mon) {
        root.pendingMonitor = mon || "";
        root.openPending = true;
        root.flushPendingOpen();
    }
    function flushPendingOpen() {
        if (!root.openPending || !PanelHost.booted || claim.instance === null)
            return;
        root.openPending = false;
        if (!root.shown)
            GlobalStates.openAppDrawer(root.pendingMonitor);
    }
    function hide() {
        root.openPending = false;
        GlobalStates.appDrawerOpen = false;
    }
    function toggle(mon) {
        if (root.shown || root.openPending)
            root.hide();
        else
            root.show(mon);
    }
    function stateDump() {
        return JSON.stringify({ shown: root.shown, monitor: GlobalStates.activeAppDrawerMonitor, loaded: claim.instance !== null });
    }

    PanelClaim {
        id: claim
        name: "appDrawer"
        path: "components/launcher/ii-p3drovfx-tdrawer/AppDrawerHost.qml"
        onInstanceChanged: root.flushPendingOpen()
    }
}
