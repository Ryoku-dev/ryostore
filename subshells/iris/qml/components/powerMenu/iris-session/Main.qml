// Shima is based on iNiR by snowarch and iNiR contributors, GPL-3.0-only.
// Ryoku adapter: iNiR's iRiS session screen (modules/iris/session) as Ryoku's
// power menu (`ryoku-shell power`). The screen opens on GlobalStates.sessionOpen
// and runs its actions through Ryoku's session service. While Shima's bar runs,
// its panel set already holds the screen, so this only opens it there.
import QtQuick
import Quickshell
import inir
import inir.modules.common
import inir.modules.iris.style
import inir.modules.iris.session

Scope {
    id: root

    readonly property bool shown: GlobalStates.sessionOpen
    readonly property bool panelSetShows: RyokuRuntime.fullActive || (RyokuRuntime.barActive && Config.ready && Directories.ready
        && (Config.options?.enabledPanels ?? []).includes("irisSessionScreen")
        && (Config.options?.iris?.modules?.sessionScreen ?? true))

    function show(mon) { GlobalStates.sessionOpen = true; }
    function hide() { GlobalStates.sessionOpen = false; }
    function toggle(mon) {
        if (root.shown) root.hide();
        else root.show(mon);
    }
    function stateDump() {
        return JSON.stringify({ shown: root.shown, hosted: !root.panelSetShows, resident: root.resident });
    }

    // Kept loaded through its closing motion, as the panel set does.
    property bool resident: root.shown
    Timer {
        id: closeGrace
        interval: IrisStyle.revealDuration + 30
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
        activeAsync: !root.panelSetShows && Config.ready && GlobalStates.deferredPanelsReady && root.resident
        component: IrisSessionScreen {}
    }

    Component.onCompleted: RyokuRuntime.acquire("powerMenu")
    Component.onDestruction: {
        if (!root.panelSetShows) root.hide();
        RyokuRuntime.release("powerMenu");
    }
}
