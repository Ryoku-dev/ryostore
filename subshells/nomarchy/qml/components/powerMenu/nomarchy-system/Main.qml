// Nomarchy is based on Omarchy by 37signals LLC and Omarchy contributors, MIT.
// Ryoku adapter: Omarchy's power menu as Ryoku's power menu (`ryoku-shell
// power`). In Omarchy the power menu is the command menu (plugins/menu) opened
// at its System route (lock, suspend, log out, reboot, shut down), so this
// opens that menu there, the way `omarchy-menu system` does.
import QtQuick
import Quickshell
import nomarchy
import "../../../plugins/menu" as MenuPlugin

Scope {
    id: root

    readonly property bool shown: menu.item?.opened ?? false
    property string pendingMonitor: ""
    property bool pendingOpen: false

    function show(mon) {
        root.pendingMonitor = String(mon ?? "");
        root.pendingOpen = true;
        root.openReady();
    }
    function openReady() {
        if (!menu.item || !root.pendingOpen) return;
        menu.item.screenName = root.pendingMonitor;
        menu.item.open(JSON.stringify({ menu: "system" }));
        root.pendingOpen = false;
    }
    function hide() {
        root.pendingOpen = false;
        if (menu.item) menu.item.close();
    }
    function toggle(mon) {
        if (root.shown || root.pendingOpen) root.hide();
        else root.show(mon);
    }
    function stateDump() {
        return { open: root.shown, menu: menu.item?.activeMenu ?? "", resultCount: menu.item?.resultCount ?? 0 };
    }

    Component.onCompleted: Runtime.acquire("powerMenu")
    Component.onDestruction: Runtime.release("powerMenu")

    Loader {
        id: menu
        active: Runtime.settingsReady && !!Runtime.appLibrary
        sourceComponent: MenuPlugin.Menu {
            shell: QtObject {
                readonly property var appLibrary: Runtime.appLibrary
                function summon(id, payload) { return Runtime.host ? Runtime.host.summon(id, payload) : false }
            }
        }
        onLoaded: root.openReady()
    }
}
