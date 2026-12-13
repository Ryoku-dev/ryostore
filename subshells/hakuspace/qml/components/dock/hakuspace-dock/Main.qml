import QtQuick
import "../../../hakuspace/services"
import "../../../hakuspace/components" as Components

// Ryoku dock entry for HakuSpace's Dockbar: upstream's DockBar (flared bottom
// dock, hover reveal, pins, running apps, app menu) on the screen Ryoku's
// UniversalDockHost gives this entry. While any entry is loaded the Dockbar is
// requested (AppState.dockbarHosts); the item's Taskbar layout still takes the
// bottom edge from it, as upstream does.
Item {
    id: root
    required property var screen
    property bool surfaceVisible: true
    property bool stageEditing: false
    // Upstream's bottom dock window (the one marked bottomChromeHost), found
    // once the DockBar is built: its windows sit in `data`, which cannot be
    // bound to.
    property var surface: null
    function findSurface(dock) {
        if (!dock) return null
        for (var i = 0; i < dock.data.length; ++i)
            if (dock.data[i] && dock.data[i].bottomChromeHost === true) return dock.data[i]
        return null
    }

    Component.onCompleted: AppState.dockbarHosts += 1
    Component.onDestruction: AppState.dockbarHosts -= 1

    Loader {
        id: loader
        active: !!root.screen && (root.surfaceVisible || root.stageEditing)
        sourceComponent: Component {
            Components.DockBar { modelData: root.screen }
        }
        onItemChanged: root.surface = root.findSurface(loader.item)
    }
}
