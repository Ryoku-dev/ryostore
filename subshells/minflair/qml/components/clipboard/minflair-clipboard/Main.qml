import QtQuick
import "../../../Core/Services"
import "../../../Core/Windows"
import "../../../Modules/Clipboard"

// Ryoku clipboard controller for minflair's Clipboard. With the minflair bar on screen the
// bar draws it inside its island or convex notch, as upstream does; with
// another bar it opens as upstream's own floating window.
Item {
    id: root

    readonly property bool shown: AppState.isWidgetOpen("clipboard")
    property string monitor: ""

    function show(mon) {
        root.monitor = mon || "";
        AppState.openWidget("clipboard");
    }

    function hide() {
        AppState.closeWidget("clipboard");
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

    Component.onDestruction: AppState.closeWidget("clipboard")

    WidgetLoader {
        id: loader

        widgetId: "clipboard"
        sourceComponent: Component {
            Clipboard {
            }

        }

    }

}
