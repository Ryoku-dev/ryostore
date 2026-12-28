// Shima is based on iNiR by snowarch and iNiR contributors, GPL-3.0-only.
// Ryoku adapter: iNiR's clipboard panel (modules/shared/clipboard) as Ryoku's
// clipboard (Super+V). While the complete Shima subshell runs, the family that is
// on opens its own, by the verb upstream's `clipboard` command uses.
import QtQuick
import Quickshell
import inir
import inir.modules.common
import inir.modules.iris.style
import inir.modules.shared.clipboard

Scope {
    id: root

    readonly property bool family: RyokuRuntime.fullActive
    readonly property bool shown: GlobalStates.clipboardOpen
        || root.family && (GlobalStates.familyVerb("clipboard", "shown")?.() ?? false)

    function show(mon) { root.ask("open", true); }
    function hide() { root.ask("close", false); }
    function ask(verb, open) {
        const own = root.family ? GlobalStates.familyVerb("clipboard", verb) : null;
        if (own) own();
        else GlobalStates.clipboardOpen = open;
    }
    function toggle(mon) {
        if (root.shown) root.hide();
        else root.show(mon);
    }
    function stateDump() { return JSON.stringify({ shown: root.shown, hosted: !root.family }); }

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
        activeAsync: !root.family && Config.ready && Directories.ready && GlobalStates.deferredPanelsReady && root.resident
        component: ClipboardPanel {}
    }

    Component.onCompleted: RyokuRuntime.acquire("clipboard")
    Component.onDestruction: {
        if (!root.family) root.hide();
        RyokuRuntime.release("clipboard");
    }
}
