import QtQuick
import "../../../Core/Services"
import "../../../Core/Windows"
import "../../../Modules/WallpaperSelector"

// Ryoku wallpaperPicker controller for minflair's WallpaperSelector. With the minflair bar on screen the
// bar draws it inside its island or convex notch, as upstream does; with
// another bar it opens as upstream's own floating window.
Item {
    id: root

    readonly property bool shown: AppState.isWidgetOpen("wallpaper")
    property string monitor: ""

    function show(mon) {
        root.monitor = mon || "";
        AppState.openWidget("wallpaper");
    }

    function hide() {
        AppState.closeWidget("wallpaper");
    }

    function toggle(mon) {
        if (root.shown)
            root.hide();
        else
            root.show(mon);
    }

    function stateDump() {
        return JSON.stringify({
            "shown": root.shown,
            "monitor": root.monitor,
            "inBar": loader.isBarOverlayHandled
        });
    }

    Component.onDestruction: AppState.closeWidget("wallpaper")

    WidgetLoader {
        id: loader

        widgetId: "wallpaper"
        sourceComponent: Component {
            WallpaperSelector {
            }

        }

    }

}
