import QtQuick
import "../../../Core/Services"
import "../../../Core/Windows"
import "../../../Modules/Launcher"

// Ryoku launcher controller for minflair's Launcher. With the minflair bar on screen the
// bar draws it inside its island or convex notch, as upstream does; with
// another bar it opens as upstream's own floating window.
Item {
    id: root

    readonly property bool shown: AppState.isWidgetOpen("launcher")
    property string monitor: ""

    function show(mon) {
        root.monitor = mon || "";
        AppState.openWidget("launcher");
    }

    function hide() {
        AppState.closeWidget("launcher");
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

    Component.onDestruction: AppState.closeWidget("launcher")

    WidgetLoader {
        id: loader

        widgetId: "launcher"
        sourceComponent: Component {
            Launcher {
            }

        }

    }

}
