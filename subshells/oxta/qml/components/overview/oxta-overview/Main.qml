pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../../../modules/services"
import "../../../modules/globals"
import "../../../modules/widgets/overview"

// 0xta's overview (upstream OverviewPopup: workspace grid, or the scrolling
// tape, under a window search) on Ryoku's overview route (Super+Tab).
// Upstream draws it as its own window on the screen whose overview flag is
// set, never in the island, so this entry does the same whether or not the
// rest of 0xta is selected. Opening sets that flag through Visibilities;
// upstream's own dismissals (Escape, click-away, picking a window) clear it,
// which reads back here as `shown` falling.
Scope {
    id: root

    readonly property bool shown: Visibilities.currentActiveModule === "overview"

    function focusedMonitor() {
        if (AxctlService.focusedMonitor)
            return AxctlService.focusedMonitor.name;
        return Quickshell.screens.length > 0 ? Quickshell.screens[0].name : "";
    }
    function show(mon) {
        Visibilities.openModule("overview", (mon && mon.length) ? mon : root.focusedMonitor());
    }
    function hide() {
        Visibilities.closeModule("overview");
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
            monitor: root.shown ? Visibilities.lastFocusedScreen : "",
            layout: GlobalStates.compositorLayout
        };
    }

    // Upstream shell.qml: one lazily built popup per screen, alive only while
    // that screen's overview flag is set.
    Variants {
        model: Quickshell.screens

        Loader {
            id: overviewLoader

            required property ShellScreen modelData
            readonly property var flags: Visibilities.getForScreen(modelData.name)

            active: root.shown && overviewLoader.flags.overview
            sourceComponent: OverviewPopup {
                screen: overviewLoader.modelData
            }
        }
    }
}
