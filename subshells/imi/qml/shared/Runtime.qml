pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import shell.services as Host
import ".."
import "common"

Singleton {
    id: root

    property int barUsers: 0
    property int subshellUsers: 0
    property int dockUsers: 0
    // Parts selected on their own (qml/components/<kind>/imi-*) that are loaded.
    property int componentUsers: 0
    // Loaded session screens: the imi-session power menu.
    property int sessionScreens: 0
    readonly property bool barActive: barUsers > 0
    readonly property bool subshellActive: subshellUsers > 0
    readonly property bool inUse: barActive || subshellActive || dockUsers > 0 || componentUsers > 0
    readonly property var settingsWindow: settings.item

    // Whether the bar draws its own `kind` surface ("osd", "notification"):
    // while it is loaded, unless another item's design is selected for that
    // kind, which Ryoku's host then draws. With Imi's own design selected the
    // bar keeps its full version and that contribution stays empty.
    function barDraws(kind): bool {
        if (!root.barActive) return false;
        const chosen = Host.Shells.selected(kind);
        return chosen === null || chosen.item === "imi";
    }

    function closeExtras(): void {
        GlobalStates.sidebarLeftOpen = false;
        GlobalStates.sidebarRightOpen = false;
        GlobalStates.sessionOpen = false;
        GlobalStates.mediaControlsOpen = false;
        GlobalStates.modesOpen = false;
    }

    onSubshellActiveChanged: if (!subshellActive) closeExtras()
    onBarActiveChanged: {
        if (!barActive) {
            GlobalStates.closeAllBarPopups();
            GlobalStates.osdBrightnessOpen = false;
            GlobalStates.osdVolumeOpen = false;
            GlobalStates.editMode = false;
        }
    }
    onInUseChanged: if (!inUse) {
        GlobalStates.settingsOpen = false;
        GlobalStates.settingsPendingPageName = "";
    }

    LazyLoader {
        id: settings
        active: root.inUse && (GlobalStates.settingsOpen || GlobalStates.settingsPendingPageName !== "")
        source: Qt.resolvedUrl("../settings/Window.qml")
    }

    Connections {
        target: Host.ShellState
        function onSurfaceRequested(id, monitor, context): void {
            if (!root.inUse) return;
            const base = id.split("#")[0];
            if (base === "settings") GlobalStates.openSettings();
            if (!root.subshellActive) return;
            // sidebar-left is Super+Esc, Ryoku's quick settings route. Answering
            // it too opened Imi's left sidebar beside Ryoku's panel; Imi's own
            // route is the sidebarLeft IPC target.
            if (base === "sidebar-right" || base === "dashboard") GlobalStates.toggleRightSidebar(monitor);
            if (base === "session") GlobalStates.sessionOpen = !GlobalStates.sessionOpen;
        }
    }

    // The bar's and the island's session buttons open GlobalStates.sessionOpen.
    // Without the imi-session screen loaded, and with the island not drawing the
    // session menu itself, the request goes to the power menu chosen in Hub.
    Connections {
        target: GlobalStates
        function onSessionOpenChanged(): void {
            if (!GlobalStates.sessionOpen || root.sessionScreens > 0 || GlobalStates.islandOwnsSession) return;
            GlobalStates.sessionOpen = false;
            Host.ShellState.requestSurfaceActive("power", "");
        }
    }

    IpcHandler {
        target: "imi"
        function open(): void { if (root.inUse) GlobalStates.openSettings(); }
        function openSettings(): void { if (root.inUse) GlobalStates.openSettings(); }
        function toggle(): void { if (root.barActive) GlobalStates.editMode = !GlobalStates.editMode; }
    }
}
