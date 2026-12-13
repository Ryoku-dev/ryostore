// Python is based on Serpantinum by ilyamiro, AGPL-3.0-or-later.
// Ryoku adapter: Serpantinum's clipboard window (clipboard/Clipboard.qml) as
// Ryoku's clipboard (Super+V, route `clipboard`). Upstream's shell builds the
// window while ClipboardController is visible and drops it once it has stayed
// closed a while (Shell.qml); this part does the same with a controller of
// its own, which the route drives. The window's own dismissals (Escape, a
// click outside, copying an entry) hide the controller, and Ryoku sees
// `shown` fall. History and every action come from Ryoku's clipboard service.
import QtQuick
import Quickshell
import "../../.."
import "../../../reusables"
import "../../../clipboard" as Python

Scope {
    id: root

    readonly property bool shown: clipController.isVisible

    function show(mon) {
        clipController.show(mon || "");
    }

    function hide() {
        clipController.hide();
    }

    function toggle(mon) {
        if (root.shown)
            root.hide();
        else
            root.show(mon);
    }

    function stateDump() {
        const w = clipWindow.item;
        return {
            shown: root.shown,
            monitor: clipController.screen ? clipController.screen.name : "",
            loaded: clipWindow.active,
            entries: w ? w.allFetchedClips.length : 0,
            query: w ? w.pendingQuery : ""
        };
    }

    ClipboardController {
        id: clipController
    }

    IdleLazyLoader {
        id: clipWindow
        wanted: clipController.isVisible
        Python.Clipboard {
            controller: clipController
        }
    }

    Component.onCompleted: Runtime.acquire("clipboard")
    Component.onDestruction: Qt.callLater(function() { Runtime.release("clipboard"); })
}
