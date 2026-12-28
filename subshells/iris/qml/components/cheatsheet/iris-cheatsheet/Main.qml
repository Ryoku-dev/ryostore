// Shima is based on iNiR by snowarch and iNiR contributors, GPL-3.0-only.
// Ryoku adapter: iNiR's cheatsheet (modules/shared/cheatsheet) as Ryoku's shortcuts
// sheet (Super+K). The sheet opens on GlobalStates.cheatsheetOpen and lists
// Ryoku's own key catalogue. While the complete Shima subshell runs, its panel
// set already holds the sheet, so this only opens it there.
import QtQuick
import Quickshell
import inir
import inir.modules.common
import inir.modules.iris.style
import inir.modules.shared.cheatsheet

Scope {
    id: root

    readonly property bool shown: GlobalStates.cheatsheetOpen
    readonly property bool panelSetShows: RyokuRuntime.fullActive && Config.ready && Directories.ready

    function show(mon) { GlobalStates.cheatsheetOpen = true; }
    function hide() { GlobalStates.cheatsheetOpen = false; }
    function toggle(mon) {
        if (root.shown) root.hide();
        else root.show(mon);
    }
    function stateDump() {
        return JSON.stringify({ shown: root.shown, hosted: !root.panelSetShows, page: sheet.item?.currentPage ?? 0 });
    }

    // Kept loaded through its closing motion, as the panel set does.
    property bool resident: root.shown
    Timer {
        id: closeGrace
        interval: IrisStyle.settleDuration + 120
        onTriggered: root.resident = root.shown
    }
    onShownChanged: {
        if (root.shown) {
            closeGrace.stop();
            root.resident = true;
        } else {
            closeGrace.restart();
        }
    }

    LazyLoader {
        id: sheet
        activeAsync: !root.panelSetShows && Config.ready && GlobalStates.deferredPanelsReady && root.resident
        component: Cheatsheet {}
    }

    Component.onCompleted: RyokuRuntime.acquire("cheatsheet")
    Component.onDestruction: {
        if (!root.panelSetShows) root.hide();
        RyokuRuntime.release("cheatsheet");
    }
}
