import QtQuick
import Quickshell
import "../../../services"
import "../../../modules/tansu/dock"

// Tansu's dock as a Ryoku dock design. Ryoku's UniversalDockHost creates one
// entry per monitor; upstream's own placement settings (dock.position,
// dock.perMonitor, dock.screen) decide which monitor shows it and on which edge.
Item {
    id: root
    required property var screen
    property bool surfaceVisible: true
    property bool stageEditing: false
    readonly property var surface: dockLoader.item

    readonly property bool hosts: {
        if (!root.screen || !SettingsService.loaded || !GameModeService.loaded || GameModeService.enabled)
            return false
        if (SettingsService.flag("dock.perMonitor"))
            return true
        const want = SettingsService.get("dock.screen")
        const named = Quickshell.screens.find(s => s.name === want)
        return (named ?? Quickshell.screens[0])?.name === root.screen.name
    }
    readonly property string edge: {
        const saved = SettingsService.get("dock.position")
        return (saved === "left" || saved === "right" || saved === "top") ? saved : "bottom"
    }

    RyokuRoutes { id: routes }

    Loader {
        id: dockLoader
        active: (root.surfaceVisible || root.stageEditing) && root.hosts
        sourceComponent: Dock {
            modelData: ({ screen: root.screen, position: root.edge,
                          perMonitor: SettingsService.flag("dock.perMonitor"), afterBar: null })
            notificationSource: PhoneLink.panel ? PhoneLink.panel.notificationSource : null
            launcher: routes
            overviewBoard: routes
        }
    }
}
