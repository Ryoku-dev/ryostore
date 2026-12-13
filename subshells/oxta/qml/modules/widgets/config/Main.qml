import QtQuick
import Quickshell
import "../../services"
import "../../globals"

// 0xta's settings window (`[shell] settingsWindow`, Super+.): Ambxst's own
// settings, the same window the dashboard's gear opens. GlobalShortcuts holds
// the window, so Ryoku's route and the gear toggle one window; this controller
// only reads and flips its flag, and Ryoku may unload it after a hide.
Scope {
    id: root

    readonly property bool shown: GlobalStates.settingsWindowVisible

    function show(mon) {
        if (!root.shown)
            GlobalShortcuts.toggleSettings(mon ? String(mon) : "");
    }

    function hide() {
        if (root.shown)
            GlobalShortcuts.toggleSettings("");
    }

    function toggle(mon) {
        if (root.shown)
            root.hide();
        else
            root.show(mon);
    }
}
