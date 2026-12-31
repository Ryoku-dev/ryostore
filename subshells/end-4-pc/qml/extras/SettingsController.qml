import QtQuick
import Quickshell
import "../ryoku"
import "../end4pc"

// end-4-PC's own settings window (`[shell] settingsWindow`, Super+.), the one its gear buttons open.
// With only end-4-PC's bar worn, this loads it; Panels keeps one window however many ask.
Scope {
    id: root

    readonly property bool shown: GlobalStates.settingsOpen

    function show(mon) {
        GlobalStates.settingsOpen = true;
    }

    function hide() {
        GlobalStates.settingsOpen = false;
    }

    function toggle(mon) {
        GlobalStates.settingsOpen = !GlobalStates.settingsOpen;
    }

    Component.onCompleted: Panels.acquire("settingsRoute", {
        settings: Qt.resolvedUrl("../end4pc/modules/ii/settings/Settings.qml")
    })
    Component.onDestruction: Panels.release("settingsRoute")
}
