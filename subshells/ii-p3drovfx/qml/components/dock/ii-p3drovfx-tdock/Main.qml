import QtQuick
import Quickshell
import "../../../ryoku"
import "../../../modules/common"
import "../../../modules/tablet/dock"

// The tablet family's taskbar as a Ryoku dock design: pinned and running apps, the
// app drawer button, the search pill, overflow and the navigation buttons, the Pixel
// Tablet's taskbar. Ryoku hosts one per screen, which is what upstream's per-screen
// TabletDock does, so each host builds that screen's TabletDockWindow itself.
Item {
    id: root

    required property var screen
    property bool surfaceVisible: true
    property bool stageEditing: false

    readonly property bool ready: PanelHost.booted
    readonly property var surface: dockLoader.item

    Component.onCompleted: {
        if (!root.ready)
            Qt.callLater(() => PanelHost.boot());
    }

    Loader {
        id: dockLoader
        active: root.ready && Config.ready && (root.surfaceVisible || root.stageEditing)
        sourceComponent: TabletDockWindow {
            screen: root.screen
        }
    }
}
