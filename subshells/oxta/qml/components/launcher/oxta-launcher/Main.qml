pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../../../modules/services"
import "../../../modules/globals"

// 0xta's launcher (upstream LauncherView: fuzzy app search ranked by use,
// per-app actions, and the clipboard and emoji tabs behind their prefixes) on
// Ryoku's launcher route (Super+Space). With the whole 0xta desktop selected it
// opens inside the island, as upstream does; otherwise it comes up on its own
// in an island-shaped panel (LauncherWindow).
// Upstream's toggle opens on the apps tab with an empty search. In the island
// `shown` reads true only on that tab, so the route reopening while the
// clipboard or emoji tab is up returns to the apps tab, as upstream's
// toggleLauncher() does. The panel of its own counts as shown on every tab:
// Ryoku releases a hidden launcher, which would take the panel with it.
Scope {
    id: root

    readonly property bool onAppsTab: GlobalStates.widgetsTabCurrentIndex === 0
    readonly property bool inlineShown: Visibilities.currentActiveModule === "launcher"
    readonly property bool shown: (root.inlineShown && root.onAppsTab) || standalone.open

    function focusedMonitor() {
        if (AxctlService.focusedMonitor)
            return AxctlService.focusedMonitor.name;
        return Quickshell.screens.length > 0 ? Quickshell.screens[0].name : "";
    }

    function show(mon) {
        const name = (mon && mon.length) ? mon : root.focusedMonitor();
        GlobalStates.widgetsTabCurrentIndex = 0;
        GlobalStates.launcherSearchText = "";
        GlobalStates.launcherSelectedIndex = -1;
        if (Visibilities.opensInline("launcher", name))
            Visibilities.openModule("launcher", name);
        else
            standalone.present(name);
    }

    function hide() {
        if (!root.shown)
            return;
        if (root.inlineShown)
            Visibilities.closeModule("launcher");
        standalone.dismiss();
    }

    function toggle(mon) {
        if (root.shown)
            root.hide();
        else
            root.show(mon);
    }

    function stateDump() {
        return {
            shown: root.shown,
            inline: root.inlineShown,
            standalone: standalone.open,
            monitor: root.inlineShown ? Visibilities.lastFocusedScreen : standalone.openMon,
            tab: GlobalStates.widgetsTabCurrentIndex
        };
    }

    LauncherWindow {
        id: standalone
        owner: "oxta-launcher"
    }
}
