import QtQuick
import Quickshell
import ".."
import "../shared"

// Imi's own settings window (`[shell] settingsWindow`, Super+.), the one its gear buttons open.
// Runtime holds the window; this only reads and flips its flag, and Ryoku may unload it after a hide.
Scope {
    id: root

    readonly property bool shown: GlobalStates.settingsOpen
    // Touching Runtime keeps the holder of the window alive while the route is in use.
    readonly property bool hosted: Runtime.inUse

    function show(mon) {
        GlobalStates.openSettings();
    }

    function hide() {
        GlobalStates.settingsOpen = false;
    }

    function toggle(mon) {
        if (root.shown)
            root.hide();
        else
            root.show(mon);
    }
}
