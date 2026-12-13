import QtQuick
import Quickshell
import "../../../ryoku"
import "../../.."

// ii's cheatsheet (Super+K): keybinds, periodic table, timetable and the rest.
Scope {
    id: root

    readonly property bool shown: PanelHost.booted && GlobalStates.cheatsheetOpen

    function show(mon) {
        GlobalStates.cheatsheetOpen = true;
    }
    function hide() {
        GlobalStates.cheatsheetOpen = false;
    }
    function toggle(mon) {
        GlobalStates.cheatsheetOpen = !GlobalStates.cheatsheetOpen;
    }
    function stateDump() {
        return JSON.stringify({ shown: root.shown, loaded: claim.instance !== null });
    }

    PanelClaim {
        id: claim
        name: "cheatsheet"
        path: "modules/ii/cheatsheet/Cheatsheet.qml"
    }
}
