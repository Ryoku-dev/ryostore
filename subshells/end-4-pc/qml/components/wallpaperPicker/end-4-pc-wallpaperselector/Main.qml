import QtQuick
import "../../../end4pc"
import "../../../ryoku"

// end-4-PC's wallpaper selector: folders, search, Wallhaven and online grids.
// Choosing a wallpaper applies it through Ryogami.
Item {
    id: root
    readonly property bool shown: GlobalStates.wallpaperSelectorOpen

    function show(mon) {
        Panels.set("wallpaperSelectorOpen", true);
    }
    function hide() {
        Panels.set("wallpaperSelectorOpen", false);
    }
    function toggle(mon) {
        if (root.shown)
            root.hide();
        else
            root.show(mon);
    }
    function stateDump() {
        return JSON.stringify({ shown: root.shown, loaded: Panels.loaded("wallpaperSelector") });
    }

    Component.onCompleted: Panels.acquire("wallpaperSelector", { wallpaperSelector: Qt.resolvedUrl("../../../end4pc/modules/ii/wallpaperSelector/WallpaperSelector.qml") })
    Component.onDestruction: {
        root.hide();
        Panels.release("wallpaperSelector");
    }
}
