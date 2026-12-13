import QtQuick
import "../../../end4pc"
import "../../../ryoku"

// end-4-PC's session screen: lock, sleep, log out, hibernate, shut down, reboot
// and firmware setup as large buttons. Each action runs through Ryoku's session verbs.
Item {
    id: root
    readonly property bool shown: GlobalStates.sessionOpen

    function show(mon) {
        Panels.set("sessionOpen", true);
    }
    function hide() {
        Panels.set("sessionOpen", false);
    }
    function toggle(mon) {
        if (root.shown)
            root.hide();
        else
            root.show(mon);
    }
    function stateDump() {
        return JSON.stringify({ shown: root.shown, loaded: Panels.loaded("session") });
    }

    Component.onCompleted: Panels.acquire("session", { session: Qt.resolvedUrl("../../../end4pc/modules/ii/sessionScreen/SessionScreen.qml") })
    Component.onDestruction: {
        root.hide();
        Panels.release("session");
    }
}
