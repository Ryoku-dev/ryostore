import QtQuick
import Quickshell
import "../../../ryoku"
import "../../.."

// Waffle's Start menu (Super+Space): pinned apps, recommendations, categories and
// the search page, attached to the taskbar's edge, as upstream's searchToggle
// opens it. Upstream's Start and Search buttons set the same searchOpen flag;
// while this part is not selected PanelHost sends that flag to Ryoku's launcher.
Scope {
    id: root

    readonly property bool shown: PanelHost.booted && claim.instance !== null && GlobalStates.searchOpen

    function show(mon) {
        GlobalStates.searchOpen = true;
    }
    function hide() {
        GlobalStates.searchOpen = false;
    }
    function toggle(mon) {
        if (root.shown)
            root.hide();
        else
            root.show(mon);
    }
    function stateDump() {
        return JSON.stringify({ shown: root.shown, loaded: claim.instance !== null });
    }

    PanelClaim {
        id: claim
        name: "wStartMenu"
        path: "modules/waffle/startMenu/WaffleStartMenu.qml"
    }
}
