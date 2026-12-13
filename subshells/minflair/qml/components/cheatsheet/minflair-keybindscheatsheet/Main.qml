import QtQuick
import "../../../Core/Services"
import "../../../Core/Windows"
import "../../../Modules/KeybindsCheatSheet"

// Ryoku cheatsheet controller for minflair's keybinds sheet, upstream's own
// standalone window. Super+K reaches it through Ryoku's cheatsheet route.
Item {
    id: root

    readonly property bool shown: loader._isInternalActive
    property string monitor: ""

    function show(mon) {
        root.monitor = mon || "";
        if (!root.shown)
            AppState.openWidget("minflair_keybinds");

    }

    function hide() {
        if (loader.item)
            loader.item.isOpen = false;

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
            "monitor": root.monitor
        });
    }

    WidgetLoader {
        id: loader

        widgetId: "minflair_keybinds"
        exclusive: false
        sourceComponent: Component {
            KeybindsCheatSheet {
            }

        }

    }

}
