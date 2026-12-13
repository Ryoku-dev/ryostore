// Nomarchy is based on Omarchy by 37signals LLC and Omarchy contributors, MIT.
// Ryoku adapter: Omarchy's dock plugin (plugins/dock) as Ryoku's dock design.
// Ryoku makes one of these per output while the design is selected and shown.
// Omarchy's dock is one service with a window on every screen, so each
// instance registers its screen with the shared dock (plugins/dock/DockShare)
// and exposes that screen's dock window as its surface. Runtime prepares the
// private settings and the app library while any part is in use.
import QtQuick
import nomarchy
import "../../../plugins/dock" as DockPlugin

Item {
    id: entry

    property var screen: null
    property bool surfaceVisible: true
    property bool stageEditing: false
    readonly property var surface: entry.registered ? DockPlugin.DockShare.surfaceFor(entry.screen) : null

    // The screen this instance put on the shared dock, so it takes off the
    // same one when Ryoku swaps the screen or hides the design.
    property var registered: null

    width: 0
    height: 0

    function sync() {
        const want = entry.surfaceVisible ? entry.screen : null;
        if (entry.registered === want) {
            if (want) DockPlugin.DockShare.setEditing(want, entry.stageEditing);
            return;
        }
        if (entry.registered) DockPlugin.DockShare.hide(entry.registered);
        entry.registered = want;
        if (want) {
            DockPlugin.DockShare.show(want);
            DockPlugin.DockShare.setEditing(want, entry.stageEditing);
        }
    }

    onScreenChanged: entry.sync()
    onSurfaceVisibleChanged: entry.sync()
    onStageEditingChanged: entry.sync()

    Component.onCompleted: {
        Runtime.acquire("dock");
        entry.sync();
    }
    Component.onDestruction: {
        if (entry.registered) DockPlugin.DockShare.hide(entry.registered);
        entry.registered = null;
        Runtime.release("dock");
    }
}
