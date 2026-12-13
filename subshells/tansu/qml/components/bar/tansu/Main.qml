import QtQuick
import Quickshell
import "../../../services"
import "../../../modules/tansu/bar"

// The Tansu bar on its own (Appearance › Bar). One upstream Bar per monitor,
// built the way upstream's shell.qml builds it; PanelLink stands in for the
// phone when the complete subshell is not selected.
Scope {
    id: root
    required property var modelData
    readonly property var surfaces: bars.instances

    readonly property var barModels: root.modelData && BarPositionService.loaded && GameModeService.loaded
        && SettingsService.flag("bar.visible")
        ? [{ screen: root.modelData, position: BarPositionService.position }] : []

    TraySource { id: tray }
    PanelLink { id: link }

    Variants {
        id: bars
        model: root.barModels
        Bar {
            traySource: tray
            quickPanel: link
            picker: link.picker
        }
    }
}
