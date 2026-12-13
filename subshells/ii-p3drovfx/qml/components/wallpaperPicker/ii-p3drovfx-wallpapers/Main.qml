import QtQuick
import Quickshell
import "../../../ryoku"
import "../../.."

// ii's wallpaper selector (Super+W while selected). Choosing a wallpaper goes
// to Ryogami through Ryoku's WallpaperApply (the Wallpapers service seam).
Scope {
    id: root

    readonly property bool shown: PanelHost.booted && GlobalStates.wallpaperSelectorOpen

    function show(mon) {
        if (root.shown)
            return;
        GlobalStates.wallpaperSelectorTarget = "desktop";
        GlobalStates.wallpaperSelectorOpen = true;
    }
    function hide() {
        GlobalStates.wallpaperSelectorOpen = false;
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
        name: "wallpaperSelector"
        path: "modules/ii/wallpaperSelector/WallpaperSelector.qml"
    }
}
