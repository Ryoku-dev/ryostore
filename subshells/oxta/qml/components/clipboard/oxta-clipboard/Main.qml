pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../../../modules/services"
import "../../../modules/globals"
import "../../../config"
import "../../launcher/oxta-launcher"

// 0xta's clipboard (upstream ClipboardTab: searchable history with pins,
// picture and file previews, open, delete and clear) on Ryoku's clipboard
// route (Super+V). Upstream has no clipboard window of its own: its binding
// opens the launcher on the clipboard tab with the clipboard prefix typed
// (toggleLauncherWithPrefix), and this does the same. With the whole 0xta
// desktop selected that is the island; otherwise the launcher panel comes up
// on its own (LauncherWindow). In the island `shown` reads true only on the
// clipboard tab, so the route reopening from another tab returns to it, as
// upstream's toggle does; the panel of its own counts as shown on every tab,
// since Ryoku releases a hidden clipboard and would take the panel with it.
// History comes from Ryoku's clipboard service; what Ryoku cannot do with an
// entry (rename, reorder) simply has no control (ClipboardGaps).
Scope {
    id: root

    readonly property int clipboardTab: 1
    readonly property bool onClipboardTab: GlobalStates.widgetsTabCurrentIndex === root.clipboardTab
    readonly property bool inlineShown: Visibilities.currentActiveModule === "launcher"
    readonly property bool shown: (root.inlineShown && root.onClipboardTab) || standalone.open

    function focusedMonitor() {
        if (AxctlService.focusedMonitor)
            return AxctlService.focusedMonitor.name;
        return Quickshell.screens.length > 0 ? Quickshell.screens[0].name : "";
    }

    function opensInline(name) {
        return !!Visibilities.getNotchPanelForScreen(name) && OxtaDesktop.hosted("clipboard");
    }

    function show(mon) {
        const name = (mon && mon.length) ? mon : root.focusedMonitor();
        GlobalStates.widgetsTabCurrentIndex = root.clipboardTab;
        GlobalStates.launcherSearchText = Config.prefix.clipboard + " ";
        if (root.opensInline(name))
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
        GlobalStates.clearLauncherState();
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
        owner: "oxta-clipboard"
    }
}
