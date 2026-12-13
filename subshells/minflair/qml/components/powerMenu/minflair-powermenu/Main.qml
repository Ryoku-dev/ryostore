import QtQuick
import "../../../Core/Services"
import "../../../Core/Windows"

// Ryoku powerMenu controller for minflair's power menu. With the minflair bar
// on screen the bar draws it inside its island or convex notch, as upstream
// does; with another bar it opens in a floating window.
Item {
    id: root

    readonly property bool shown: AppState.isWidgetOpen("powerMenu")
    property string monitor: ""

    function show(mon) {
        root.monitor = mon || "";
        AppState.openWidget("powerMenu");
    }

    function hide() {
        AppState.closeWidget("powerMenu");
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

    Component.onDestruction: AppState.closeWidget("powerMenu")

    WidgetLoader {
        id: loader

        widgetId: "powerMenu"
        sourceComponent: Component {
            PowerMenuWindow {
            }

        }

    }

}
