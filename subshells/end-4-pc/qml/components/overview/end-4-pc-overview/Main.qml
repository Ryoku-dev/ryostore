import QtQuick
import "../../../end4pc"
import "../../../ryoku"

// end-4-PC's overview: the search launcher with the workspace grid under it.
// Ryoku's route opens it; the panel itself is shared with the other parts that
// use it (launcher, overview and clipboard search).
Item {
    id: root
    readonly property bool shown: GlobalStates.overviewOpen

    function show(mon) {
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
