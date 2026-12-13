import QtQuick
import "../../../end4pc"
import "../../../ryoku"

// end-4-PC's clipboard is its overview search opened on the clipboard prefix,
// reading Ryoku's clipboard history.
Item {
    id: root
    readonly property bool shown: GlobalStates.overviewOpen

    function show(mon) {
        const panel = Panels.overview;
        if (panel && !root.shown)
            panel.toggleClipboard();
        else if (!panel)
            Panels.set("overviewOpen", true);
    }
    function hide() {
        Panels.set("overviewOpen", false);
    }
    function toggle(mon) {
        if (root.shown)
            root.hide();
        else
            root.show(mon);
    }
    function stateDump() {
        return JSON.stringify({ shown: root.shown, loaded: Panels.loaded("overview") });
    }

    Component.onCompleted: Panels.acquire("overview", { overview: Qt.resolvedUrl("../../../end4pc/modules/ii/overview/Overview.qml") })
    Component.onDestruction: {
        if (Panels.lastOwner("overview"))
            root.hide();
        Panels.release("overview");
    }
}
